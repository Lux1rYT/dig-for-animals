# Phoenix (showpiece): Traits: huge spread wings of shingled feathers running red to orange to glowing yellow tips, flame crest, long streaming tail plumes, gold hooked beak and talons.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Phoenix', move='flap', tier='showpiece', rarity='Mythic')
A.tones('R', 'e23a26').tones('O', 'ff8a1e').tones('Y', 'ffcf3a').tones('G', 'f2b632').glows(FG='fff27a')
A.body(0.0, 8.2)
A.loaf(-1.8, 1.8, 2.0, 6.0, 10.4, 'R', front=0, belly_key='O1')
A.b(-2.2, -1.8, -1.5, 1.5, 6.6, 9.7, 'O1')                                 # chest
A.b(-2.5, -2.2, -1.0, 1.0, 7.0, 9.0, 'Y1')
A.bone('neck1', (0, -1.0, 10.0), (0, -1.6, 12.0))
A.b(-2.1, -0.5, -1.05, 1.05, 9.8, 12.2, 'R1', 'neck1')
A.b(-2.3, -2.1, -0.7, 0.7, 10.0, 11.6, 'O1', 'neck1')
A.bone('head', (0, -1.6, 12.0), (0, -1.6, 13.8), 'neck1')
A.b(-3.5, -0.4, -1.45, 1.45, 11.8, 14.0, 'R1', 'head')                     # skull
A.b(-3.2, -0.8, -1.0, 1.0, 14.0, 14.3, 'R2', 'head')
A.s(-3.3, -1.9, 1.45, 1.52, 12.2, 12.85, 'Y1', 'head')                     # cheek patches
A.b(-4.7, -3.5, -0.7, 0.7, 12.5, 13.3, 'G1', 'head')                       # hooked beak
A.b(-5.1, -4.7, -0.45, 0.45, 12.1, 13.0, 'G1', 'head')
A.b(-4.5, -3.5, -0.4, 0.4, 13.3, 13.5, 'G2', 'head')
A.bone('jaw', (0, -3.5, 12.5), (0, -4.4, 12.3), 'head')
A.b(-4.4, -3.45, -0.5, 0.5, 12.15, 12.5, 'G3', 'jaw')
A.eyes_glow(-3.1, 0, 12.95, w=1.0, h=0.6, key='FG', side=1.45, brow='R3')
for x, y1, z1 in ((0.0, 0.5, 16.8), (0.75, 0.7, 15.9), (-0.75, 0.7, 15.9)):      # flame crest
    A.limb((x * 0.6, -1.5, 14.1), (x, y1 - 0.5, z1 - 0.7), 0.5, 0.5, 'O1', 'head')
    A.limb((x, y1 - 0.62, z1 - 0.85), (x * 1.15, y1, z1), 0.36, 0.36, 'FG', 'head')
for sx, s in ((1, 'L'), (-1, 'R')):                                        # wings: arm bars + three rows of feather blocks
    wi, wo = 'wing.' + s, 'wingtip.' + s
    A.bone(wi, (2.0 * sx, 0.2, 9.6), (6.5 * sx, 0.2, 11.6))
    A.bone(wo, (6.5 * sx, 0.2, 11.6), (11.8 * sx, 0.2, 12.7), wi)
    A.limb((1.7 * sx, 0.2, 9.35), (6.7 * sx, 0.2, 11.65), 1.3, 0.95, 'R1', wi)
    A.limb((6.4 * sx, 0.2, 11.55), (11.9 * sx, 0.2, 12.7), 1.05, 0.75, 'R1', wo)
    for i, (x, L) in enumerate(((2.3, 3.3), (3.4, 3.9), (4.5, 4.4), (5.6, 4.9))):
        top = 9.4 + (x - 1.7) * 0.46; dy = 0.1 if i % 2 else -0.05
        A.b(dy, dy + 0.42, (x - 0.5) * sx, (x + 0.5) * sx, top - 1.3, top + 0.1, 'R3', wi)
        A.b(dy + 0.05, dy + 0.45, (x - 0.5) * sx, (x + 0.5) * sx, top - 1.3 - L * 0.5, top - 1.3, 'O1', wi)
        A.b(dy + 0.1, dy + 0.48, (x - 0.46) * sx, (x + 0.46) * sx, top - 1.3 - L, top - 1.3 - L * 0.5, 'Y1', wi)
    for i, (x, L) in enumerate(((6.9, 5.2), (8.0, 5.4), (9.1, 5.0), (10.2, 4.3), (11.3, 3.2))):
        top = 11.55 + (x - 6.4) * 0.21; dy = 0.1 if i % 2 else -0.05
        A.b(dy, dy + 0.42, (x - 0.5) * sx, (x + 0.5) * sx, top - 1.0, top + 0.1, 'R3', wo)
        A.b(dy + 0.05, dy + 0.45, (x - 0.5) * sx, (x + 0.5) * sx, top - 1.0 - L * 0.45, top - 1.0, 'O1', wo)
        A.b(dy + 0.1, dy + 0.48, (x - 0.46) * sx, (x + 0.46) * sx, top - 1.0 - L * 0.85, top - 1.0 - L * 0.45, 'Y1', wo)
        A.b(dy + 0.12, dy + 0.46, (x - 0.4) * sx, (x + 0.4) * sx, top - 1.0 - L, top - 1.0 - L * 0.85, 'FG', wo)
    lg = 'leg.' + s                                                        # tucked legs, gold talons
    A.bone(lg, (0.95 * sx, 0.0, 6.2), (0.95 * sx, -0.2, 3.7))
    A.b(-0.6, 0.5, 0.55 * sx, 1.35 * sx, 4.9, 6.35, 'O3', lg)
    A.b(-0.35, 0.25, 0.75 * sx, 1.15 * sx, 4.0, 4.9, 'G1', lg)
    A.b(-1.0, 0.35, 0.6 * sx, 1.3 * sx, 3.7, 4.0, 'G1', lg)
    for cx in (0.72, 1.18):
        A.b(-1.35, -1.0, (cx - 0.11) * sx, (cx + 0.11) * sx, 3.45, 3.85, 'G3', lg)
A.chain('tail', [(0, 1.6, 6.6), (0, 4.9, 4.3), (0, 8.1, 2.7), (0, 9.8, 1.9)])
A.limb((0, 1.4, 6.8), (0, 5.0, 4.2), 1.1, 0.5, 'O1', 'tail1')              # centre plume
A.limb((0, 4.8, 4.3), (0, 8.2, 2.6), 0.85, 0.45, 'Y1', 'tail2')
A.limb((0, 8.0, 2.7), (0, 9.7, 1.95), 1.5, 0.5, 'R1', 'tail3')
A.limb((0, 8.5, 2.6), (0, 9.3, 2.25), 0.7, 0.62, 'FG', 'tail3')
for sx in (1, -1):                                                         # side plumes
    A.limb((0.8 * sx, 1.4, 6.7), (2.2 * sx, 4.6, 4.5), 0.85, 0.45, 'R1', 'tail1')
    A.limb((2.1 * sx, 4.4, 4.6), (3.4 * sx, 7.2, 3.3), 0.7, 0.4, 'O1', 'tail2')
    A.limb((3.3 * sx, 7.0, 3.4), (4.0 * sx, 8.5, 2.75), 1.15, 0.45, 'Y1', 'tail3')
    A.limb((0.5 * sx, 1.5, 6.3), (1.2 * sx, 3.9, 3.9), 0.6, 0.4, 'O3', 'tail1')
globals().update(A.module())
