# Jackalope: sits upright. Traits: a chubby sandy-tan rabbit with a pair of small ivory antlers (two tines each) between long ears that lean outward in a V, dark ear tips and pink insides, fluffy cheeks with cream tufts, cream belly and muzzle, pink nose, a fluffy white tail, big back feet.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Jackalope', move='hop', rarity='Rare', title='Jackalope',
           note='A sitting rabbit with small branched antlers between ears that lean outward in a V. The antlers ride on the head bone.')
A.tones('F', 'dcb27c').tones('W', 'fff3dc').tones('T', 'ffffff').tones('A', 'f1deb0').pal(PK='ffb3c4', NS='ff8fa8', IR='7a4a2a')
A.smooth('A1', 'A2')
A.body(0.2, 1.7)
A.loaf(-1.5, 1.85, 1.75, 0.45, 3.3, 'F', front=0, back=0)                  # chubby body
A.b(-1.85, -1.5, -1.25, 1.25, 0.9, 2.9, 'W1')                              # cream belly
A.b(-2.1, -1.85, -0.8, 0.8, 1.2, 2.5, 'W1')
A.legs('leg.%', 0.8, -1.55, 0.9, w=0.75, d=0.8, key='F1', paw='W1', paw_h=0.35, toes=2)
A.bone_lr('hind.%', (1.65, 0.9, 1.3), (1.65, 0.9, 0.0))
A.s(0.0, 2.0, 1.75, 2.3, 0.5, 2.4, 'F1', 'hind.%')                         # haunch
A.s(0.2, 1.8, 1.75, 2.2, 2.4, 2.6, 'F2', 'hind.%')
A.s(-1.2, 1.7, 1.3, 2.25, 0.0, 0.5, 'F2', 'hind.%')                        # long back foot
A.s(-1.5, -1.2, 1.35, 2.2, 0.0, 0.4, 'W1', 'hind.%')
A.bone('tail1', (0, 1.9, 1.7), (0, 3.0, 1.7))
A.b(1.8, 2.9, -0.85, 0.85, 0.9, 2.5, 'T1', 'tail1')                        # fluffy white tail: a pom with tufts on top and both sides
A.b(2.0, 2.7, -0.55, 0.55, 2.5, 2.8, 'T1', 'tail1')
A.s(2.05, 2.7, 0.85, 1.1, 1.25, 2.15, 'T1', 'tail1')
A.bone('head', (0, -1.0, 3.2), (0, -1.0, 4.7))
A.loaf(-3.8, -0.6, 2.05, 3.0, 5.9, 'F', bone='head', front=0, side=0)
A.s(-3.55, -1.7, 2.05, 2.45, 3.15, 4.55, 'W1', 'head')                     # fluffy cheeks: a cream ruff in two steps
A.s(-3.3, -2.1, 2.45, 2.75, 3.35, 4.15, 'W1', 'head')
A.s(-3.4, -2.3, 2.05, 2.4, 2.8, 3.15, 'W1', 'head')                        # and a tuft hanging below
A.b(-4.15, -3.8, -0.85, 0.85, 3.3, 4.2, 'W1', 'head')                      # muzzle
A.b(-4.3, -4.15, -0.25, 0.25, 3.9, 4.2, 'NS', 'head')
A.b(-4.19, -4.15, -0.05, 0.05, 3.4, 3.9, 'DK', 'head')
A.eyes(-3.8, 0.6, 4.25, w=1.0, h=1.15, bw=0.38)
A.bone_lr('ear.%', (1.3, -1.6, 5.6), (2.5, -1.2, 9.2), 'head')             # long ears leaning outward in a V, and a little back
A.limbs((1.3, -1.6, 5.5), (2.35, -1.25, 8.7), 0.55, 0.95, 'F1', 'ear.%')
A.limbs((2.32, -1.26, 8.6), (2.56, -1.18, 9.34), 0.5, 0.62, 'F4', 'ear.%')  # dark tips
A.limbs((1.54, -1.83, 5.95), (2.37, -1.55, 8.48), 0.08, 0.5, 'PK', 'ear.%')
# small ivory antlers between the ears: a stepped beam that forks into two tines (one out and back, one up and forward)
A.s(-3.05, -2.5, 0.36, 0.92, 5.85, 7.1, 'A1', 'head')
A.s(-3.0, -2.47, 0.62, 1.16, 7.05, 7.9, 'A1', 'head')
A.s(-2.85, -2.35, 0.92, 1.42, 7.85, 8.65, 'A1', 'head')
A.s(-2.7, -2.26, 1.18, 1.62, 8.6, 9.4, 'A2', 'head')
A.s(-3.35, -2.88, 0.34, 0.82, 7.65, 8.4, 'A1', 'head')
A.s(-3.52, -3.1, 0.26, 0.68, 8.35, 8.95, 'A2', 'head')
globals().update(A.module())
