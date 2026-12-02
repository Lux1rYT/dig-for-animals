# Cookie Crab (imaginary, Wafer Cliffs): Traits: a biscuit for a shell with chocolate chips on it, chocolate-chip eyes on stalks, two big pincers, six legs.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('CookieCrab', move='scuttle', rarity='Uncommon', title='Cookie Crab')
A.tones('C', 'e2a85e').tones('O', 'f2823a').pal(CH='5a3220', CR='fbe6c4')
A.smooth('CH')
A.body(0.0, 1.5)
A.b(-1.6, 1.6, -2.2, 2.2, 1.0, 2.2, 'C1')                                  # the biscuit
A.b(-2.0, 2.0, -1.8, 1.8, 1.0, 2.2, 'C1')
A.b(-1.4, 1.4, -1.6, 1.6, 2.2, 2.5, 'C2')
A.b(-1.3, 1.3, -1.5, 1.5, 0.6, 1.0, 'CR')
for x, y in ((-0.9, -0.7), (0.6, -0.9), (0.0, 0.1), (-0.8, 0.8), (0.9, 0.7), (1.2, -0.1)):
    A.b(y - 0.2, y + 0.2, x - 0.2, x + 0.2, 2.5, 2.65, 'CH')               # chocolate chips
A.b(-2.06, -2.0, -0.4, 0.4, 1.35, 1.45, 'DK'); A.s(-2.06, -2.0, 0.4, 0.52, 1.45, 1.57, 'DK')
for sx, s in ((1, 'L'), (-1, 'R')):
    e = 'antenna.' + s                                                     # eye stalks, chocolate-chip eyes
    A.bone(e, (0.55 * sx, -1.8, 2.2), (0.55 * sx, -1.8, 3.4))
    A.b(-1.95, -1.65, 0.4 * sx, 0.7 * sx, 2.1, 3.0, 'O1', e)
    A.b(-2.15, -1.5, 0.22 * sx, 0.88 * sx, 3.0, 3.65, 'CH', e)
    A.b(-2.21, -2.15, 0.5 * sx, 0.76 * sx, 3.3, 3.55, 'WH', e)
    c = 'claw.' + s                                                        # pincers
    A.bone(c, (1.7 * sx, -1.5, 1.4), (2.7 * sx, -3.4, 1.7))
    A.limb((1.5 * sx, -1.4, 1.3), (2.6 * sx, -2.8, 1.6), 0.55, 0.55, 'O1', c)
    A.b(-4.0, -2.6, 2.05 * sx, 3.25 * sx, 1.15, 2.25, 'O1', c)
    A.b(-4.65, -4.0, 2.05 * sx, 2.6 * sx, 1.75, 2.25, 'O2', c)
    A.b(-4.55, -4.0, 2.75 * sx, 3.25 * sx, 1.15, 1.6, 'O2', c)
    for i, y in enumerate((-0.6, 0.4, 1.3)):                               # legs
        l = 'leg%d.%s' % (i + 1, s)
        A.bone(l, (1.9 * sx, y, 1.3), (3.4 * sx, y, 0.0))
        A.limb((1.7 * sx, y, 1.2), (3.0 * sx, y, 1.75), 0.42, 0.42, 'O1', l)
        A.limb((2.9 * sx, y, 1.8), (3.5 * sx, y + 0.1, 0.06), 0.36, 0.36, 'O3', l)
globals().update(A.module())
