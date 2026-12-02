# Seahorse: Traits: 1 upright S-posture (neck back, belly forward, tail tucked back) with the tail curled forward underneath, 2 a horse-like head at a right angle to the body, with a tube snout and a little crown bump on top, 3 a cream belly of stacked ridged plates, a small fan fin on the back.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Seahorse', move='float', rarity='Common', title='Seahorse')
A.tones('F', 'ffb23a').tones('C', 'fff0c8').pal(R='ff7a3a', IR='5a3018')
A.body(0.0, 3.4)

# ---- trunk in an S: the chest and belly bulge forward, the back bows out behind, the lower belly tucks back ----
A.b(-0.9, 0.75, -1.1, 1.1, 3.9, 4.95, 'F1')                                # chest
A.b(-1.15, 1.0, -1.25, 1.25, 2.4, 3.95, 'F1')                              # belly
A.b(-0.85, 0.8, -1.0, 1.0, 1.75, 2.45, 'F1')                               # lower belly
A.b(-1.05, -0.7, -0.8, 0.8, 3.95, 4.9, 'C1')                               # cream belly: three stacked plates
A.b(-1.3, -0.95, -0.9, 0.9, 2.45, 3.95, 'C1')
A.b(-1.0, -0.65, -0.72, 0.72, 1.8, 2.45, 'C1')
for y0, x1, z0, z1 in ((-1.1, 0.86, 4.32, 4.57), (-1.35, 0.96, 3.45, 3.7), (-1.35, 0.96, 2.85, 3.1), (-1.05, 0.78, 2.05, 2.28)):
    A.b(y0, y0 + 0.45, -x1, x1, z0, z1, 'R')                               # orange ridges across the plates
A.b(0.95, 1.35, -0.2, 0.2, 2.5, 3.75, 'R')                                 # small fan fin on the back
A.b(1.3, 1.6, -0.18, 0.18, 2.65, 3.55, 'R')
A.b(1.55, 1.75, -0.16, 0.16, 2.8, 3.3, 'R')

# ---- tail curled forward underneath ----
A.chain('tail', [(0, 0.2, 1.8), (0, 0.15, 0.9), (0, -1.2, 0.6), (0, -1.55, 1.5)])
A.b(-0.35, 0.7, -0.75, 0.75, 1.2, 1.85, 'F1', 'tail1')                     # tail base
A.b(-0.3, 0.6, -0.62, 0.62, 0.6, 1.3, 'F1', 'tail1')
A.b(-0.35, 0.65, -0.67, 0.67, 0.95, 1.18, 'R', 'tail1')
A.b(-1.5, -0.2, -0.52, 0.52, 0.3, 0.9, 'F1', 'tail2')
A.b(-1.0, -0.76, -0.57, 0.57, 0.25, 0.95, 'R', 'tail2')
A.b(-1.85, -1.3, -0.44, 0.44, 0.7, 1.55, 'F1', 'tail3')                    # the curl comes up in front
A.b(-1.45, -1.0, -0.36, 0.36, 1.35, 1.7, 'F1', 'tail3')                    # and turns back in

# ---- head at a right angle, the snout dipping a little: big skull, tube snout, crown bump ----
A.bone('head', (0, 0.35, 5.2), (0, -1.2, 6.0))
A.tilt((0, 0.35, 5.2), 6)
A.b(-0.15, 0.6, -0.8, 0.8, 4.8, 5.5, 'F1', 'head')                         # neck
A.loaf(-0.8, 0.95, 1.4, 5.35, 7.0, 'F', bone='head', front=0, side=0, back=0.25, belly=0.25, belly_key='C1', inset=0.3)
A.b(-0.15, 0.55, -0.4, 0.4, 6.95, 7.3, 'R', 'head')                        # crown bump
A.b(0.0, 0.4, -0.22, 0.22, 7.3, 7.6, 'R', 'head')
A.b(-2.0, -0.8, -0.4, 0.4, 5.55, 6.25, 'F1', 'head')                       # tube snout
A.b(-2.12, -1.85, -0.46, 0.46, 5.5, 6.3, 'F3', 'head')
A.b(-2.15, -2.12, -0.16, 0.16, 5.77, 6.0, 'DK', 'head')
A.eyes(-0.8, 0.5, 5.85, w=0.9, h=0.82, bone='head', blush=None)
A.eyes_side(1.4, -0.8, 5.85, d=0.7, h=0.82, bone='head')
A.s(-0.85, -0.8, 0.7, 1.2, 5.6, 5.8, 'BL', 'head')                        # blush
A.untilt()
globals().update(A.module())
