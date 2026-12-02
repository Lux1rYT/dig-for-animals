# Spinosaurus (showpiece): Traits: a tall sail of stepped spines along the back, highest over the hips, deep red at the base through coral to a pale rim with softly glowing spine tips; a long, low crocodile snout with a rosette tip, conical white teeth and the jaw a little open; nostrils far back by the eyes and a small coral crest; strong reaching arms with big hooked thumb claws; short hind legs; a deep, flat paddle tail with fins above and below; teal body leaning forward from the hips, darker bands, a sand belly.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Spinosaurus', move='stride', tier='showpiece', rarity='Mythic', title='Spinosaurus',
           note='Late Cretaceous, about 99 to 93.5 million years ago; a river hunter')
A.tones('F', '2f8a8a').tones('C', 'e6d7a8').tones('S', 'ff7650')
A.pal(SD='9a1b2b', SL='ffdcc8', BD='1c5260', CL='f4ead2', TG='fffaf0', MO='7a2236', TN='e8607a', IR='ffb22e').glows(GL='ffb08c')
A.smooth('BD', 'SL')
A.body(0.0, 6.6)


def cone(y, x, z, h, w, bone, up=False):
    """conical tooth pair (mirrored): a base and a narrower tip; z = the root, up = points up"""
    sg = 1 if up else -1
    A.s(y - w / 2, y + w / 2, x - w / 2, x + w / 2, z, z + sg * h * 0.6, 'TG', bone)
    A.s(y - w * 0.27, y + w * 0.27, x - w * 0.27, x + w * 0.27, z + sg * h * 0.6, z + sg * h, 'TG', bone)


# ---- torso, sail and tail base lean forward from the hips ----
A.tilt((0, 1.7, 6.4), 10)
HW = 2.45
A.b(-4.0, 3.4, -HW, HW, 5.6, 8.3, 'F1')                                     # flank
A.b(-4.0, 3.4, -HW, HW, 4.6, 5.6, 'C1')                                     # sand lower flank
A.b(-3.6, 3.0, -1.95, 1.95, 8.3, 8.6, 'F2')                                 # back cap
A.s(-3.6, 3.0, HW, HW + 0.3, 5.9, 8.0, 'F3')                                # side steps
A.s(-3.6, 3.0, HW, HW + 0.22, 4.8, 5.6, 'C3')
A.b(-4.6, -1.0, -2.1, 2.1, 3.7, 4.6, 'C1')                                  # deep chest
A.b(-1.0, 2.8, -1.8, 1.8, 4.3, 4.6, 'C4')                                   # belly plate
A.b(-4.5, -4.0, -1.9, 1.9, 4.6, 7.6, 'C1')                                  # throat front
for y in (-3.2, -1.4, 0.4, 2.2):
    A.b(y, y + 0.7, -(HW + 0.38), HW + 0.38, 6.3, 8.38, 'BD')               # darker bands over the back

# the sail: stepped spines; deep red at the base, red, coral, light coral, a pale rim and glowing tips
CUTS = ((10.2, 'SD', 0.62), (11.9, 'S3', 0.52), (13.6, 'S1', 0.44), (99.0, 'S2', 0.44))
def sail(y0, top, bone='body', w=1.1):
    y1 = y0 + w; rim = top - 0.55; z = 8.45
    for zt, k, hw in CUTS:
        z1 = min(zt, rim)
        if rim - z1 < 0.3: z1 = rim                                         # no sliver under the rim
        A.b(y0, y1, -hw, hw, z, z1, k, bone); z = z1
        if z >= rim: break
    A.b(y0, y1, -0.36, 0.36, rim, top, 'SL', bone)                         # pale rim
    A.b(y0 + w / 2 - 0.13, y0 + w / 2 + 0.13, -0.56, 0.56, 8.45, top - 0.15, 'SD', bone)   # the spine inside the sail
    A.b(y0 + w / 2 - 0.22, y0 + w / 2 + 0.22, -0.2, 0.2, top - 0.05, top + 0.3, 'GL', bone)  # glowing spine tip
for i, top in enumerate((12.2, 13.8, 14.7, 15.2, 15.55, 15.75, 15.6, 14.9, 13.0)):
    sail(-3.9 + 1.1 * i, top)

