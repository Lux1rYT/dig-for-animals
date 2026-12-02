# Woolly Mammoth (showpiece, Legendary): Traits: 1 two huge ivory tusks sweeping out, down and forward, then up and in until the tips nearly cross in front of the trunk, frost-blue glowing tips; 2 a high domed head under a dark woolly topknot with snow on it, a shoulder hump, the back sloping down to the hips; 3 a long shaggy coat: a brown upper coat with a ragged hem over a dark stepped skirt that hangs over the upper legs; small dark ears, a short tufted tail, a trunk curling forward and up at the tip, frost-blue eyes.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Mammoth', move='trot', tier='showpiece', rarity='Legendary', title='Woolly Mammoth', note='Ice age, about 400,000 to 4,000 years ago')
A.tones('C', '9a6238').tones('S', '5a3a26').tones('I', 'fff3d6').tones('W', 'e6f5ff').pal(CL='fff3d6').glows(GI='46c2ff')
A.smooth('I1', 'I2', 'I3')
A.body(0.0, 7.0)

# ---- pillar legs with ivory toenails
A.legs('leg.%', 2.0, -2.2, 5.0, w=2.0, d=2.0, key='C1', paw='C4', paw_h=0.7, toes=3, claw='CL', grow=0.15, fwd=0.3)
A.legs('hind.%', 2.0, 2.2, 5.0, w=2.0, d=2.0, key='C1', paw='C4', paw_h=0.7, toes=3, claw='CL', grow=0.15, fwd=0.3)

# ---- body: a high shoulder hump, the back stepping down to the hips, a little snow
A.b(-3.6, 3.4, -3.0, 3.0, 4.6, 9.0, 'C1')
A.b(-3.95, -3.6, -2.4, 2.4, 5.4, 9.6, 'C1')                                # chest
A.b(3.4, 3.75, -2.4, 2.4, 5.4, 8.6, 'C1')                                  # rump
A.b(-3.6, 0.2, -2.9, 2.9, 8.9, 10.4, 'C1')                                 # shoulders
A.b(-3.2, -0.3, -2.4, 2.4, 10.4, 11.4, 'C1')                               # hump
A.b(-2.75, -0.75, -1.75, 1.75, 11.4, 12.0, 'C2')
A.b(-2.45, -1.05, -1.15, 1.15, 12.0, 12.25, 'W1')                          # snow
A.b(0.2, 2.0, -2.7, 2.7, 8.9, 9.75, 'C1')                                  # the back sloping down ...
A.b(0.4, 1.8, -2.1, 2.1, 9.75, 10.1, 'C2')
A.b(2.0, 3.0, -2.3, 2.3, 8.95, 9.3, 'C2')                                  # ... to the hips

# ---- shaggy coat: brown upper coat with a ragged hem over a dark skirt with a stepped hem
A.s(-3.3, 0.2, 3.0, 3.5, 6.9, 9.9, 'C3')                                   # upper coat, higher over the shoulders
A.s(0.2, 3.1, 3.0, 3.5, 6.9, 8.5, 'C3')
for (y0, y1, zl) in ((-3.3, -2.0, 6.2), (-2.0, -0.7, 6.55), (-0.7, 0.6, 6.1), (0.6, 1.9, 6.5), (1.9, 3.1, 6.25)):
    A.s(y0, y1, 3.0, 3.5, zl, 6.95, 'C3')
A.s(-3.5, 3.3, 3.0, 3.4, 3.5, 6.6, 'S1')                                   # dark skirt
for i, (y0, y1, zl) in enumerate(((-3.5, -2.45, 2.7), (-2.45, -1.2, 3.1), (-1.2, 0.1, 2.8), (0.1, 1.3, 3.2), (1.3, 2.45, 2.75), (2.45, 3.25, 3.05))):
    A.s(y0, y1, 3.02, 3.46 if i % 2 else 3.42, zl, 3.6, 'S3' if i % 2 else 'S1')
A.b(-4.35, -3.85, -2.75, 2.75, 3.6, 6.9, 'S1')                             # front skirt
for i, (x0, x1, zl) in enumerate(((-2.7, -1.4, 3.05), (-1.4, 0.0, 2.75), (0.0, 1.4, 3.15), (1.4, 2.75, 2.85))):
    A.b(-4.42 if i % 2 == 0 else -4.4, -3.9, x0, x1, zl, 3.7, 'S3' if i % 2 == 0 else 'S1')
A.b(3.65, 4.15, -2.75, 2.75, 3.7, 6.7, 'S1')                               # rear skirt
for i, (x0, x1, zl) in enumerate(((-2.7, -0.9, 3.2), (-0.9, 0.9, 2.9), (0.9, 2.7, 3.3))):
    A.b(3.7, 4.22 if i % 2 == 0 else 4.2, x0, x1, zl, 3.8, 'S3' if i % 2 == 0 else 'S1')

