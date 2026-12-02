# Griffin (monster, showpiece): Traits: white eagle head with a gold hooked beak and glowing eyes, a white feathered chest and front legs with yellow talons, a tan lion body and hind legs, raised wings of shingled brown feathers with white tips, a lion tail with a dark tuft.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Griffin', move='trot', tier='showpiece', rarity='Legendary')
A.tones('T', 'd9a55a').tones('W', 'fbf7ee').tones('N', '8a5a36').pal(BK='ffc23a', BK2='e89a1a', CL='3a2e2a', TU='5a3a22').glows(GL='ffe45a')
A.body(0.4, 5.8)
A.legs('hind.%', 1.8, 3.2, 4.0, w=1.5, d=1.7, key='T1', paw='T3', paw_h=0.6, toes=3, claw='CL', grow=0.12, fwd=0.35)
A.s(2.2, 4.4, 2.2, 2.8, 3.8, 6.6, 'T3', 'hind.%')                          # haunches
for sx, s in ((1, 'L'), (-1, 'R')):                                        # eagle front legs
    b = 'leg.' + s
    A.bone(b, (1.7 * sx, -2.6, 4.2), (1.7 * sx, -2.6, 0.0))
    A.b(-3.3, -1.9, 0.9 * sx, 2.5 * sx, 2.2, 4.4, 'W1', b)
    A.b(-3.0, -2.2, 1.2 * sx, 2.2 * sx, 0.55, 2.2, 'BK', b)
    A.b(-3.9, -1.9, 0.9 * sx, 2.5 * sx, 0.0, 0.6, 'BK', b)
    for cx in (1.15, 1.7, 2.25):
        A.b(-4.45, -3.9, (cx - 0.2) * sx, (cx + 0.2) * sx, 0.0, 0.45, 'CL', b)
A.loaf(-3.2, 4.0, 2.2, 3.6, 7.6, 'T', cap2=0.3, side=0, front=0)
A.b(-3.9, -3.2, -2.0, 2.0, 3.9, 7.9, 'W1')                                 # feathered chest
A.b(-4.4, -3.9, -1.4, 1.4, 4.4, 7.3, 'W2')
A.s(-3.4, -1.6, 2.2, 2.6, 4.6, 7.4, 'W3')
A.b(-3.3, -1.2, -1.9, 1.9, 7.6, 8.0, 'W1')
A.bone('neck1', (0, -3.4, 7.4), (0, -4.4, 9.6))
A.limb((0, -3.2, 7.0), (0, -4.5, 9.8), 2.4, 2.4, 'W1', 'neck1')
A.bone('head', (0, -4.4, 9.6), (0, -4.4, 11.2), 'neck1')
A.b(-7.0, -3.8, -1.6, 1.6, 9.2, 11.6, 'W1', 'head')                        # skull
A.b(-6.6, -4.2, -1.2, 1.2, 11.6, 11.9, 'W2', 'head')
A.b(-8.4, -7.0, -0.8, 0.8, 9.9, 10.9, 'BK', 'head')                        # hooked beak
A.b(-8.9, -8.4, -0.5, 0.5, 9.35, 10.6, 'BK2', 'head')
A.b(-7.9, -7.0, -0.5, 0.5, 10.9, 11.1, 'BK2', 'head')
A.bone('jaw', (0, -7.0, 9.9), (0, -8.2, 9.6), 'head')
A.b(-8.2, -6.95, -0.6, 0.6, 9.5, 9.9, 'BK2', 'jaw')
A.eyes_glow(-6.7, 0, 10.45, w=1.0, h=0.6, key='GL', side=1.6, brow='N1')
A.spikes((1.2, -4.6, 11.5), (0.4, 0.5, 1.0), 1.7, 0.6, 'W1', 'N1', 'head')  # ear tufts
for sx, s in ((1, 'L'), (-1, 'R')):                                        # wings
    wi, wo = 'wing.' + s, 'wingtip.' + s
    A.bone(wi, (2.2 * sx, -0.8, 7.4), (6.2 * sx, -0.8, 10.6))
    A.bone(wo, (6.2 * sx, -0.8, 10.6), (11.0 * sx, -0.8, 11.5), wi)
    A.limb((2.0 * sx, -0.8, 7.2), (6.3 * sx, -0.8, 10.7), 1.2, 0.9, 'N1', wi)
    A.limb((6.1 * sx, -0.8, 10.6), (11.1 * sx, -0.8, 11.5), 1.0, 0.7, 'N1', wo)
    for i, (x, L) in enumerate(((2.9, 2.9), (4.0, 3.6), (5.1, 4.2))):
        top = 7.2 + (x - 2.0) * 0.81; dy = -0.9 + (0.1 if i % 2 else -0.05)
        A.b(dy, dy + 0.42, (x - 0.5) * sx, (x + 0.5) * sx, top - 1.1 - L * 0.55, top + 0.05, 'N3', wi)
        A.b(dy + 0.06, dy + 0.46, (x - 0.46) * sx, (x + 0.46) * sx, top - 1.1 - L, top - 1.1 - L * 0.55, 'W1', wi)
    for i, (x, L) in enumerate(((6.6, 4.8), (7.7, 5.0), (8.8, 4.6), (9.9, 3.9), (10.9, 2.9))):
        top = 10.6 + (x - 6.1) * 0.18; dy = -0.9 + (0.1 if i % 2 else -0.05)
        A.b(dy, dy + 0.42, (x - 0.5) * sx, (x + 0.5) * sx, top - 0.9 - L * 0.5, top + 0.05, 'N3', wo)
        A.b(dy + 0.06, dy + 0.46, (x - 0.46) * sx, (x + 0.46) * sx, top - 0.9 - L, top - 0.9 - L * 0.5, 'W1', wo)
A.chain('tail', [(0, 4.0, 6.6), (0, 6.6, 7.4), (0, 8.4, 6.5), (0, 9.5, 5.8)])
A.limb((0, 3.9, 6.5), (0, 6.6, 7.4), 0.55, 0.55, 'T1', 'tail1')
A.limb((0, 6.5, 7.4), (0, 8.4, 6.5), 0.5, 0.5, 'T1', 'tail2')
A.limb((0, 8.2, 6.6), (0, 9.5, 5.8), 1.15, 1.15, 'TU', 'tail3')
globals().update(A.module())
