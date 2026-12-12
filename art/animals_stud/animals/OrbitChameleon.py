# Orbit Chameleon (imaginary, space, Rare): Traits: 1 a big tail curled in a tight spiral, banded violet and teal like a
# galaxy's arms, holding a small glowing orange planet at its centre; 2 turret eyes bulging from the sides of the head,
# set in smooth silver rings like goggles (the Rare second material), each a glowing orange slit under a brow, that
# show head-on; 3 a tall, narrow violet body with an arched back, teal bands and pale star specks, a pointed snout, a
# peaked violet casque at the back of the head, pincer feet. Glow (Rare): the planet (one core) and the eye slits, one hue.
# On the roster since 2026-12-07 (Star Side, Rare, 1 in 150; Max let the animals chat pick): see the vault note
# "Dig for Animals - Imaginary Animals (sample of three)".
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('OrbitChameleon', move='crawl', rarity='Rare', title='Orbit Chameleon',
           note="Keeps a tiny planet in its tail and changes colour with the night sky")
A.tones('G', '7357f0').tones('T', '3fd6c8').pal(ST='fff3b0', CR='e8ecf6', IR='2a1a40').glows(GL='ffb347')
A.smooth('CR')                                                             # the silver eye rings: no studs
A.body(0.0, 2.8)

# ---- the body: tall and flat, teal bands, pale star specks ----
A.b(-1.9, 1.9, -0.8, 0.8, 1.7, 4.3, 'G1')                                  # tall and narrow
A.b(-1.6, 1.6, -0.5, 0.5, 4.3, 4.7, 'G2')                                  # light top ...
A.b(-1.0, 1.0, -0.32, 0.32, 4.7, 5.1, 'G2')                                # ... arching up in the middle
A.b(-1.6, 1.6, -0.6, 0.6, 1.4, 1.7, 'T1')                                  # belly
A.s(-1.6, 1.6, 0.8, 0.95, 2.0, 4.0, 'G3')                                  # side steps
for y in (-1.0, 0.05, 1.1):
    A.s(y - 0.18, y + 0.18, 0.93, 1.0, 2.1, 3.9, 'T1')                     # teal bands round the flanks ...
    A.b(y - 0.18, y + 0.18, -0.52, 0.52, 4.63, 4.72, 'T1')                 # ... and over the top
    if abs(y) < 1: A.b(y - 0.18, y + 0.18, -0.34, 0.34, 5.06, 5.14, 'T1')
for y, z, sx in ((-0.5, 3.3, 1), (0.6, 2.5, 1), (1.5, 3.4, 1), (-1.4, 2.6, -1), (0.55, 3.45, -1)):
    A.b(y - 0.14, y + 0.14, 0.93 * sx, 1.01 * sx, z - 0.14, z + 0.14, 'ST')  # star specks, not mirrored

# ---- head: neck box, a pointed snout, silver-ringed turret eyes, a peaked casque at the back (the top centre stays free) ----
A.bone('head', (0, -1.9, 3.0), (0, -3.4, 3.2))
A.b(-2.3, -1.7, -0.75, 0.75, 2.2, 3.9, 'G1', 'head')                       # neck box
A.loaf(-3.6, -1.9, 0.9, 2.2, 4.0, 'G', bone='head', front=0, back=0, side=0.15, cap=0.2, belly=0.2)
A.b(-4.1, -3.55, -0.55, 0.55, 2.35, 3.3, 'G1', 'head')                     # snout ...
A.b(-4.5, -4.05, -0.34, 0.34, 2.5, 3.05, 'G1', 'head')                     # ... pointed
A.b(-4.56, -4.5, -0.26, 0.26, 2.62, 2.72, 'DK', 'head')                    # mouth
A.s(-3.3, -2.3, 0.8, 1.35, 2.85, 3.85, 'CR', 'head')                       # turret domes in silver rings ...
A.s(-3.15, -2.45, 1.35, 1.5, 3.0, 3.7, 'CR', 'head')
A.eyes_glow(-3.3, 0.9, 3.1, w=0.42, h=0.45, brow='G4')                     # ... a glowing slit on each front
A.b(-2.0, -1.25, -0.45, 0.45, 3.95, 4.45, 'G3', 'head')                    # casque: a violet peak stepping up and back
A.b(-1.75, -0.95, -0.3, 0.3, 4.4, 4.85, 'G3', 'head')
A.b(-1.5, -0.7, -0.2, 0.2, 4.8, 5.25, 'G3', 'head')

# ---- pincer feet ----
A.legs('leg.%', 0.85, -1.2, 1.75, w=0.55, d=0.55, key='G3', paw='T1', paw_h=0.35, toes=2, grow=0.1, fwd=0.1)
A.legs('hind.%', 0.85, 1.2, 1.75, w=0.55, d=0.55, key='G3', paw='T1', paw_h=0.35, toes=2, grow=0.1, fwd=0.1)

# ---- the tail: out from the rump, then a spiral (1 turn, 30 degrees a segment) round a glowing planet ----
CY, CZ = 3.3, 2.0
def sp(i):
    a = math.radians(100 - 30 * i); r = 1.45 - 1.0 * i / 12
    return (0, CY + r * math.cos(a), CZ + r * math.sin(a))
P0 = (0, 1.8, 3.0)
A.chain('tail', [P0, sp(0), sp(4), sp(8), sp(12)])
A.limb(P0, sp(0), 0.85, 0.85, 'G1', 'tail1', extend=0.3)
for i in range(12):
    w = 0.85 - 0.45 * i / 11
    A.limb(sp(i), sp(i + 1), w, w, 'T1' if i % 3 == 2 else 'G1', 'tail%d' % (2 + i // 4), extend=0.22)
A.b(CY - 0.3, CY + 0.3, -0.3, 0.3, CZ - 0.3, CZ + 0.3, 'GL', 'tail4')      # the planet ...
A.b(CY - 0.2, CY + 0.2, -0.42, 0.42, CZ - 0.2, CZ + 0.2, 'GL', 'tail4')    # ... rounder from the front
globals().update(A.module())
