# Ankylosaurus: Traits: a huge lumpy bone club with rust knobs on a stiff tail handle (swung a little to one side), a wide low body roofed with rows of light sand plates and cream cones that run on down the flanks as low keeled plates, a broad wedge head held up a little with two small horns at the back corners, a parrot beak and eyes under a heavy brow, short thick legs with hoof toes.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Ankylosaurus', move='trot', rarity='Epic', title='Ankylosaurus', note='Late Cretaceous, about 68 to 66 million years ago')
A.tones('F', '6a6236').tones('P', 'd6c08a').tones('B', 'c9c39a').tones('R', 'ba5a32').pal(CL='f2e8cc', BK='d2cba2', BK2='9d9670')
A.smooth('BK', 'BK2')
A.body(0.0, 2.6)


def leg(nm, x, y, h, w):                                                   # short thick leg, wide foot, three hoof toes
    for sx, s in ((1, 'L'), (-1, 'R')):
        bn = nm + s
        A.bone(bn, (x * sx, y, h - 0.3), (x * sx, y, 0))
        A.b(y - w / 2, y + w / 2, (x - w / 2) * sx, (x + w / 2) * sx, 0.4, h, 'F1', bn)
        A.b(y - w / 2 - 0.2, y + w / 2 + 0.1, (x - w / 2 - 0.12) * sx, (x + w / 2 + 0.12) * sx, 0.0, 0.4, 'F3', bn)
        for i in range(3):
            cx = x - w / 2 - 0.12 + (w + 0.24) * (i + 0.5) / 3
            A.b(y - w / 2 - 0.45, y - w / 2 - 0.15, (cx - 0.17) * sx, (cx + 0.17) * sx, 0.0, 0.3, 'CL', bn)


def yawed(y0, y1, x0, x1, z0, z1, key, bone, piv, deg):                   # a box turned about the upright axis through piv (x, y)
    a = math.radians(deg); cx, cy = (x0 + x1) / 2 - piv[0], (y0 + y1) / 2 - piv[1]
    c = (piv[0] + cx * math.cos(a) - cy * math.sin(a), piv[1] + cx * math.sin(a) + cy * math.cos(a), (z0 + z1) / 2)
    A.rb(c, (x1 - x0, y1 - y0, z1 - z0), key, bone, rot=(0, 0, deg))


leg('leg.', 1.75, -1.7, 1.9, 1.2)
leg('hind.', 1.7, 1.5, 2.0, 1.3)
A.loaf(-2.9, 2.5, 2.4, 1.3, 3.9, 'F', belly_key='B1')                       # wide, low body
A.s(-2.4, 2.2, 1.15, 2.75, 3.3, 4.05, 'P1')                                # armour rim along each flank
for y in (-2.35, -1.2, -0.05, 1.1):                                        # four rows of plates across the back ...
    c = y + 0.5
    A.b(y, y + 1.0, -0.9, 0.9, 3.85, 4.25, 'P2')                           # spine plate with a short cone
    A.b(c - 0.2, c + 0.2, -0.2, 0.2, 4.2, 4.55, 'CL')
    A.s(c - 0.22, c + 0.22, 1.7, 2.15, 4.0, 4.4, 'CL')                     # cones along the rim
    A.s(c - 0.47, c + 0.47, 2.6, 2.88, 2.3, 3.0, 'P1')                     # ... running on down the flanks as low plates
    A.s(c - 0.35, c + 0.35, 2.83, 3.0, 2.55, 2.77, 'CL')                   # with a keel
A.bone('head', (0, -3.1, 2.3), (0, -3.1, 3.5))
A.tilt((0, -3.1, 2.3), -10)                                                # the head is held up a little
A.b(-4.0, -2.8, -1.25, 1.25, 1.5, 3.0, 'F1', 'head')                       # short neck
A.b(-3.75, -3.25, -1.4, 1.4, 2.85, 3.25, 'P1', 'head')                     # neck half-ring
A.b(-5.6, -3.8, -1.8, 1.8, 1.2, 2.6, 'F1', 'head')                         # broad skull
A.b(-5.45, -3.95, -1.5, 1.5, 2.55, 2.85, 'P1', 'head')                     # armoured skull roof
A.b(-6.3, -5.6, -1.05, 1.05, 1.3, 2.4, 'F1', 'head')                       # snout
A.b(-6.65, -6.25, -0.75, 0.75, 1.45, 2.25, 'BK', 'head')                   # parrot beak: the upper half overhangs
A.b(-6.5, -6.25, -0.55, 0.55, 1.2, 1.45, 'BK2', 'head')
A.s(-6.35, -6.3, 0.79, 1.0, 1.95, 2.25, 'DK', 'head')                      # nostrils
A.eyes(-5.6, 1.08, 1.55, w=0.7, h=0.7, style='dot', blush=None)            # eyes on the front of the skull ...
A.eyes_side(1.8, -5.5, 1.55, d=0.7, h=0.7, style='dot')                    # ... and on its sides
A.s(-5.75, -4.7, 0.95, 1.95, 2.3, 2.65, 'P3', 'head')                      # heavy bony brow
A.limbs(A.tp((1.5, -4.15, 2.45)), A.tp((2.15, -3.65, 2.5)), 0.55, 0.45, 'P1', 'head')   # small horns at the back corners
A.limbs(A.tp((2.1, -3.7, 2.5)), A.tp((2.5, -3.3, 2.52)), 0.32, 0.3, 'CL', 'head')
A.untilt()
P, W = (0.0, 4.2), 20                                                      # the club is swung a little to the right
A.chain('tail', [(0, 2.5, 2.6), (0, 4.2, 2.4), (-0.85, 6.55, 2.0)])
A.b(2.4, 4.2, -1.1, 1.1, 1.9, 3.1, 'F1', 'tail1')
A.b(2.7, 3.95, -0.75, 0.75, 3.05, 3.35, 'P1', 'tail1')                     # tail plate
A.limbs((1.0, 3.1, 2.55), (1.7, 3.95, 2.45), 0.42, 0.34, 'CL', 'tail1')    # small triangular points at the hips
yawed(4.1, 5.0, -0.65, 0.65, 1.85, 2.65, 'F1', 'tail2', P, W)              # stiff handle
yawed(4.8, 6.5, -1.75, 1.75, 0.95, 2.7, 'P1', 'tail2', P, W)               # the club: a big wide block ...
yawed(5.0, 6.3, -1.2, 1.2, 2.7, 3.1, 'P2', 'tail2', P, W)                  # ... a lump on top ...
yawed(5.0, 6.3, 1.7, 2.3, 1.15, 2.5, 'R1', 'tail2', P, W)                  # ... big rust knobs at the sides ...
yawed(5.0, 6.3, -2.3, -1.7, 1.15, 2.5, 'R1', 'tail2', P, W)
yawed(6.45, 6.8, -1.0, 1.0, 1.15, 2.5, 'P3', 'tail2', P, W)                # ... and a blunt end
globals().update(A.module())
