# Allosaurus: Late Jurassic hunter. Traits: a brick-red triangular horn in front of and above each eye and a low rough
# brick-red ridge along the top of the snout; a long, narrow, deep skull with white serrated teeth and the jaw a little open;
# long strong arms with three big hooked claws each; strong legs with three-toed feet in mid-stride; a long tail held straight
# out; charcoal slate with paler grey bands across the back and tail, a cream belly and glowing amber eyes.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Allosaurus', move='stride', rarity='Epic', title='Allosaurus', note='Late Jurassic, about 155 to 145 million years ago')
A.tones('F', '4a4e58').tones('C', 'ecdcc0').tones('H', 'c8402e')
A.pal(BD='7a808c', CL='f4ead2', TG='fffaf0', MO='6e1c24').glows(GI='ffc23a')   # Epic: amber glowing irises
A.smooth('BD', 'H1', 'H2', 'H3')
A.body(0.0, 5.8)


def hook(x, y, z, L1, L2, w, bone):
    """hooked claw from (x, y, z) on the front of the hand: a base reaching forward and down, then a tip curling back under"""
    a1, a2 = 28, 105
    c1 = (x, y - L1 / 2 * math.cos(math.radians(a1)), z - L1 / 2 * math.sin(math.radians(a1)))
    A.rb(c1, (w, L1, w * 1.15), 'CL', bone, rot=(a1, 0, 0))
    ey, ez = y - L1 * math.cos(math.radians(a1)), z - L1 * math.sin(math.radians(a1))
    c2 = (x, ey + 0.05 - L2 / 2 * math.cos(math.radians(a2)), ez + 0.04 - L2 / 2 * math.sin(math.radians(a2)))
    A.rb(c2, (w * 0.8, L2, w * 0.9), 'CL', bone, rot=(a2, 0, 0))


# ---- torso: a deep cream chest in front of the hips, paler grey bands across the back ----
HW = 1.55
A.b(-2.8, 2.2, -HW, HW, 4.7, 7.0, 'F1')                                     # flank
A.b(-2.8, 2.2, -HW, HW, 4.3, 4.7, 'C1')                                     # cream lower flank
A.b(-2.4, 1.8, -1.3, 1.3, 7.0, 7.3, 'F2')                                   # back cap
A.s(-2.4, 1.8, HW, HW + 0.25, 5.0, 6.8, 'F3')                               # side steps
A.b(-3.2, -0.6, -1.3, 1.3, 3.7, 6.0, 'C1')                                  # deep chest
for y, z0 in ((-1.9, 5.5), (-0.6, 5.8), (0.7, 5.9)):
    A.b(y, y + 0.55, -(HW + 0.3), HW + 0.3, z0, 7.36, 'BD')                 # bands

# ---- legs: big thighs, shins slanting back from the knee, long three-toed feet, mid-stride (left foot forward) ----
for sx, s, dy in ((1, 'L', -0.6), (-1, 'R', 0.55)):
    b = 'leg.' + s
    A.bone(b, (1.5 * sx, 0.9 + dy, 5.6), (1.5 * sx, 0.9 + dy, 0.0))
    A.b(-0.4 + dy, 1.9 + dy, 0.9 * sx, 2.15 * sx, 3.5, 6.5, 'F1', b)       # thigh
    A.b(0.5 + dy, 0.95 + dy, 2.15 * sx, 2.21 * sx, 4.2, 6.4, 'BD', b)      # thigh band
    A.limb((1.52 * sx, 0.0 + dy, 4.0), (1.52 * sx, 1.15 + dy, 0.75), 0.95, 0.95, 'F3', b)   # shin
    A.b(-0.95 + dy, 1.65 + dy, 0.9 * sx, 2.15 * sx, 0.0, 0.7, 'F3', b)     # foot
    for cx in (1.1, 1.525, 1.95):
        A.b(-1.4 + dy, -0.95 + dy, (cx - 0.15) * sx, (cx + 0.15) * sx, 0.0, 0.45, 'CL', b)   # toe claws

# ---- arms: long and strong, three big hooked claws (the inner thumb claw biggest) ----
for sx, s in ((1, 'L'), (-1, 'R')):
    a = 'arm.' + s
    A.bone(a, (1.45 * sx, -2.3, 5.9), (1.85 * sx, -4.8, 4.4))
    A.limb((1.5 * sx, -2.2, 6.1), (1.8 * sx, -3.5, 4.8), 0.8, 0.8, 'F1', a)     # upper arm
    A.limb((1.8 * sx, -3.4, 4.85), (1.9 * sx, -4.7, 4.4), 0.65, 0.65, 'F3', a)  # forearm
    A.rb((1.9 * sx, -4.95, 4.35), (0.8, 0.5, 0.6), 'F3', a)                   # hand
    for cx, cz, L1, L2, w in ((1.58, 4.62, 0.62, 0.48, 0.26), (1.9, 4.38, 0.56, 0.42, 0.23), (2.22, 4.14, 0.48, 0.36, 0.2)):
        hook(cx * sx, -5.12, cz, L1, L2, w, a)

