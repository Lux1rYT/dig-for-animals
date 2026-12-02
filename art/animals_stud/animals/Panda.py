# Panda: sits upright. Traits: round white body, black legs, arms, ears and eye patches, a bamboo stalk held across its chest.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Panda', move='waddle', rarity='Rare')
A.tones('W', 'fbfaf5').tones('K', '2f2d33').pal(BM='6cbf4a', BM2='4e9a38', BM3='a8e07a')
A.body(0.2, 2.2)
A.loaf(-1.6, 1.8, 1.9, 0.5, 3.9, 'W', front=0, cap2=0.3)
A.bone_lr('leg.%', (1.2, -1.2, 1.0), (1.2, -2.8, 0.6))                     # legs stretched forward
A.s(-3.0, -1.2, 0.6, 1.85, 0.0, 1.2, 'K1', 'leg.%')
A.s(-3.2, -3.0, 0.75, 1.75, 0.15, 1.05, 'K2', 'leg.%')
A.bone_lr('arm.%', (1.9, -0.9, 3.2), (1.5, -2.0, 2.2))
A.s(-2.3, -0.6, 1.5, 2.4, 2.0, 3.4, 'K1', 'arm.%')
A.limb((-1.7, -2.45, 1.5), (1.5, -2.45, 4.7), 0.42, 0.42, 'BM', 'body')    # bamboo
for t in (0.3, 0.62):
    A.limb((-1.7 + 3.2 * t - 0.12, -2.45, 1.5 + 3.2 * t - 0.12), (-1.7 + 3.2 * t + 0.12, -2.45, 1.5 + 3.2 * t + 0.12), 0.5, 0.5, 'BM2', 'body')
A.b(-2.55, -2.35, 1.3, 2.2, 4.6, 4.8, 'BM3'); A.b(-2.55, -2.35, 1.5, 1.7, 4.8, 5.3, 'BM3')
A.bone('head', (0, -0.6, 3.7), (0, -0.6, 5.2))
A.loaf(-2.6, 0.6, 2.1, 3.6, 6.4, 'W', bone='head', front=0, side=0)
A.ears_round(1.6, -1.3, -0.7, 6.2, w=1.2, h=0.9, key='K1', inner=None)
A.s(-2.68, -2.6, 0.35, 1.5, 4.5, 5.6, 'K1', 'head')                        # eye patches
A.eyes(-2.6, 0.55, 4.72, w=0.7, h=0.7, style='white', proud=0.16, bw=0.3)
A.b(-2.95, -2.6, -0.7, 0.7, 3.8, 4.5, 'W2', 'head')                        # muzzle
A.b(-3.08, -2.95, -0.3, 0.3, 4.15, 4.5, 'NS', 'head')
A.bone('tail1', (0, 1.8, 1.2), (0, 2.4, 1.2))
A.b(1.8, 2.4, -0.5, 0.5, 0.8, 1.6, 'W3', 'tail1')
globals().update(A.module())
