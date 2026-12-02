# Magma Bear: Traits: basalt-black bear with bright lava cracks, cooled rock shoulder plates, glowing eyes, molten claws.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('MagmaBear', move='trot', rarity='Rare', title='Magma Bear')
A.tones('F', '4a3336').tones('R', '6e5356').pal(LV='ff7a1e', LV2='ffb43a', CL='ffb43a').glows(GL='ffd84a')
A.smooth('LV', 'LV2')
A.body(0.0, 3.2)
A.legs('leg.%', 1.35, -1.9, 2.4, w=1.4, d=1.4, key='F1', paw='F3', paw_h=0.5, toes=3, claw='CL')
A.legs('hind.%', 1.35, 2.0, 2.4, w=1.4, d=1.4, key='F1', paw='F3', paw_h=0.5, toes=3, claw='CL')
A.loaf(-2.9, 2.9, 2.2, 1.9, 5.2, 'F', belly_key='LV')
A.b(-2.4, -0.4, -1.5, 1.5, 5.2, 5.75, 'R1')                                # rock shoulder plates
A.b(-2.1, -0.7, -1.0, 1.0, 5.75, 6.1, 'R2')
A.b(0.5, 2.0, -1.2, 1.2, 5.2, 5.55, 'R1')
A.b(-0.4, 0.5, -1.6, 1.6, 5.15, 5.27, 'LV')                                # lava seam across the back
for y in (-1.6, 0.2, 1.7):                                                 # cracks down the flanks
    A.s(y, y + 0.14, 2.5, 2.57, 3.0, 4.6, 'LV')
A.s(-0.9, -0.3, 2.5, 2.57, 3.7, 3.84, 'LV2')
A.s(0.9, 1.5, 2.5, 2.57, 3.4, 3.54, 'LV2')
for (x, y, h) in ((-0.5, -1.9, 1.5), (0.5, -1.1, 1.9), (-0.3, 0.9, 1.3), (0.4, 1.6, 0.9)):   # rock spikes with lava tips
    z = 6.1 if y < -0.7 else 5.55
    A.rb((x, y, z - 0.15 + h / 2), (0.75, 0.75, h), 'R1', rot=(-14, 8 if x > 0 else -8, 0))
    A.rb((x + (0.02 if x > 0 else -0.02) * h, y + 0.13 * h, z - 0.15 + h * 1.05), (0.42, 0.42, h * 0.28), 'LV', rot=(-14, 8 if x > 0 else -8, 0))
A.bone('head', (0, -2.8, 4.6), (0, -2.8, 6.2))
A.b(-3.4, -2.6, -1.5, 1.5, 3.9, 5.4, 'F1', 'head')                         # neck
A.loaf(-5.6, -3.0, 2.2, 3.9, 6.9, 'F', bone='head', front=0, side=0)
A.s(-5.4, -3.6, 2.2, 2.5, 4.2, 5.4, 'F3', 'head')
A.b(-6.6, -5.6, -1.1, 1.1, 4.1, 5.3, 'R1', 'head')                         # muzzle
A.b(-6.6, -5.6, -0.75, 0.75, 5.3, 5.5, 'R1', 'head')
A.b(-6.8, -6.6, -0.5, 0.5, 4.85, 5.35, 'NS', 'head')
A.bone('jaw', (0, -5.6, 4.1), (0, -6.5, 4.0), 'head')
A.b(-6.5, -5.55, -0.9, 0.9, 3.8, 4.1, 'LV', 'jaw')
A.eyes_glow(-5.6, 0.85, 5.5, w=0.9, h=0.6, key='GL', brow='R1')
A.ears_round(1.6, -4.2, -3.6, 6.55, w=1.2, h=1.0, key='F1', inner='LV')
A.b(-5.0, -3.4, -0.07, 0.07, 6.9, 6.96, 'LV', 'head')                      # crack over the skull
A.bone('tail1', (0, 2.9, 4.0), (0, 3.9, 4.0))
A.b(3.15, 3.8, -0.6, 0.6, 3.5, 4.5, 'F1', 'tail1')
globals().update(A.module())
