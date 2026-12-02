# Sea Turtle: Traits: 1 long front flippers swept back like wings, 2 a low streamlined shell of big plates (dark spine row, green sides, darker rim) split by pale seams, the same green scales with pale edges on the flippers and head, 3 head and flippers always out: a kind beaked face with big eyes, pale underside.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal, _euler

A = Animal('SeaTurtle', move='swim', rarity='Rare', title='Sea Turtle', note='')
A.tones('G', '4fa87a').tones('K', 'e8d39a').pal(P='2f7a55', W='f6efc8', BK='c29a4a', BK2='9a7436', IR='3a2a1e', BN='e6e2d6', BD='9a9484')
A.smooth('BK', 'BK2', 'BN', 'BD')
A.body(0.0, 3.0)


def paddle(O, rot, parts, bone):
    """A flat limb of boxes that share one turn, built on the left side and mirrored. O = joint (left side),
    rot = (0, droop, sweep) degrees; parts = (u0, u1, v0, v1, w0, w1, key): u along the span (outward),
    v along the chord (+ = toward the tail), w through the thickness (+ = up)."""
    for sx, s in ((1, 'L'), (-1, 'R')):
        r = (rot[0], rot[1] * sx, rot[2] * sx); ax = _euler(r)
        for u0, u1, v0, v1, w0, w1, key in parts:
            off = ((u0 + u1) / 2 * sx, (v0 + v1) / 2, (w0 + w1) / 2)
            c = tuple((O[0] * sx if k == 0 else O[k]) + sum(ax[i][k] * off[i] for i in range(3)) for k in range(3))
            A.rb(c, (u1 - u0, v1 - v0, w1 - w0), key, bone.replace('%', s), r)


def along(O, rot, u):
    ax = _euler(rot); return tuple(O[k] + ax[0][k] * u for k in range(3))


# ---- shell: pale plastron, darker rim, a pale seam layer, big plates on top with gaps (the seams) ----
A.b(-1.75, 2.3, -1.8, 1.8, 2.0, 2.5, 'W')                                  # plastron
A.b(-1.95, 2.25, -2.25, 2.25, 2.45, 3.0, 'G3')                             # rim (marginal plates)
A.b(-2.25, -1.95, -1.6, 1.6, 2.45, 2.95, 'G3')
A.b(2.25, 2.75, -1.55, 1.55, 2.45, 2.95, 'G3')                             # the shell tapers to a point behind
A.b(2.75, 3.1, -0.75, 0.75, 2.45, 2.9, 'G3')
A.b(-1.85, 2.15, -1.98, 1.98, 2.95, 3.08, 'W')                             # seam layer
for y0, y1, top in ((-1.75, -0.55, 3.88), (-0.33, 0.95, 3.8), (1.17, 2.05, 3.52)):
    A.b(y0, y1, -0.73, 0.73, 3.04, top, 'P')                               # spine row, sloping down to the tail
for y0, y1, x1, top in ((-1.75, -0.12, 1.88, 3.52), (0.1, 1.22, 1.88, 3.38), (1.44, 2.05, 1.6, 3.24)):
    A.s(y0, y1, 0.95, x1, 3.04, top, 'G1')                                 # side plates
for y in (-1.05, 0.1, 1.25):
    A.s(y - 0.11, y + 0.11, 2.2, 2.3, 2.58, 2.98, 'W')                     # seams between the rim plates
A.b(2.2, 2.7, 0.6, 1.1, 2.9, 3.12, 'BN')                                   # Rare: a cluster of smooth barnacles at the back, one side only
A.b(2.33, 2.57, 0.73, 0.97, 3.12, 3.27, 'BN')
A.b(2.4, 2.5, 0.8, 0.9, 3.27, 3.3, 'BD')
A.b(1.65, 2.0, 1.15, 1.5, 3.19, 3.36, 'BN')
A.b(1.78, 1.88, 1.28, 1.38, 3.36, 3.39, 'BD')
A.b(2.25, 2.5, 1.15, 1.4, 2.9, 3.03, 'BN')
A.b(2.33, 2.42, 1.23, 1.32, 3.03, 3.06, 'BD')

# ---- head on a short neck, raised ----
A.bone('head', (0, -1.9, 2.9), (0, -3.3, 3.5))
A.tilt((0, -1.9, 2.9), -12)
A.b(-2.6, -1.7, -0.7, 0.7, 2.4, 3.4, 'K1', 'head')                         # neck
A.loaf(-4.1, -2.45, 1.2, 2.4, 4.4, 'K', bone='head', front=0, side=0, back=0, belly_key='W', inset=0.3)
A.s(-3.75, -3.0, 0.12, 0.75, 4.35, 4.46, 'G1', 'head')                     # green scales on the crown
A.eyes(-4.1, 0.35, 3.1, w=0.85, h=0.9, bone='head', blush=None)
A.eyes_side(1.2, -4.1, 3.1, d=0.72, h=0.9, bone='head')
A.b(-4.36, -4.1, -0.4, 0.4, 2.62, 3.08, 'BK', 'head')                      # beak: narrow, the upper half overhangs
A.b(-4.42, -4.3, -0.18, 0.18, 2.55, 2.9, 'BK', 'head')                     # with a small hook in the middle
A.b(-4.25, -4.1, -0.3, 0.3, 2.48, 2.62, 'BK2', 'head')
A.s(-4.13, -4.1, 0.4, 0.68, 2.66, 2.76, 'DK', 'head')                      # smile corners
A.s(-4.15, -4.1, 0.85, 1.2, 2.78, 2.98, 'BL', 'head')                      # blush
A.untilt()

# ---- front flippers: long, swept back, drooping a little, bending back at the wrist; green scales on top ----
OF, RI, RO = (1.2, -1.55, 2.7), (0, 20, 32), (0, 24, 58)
WR = along(OF, RI, 2.0)
TIP = along(WR, RO, 1.85)
A.bone_lr('fin.%', OF, TIP)
paddle(OF, RI, [(0.0, 2.05, -0.62, 0.62, -0.27, 0.27, 'K1'), (1.15, 1.95, -0.45, 0.45, 0.25, 0.32, 'G1')], 'fin.%')
paddle(WR, RO, [(-0.15, 1.2, -0.52, 0.48, -0.23, 0.23, 'K1'), (1.15, 1.85, -0.4, 0.12, -0.2, 0.2, 'K1'),
                (0.05, 1.05, -0.36, 0.3, 0.21, 0.28, 'G1')], 'fin.%')

# ---- back flippers: short rudders ----
OH, RH = (1.0, 2.0, 2.45), (0, 10, 52)
A.bone_lr('hind.%', OH, along(OH, RH, 1.85))
paddle(OH, RH, [(0.0, 1.5, -0.45, 0.45, -0.2, 0.2, 'K1'), (1.4, 1.85, -0.3, 0.3, -0.18, 0.18, 'K1'),
                (0.6, 1.35, -0.3, 0.3, 0.18, 0.25, 'G1')], 'hind.%')

# ---- short tail ----
A.bone('tail1', (0, 2.6, 2.4), (0, 3.8, 2.35))
A.b(2.6, 3.5, -0.3, 0.3, 2.15, 2.6, 'K1', 'tail1')
A.b(3.5, 3.8, -0.18, 0.18, 2.22, 2.5, 'K1', 'tail1')
globals().update(A.module())