# ---- neck ----
A.bone('neck1', (0, -2.5, 6.4), (0, -3.9, 7.25))
A.limb((0, -2.3, 6.1), (0, -4.0, 7.25), 2.0, 2.0, 'F1', 'neck1')
A.limb((0, -2.9, 5.4), (0, -4.3, 6.5), 1.4, 0.8, 'C1', 'neck1')             # cream throat

# ---- head: a long, narrow, deep skull; eyes that read from the front and the side, a horn above each ----
A.bone('head', (0, -3.9, 7.25), (0, -3.9, 8.55), 'neck1')
A.head_scale(1.15, (0, -3.9, 7.25))
A.b(-5.6, -3.7, -1.05, 1.05, 6.75, 8.45, 'F1', 'head')                      # skull
A.s(-4.8, -3.8, 1.05, 1.25, 6.85, 7.85, 'F3', 'head')                       # jaw-muscle cheeks
A.b(-7.6, -5.6, -0.85, 0.85, 6.75, 7.75, 'F1', 'head')                      # long snout
for y0, y1, z1 in ((-7.35, -6.8, 7.95), (-6.74, -6.15, 8.15), (-6.09, -5.6, 8.03)):
    A.b(y0, y1, -0.2, 0.2, 7.75, z1, 'H1', 'head')                          # low rough ridge along the snout
A.s(-5.8, -4.9, 0.4, 1.1, 8.45, 8.78, 'H1', 'head')                         # triangular horns: base,
A.s(-5.72, -5.12, 0.5, 1.0, 8.78, 9.12, 'H1', 'head')                       # middle step
A.s(-5.66, -5.34, 0.6, 0.9, 9.12, 9.5, 'H2', 'head')                        # and the point
A.eyes(-5.6, 0.34, 7.87, w=0.62, h=0.52, iris='GI', blush=None)             # eyes that read from the front ...
A.eyes_side(1.05, -5.55, 7.87, d=0.64, h=0.52, iris='GI')                   # ... and from the side
A.b(-7.5, -4.1, -0.48, 0.48, 6.68, 6.75, 'MO', 'head')                      # roof of the mouth
for y, h in ((-7.5, 0.44), (-6.85, 0.32), (-6.2, 0.42)):
    A.s(y, y + 0.3, 0.52, 0.8, 6.75 - h, 6.75, 'TG', 'head')                # upper teeth, big and small: serrated
A.bone('jaw', (0, -3.9, 6.75), (0, -7.4, 6.05), 'head')
A.tilt((0, -3.9, 6.75), 17)                                                 # the jaw a little open
A.b(-7.4, -3.9, -0.75, 0.75, 6.1, 6.65, 'F3', 'jaw')                        # lower jaw
A.b(-7.2, -4.3, -0.55, 0.55, 5.9, 6.1, 'C1', 'jaw')                         # cream chin
A.b(-7.25, -4.3, -0.48, 0.48, 6.65, 6.71, 'MO', 'jaw')                      # floor of the mouth
for y in (-7.2, -6.55):
    A.s(y, y + 0.28, 0.42, 0.66, 6.65, 6.97, 'TG', 'jaw')                   # lower teeth
A.untilt()

# ---- tail: long, held straight out, bands to the tip ----
A.chain('tail', [(0, 2.0, 6.0), (0, 3.8, 6.05), (0, 5.2, 6.0), (0, 6.4, 5.9), (0, 7.2, 5.85)])
A.b(2.0, 3.8, -1.2, 1.2, 5.1, 6.8, 'F1', 'tail1')
A.b(2.2, 3.8, -0.95, 0.95, 4.8, 5.1, 'C1', 'tail1')
A.b(3.8, 5.2, -0.85, 0.85, 5.25, 6.6, 'F1', 'tail2')
A.b(5.2, 6.4, -0.55, 0.55, 5.4, 6.35, 'F1', 'tail3')
A.b(6.4, 7.2, -0.32, 0.32, 5.55, 6.15, 'F3', 'tail4')
for y, bn, hw, z0, z1 in ((2.45, 'tail1', 1.2, 5.6, 6.8), (3.2, 'tail1', 1.2, 5.6, 6.8), (4.25, 'tail2', 0.85, 5.7, 6.6), (5.6, 'tail3', 0.55, 5.8, 6.35)):
    A.b(y, y + 0.45, -hw - 0.05, hw + 0.05, z0, z1 + 0.05, 'BD', bn)
globals().update(A.module())
