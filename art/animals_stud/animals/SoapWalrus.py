# Soap Walrus (imaginary, underwater, Legendary): Traits: 1 two long mint soap-bar tusks with a pale label band and
# rounded ends, under a big lumpy foam moustache; 2 the Legendary outline extra and action pose: the right flipper raised
# high, scrubbing its back with a long yellow bath brush (teal bristles) held over its shoulder; 3 a rosy blubbery
# walrus propped up on its left fore flipper, suds clinging to its shoulder, flank and rump, aqua slit eyes under heavy
# brows. Glow (Legendary): the eyes only.
# On the roster since 2026-12-07 (Sudsy Springs, Legendary, 1 in 100,000; Max let the animals chat pick): see the vault note
# "Dig for Animals - Imaginary Animals (sample of three)".
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('SoapWalrus', move='crawl', rarity='Legendary', title='Soap Walrus',
           note="Scrubs its back in the giant's bath, and nobody dares to tell it the soap was a gift")
A.tones('W', 'c97a5d').tones('T', '6fd6b0').pal(FM='ffffff', BH='ffd24a', BB='22a3b8', IR='2a1a14').glows(GL='8ff5ff')
A.smooth('T1', 'T2', 'T3', 'T4', 'FM', 'BH', 'BB')                          # soap, suds and the brush are smooth
A.body(0.5, 2.2)

# ---- the body: a big rosy loaf propped up at the chest, tapering to the hind flippers ----
A.loaf(-2.0, 1.4, 2.3, 0.3, 4.2, 'W', front=0.3, back=0, side=0.3, cap=0.35, belly=0.25)
A.loaf(1.3, 3.6, 2.0, 0.3, 3.3, 'W', front=0, back=0.3, side=0.3, cap=0.3, belly=0.25)   # the back half, lower
A.b(-3.0, -1.8, -1.9, 1.9, 0.5, 4.5, 'W1')                                 # the raised chest
A.b(-2.75, -2.35, -2.05, 2.05, 0.8, 4.65, 'W3')                            # a blubber roll round the neck ...
A.s(-0.6, -0.2, 2.5, 2.7, 1.0, 3.4, 'W3')                                  # ... and a fold on the flank
A.b(3.5, 4.7, -1.4, 1.4, 0.3, 2.3, 'W1')                                   # the rear tapering ...
A.b(4.6, 5.3, -0.95, 0.95, 0.3, 1.5, 'W1')                                 # ... to the hind flippers

# ---- head: a neck box in the chest, slit eyes under heavy brows, a lumpy foam moustache, soap-bar tusks ----
A.bone('head', (0, -3.0, 3.6), (0, -4.5, 3.9))
A.b(-3.4, -2.6, -1.4, 1.4, 2.6, 4.6, 'W1', 'head')                         # neck box
A.loaf(-4.9, -2.9, 1.55, 3.2, 5.6, 'W', bone='head', front=0, back=0, side=0.2, cap=0.3, belly=0.2)
A.eyes_glow(-4.9, 0.3, 4.6, w=0.75, h=0.42, brow='W3')
A.b(-5.7, -4.85, -1.45, 1.45, 3.3, 4.35, 'FM', 'head')                     # the moustache: a wide cloud of foam ...
A.b(-5.95, -5.65, -1.05, 1.05, 3.45, 4.2, 'FM', 'head')
A.s(-5.5, -4.95, 1.4, 1.75, 3.45, 4.15, 'FM', 'head')                      # ... puffing out at the sides ...
A.b(-5.6, -5.0, -0.95, -0.2, 4.35, 4.45, 'FM', 'head')                     # ... and lumpy on top
A.b(-5.55, -5.05, 0.25, 0.9, 4.35, 4.43, 'FM', 'head')
A.b(-6.0, -5.94, -0.35, 0.35, 3.95, 4.2, 'DK', 'head')                     # nose
A.limbs((0.78, -5.2, 3.45), (0.86, -5.45, 1.85), 0.6, 0.5, 'T1', 'head', extend=0.1)        # soap-bar tusks (they stop well
A.limbs((0.8, -5.3, 2.85), (0.82, -5.36, 2.5), 0.68, 0.58, 'T2', 'head')                     # above the ground: longer, they
A.limbs((0.85, -5.43, 1.95), (0.87, -5.48, 1.65), 0.48, 0.4, 'T3', 'head')                    # read as front legs in Studio)

# ---- fore flippers: the left one propped on the ground, the right one raised with the brush (the action pose) ----
A.bone('leg.L', (1.9, -2.3, 2.0), (2.9, -3.0, 0.2))
A.limb((1.8, -2.3, 2.3), (2.6, -2.8, 0.5), 0.9, 0.9, 'W3', 'leg.L', extend=0.3)
A.b(-3.6, -2.2, 2.0, 3.5, 0.0, 0.4, 'W3', 'leg.L')                         # paddle
for x in (2.3, 2.75, 3.2):
    A.b(-3.68, -3.55, x - 0.12, x + 0.12, 0.0, 0.3, 'DK', 'leg.L')         # nails
A.bone('leg.R', (-1.9, -2.3, 2.6), (-2.8, -1.4, 5.2))
A.limb((-1.8, -2.3, 2.8), (-2.65, -1.6, 4.9), 0.9, 0.9, 'W3', 'leg.R', extend=0.3)
A.limb((-2.65, -1.6, 4.9), (-2.95, -1.0, 6.0), 1.3, 0.5, 'W3', 'leg.R', extend=0.2)   # the raised paddle
A.limb((-2.9, -1.3, 5.6), (-2.1, 1.6, 6.3), 0.5, 0.5, 'BH', 'leg.R', extend=0.2)     # brush handle over the shoulder
A.limb((-2.12, 1.5, 6.28), (-1.7, 3.1, 6.62), 1.0, 0.55, 'BH', 'leg.R')               # brush head ...
A.limb((-2.12, 1.5, 5.85), (-1.7, 3.1, 6.19), 0.85, 0.42, 'BB', 'leg.R')              # ... its bristles toward the back

# ---- hind flippers, splayed back ----
A.bone_lr('hind.%', (1.3, 4.4, 0.8), (2.0, 6.0, 0.2))
A.limbs((1.2, 4.3, 0.9), (1.9, 5.6, 0.35), 0.8, 0.6, 'W3', 'hind.%', extend=0.2)
A.s(5.3, 6.6, 1.2, 2.6, 0.0, 0.4, 'W3', 'hind.%')

# ---- suds clinging to the shoulder, the flank and the rump (not mirrored) ----
A.b(-1.5, -0.4, 2.5, 2.85, 2.6, 3.5, 'FM'); A.b(-1.2, -0.6, 2.8, 3.02, 2.8, 3.3, 'FM'); A.b(-1.3, -0.7, 2.55, 2.8, 3.45, 3.85, 'FM')
A.b(1.8, 2.9, -2.6, -2.2, 1.4, 2.4, 'FM'); A.b(2.1, 2.6, -2.82, -2.5, 1.6, 2.2, 'FM')
A.b(4.9, 5.35, -0.7, 0.4, 0.9, 1.75, 'FM')
globals().update(A.module())
