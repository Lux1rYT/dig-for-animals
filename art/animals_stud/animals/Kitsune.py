# Kitsune (monster, showpiece): a nine-tailed fox spirit. Traits: nine tails fanned out behind with glowing blue flame tips, white coat with red marks on brow, cheeks, flanks and ear tips, red paws, a red collar with a gold bell, big amber eyes.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Kitsune', move='trot', tier='showpiece', rarity='Mythic')
A.tones('W', 'fbf8f2').tones('R', 'e23a3a').pal(GD='ffcf3a', IR='ffb02e', NS='2b2430').glows(BF='7fd6ff', BG='e2f7ff')
A.smooth('GD')
A.body(0.3, 5.0)
A.legs('leg.%', 1.4, -2.3, 3.6, w=1.2, d=1.2, key='W1', paw='R1', paw_h=0.55, toes=2, grow=0.1, fwd=0.3)
A.legs('hind.%', 1.4, 2.5, 3.6, w=1.2, d=1.2, key='W1', paw='R1', paw_h=0.55, toes=2, grow=0.1, fwd=0.3)
A.s(1.6, 3.4, 2.0, 2.5, 3.4, 5.8, 'W3', 'hind.%')                          # haunches
A.loaf(-3.2, 3.4, 2.0, 3.2, 6.6, 'W', front=0)
A.b(-3.8, -3.2, -1.5, 1.5, 3.6, 6.3, 'W2')                                 # chest ruff
A.b(-4.2, -3.8, -0.9, 0.9, 4.0, 5.8, 'W2')
A.s(-0.9, 0.9, 2.3, 2.37, 4.7, 4.92, 'R1'); A.s(0.68, 0.9, 2.3, 2.37, 4.92, 5.6, 'R1')     # red flank marks
A.s(-1.9, -1.68, 2.3, 2.37, 4.2, 5.0, 'R1')
A.bone('head', (0, -3.0, 6.6), (0, -3.0, 8.4))
A.b(-3.9, -2.5, -1.45, 1.45, 5.4, 7.6, 'W1', 'head')                       # neck
A.b(-4.0, -2.4, -1.72, 1.72, 6.0, 6.5, 'R1', 'head')                       # collar
A.b(-4.5, -4.0, -0.42, 0.42, 5.5, 6.35, 'GD', 'head')                      # bell
A.loaf(-7.2, -3.2, 2.7, 6.2, 9.8, 'W', bone='head', front=0, side=0)
A.s(-7.0, -4.6, 2.7, 3.2, 6.5, 8.0, 'W2', 'head')                          # cheek ruff
A.s(-6.6, -5.2, 3.2, 3.6, 6.8, 7.7, 'W2', 'head')
A.b(-8.6, -7.2, -1.2, 1.2, 6.6, 7.9, 'W1', 'head')                         # snout
A.b(-9.3, -8.6, -0.8, 0.8, 6.7, 7.6, 'W1', 'head')
A.b(-9.5, -9.3, -0.4, 0.4, 7.15, 7.6, 'NS', 'head')
A.bone('jaw', (0, -7.2, 6.7), (0, -8.5, 6.5), 'head')
A.b(-8.5, -7.15, -0.85, 0.85, 6.25, 6.6, 'W3', 'jaw')
A.b(-7.28, -7.2, -0.5, 0.5, 9.0, 9.55, 'R1', 'head')                       # brow mark
A.b(-7.28, -7.2, -0.2, 0.2, 8.6, 9.0, 'R1', 'head')
A.s(-7.28, -7.2, 1.95, 2.6, 7.25, 7.45, 'R1', 'head')                      # cheek marks
A.s(-7.28, -7.2, 2.05, 2.6, 6.85, 7.05, 'R1', 'head')
A.eyes(-7.2, 0.55, 7.95, w=1.25, h=1.25, iris='IR', blush=None)
A.s(-7.3, -7.2, 1.8, 2.45, 9.2, 9.42, 'R1', 'head')                        # red eye wings
A.ears_tri(0.8, 2.7, -5.6, -4.8, 9.4, 3.1, key='W1', inner='R1', tip='R1', steps=5)
for i in range(9):                                                         # nine tails, fanned, flame tips
    a = math.radians(-64 + 16 * i); dx, dz = math.sin(a), math.cos(a); t = 'tail%d' % (i + 1)
    base = (0.6 * dx, 3.3, 5.3 + 0.3 * dz); mid = (base[0] + 4.3 * dx, 5.3, base[2] + 4.3 * dz); tip = (mid[0] + 2.9 * dx, 6.6, mid[2] + 2.9 * dz)
    A.bone(t, base, tip)
    A.limb(base, mid, 1.15, 1.15, 'W1', t)
    A.limb((mid[0] - 0.2 * dx, mid[1] - 0.1, mid[2] - 0.2 * dz), tip, 0.95, 0.95, 'W2', t)
    A.limb((tip[0] - 0.25 * dx, tip[1] - 0.1, tip[2] - 0.25 * dz), (tip[0] + 1.0 * dx, tip[1] + 0.4, tip[2] + 1.0 * dz), 0.66, 0.66, 'BF', t)
    A.limb((tip[0] + 0.9 * dx, tip[1] + 0.36, tip[2] + 0.9 * dz), (tip[0] + 1.5 * dx, tip[1] + 0.6, tip[2] + 1.5 * dz), 0.36, 0.36, 'BG', t)
globals().update(A.module())
