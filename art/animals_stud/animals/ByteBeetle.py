# Byte Beetle (imaginary, Glow Circuit): Traits: dark teal beetle with a small glowing screen on its back that shows a smiling face, antennae with glowing tips, six legs.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('ByteBeetle', move='scuttle', rarity='Uncommon', title='Byte Beetle')
A.tones('S', '1f6f7a').tones('K', '2a3348').pal(FR='141a2a', SC='6ff3ff', TG2='ffd84a').smooth('SC', 'TG2')   # Uncommon: bright but not Neon
A.smooth('FR')
A.body(0.4, 1.6)
A.b(-1.2, 2.4, -1.8, 1.8, 0.9, 2.6, 'S1')                                  # shell
A.b(-1.0, 2.2, -2.0, 2.0, 1.2, 2.2, 'S3')
A.b(-0.8, 2.0, -1.4, 1.4, 2.6, 3.0, 'S2')
A.b(-1.0, 2.2, -1.5, 1.5, 0.55, 0.9, 'K1')
A.b(-0.5, 1.7, -1.1, 1.1, 3.0, 3.16, 'FR')                                 # screen frame
A.b(-0.36, 1.56, -0.96, 0.96, 3.16, 3.22, 'SC')                            # screen
A.s(1.0, 1.25, 0.32, 0.58, 3.22, 3.26, 'FR')                               # the face on it
A.b(0.2, 0.36, -0.5, 0.5, 3.22, 3.26, 'FR'); A.s(0.36, 0.52, 0.5, 0.66, 3.22, 3.26, 'FR')
A.bone('head', (0, -1.2, 1.5), (0, -1.2, 2.8))
A.b(-2.3, -1.2, -1.0, 1.0, 0.9, 2.15, 'K1', 'head')
A.eyes(-2.3, 0.25, 1.35, w=0.55, h=0.55, style='white', blush=None)
A.b(-2.7, -2.3, -0.2, 0.2, 1.9, 2.6, 'S1', 'head')                         # little horn
for sx, s in ((1, 'L'), (-1, 'R')):
    a = 'antenna.' + s
    A.bone(a, (0.6 * sx, -2.0, 2.1), (1.3 * sx, -2.8, 3.4), 'head')
    A.limb((0.6 * sx, -2.0, 2.05), (1.2 * sx, -2.7, 3.2), 0.2, 0.2, 'K1', a)
    A.limb((1.15 * sx, -2.65, 3.1), (1.35 * sx, -2.9, 3.55), 0.34, 0.34, 'TG2', a)
    for i, y in enumerate((-0.6, 0.6, 1.7)):
        l = 'leg%d.%s' % (i + 1, s)
        A.bone(l, (1.7 * sx, y, 1.1), (3.0 * sx, y, 0.0))
        A.limb((1.5 * sx, y, 1.0), (2.6 * sx, y, 1.5), 0.36, 0.36, 'K1', l)
        A.limb((2.5 * sx, y, 1.55), (3.0 * sx, y + 0.1, 0.06), 0.3, 0.3, 'K3', l)
globals().update(A.module())