# tail base (still in the lean)
A.chain('tail', [A.tp((0, 3.4, 7.0)), A.tp((0, 6.2, 7.0)), (0, 8.5, 7.7), (0, 11.0, 7.6), (0, 13.2, 7.5)])
A.b(3.4, 6.2, -1.7, 1.7, 5.9, 8.3, 'F1', 'tail1')
A.b(3.4, 6.2, -1.7, 1.7, 5.0, 5.9, 'C1', 'tail1')
A.b(3.7, 5.9, -1.25, 1.25, 8.3, 8.55, 'F2', 'tail1')
A.s(3.7, 5.9, 1.7, 1.95, 6.1, 8.0, 'F3', 'tail1')
A.b(4.4, 5.0, -1.76, 1.76, 6.4, 8.36, 'BD', 'tail1')
SH = A.tp((2.15, -3.4, 6.3))                                               # shoulder, carried by the lean
NK = A.tp((0, -3.8, 7.2))                                                  # base of the neck
A.untilt()

# ---- tail: a deep, flat paddle (fin above and below), widest in the middle ----
for bn, y0, y1, hw, c0, c1, ftop, fbot in (('tail2', 5.75, 8.5, 0.85, 6.7, 8.7, 10.3, 4.9),
                                          ('tail3', 8.5, 11.0, 0.58, 6.8, 8.5, 11.0, 4.1),
                                          ('tail4', 11.0, 12.6, 0.4, 6.9, 8.3, 10.3, 4.7)):
    A.b(y0, y1, -hw, hw, c0, c1, 'F1', bn)                                   # core
    A.b(y0, y1, -hw + 0.15, hw - 0.15, c0 - 0.4, c0, 'C1', bn)               # sand underside
    A.b(y0, y1, -0.26, 0.26, c1, ftop, 'F2', bn)                             # dorsal fin
    A.b(y0 + 0.2, y1, -0.26, 0.26, fbot, c0 - 0.4, 'C3', bn)                 # ventral fin
    yb = (y0 + y1) / 2 - 0.3
    A.b(yb, yb + 0.6, -hw - 0.06, hw + 0.06, c0 + 0.2, c1 + 0.06, 'BD', bn)  # bands across the paddle
    A.b(yb, yb + 0.6, -0.32, 0.32, c1, ftop + 0.06, 'BD', bn)
A.b(12.6, 13.2, -0.26, 0.26, 5.4, 9.5, 'F2', 'tail4')                       # the paddle narrows to its tip
A.b(13.2, 13.65, -0.2, 0.2, 6.4, 8.7, 'F2', 'tail4')

# ---- hind legs: short and thick ----
for sx, s in ((1, 'L'), (-1, 'R')):
    b = 'leg.' + s
    A.bone(b, (2.5 * sx, 1.7, 6.4), (2.5 * sx, 1.7, 0.0))
    A.b(0.3, 3.1, 1.5 * sx, 3.7 * sx, 3.4, 7.5, 'F1', b)                   # thigh
    A.b(1.4, 2.0, 3.7 * sx, 3.78 * sx, 4.0, 7.2, 'BD', b)                  # band
    A.b(1.0, 2.5, 1.9 * sx, 3.3 * sx, 0.8, 3.4, 'F3', b)                   # shin
    A.b(-0.5, 2.7, 1.6 * sx, 3.6 * sx, 0.0, 0.8, 'F3', b)                  # foot
    for cx in (1.95, 2.6, 3.25):
        A.b(-1.2, -0.5, (cx - 0.24) * sx, (cx + 0.24) * sx, 0.0, 0.5, 'CL', b)

# ---- arms: strong, a big hooked thumb claw; the right one reaches further out than the left ----
for sx, s, (hx, hy, hz) in ((1, 'L', (2.7, -6.9, 3.25)), (-1, 'R', (2.8, -7.75, 4.0))):
    b = 'arm.' + s
    el = (2.6, (SH[1] + hy) / 2 + 0.3, (SH[2] + hz) / 2 - 0.4)                # elbow, a little under the reach
    A.bone(b, (SH[0] * sx, SH[1], SH[2]), (hx * sx, hy - 0.4, hz - 0.1))
    A.limb((2.15 * sx, SH[1] + 0.2, SH[2] + 0.2), (el[0] * sx, el[1], el[2]), 1.45, 1.45, 'F1', b)   # upper arm
    A.limb((el[0] * sx, el[1] + 0.1, el[2] + 0.1), (hx * sx, hy + 0.3, hz + 0.1), 1.2, 1.2, 'F3', b)  # forearm
    A.rb((hx * sx, hy, hz), (1.4, 0.9, 1.15), 'F3', b)                                    # hand
    for dx in (0.4, -0.05):
        A.rb(((hx + dx) * sx, hy - 0.65, hz - 0.35), (0.32, 0.8, 0.45), 'CL', b, rot=(40, 0, 0))   # finger claws
    A.spike(((hx - 0.55) * sx, hy - 0.25, hz + 0.25), (-0.35 * sx, -0.75, -0.55), 1.55, 0.62, 'CL', bone=b)   # the big thumb claw

