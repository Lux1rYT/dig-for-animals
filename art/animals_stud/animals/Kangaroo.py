# Kangaroo: stands upright. Traits: 1 a joey looking out of the belly pouch, with its own eyes and ears; 2 huge hind feet and a thick tail resting on the ground as a third leg; 3 an upright body leaning forward a little, small arms held in front, tall ears.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Kangaroo', move='hop', rarity='Uncommon', title='Kangaroo', note='Fits Upside Outback')
A.tones('K', 'c98a5a').tones('B', 'f3dcc0').tones('J', 'e0a878').pal(PR='a86a42', IR='5a3420')
A.body(0.0, 2.2)

# ---- huge hind feet and big haunches
A.bone_lr('hind.%', (1.35, 0.4, 2.2), (1.35, 0.4, 0.0))
A.s(-3.0, 1.4, 0.7, 1.7, 0.0, 0.5, 'K1', 'hind.%')                        # long foot reaching far forward
A.s(-2.65, 0.9, 0.85, 1.55, 0.5, 0.75, 'K2', 'hind.%')
A.s(-3.25, -2.95, 1.0, 1.4, 0.0, 0.32, 'DK', 'hind.%')                     # big toe claw
A.s(-0.7, 1.7, 1.1, 1.95, 0.4, 2.8, 'K1', 'hind.%')                        # haunch over the heel
A.s(-0.4, 1.4, 1.95, 2.15, 0.75, 2.4, 'K3', 'hind.%')
A.s(-0.4, 1.4, 1.3, 1.8, 2.8, 3.05, 'K2', 'hind.%')

# ---- upright body: wide hips, a narrower chest set forward (the lean), pale front
A.b(-1.2, 1.6, -1.4, 1.4, 0.7, 3.3, 'K1')                                  # hips and belly
A.b(1.6, 1.85, -1.0, 1.0, 1.0, 3.0, 'K1')
A.b(-1.5, -1.15, -1.0, 1.0, 0.9, 3.2, 'B1')                                # pale belly
A.b(-1.5, 0.9, -1.2, 1.2, 3.1, 5.1, 'K1')                                  # chest, leaning forward
A.b(-1.75, -1.45, -0.8, 0.8, 3.3, 4.9, 'B1')                               # pale chest
A.b(-1.2, 0.6, -0.9, 0.9, 5.1, 5.3, 'K2')

# ---- the pouch and the joey looking out of it
A.b(-1.95, -1.4, -1.1, 1.1, 0.9, 2.2, 'B1')                                # pouch
A.b(-2.05, -1.35, -1.18, 1.18, 2.15, 2.45, 'PR')                           # pouch rim
A.b(-2.25, -1.35, -0.85, 0.85, 2.35, 3.6, 'J1')                            # joey's head
A.b(-2.0, -1.45, -0.6, 0.6, 3.6, 3.8, 'J2')
A.b(-2.5, -2.2, -0.42, 0.42, 2.45, 2.95, 'J2')                             # joey's snout
A.b(-2.6, -2.45, -0.22, 0.22, 2.7, 2.91, 'DK')
A.eyes(-2.25, 0.16, 3.0, w=0.5, h=0.55, iris=None, blush=None, proud=0.06, style='dot', bone='body')
A.s(-1.85, -1.6, 0.3, 0.68, 3.55, 4.35, 'J1')                              # joey's ears
A.s(-1.9, -1.85, 0.4, 0.58, 3.7, 4.2, 'B1')

# ---- small arms held in front
A.bone_lr('arm.%', (1.15, -0.9, 4.8), (1.15, -2.4, 3.8))
A.s(-1.75, -1.05, 1.05, 1.55, 3.9, 4.9, 'K1', 'arm.%')
A.s(-2.35, -1.6, 1.0, 1.5, 3.65, 4.15, 'K1', 'arm.%')
A.s(-2.6, -2.3, 1.02, 1.48, 3.5, 4.05, 'K4', 'arm.%')

# ---- head: long face, pale muzzle, big eyes, tall ears
A.bone('head', (0, -0.9, 5.6), (0, -0.9, 7.2))
A.b(-1.6, -0.2, -0.8, 0.8, 5.0, 6.1, 'K1', 'head')                         # neck
A.loaf(-2.7, -0.4, 1.35, 5.6, 7.9, 'K', bone='head', front=0, side=0)
A.s(-2.4, -0.9, 1.35, 1.6, 5.9, 6.9, 'K3', 'head')                         # cheeks
A.b(-3.55, -2.65, -0.72, 0.72, 6.05, 6.65, 'K1', 'head')                   # snout
A.b(-3.45, -2.65, -0.62, 0.62, 5.7, 6.05, 'B1', 'head')                    # pale muzzle
A.b(-3.68, -3.5, -0.36, 0.36, 6.3, 6.6, 'DK', 'head')                      # nose
A.eyes(-2.7, 0.35, 6.7, w=0.7, h=0.8, iris='IR', bw=0.25)
A.bone('ear.L', (0.8, -1.05, 7.8), (0.85, -1.05, 9.3), 'head')             # left ear up ...
A.b(-1.3, -0.8, 0.4, 1.2, 7.6, 8.9, 'K1', 'ear.L')
A.b(-1.3, -0.8, 0.55, 1.05, 8.9, 9.3, 'K1', 'ear.L')
A.b(-1.35, -1.3, 0.55, 1.05, 7.8, 8.8, 'B1', 'ear.L')
A.bone('ear.R', (-0.8, -1.05, 7.8), (-1.3, -1.05, 9.2), 'head')            # ... right ear turned out (the one asymmetry)
A.rb((-1.0, -1.05, 8.25), (0.8, 0.5, 1.3), 'K1', 'ear.R', rot=(0, -20, 0))
A.rb((-1.27, -1.05, 9.0), (0.5, 0.5, 0.4), 'K1', 'ear.R', rot=(0, -20, 0))
A.rb((-1.0, -1.32, 8.3), (0.5, 0.05, 1.0), 'B1', 'ear.R', rot=(0, -20, 0))

# ---- thick tail: down from the hips, then resting on the ground as a third leg
A.chain('tail', [(0, 1.5, 2.0), (0, 3.0, 0.8), (0, 4.8, 0.4)])
A.limb((0, 1.4, 2.1), (0, 3.1, 0.75), 1.3, 1.1, 'K1', 'tail1', extend=0.4)
A.b(2.7, 4.6, -0.5, 0.5, 0.0, 0.75, 'K1', 'tail2')
A.b(2.9, 4.3, -0.35, 0.35, 0.75, 0.95, 'K2', 'tail2')
A.b(4.6, 4.95, -0.35, 0.35, 0.0, 0.55, 'K3', 'tail2')
globals().update(A.module())