# ---- head: high dome under a dark woolly topknot with snow, ragged forelock, frost-blue eyes, small ears, throat hair
A.bone('head', (0, -4.0, 8.8), (0, -4.0, 10.6))
A.b(-4.4, -3.2, -2.1, 2.1, 7.0, 10.6, 'C1', 'head')                        # neck
A.b(-7.2, -4.0, -2.4, 2.4, 6.8, 11.6, 'C1', 'head')                        # head
A.s(-6.8, -4.4, 2.4, 2.7, 7.2, 10.2, 'C3', 'head')                         # cheeks
A.b(-6.8, -4.4, -2.0, 2.0, 11.6, 12.7, 'S1', 'head')                       # high dome, woolly
A.b(-6.4, -4.8, -1.4, 1.4, 12.7, 13.45, 'S2', 'head')
A.b(-6.2, -5.0, -1.0, 1.0, 13.45, 13.7, 'W1', 'head')                      # snow
A.b(-7.5, -6.75, -2.05, -0.7, 10.75, 12.0, 'S1', 'head')                   # ragged forelock
A.b(-7.45, -6.75, -0.7, 0.7, 11.0, 12.0, 'S3', 'head')
A.b(-7.5, -6.75, 0.7, 2.05, 10.65, 12.0, 'S1', 'head')
A.b(-6.6, -4.2, -1.9, 1.9, 5.9, 6.9, 'S1', 'head')                         # throat hair
A.s(-7.55, -7.1, 1.0, 1.95, 6.9, 8.0, 'C3', 'head')                        # tusk sockets
A.eyes(-7.2, 0.95, 9.2, w=1.0, h=1.1, iris='GI', bw=0.35)
A.bone_lr('ear.%', (2.55, -5.2, 9.9), (3.0, -5.2, 11.0), 'head')
A.s(-5.8, -4.7, 2.35, 2.95, 9.0, 10.8, 'S1', 'ear.%')
A.s(-5.65, -4.85, 2.95, 3.2, 9.3, 10.5, 'S3', 'ear.%')

# ---- trunk on its own chain, wrinkle rings, the tip curling forward and up (and a little to one side)
A.chain('tent', [(0, -7.7, 9.4), (0, -7.85, 7.0), (0, -7.95, 4.85), (0.3, -9.0, 3.8)], 'head')
A.b(-8.3, -7.15, -0.9, 0.9, 6.9, 9.65, 'C1', 'tent1')
A.b(-8.36, -7.1, -0.96, 0.96, 7.7, 8.1, 'C3', 'tent1')
A.b(-8.4, -7.35, -0.72, 0.72, 4.8, 7.0, 'C1', 'tent2')
A.b(-8.46, -7.3, -0.78, 0.78, 5.6, 6.0, 'C3', 'tent2')
A.b(-8.45, -7.5, -0.58, 0.58, 3.65, 4.9, 'C3', 'tent3')
A.b(-9.35, -8.4, -0.22, 0.82, 3.5, 4.25, 'C3', 'tent3')
A.b(-9.5, -8.85, -0.15, 0.75, 4.2, 4.95, 'C1', 'tent3')

# ---- the tusks: out, down and forward, then up and in until the tips nearly cross in front of the trunk; frost-blue glowing tips
T = [(1.45, -6.8, 7.4), (2.35, -8.0, 6.2), (3.35, -9.15, 5.65), (3.85, -10.2, 6.1), (4.1, -10.95, 7.3), (3.9, -11.25, 8.6), (3.15, -11.15, 9.1), (2.0, -10.8, 9.35), (0.75, -10.3, 9.1)]
TW = (1.15, 1.08, 1.0, 0.94, 0.88, 0.8, 0.72, 0.62)
for sx in (1, -1):
    P = [(p[0] * sx, p[1], p[2]) for p in T]
    for i in range(len(P) - 1):
        end = P[i + 1] if i < len(P) - 2 else tuple(P[i][k] + (P[i + 1][k] - P[i][k]) * 0.6 for k in range(3))
        A.limb(P[i], end, TW[i], TW[i], 'I3' if i == 0 else 'I1', 'head', extend=0.35)
    mid = tuple(P[-2][k] + (P[-1][k] - P[-2][k]) * 0.55 for k in range(3))
    A.limb(mid, P[-1], 0.54, 0.54, 'GI', 'head', extend=0.25)

# ---- short tail with a dark tuft
A.bone('tail1', (0, 3.45, 8.7), (0, 4.2, 7.3))
A.limb((0, 3.3, 8.8), (0, 4.2, 7.4), 0.7, 0.7, 'C3', 'tail1')
A.b(3.95, 4.65, -0.5, 0.5, 6.75, 7.85, 'S1', 'tail1')
globals().update(A.module())