# ---- neck ----
A.bone('neck1', NK, (0, -6.8, 8.3))
A.limb((0, NK[1] + 0.4, NK[2] - 0.5), (0, -7.0, 8.4), 2.5, 2.7, 'F1', 'neck1')
A.limb((0, NK[1] + 0.2, NK[2] - 1.4), (0, -7.0, 7.5), 1.7, 1.1, 'C1', 'neck1')          # throat
A.limb((0, -5.0, 7.15), (0, -5.7, 7.55), 2.64, 2.84, 'BD', 'neck1')                       # band

# ---- head: long low snout, rosette tip, eyes up on bumps, nostrils far back ----
A.bone('head', (0, -6.8, 8.3), (0, -6.8, 10.0), 'neck1')
A.head_scale(1.1, (0, -6.8, 8.3))
A.b(-9.8, -6.6, -1.45, 1.45, 7.4, 9.6, 'F1', 'head')                       # skull
A.b(-9.6, -6.9, -1.05, 1.05, 9.6, 9.85, 'F2', 'head')
A.s(-9.6, -7.0, 1.45, 1.7, 7.6, 8.85, 'F3', 'head')                        # cheeks
A.b(-13.4, -9.8, -0.85, 0.85, 7.5, 8.7, 'F1', 'head')                      # long low snout
A.b(-13.2, -9.8, -0.55, 0.55, 8.7, 8.85, 'F2', 'head')
A.s(-13.4, -9.8, 0.85, 0.91, 7.5, 7.8, 'F3', 'head')                       # darker lip line
A.b(-14.4, -13.4, -1.05, 1.05, 7.3, 8.85, 'F1', 'head')                    # the rosette at the tip
A.s(-9.55, -8.2, 0.45, 1.65, 9.6, 10.6, 'F1', 'head')                      # eye bumps
A.s(-9.45, -8.3, 0.6, 1.5, 10.6, 10.75, 'F2', 'head')
A.eyes(-9.55, 0.6, 9.7, w=1.05, h=0.8, iris='IR', blush=None)              # eyes that read from the front ...
A.eyes_side(1.65, -9.55, 9.7, d=1.0, h=0.8, iris='IR')                     # ... and from the side
A.b(-11.4, -10.5, -0.22, 0.22, 8.8, 9.25, 'S3', 'head')                    # small crest
A.b(-10.5, -9.5, -0.24, 0.24, 8.8, 9.75, 'S1', 'head')
A.s(-11.3, -10.6, 0.85, 0.9, 8.3, 8.55, 'NS', 'head')                      # nostrils, set far back by the eyes
A.b(-14.1, -7.4, -0.72, 0.72, 7.36, 7.5, 'MO', 'head')                     # roof of the mouth
cone(-14.1, 0.75, 7.35, 0.7, 0.34, 'head')                                 # upper teeth: big at the rosette
cone(-13.65, 0.82, 7.35, 0.55, 0.3, 'head')
for y in (-12.6, -11.5, -10.4):
    A.s(y - 0.15, y + 0.15, 0.5, 0.78, 7.05, 7.52, 'TG', 'head')
A.bone('jaw', (0, -7.6, 7.4), (0, -13.8, 7.0), 'head')
A.tilt((0, -7.6, 7.4), 15)                                                 # the jaw a little open
A.b(-13.4, -7.6, -0.8, 0.8, 6.75, 7.36, 'F3', 'jaw')
A.b(-14.3, -13.4, -1.0, 1.0, 6.6, 7.36, 'F3', 'jaw')                       # lower rosette
A.b(-13.9, -8.0, -0.58, 0.58, 6.5, 6.75, 'C1', 'jaw')                      # sand chin
A.b(-14.1, -7.8, -0.62, 0.62, 7.36, 7.44, 'MO', 'jaw')                     # floor of the mouth
A.b(-12.2, -8.4, -0.38, 0.38, 7.44, 7.56, 'TN', 'jaw')                     # tongue
cone(-14.0, 0.72, 7.36, 0.65, 0.32, 'jaw', up=True)
cone(-13.55, 0.78, 7.36, 0.5, 0.28, 'jaw', up=True)
for y in (-12.1, -11.0, -9.9):
    A.s(y - 0.14, y + 0.14, 0.44, 0.69, 7.3, 7.72, 'TG', 'jaw')
A.untilt()
globals().update(A.module())
