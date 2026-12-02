# Dilophosaurus: Traits: a full-sized two-legged hunter, deep green with yellow-ochre spots and a pale yellow belly, two tall half-moon crests side by side on the head in a slight V (crimson to orange, dark red stripes), a long head with a notch in the upper jaw behind the nose, the jaw open on rows of white teeth, small clawed arms, long legs, a long tail held out with the tip lifting.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Dilophosaurus', move='stride', rarity='Rare', title='Dilophosaurus', note='Early Jurassic, about 193 million years ago')
A.tones('F', '3e6b46').tones('C', 'e8dca0').pal(SP='d8aa3a', CR1='c8322e', CR2='d95a34', CR3='e8823a', RS='8a1d1f', IR='f0a830')
A.smooth('SP', 'RS')
A.body(0.3, 4.7)
A.loaf(-1.8, 1.9, 1.25, 3.7, 5.6, 'F', belly_key='C1', side=0.25)          # strong body
A.b(-2.0, 0.8, -0.95, 0.95, 3.5, 4.35, 'C1')                               # pale chest and belly
for y0, y1, x0, x1 in ((-1.2, -0.6, 0.1, 0.65), (-0.2, 0.4, -0.7, -0.15), (0.75, 1.3, 0.05, 0.6)):
    A.b(y0, y1, x0, x1, 5.55, 5.64, 'SP')                                  # yellow-ochre spots, not mirrored
A.b(-1.3, -0.65, -1.54, -1.5, 4.4, 4.95, 'SP')
A.b(-1.05, -0.5, 1.5, 1.54, 4.45, 4.9, 'SP')
for sx, s in ((1, 'L'), (-1, 'R')):                                        # long legs: thigh, shin, foot, claws
    b = 'leg.' + s
    A.bone(b, (1.1 * sx, 0.5, 4.7), (1.1 * sx, 0.5, 0.0))
    A.b(-0.4, 1.4, 0.5 * sx, 1.7 * sx, 2.7, 4.9, 'F1', b)
    A.b(0.3, 1.1, 0.75 * sx, 1.45 * sx, 0.45, 2.75, 'F3', b)
    A.b(-0.75, 1.2, 0.6 * sx, 1.6 * sx, 0.0, 0.45, 'F3', b)
    for cx in (0.77, 1.1, 1.43):
        A.b(-1.05, -0.7, (cx - 0.13) * sx, (cx + 0.13) * sx, 0.0, 0.3, 'CL', b)
    a = 'arm.' + s                                                         # small arms with clawed hands
    A.bone(a, (1.1 * sx, -1.4, 4.7), (1.3 * sx, -2.45, 3.95))
    A.limb((1.05 * sx, -1.3, 4.8), (1.25 * sx, -2.5, 3.95), 0.42, 0.45, 'F1', a)
    for cx in (1.12, 1.38):
        A.b(-2.85, -2.45, (cx - 0.08) * sx, (cx + 0.08) * sx, 3.6, 3.95, 'CL', a)
A.b(0.15, 0.75, -1.74, -1.7, 3.45, 4.0, 'SP', 'leg.R')
A.bone('neck1', (0, -1.5, 5.2), (0, -2.8, 6.6))
A.limb((0, -1.3, 4.9), (0, -2.85, 6.6), 1.2, 1.3, 'F1', 'neck1')           # S-neck
A.limb((0, -1.75, 4.45), (0, -3.15, 6.0), 0.85, 0.5, 'C1', 'neck1')        # pale throat
A.bone('head', (0, -2.8, 6.6), (0, -2.8, 7.9), 'neck1')
A.b(-4.4, -2.5, -1.32, 1.32, 5.85, 7.1, 'F1', 'head')                      # skull, wider at the back
A.b(-6.5, -4.4, -0.6, 0.6, 6.45, 7.0, 'F1', 'head')                        # long snout ...
A.b(-6.5, -5.8, -0.52, 0.52, 5.95, 6.5, 'F1', 'head')                      # ... a drooping nose tip ...
A.b(-5.35, -4.4, -0.64, 0.64, 6.1, 6.5, 'F1', 'head')                      # ... the notch, then the upper jaw
A.b(-6.25, -3.3, -0.42, 0.42, 5.9, 6.15, 'MO', 'head')                     # palate
A.b(-5.85, -5.3, -0.45, 0.45, 6.12, 6.48, 'MO', 'head')                    # the notch: the mouth line kinks up behind the nose
A.s(-6.35, -6.15, 0.34, 0.5, 5.72, 6.0, 'TG', 'head')                      # upper teeth
for y in (-5.2, -4.75):
    A.s(y, y + 0.2, 0.44, 0.6, 5.78, 6.15, 'TG', 'head')
A.eyes(-4.4, 0.66, 6.2, w=0.64, h=0.7, iris='IR', blush=None)              # eyes wrap the corners of the skull:
A.eyes_side(1.32, -4.4, 6.2, d=0.7, h=0.7, iris='IR')                      # seen from the front and from the side
LEAN, BX, BZ = 7, 0.425, 6.95                                              # twin crests, leaning out a little: a V head-on


def crest(y0, y1, x0, x1, z0, z1, key):
    a = math.radians(LEAN); dx, dz = (x0 + x1) / 2 - BX, (z0 + z1) / 2 - BZ
    A.rbs((BX + dx * math.cos(a) + dz * math.sin(a), (y0 + y1) / 2, BZ - dx * math.sin(a) + dz * math.cos(a)),
          (x1 - x0, y1 - y0, z1 - z0), key, 'head', rot=(0, LEAN, 0))


crest(-6.4, -2.85, 0.2, 0.65, 6.95, 7.5, 'CR1')                            # half-moon blades, 0.45 thick
crest(-6.0, -3.1, 0.2, 0.65, 7.5, 8.05, 'CR2')
crest(-5.4, -3.5, 0.2, 0.65, 8.05, 8.5, 'CR3')
crest(-5.8, -5.5, 0.65, 0.69, 7.0, 8.0, 'RS')                              # dark red stripes
crest(-4.8, -4.5, 0.65, 0.69, 7.0, 8.45, 'RS')
A.bone('jaw', (0, -3.2, 5.95), (0, -6.0, 5.75), 'head')
A.tilt((0, -3.2, 5.95), 15)                                                # the jaw hangs open
A.b(-6.3, -3.1, -0.52, 0.52, 5.45, 5.95, 'F3', 'jaw')
A.b(-6.0, -3.3, -0.4, 0.4, 5.95, 6.02, 'MO', 'jaw')                        # mouth floor
for y in (-5.95, -5.0):
    A.s(y, y + 0.2, 0.3, 0.46, 5.9, 6.22, 'TG', 'jaw')                     # lower teeth
A.untilt()
A.chain('tail', [(0, 2.0, 4.9), (0, 3.7, 5.05), (0, 5.2, 5.25), (0, 6.6, 5.8)])
A.b(1.9, 3.7, -0.85, 0.85, 4.2, 5.45, 'F1', 'tail1')                       # long tail held out, the tip lifting
A.b(2.4, 3.0, -0.89, -0.85, 4.55, 5.05, 'SP', 'tail1')
A.b(2.9, 3.4, 0.85, 0.89, 4.6, 5.0, 'SP', 'tail1')
A.b(3.7, 5.2, -0.6, 0.6, 4.55, 5.45, 'F1', 'tail2')
A.limb((0, 5.15, 5.0), (0, 6.65, 5.75), 0.76, 0.58, 'F3', 'tail3')
globals().update(A.module())
