# Rover Tortoise (imaginary, space, Rare): Traits: 1 its shell is a moon rover: a white panelled body with a top deck
# and dark seams, two navy solar panels with silver frames and grid lines spread out to the sides like wings, a dish
# aerial on the rear; 2 four stubby legs that end in rover wheels (dark tyres, silver hubs); 3 a lavender-grey head with
# yellow headlamp slit eyes under a silver visor brow. The Rare second material: a smooth gold-foil skirt round the
# bottom of the shell (satellite insulation). Glow (Rare): the headlamp eyes.
# On the roster since 2026-12-07 (Cheddar Moon, Rare, 1 in 150; Max let the animals chat pick): see the vault note
# "Dig for Animals - Imaginary Animals (sample of three)".
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('RoverTortoise', move='crawl', rarity='Rare', title='Rover Tortoise',
           note="Left behind by a moon mission, it has been patrolling the cheese ever since")
A.tones('S', 'e9edf5').tones('K', 'a3b4d6').tones('P', '2f4fb8').pal(GF='e8a020', IR='1e2440').glows(GL='fff27a')
A.smooth('GF', 'P1', 'P2', 'P3', 'P4')                                     # foil and glass panels: no studs
A.body(0.3, 1.8)

# ---- the rover shell: a panelled body, a top deck, dark seams, a gold-foil skirt ----
A.b(-2.4, 2.6, -2.0, 2.0, 1.3, 3.2, 'S1')
A.b(-2.0, 2.2, -1.6, 1.6, 3.2, 3.7, 'S2')                                  # top deck
A.b(-2.55, 2.75, -2.1, 2.1, 1.05, 1.55, 'GF')                              # gold-foil skirt (the Rare second material)
for y in (-0.9, 0.9):
    A.s(y - 0.07, y + 0.07, 1.98, 2.06, 1.6, 3.15, 'S3')                   # seams down the sides ...
A.b(-2.45, -2.38, -1.2, 1.2, 1.6, 3.1, 'S3')                               # ... and a hatch outline on the front
A.b(-2.47, -2.4, -0.95, 0.95, 1.85, 2.85, 'S2')

# ---- solar panels spread out to the sides, silver frames and grid lines ----
A.s(-1.0, 1.4, 1.95, 4.6, 2.3, 2.8, 'P1')
A.s(-1.1, 1.5, 4.6, 4.8, 2.25, 2.85, 'S3')                                 # outer frame
A.s(-1.0, 1.4, 3.22, 3.36, 2.8, 2.86, 'S3')                                # grid
A.s(0.13, 0.27, 1.95, 4.6, 2.8, 2.86, 'S3')

# ---- a dish aerial on the rear (the back stays free) ----
A.b(2.6, 3.3, 0.75, 1.15, 2.5, 2.9, 'S3')
A.rb((0.95, 3.45, 2.85), (1.5, 0.3, 1.5), 'S2', 'body', rot=(20, 0, 0))
A.b(3.5, 3.95, 0.84, 1.06, 2.74, 2.96, 'S3'); A.b(3.9, 4.12, 0.8, 1.1, 2.7, 3.0, 'DK')   # the dish's feed

# ---- head: neck box, headlamp slit eyes under a silver visor brow ----
A.bone('head', (0, -2.3, 2.0), (0, -3.5, 2.4))
A.b(-2.9, -2.2, -0.7, 0.7, 1.4, 2.5, 'K1', 'head')                         # neck box
A.loaf(-4.3, -2.8, 1.0, 1.35, 3.0, 'K', bone='head', front=0, back=0, side=0.15, cap=0.2, belly=0.2)
A.eyes_glow(-4.3, 0.15, 2.0, w=0.7, h=0.45, brow='S3')
A.b(-4.36, -4.3, -0.45, 0.45, 1.58, 1.68, 'DK', 'head')                    # beak line

# ---- stubby legs that end in rover wheels ----
for name, y in (('leg', -1.4), ('hind', 1.6)):
    for sx, s in ((1, 'L'), (-1, 'R')):
        bn = '%s.%s' % (name, s)
        A.bone(bn, (1.55 * sx, y, 1.6), (1.55 * sx, y, 0.0))
        A.b(y - 0.45, y + 0.45, 1.1 * sx, 2.0 * sx, 0.55, 1.65, 'K1', bn)
        A.b(y - 0.6, y + 0.6, 1.05 * sx, 2.05 * sx, 0.15, 0.95, 'DK', bn)   # tyre: two crossed boxes
        A.b(y - 0.45, y + 0.45, 1.05 * sx, 2.05 * sx, 0.0, 1.1, 'DK', bn)
        A.b(y - 0.22, y + 0.22, 2.03 * sx, 2.11 * sx, 0.33, 0.77, 'S2', bn)  # hub
A.b(2.6, 3.0, -0.3, 0.3, 1.3, 1.8, 'K3')                                    # stub of a tail
globals().update(A.module())
