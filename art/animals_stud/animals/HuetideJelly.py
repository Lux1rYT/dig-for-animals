# Huetide Jelly (imaginary, sea): Traits: stepped aqua bell with a glowing rim, a small smiling face, four frilly arms and four trailing tentacles.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('HuetideJelly', move='float', rarity='Rare', title='Huetide Jelly')
A.tones('A', '4fd6d0').tones('V', '8f8cff').glows(AG='c8fff6')
A.body(0.0, 5.8)
A.b(-1.8, 1.8, -1.8, 1.8, 5.0, 6.6, 'A1')                                  # bell
A.b(-1.4, 1.4, -1.4, 1.4, 6.6, 7.3, 'A2')
A.b(-0.8, 0.8, -0.8, 0.8, 7.3, 7.6, 'A2')
A.b(-2.1, 2.1, -2.1, 2.1, 4.6, 5.2, 'A3')                                  # skirt
A.b(-2.16, 2.16, -2.16, 2.16, 4.78, 4.98, 'AG')                            # glowing rim
A.eyes(-1.8, 0.45, 5.6, w=0.5, h=0.55, style='dot', bw=0.3, bone='body')
A.b(-1.86, -1.8, -0.3, 0.3, 5.35, 5.45, 'DK')
for i, (x, y, L) in enumerate(((1.45, -1.45, 4.0), (-1.45, -1.45, 3.6), (1.45, 1.45, 3.7), (-1.45, 1.45, 4.1), (0.0, -1.7, 2.8), (0.0, 1.7, 3.0), (1.7, 0.0, 3.1), (-1.7, 0.0, 2.7))):
    t = 'tent%d' % (i + 1)                                                 # thin wavy tentacles of different lengths
    A.bone(t, (x, y, 4.6), (x, y, 4.6 - L))
    dx, dy = (0.16 if x >= 0 else -0.16), (0.16 if y >= 0 else -0.16)
    A.b(y - 0.2, y + 0.2, x - 0.2, x + 0.2, 4.65 - L * 0.36, 4.65, 'A3', t)
    A.b(y - dy - 0.17, y - dy + 0.17, x - dx - 0.17, x - dx + 0.17, 4.65 - L * 0.70, 4.68 - L * 0.36, 'V1', t)
    A.b(y - 0.14, y + 0.14, x - 0.14, x + 0.14, 4.65 - L, 4.68 - L * 0.70, 'V3', t)
for (x, y) in ((0.55, 0.0), (-0.55, 0.0), (0.0, 0.55), (0.0, -0.55)):      # frilly arms under the bell
    A.b(y - 0.42, y + 0.42, x - 0.42, x + 0.42, 3.7, 4.65, 'A2')
    A.b(y - 0.3, y + 0.3, x - 0.3, x + 0.3, 2.9, 3.7, 'A1')
globals().update(A.module())
