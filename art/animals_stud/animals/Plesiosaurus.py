# Plesiosaurus: Traits: 1 a long stiff neck carried forward near level, ending in a small head with big kind eyes and a grin of needle teeth 2 four long broad paddle flippers, tapering and swept back, a small glowing spot near each tip 3 a broad flat body with a short tail; sea-teal back with big darker spots, cream belly up the flanks.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Plesiosaurus', move='swim', rarity='Rare', title='Plesiosaurus',
           note='Early Jurassic, about 200 to 193 million years ago; a sea reptile, not a dinosaur')
A.tones('F', '3a9bb0').tones('C', 'f5f0dc').pal(SP='2a6f86', TG='fffaf0', MO='c8506a', IR='6a4226').glows(GL='9ff2ff')
A.body(0.0, 3.0)


def paddle(bone, S, roll, yaw, parts, dot=None):
    """mirrored flipper from the shoulder S: parts (t0, t1, chord, thickness, key) along it, swept back and drooping;
    dot = (t, size, thickness of that part, key): a small spot sunk into its top"""
    r, w = math.radians(roll), math.radians(yaw)
    dx = (math.cos(r) * math.cos(w), math.cos(r) * math.sin(w), -math.sin(r))
    dz = (math.sin(r) * math.cos(w), math.sin(r) * math.sin(w), math.cos(r))
    A.bone_lr(bone, S, tuple(S[i] + dx[i] * parts[-1][1] for i in range(3)))
    for t0, t1, ch, th, k in parts:
        A.rbs(tuple(S[i] + dx[i] * (t0 + t1) / 2 for i in range(3)), (t1 - t0, ch, th), k, bone, rot=(0, roll, yaw))
    if dot:
        t, sz, th, k = dot
        A.rbs(tuple(S[i] + dx[i] * t + dz[i] * (th / 2 + 0.02) for i in range(3)), (sz, sz, 0.1), k, bone, rot=(0, roll, yaw))


# ---- broad flat body: teal above, the cream belly climbing the flanks, big darker spots ----
A.b(-2.2, 2.2, -2.3, 2.3, 2.3, 4.0, 'F1')
A.b(-2.2, 2.2, -2.3, 2.3, 1.65, 2.3, 'C1')
A.b(-1.8, 1.8, -1.8, 1.8, 1.3, 1.65, 'C4')                                # belly plate
A.b(-1.8, 1.8, -1.85, 1.85, 4.0, 4.35, 'F2')                              # back, two light steps
A.b(-1.2, 1.2, -1.25, 1.25, 4.35, 4.6, 'F2')
A.s(-1.8, 1.8, 2.3, 2.6, 2.6, 3.75, 'F3')                                 # side steps
A.b(-2.6, -2.2, -1.8, 1.8, 2.3, 3.7, 'F1')                                # shoulders
A.b(2.2, 2.6, -1.7, 1.7, 2.3, 3.6, 'F1')                                  # hips
for y0, y1, x0, x1, z0, z1 in ((-1.15, -0.2, 0.1, 1.15, 4.55, 4.65), (0.3, 1.1, -1.2, -0.45, 4.55, 4.65),   # on the top
                               (-1.0, -0.1, -1.8, -1.3, 4.3, 4.4), (0.4, 1.5, 1.3, 1.8, 4.3, 4.4),          # on the first step
                               (-1.6, -0.6, 1.6, 2.67, 3.55, 4.42), (1.0, 1.6, 1.6, 2.67, 3.6, 4.42),      # draped over the rim of the back
                               (0.2, 1.4, -2.67, -1.6, 3.55, 4.42), (-1.7, -1.1, -2.67, -1.6, 3.65, 4.42)):
    A.b(y0, y1, x0, x1, z0, z1, 'SP')                                     # big darker spots, not mirrored

