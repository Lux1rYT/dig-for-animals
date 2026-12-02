# Penguin: Traits: upright navy body with a white belly and face, orange beak and feet, flippers, a red scarf.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Penguin', move='waddle', rarity='Common')
A.tones('K', '2c3550').tones('W', 'fbfbff').pal(OR='ff9a2e', OR2='e07a1a', SC='e8423a', SC2='ff6a5a')
A.body(0.0, 2.6)
A.legs('leg.%', 0.75, -0.2, 0.7, w=0.9, d=0.7, key='OR2', paw='OR', paw_h=0.3, toes=3, fwd=0.7, grow=0.15)
A.loaf(-1.3, 1.4, 1.6, 0.5, 4.2, 'K', front=0)
A.b(-1.55, -1.3, -1.15, 1.15, 0.8, 3.7, 'W1')                              # white belly
A.b(-1.7, -1.55, -0.7, 0.7, 1.2, 3.3, 'W1')
A.bone_lr('wing.%', (1.6, 0.0, 3.6), (2.2, 0.2, 1.6))
A.s(-0.6, 0.7, 1.6, 2.0, 1.5, 3.7, 'K3', 'wing.%')                         # flippers
A.s(-0.4, 0.5, 2.0, 2.2, 1.3, 2.6, 'K3', 'wing.%')
A.b(-1.5, 1.55, -1.75, 1.75, 3.75, 4.15, 'SC')                             # scarf
A.b(-1.78, -1.5, 0.45, 1.1, 2.6, 3.8, 'SC2')
A.bone('head', (0, 0.0, 4.0), (0, 0.0, 5.5))
A.loaf(-1.7, 1.3, 1.75, 3.9, 6.5, 'K', bone='head', front=0, side=0)
A.b(-1.78, -1.7, -1.3, 1.3, 4.25, 5.75, 'W1', 'head')                      # white face
A.b(-2.35, -1.78, -0.4, 0.4, 4.55, 4.95, 'OR', 'head')                     # beak
A.bone('jaw', (0, -1.78, 4.55), (0, -2.3, 4.45), 'head')
A.b(-2.25, -1.78, -0.32, 0.32, 4.35, 4.55, 'OR2', 'jaw')
A.eyes(-1.7, 0.45, 4.98, w=0.7, h=0.72, proud=0.16, bw=0.12, iris=None)
A.bone('tail1', (0, 1.4, 0.9), (0, 2.0, 0.8))
A.b(1.4, 1.95, -0.5, 0.5, 0.6, 1.2, 'K3', 'tail1')
globals().update(A.module())
