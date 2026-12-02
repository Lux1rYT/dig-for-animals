# Drift Manta (imaginary, Void Isles): Traits: manta that swims through the air: wide violet wings stepping up to the tips, glowing star specks, pale underside and rim, a small face between two head fins, whip tail.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('DriftManta', move='swim', rarity='Rare', title='Drift Manta')
A.tones('I', '5a4fe6').tones('L', 'e6dcff').glows(ST='fff0a0')
A.body(0.0, 2.8)
A.b(-1.9, 1.9, -1.9, 1.9, 2.1, 3.3, 'I1')                                  # body
A.b(-1.5, 1.5, -1.4, 1.4, 3.3, 3.7, 'I2')
A.b(-1.75, 1.75, -1.7, 1.7, 1.8, 2.1, 'L1')
A.b(-2.0, -1.9, -1.2, 1.2, 2.15, 3.1, 'L1')                                # pale face
A.s(-3.1, -1.9, 1.2, 1.85, 2.2, 3.0, 'I1')                                 # head fins
A.s(-3.6, -3.1, 1.3, 1.75, 2.35, 2.85, 'I3')
A.eyes(-2.0, 0.25, 2.5, w=0.6, h=0.55, style='dot', bw=0.22, bone='body')
A.b(-2.06, -2.0, -0.3, 0.3, 2.28, 2.38, 'DK')
for sx, s in ((1, 'L'), (-1, 'R')):                                        # wings in two parts, a step higher toward the tip
    wi, wo = 'wing.' + s, 'wingtip.' + s
    A.bone(wi, (1.9 * sx, 0.0, 2.7), (4.4 * sx, 0.0, 2.9))
    A.bone(wo, (4.4 * sx, 0.0, 2.9), (7.6 * sx, 0.2, 3.3), wi)
    A.b(-1.7, 1.6, 1.9 * sx, 4.4 * sx, 2.4, 3.15, 'I1', wi)
    A.b(-1.6, 1.5, 1.9 * sx, 4.4 * sx, 2.15, 2.4, 'L1', wi)
    A.b(1.6, 2.2, 1.9 * sx, 3.4 * sx, 2.45, 2.95, 'I3', wi)
    A.b(-1.2, 1.1, 4.4 * sx, 6.4 * sx, 2.65, 3.3, 'I1', wo)
    A.b(-1.1, 1.0, 4.4 * sx, 6.4 * sx, 2.42, 2.65, 'L1', wo)
    A.b(-0.6, 0.55, 6.4 * sx, 7.6 * sx, 2.85, 3.35, 'I3', wo)
    A.b(-0.5, 0.45, 6.4 * sx, 7.6 * sx, 2.68, 2.85, 'L1', wo)
    for (x, y, z, bn) in ((2.6, -0.8, 3.15, wi), (3.6, 0.6, 3.15, wi), (5.0, -0.3, 3.3, wo), (5.9, 0.4, 3.3, wo), (7.0, 0.0, 3.35, wo)):
        A.b(y - 0.17, y + 0.17, (x - 0.17) * sx, (x + 0.17) * sx, z, z + 0.06, 'ST', bn)     # star specks
for (x, y) in ((0.5, -0.7), (-0.6, 0.3), (0.4, 0.9)):
    A.b(y - 0.17, y + 0.17, x - 0.17, x + 0.17, 3.7, 3.76, 'ST')
A.chain('tail', [(0, 1.9, 2.7), (0, 4.4, 2.65), (0, 7.0, 2.6)])
A.limb((0, 1.8, 2.7), (0, 4.5, 2.65), 0.36, 0.36, 'I3', 'tail1')
A.limb((0, 4.4, 2.65), (0, 7.0, 2.6), 0.24, 0.24, 'I3', 'tail2')
A.b(6.8, 7.2, -0.2, 0.2, 2.4, 2.8, 'ST', 'tail2')
globals().update(A.module())
