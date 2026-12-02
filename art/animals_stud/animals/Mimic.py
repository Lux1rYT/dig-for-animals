# Mimic (monster, showpiece): a treasure chest that is alive. Traits: lid gaping open with teeth on both rims, a long tongue hanging out, two glowing eyes inside the lid, glowing gold coins in its mouth, gold bands and a lock, four clawed feet.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Mimic', move='hop', tier='showpiece', rarity='Legendary')
A.tones('W', '9a5a2e').tones('G', 'f2b632').pal(IN='2a1420', TN='f0527a', TN2='ff8aa6', TG='fffaf0', GM='3fd6c8').glows(GL='b6ff4a', CN='ffd84a')
A.smooth('GM')
A.body(0.0, 3.2)
A.legs('leg.%', 2.8, -1.6, 1.9, w=1.5, d=1.5, key='W3', paw='W4', paw_h=0.6, toes=3, claw='TG')
A.legs('hind.%', 2.8, 1.6, 1.9, w=1.5, d=1.5, key='W3', paw='W4', paw_h=0.6, toes=3, claw='TG')
A.b(-2.75, 2.75, -4.0, 4.0, 1.6, 5.2, 'W1')                                # the chest
A.b(-2.4, 2.4, -3.6, 3.6, 1.3, 1.6, 'W4')
for z in (2.75, 3.95):
    A.b(-2.81, 2.81, -4.06, 4.06, z, z + 0.12, 'W4')                       # plank lines
for sx in (1, -1):                                                         # gold bands and corner caps
    A.b(-2.87, 2.87, 2.2 * sx, 3.0 * sx, 1.55, 5.26, 'G1')
    A.b(-2.93, -2.2, 3.3 * sx, 4.12 * sx, 1.5, 2.4, 'G3'); A.b(2.2, 2.93, 3.3 * sx, 4.12 * sx, 1.5, 2.4, 'G3')
A.b(-3.02, -2.75, -1.9, -0.5, 3.5, 5.0, 'G1')                              # lock plate (to one side: the tongue hangs beside it)
A.b(-3.08, -3.02, -1.4, -1.0, 3.8, 4.5, 'IN')
A.b(-3.06, -3.02, -1.75, -0.65, 4.62, 4.9, 'GM')
A.b(-2.4, 2.4, -3.6, 3.6, 5.2, 5.32, 'IN')                                 # the dark mouth
A.b(-1.4, 1.9, -2.6, 2.6, 5.32, 5.75, 'CN')                                # glowing coins
A.b(-0.5, 1.4, -1.5, 1.5, 5.75, 6.05, 'CN')
for x in (-3.3, -2.3, -1.3, -0.3, 0.7, 2.62, 3.4):
    A.b(-2.75, -2.38, x - 0.3, x + 0.3, 5.2, 5.95, 'TG')                   # lower teeth along the front rim
for y in (-1.6, -0.4, 0.8):
    A.s(y - 0.3, y + 0.3, 3.62, 4.0, 5.2, 5.85, 'TG')
A.b(-3.0, -0.8, 1.0, 2.4, 5.32, 5.62, 'TN')                                # tongue
A.b(-3.5, -3.0, 1.0, 2.4, 2.9, 5.62, 'TN')
A.b(-4.3, -3.5, 1.1, 2.3, 2.5, 3.05, 'TN2')
A.bone('jaw', (0, 2.75, 5.2), (0, -2.75, 5.2))                             # the lid: its bone is the hinge
A.tilt((0, 2.75, 5.2), -48)
A.b(-2.75, 2.75, -4.0, 4.0, 5.25, 6.6, 'W1', 'jaw')
A.b(-2.2, 2.2, -4.0, 4.0, 6.6, 7.2, 'W2', 'jaw')
A.b(-1.4, 1.4, -3.9, 3.9, 7.2, 7.5, 'W2', 'jaw')
for sx in (1, -1):
    A.b(-2.87, 2.87, 2.2 * sx, 3.0 * sx, 5.22, 6.68, 'G1', 'jaw')
    A.b(-2.3, 2.3, 2.2 * sx, 3.0 * sx, 6.6, 7.28, 'G1', 'jaw')
    A.b(-1.45, 1.45, 2.2 * sx, 3.0 * sx, 7.2, 7.58, 'G2', 'jaw')
A.b(-2.5, 2.5, -3.7, 3.7, 5.14, 5.26, 'IN', 'jaw')                         # inside of the lid
for sx in (1, -1):                                                         # eyes inside the lid
    A.b(-1.4, 0.4, 0.8 * sx, 2.5 * sx, 5.04, 5.16, 'GL', 'jaw')
    A.b(-1.2, 0.2, 1.45 * sx, 1.85 * sx, 4.98, 5.06, 'IN', 'jaw')
for x in (-3.3, -2.3, -1.3, -0.3, 0.7, 1.7, 2.7, 3.4):
    A.b(-2.75, -2.38, x - 0.3, x + 0.3, 4.5, 5.25, 'TG', 'jaw')            # upper teeth along the lid's rim
A.untilt()
globals().update(A.module())