# ---- long neck, carried forward and nearly level (it was stiff) ----
A.chain('neck', [(0, -2.3, 3.2), (0, -4.8, 3.45), (0, -7.2, 3.7)])
A.b(-4.9, -2.1, -0.95, 0.95, 2.65, 3.85, 'F1', 'neck1')
A.b(-4.9, -2.1, -0.75, 0.75, 2.4, 2.65, 'C1', 'neck1')                    # cream throat
A.b(-4.7, -2.3, -0.6, 0.6, 3.85, 4.03, 'F2', 'neck1')
A.b(-4.2, -3.4, -0.45, 0.3, 3.98, 4.08, 'SP', 'neck1')
A.b(-7.3, -4.8, -0.78, 0.78, 2.9, 3.98, 'F1', 'neck2')
A.b(-7.3, -4.8, -0.58, 0.58, 2.65, 2.9, 'C1', 'neck2')
A.b(-7.1, -5.0, -0.45, 0.45, 3.98, 4.14, 'F2', 'neck2')
A.b(-6.4, -5.7, 0.73, 0.83, 3.15, 3.7, 'SP', 'neck2')
A.b(-5.6, -5.0, -0.83, -0.73, 3.2, 3.75, 'SP', 'neck2')

# ---- small head: big kind eyes on the front corners, a grin of needle teeth ----
A.bone('head', (0, -7.2, 3.7), (0, -7.2, 4.9), 'neck2')
A.b(-8.1, -6.9, -1.3, 1.3, 2.85, 4.5, 'F1', 'head')                       # skull, just wide enough for the eyes
A.b(-7.9, -7.1, -0.9, 0.9, 4.5, 4.68, 'F2', 'head')
A.b(-9.1, -8.1, -0.5, 0.5, 3.05, 3.7, 'F1', 'head')                       # narrow snout
A.eyes(-8.1, 0.55, 3.62, w=0.75, h=0.8, iris='IR', blush=None)            # big kind eyes, head-on ...
A.eyes_side(1.3, -8.1, 3.62, d=0.72, h=0.8, style='dot')                  # ... wrapping round onto the sides
for y in (-8.95, -8.45):
    A.s(y, y + 0.18, 0.42, 0.6, 2.72, 3.15, 'TG', 'head')                 # upper needle teeth over the lip
A.bone('jaw', (0, -7.3, 2.95), (0, -9.0, 2.8), 'head')
A.tilt((0, -7.3, 2.95), 10)                                               # the mouth a little open
A.b(-9.05, -7.1, -0.5, 0.5, 2.6, 3.0, 'C1', 'jaw')                        # pale chin
A.b(-8.9, -7.3, -0.38, 0.38, 3.0, 3.06, 'MO', 'jaw')
for y in (-8.72, -8.22):
    A.s(y, y + 0.18, 0.36, 0.54, 2.9, 3.33, 'TG', 'jaw')                  # lower needle teeth, between the upper ones
A.untilt()

# ---- four long broad paddle flippers, tapering and swept back; a small glowing spot near each tip ----
paddle('fin.%', (1.9, -1.2, 2.75), 10, 38, ((0, 1.2, 1.7, 0.55, 'F1'), (1.0, 2.4, 1.45, 0.5, 'F1'), (2.2, 3.1, 1.05, 0.46, 'F3'), (2.9, 3.6, 0.65, 0.42, 'F3')),
       dot=(2.65, 0.4, 0.46, 'GL'))
paddle('hind.%', (1.8, 1.4, 2.75), 10, 44, ((0, 1.1, 1.5, 0.5, 'F1'), (0.9, 2.2, 1.3, 0.46, 'F1'), (2.0, 2.8, 0.95, 0.44, 'F3'), (2.6, 3.2, 0.6, 0.4, 'F3')),
       dot=(2.4, 0.36, 0.44, 'GL'))

# ---- short tail ----
A.chain('tail', [(0, 2.3, 3.0), (0, 3.9, 2.95), (0, 5.5, 2.9)])
A.b(2.2, 4.0, -1.15, 1.15, 2.3, 3.5, 'F1', 'tail1')
A.b(2.2, 4.0, -0.95, 0.95, 2.05, 2.3, 'C1', 'tail1')
A.b(2.4, 3.8, -0.75, 0.75, 3.5, 3.7, 'F2', 'tail1')
A.b(2.8, 3.4, 0.1, 0.7, 3.65, 3.75, 'SP', 'tail1')
A.b(3.9, 5.1, -0.65, 0.65, 2.5, 3.3, 'F1', 'tail2')
A.b(5.0, 5.6, -0.4, 0.4, 2.6, 3.15, 'F3', 'tail2')
globals().update(A.module())
