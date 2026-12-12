# Comet Swordfish (imaginary, underwater, Epic): Traits: 1 a long flat silver sword of a bill, nearly half the fish's
# length, with a glowing star at its point (the comet's head); 2 a navy body with a pale belly, a tall sickle dorsal fin
# with a glowing tip, and a navy crescent tail trailing one long cyan comet streak that fades to pale; 3 the Epic themed layer: pale four-point
# stars speckled over the back and flanks (not mirrored), and cyan slit eyes under brows on the front of the head.
# Glow (Epic): the eyes, the bill's star and the dorsal tip.
# Sample, not on the roster (Q2 (a), 2026-12-07): see the vault note "Dig for Animals - Imaginary Animals (sample of three)".
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('CometSwordfish', move='swim', rarity='Epic', title='Comet Swordfish',
           note="A swordfish that streaks across the star sea like a comet")
A.tones('N', '4b5ff0').tones('P', 'e6ecff').tones('S', 'dfe6f5').tones('C', '5fd8ff').pal(ST='fff3b8', IR='1a2050').glows(GL='a8f4ff')
A.smooth('S1', 'S2', 'S3', 'S4')                                           # the sword is polished: no studs
Z = 3.0                                                                    # the fish's middle line: it swims, the lower tail lobe clears the ground
A.body(0.0, Z)

# ---- body: navy over a pale belly, side steps, a light top ----
A.b(-2.6, 2.6, -1.3, 1.3, Z - 0.4, Z + 1.0, 'N1')
A.b(-2.6, 2.6, -1.3, 1.3, Z - 1.1, Z - 0.4, 'P1')
A.b(-2.3, 2.3, -1.0, 1.0, Z - 1.4, Z - 1.1, 'P4')                           # underside
A.b(-2.3, 2.3, -0.95, 0.95, Z + 1.0, Z + 1.4, 'N2')                         # light top
A.s(-2.2, 2.2, 1.3, 1.5, Z - 0.4, Z + 0.75, 'N3')                           # side steps
A.s(-2.2, 2.2, 1.3, 1.5, Z - 0.95, Z - 0.4, 'P3')

# ---- head: wide at the eyes, a short snout carrying the sword; slit eyes on the front ----
A.bone('head', (0, -2.5, Z), (0, -4.3, Z))
A.b(-4.25, -2.5, -1.25, 1.25, Z - 0.35, Z + 0.95, 'N1', 'head')
A.b(-4.25, -2.5, -1.25, 1.25, Z - 1.05, Z - 0.35, 'P1', 'head')            # pale throat
A.b(-4.0, -2.6, -0.9, 0.9, Z + 0.95, Z + 1.3, 'N2', 'head')
A.b(-4.85, -4.2, -0.62, 0.62, Z - 0.75, Z + 0.35, 'N1', 'head')            # snout
A.b(-4.95, -4.85, -0.5, 0.5, Z - 0.6, Z - 0.45, 'DK', 'head')              # mouth line under the sword
A.eyes_glow(-4.25, 0.66, Z + 0.05, w=0.5, h=0.4, brow='N3')

# ---- the sword: flat, wide and long, a ridge along its top, a glowing four-point star at the point ----
A.b(-9.2, -4.8, -0.36, 0.36, Z - 0.3, Z + 0.22, 'S1', 'head')
A.b(-8.8, -4.8, -0.12, 0.12, Z + 0.22, Z + 0.32, 'S2', 'head')              # ridge
A.b(-9.8, -9.15, -0.24, 0.24, Z - 0.22, Z + 0.14, 'S3', 'head')            # the point
A.b(-10.25, -9.75, -0.42, 0.42, Z - 0.2, Z + 0.12, 'GL', 'head')          # the star: a cross, wide ...
A.b(-10.15, -9.85, -0.14, 0.14, Z - 0.48, Z + 0.4, 'GL', 'head')          # ... and tall

# ---- fins: a tall sickle dorsal with a glowing tip, two pectorals ----
A.limb((0, -1.5, Z + 1.3), (0, -0.7, Z + 3.0), 0.5, 1.4, 'N3', 'body', extend=0.3)
A.limb((0, -0.75, Z + 2.9), (0, 0.4, Z + 3.7), 0.5, 0.75, 'N3', 'body', extend=0.2)
A.limb((0, 0.3, Z + 3.65), (0, 0.75, Z + 3.95), 0.5, 0.5, 'GL', 'body', extend=0.1)
A.bone_lr('fin.%', (1.3, -1.5, Z - 0.5), (2.7, -0.4, Z - 1.1))
A.limbs((1.25, -1.6, Z - 0.45), (2.7, -0.5, Z - 1.1), 1.0, 0.5, 'N3', 'fin.%', extend=0.2)

# ---- tail: a keeled stalk, a crescent fin and three comet streaks trailing behind ----
A.chain('tail', [(0, 2.5, Z), (0, 4.0, Z), (0, 5.4, Z)])
A.b(2.5, 4.15, -0.7, 0.7, Z - 0.6, Z + 0.6, 'N1', 'tail1')
A.b(3.0, 4.1, -0.85, 0.85, Z - 0.2, Z + 0.2, 'N3', 'tail1')                # keel
A.limb((0, 4.0, Z + 0.3), (0, 5.6, Z + 2.4), 0.55, 1.2, 'N3', 'tail2', extend=0.3)  # navy crescent: upper lobe ...
A.limb((0, 4.0, Z - 0.3), (0, 5.6, Z - 2.4), 0.55, 1.2, 'N3', 'tail2', extend=0.3)  # ... lower lobe ...
A.b(3.95, 4.7, -0.6, 0.6, Z - 0.75, Z + 0.75, 'N1', 'tail2')               # ... and the fork
for y0, y1, w, key in ((4.5, 5.7, 1.0, 'C1'), (5.6, 6.8, 0.8, 'C2'), (6.7, 7.7, 0.6, 'C2'), (7.6, 8.3, 0.42, 'ST')):
    A.limb((0, y0, Z), (0, y1, Z), w, w, key, 'tail2', extend=0.1)        # the comet streak, tapering and fading


# ---- the Epic layer: pale four-point stars on the back and flanks, not mirrored ----
def star_top(y, x, s):
    A.b(y - s, y + s, x - 0.13, x + 0.13, Z + 1.36, Z + 1.46, 'ST')
    A.b(y - 0.13, y + 0.13, x - s, x + s, Z + 1.36, Z + 1.46, 'ST')
def star_side(y, z, sx, s):
    X = 1.46
    A.b(y - s, y + s, (X - 0.02) * sx, (X + 0.07) * sx, z - 0.13, z + 0.13, 'ST')
    A.b(y - 0.13, y + 0.13, (X - 0.02) * sx, (X + 0.07) * sx, z - s, z + s, 'ST')
star_top(-1.4, 0.4, 0.34); star_top(0.6, -0.45, 0.3); star_top(1.8, 0.3, 0.26)
star_side(-1.6, Z + 0.35, 1, 0.34); star_side(0.4, Z + 0.1, 1, 0.28); star_side(1.6, Z + 0.45, 1, 0.24)
star_side(-0.8, Z + 0.4, -1, 0.32); star_side(1.1, Z, -1, 0.3)
globals().update(A.module())
