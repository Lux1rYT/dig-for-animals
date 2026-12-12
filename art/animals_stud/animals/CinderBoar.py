# Cinder Boar (imaginary, ground, Epic): Traits: 1 two big ash-white tusks curling up past the snout, with glowing
# ember tips; 2 the Epic themed layer: a dark ember-red hide split by bright orange lava cracks (solid, not glowing), a
# flame crest of orange spikes on the shoulder hump; 3 a heavy front-loaded boar body
# on short legs with dark hooves, a pink-orange snout disc, small ears, yellow glowing slit eyes under brows, a thin
# tail with an orange tuft. Glow (Epic): the eyes and the tusk tips.
# Sample, not on the roster (Q2 (a), 2026-12-07): see the vault note "Dig for Animals - Imaginary Animals (sample of three)".
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('CinderBoar', move='trot', rarity='Epic', title='Cinder Boar',
           note="Roots for hot coals in the Ember Core and snorts smoke when it is cross")
A.tones('B', 'a3402e').tones('L', 'f0a52b').pal(TU='d8d2cc', SN='e07a5f', SM='b8b4bc', IR='2a120c').glows(GL='ffd040')
A.smooth('TU', 'SM')
A.body(0.3, 3.0)

# ---- body: a heavy loaf, a shoulder hump with a flame crest ----
A.loaf(-2.2, 2.6, 1.7, 1.6, 4.4, 'B', front=0.25, back=0.3, side=0.25, cap=0.3, belly=0.3)
A.b(-2.4, -0.7, -1.45, 1.45, 4.05, 4.95, 'B1')                              # shoulder hump
for y, L in ((-2.05, 0.9), (-1.55, 1.15), (-1.05, 0.95)):
    A.spike((0, y, 4.85), (0, 0.5, 1.0), L, 0.6, 'L1', tip='L2')           # flame crest
A.b(-2.4, -0.7, -1.5, 1.5, 4.0, 4.1, 'L1')                                 # an orange crack round the hump's foot


# ---- lava cracks: zigzags of solid orange on both flanks (not mirrored) ----
def crack(sx, segs):
    for y0, y1, z0, z1 in segs:
        A.b(y0, y1, 1.92 * sx, 2.0 * sx, z0, z1, 'L1')          # on the side steps (1.7 to 1.95)
crack(1, ((-1.5, -0.95, 3.56, 3.78), (-1.05, -0.82, 3.0, 3.75), (-0.92, -0.25, 2.9, 3.14), (-0.35, -0.12, 2.35, 3.05), (1.2, 1.75, 2.3, 2.54), (1.65, 1.88, 2.4, 3.1)))
crack(-1, ((0.15, 0.75, 3.5, 3.74), (0.65, 0.88, 2.85, 3.6), (0.78, 1.5, 2.75, 2.99), (-1.6, -1.05, 2.4, 2.64)))
A.b(0.4, 1.7, 0.3, 0.54, 4.38, 4.45, 'L1'); A.b(1.5, 1.74, -0.4, 0.4, 4.38, 4.45, 'L1')   # and one over the back

# ---- head: snout disc, ash tusks with ember tips, slit eyes ----
A.bone('head', (0, -2.4, 3.2), (0, -4.0, 3.2))
A.b(-2.9, -2.1, -1.2, 1.2, 2.2, 4.2, 'B1', 'head')                          # neck box
A.loaf(-4.6, -2.3, 1.35, 2.0, 4.4, 'B', bone='head', front=0, back=0, side=0.2, cap=0.25, belly=0.2)
A.b(-5.5, -4.55, -0.75, 0.75, 2.2, 3.2, 'B1', 'head')                       # snout
A.b(-5.6, -5.5, -0.7, 0.7, 2.25, 3.15, 'SN', 'head')                        # snout disc
A.s(-5.66, -5.6, 0.2, 0.5, 2.5, 2.85, 'DK', 'head')                         # nostrils
A.eyes_glow(-4.6, 0.3, 3.3, w=0.8, h=0.45, brow='B3')
A.bone_lr('ear.%', (1.0, -2.7, 4.3), (1.3, -2.6, 5.0), 'head')
A.s(-2.95, -2.5, 0.75, 1.3, 4.25, 4.95, 'B1', 'ear.%')
A.s(-2.99, -2.9, 0.88, 1.17, 4.4, 4.8, 'SN', 'ear.%')
TUSK = [(0.72, -5.0, 2.55), (1.25, -5.35, 3.05), (1.58, -5.2, 3.75), (1.55, -4.75, 4.35)]
for sx in (1, -1):
    P = [(p[0] * sx, p[1], p[2]) for p in TUSK]
    for i in range(3):
        w = 0.6 - 0.08 * i
        A.limb(P[i], P[i + 1], w, w, 'TU', 'head', extend=0.2)
    d = [P[3][k] - P[2][k] for k in range(3)]; L = math.sqrt(sum(v * v for v in d)); d = [v / L for v in d]
    A.limb(tuple(P[3][k] - 0.05 * d[k] for k in range(3)), tuple(P[3][k] + 0.35 * d[k] for k in range(3)), 0.36, 0.36, 'GL', 'head')

# ---- short legs, dark hooves; a thin tail with an orange tuft ----
A.legs('leg.%', 1.05, -1.4, 1.9, w=0.85, d=0.85, key='B3', paw='DK', paw_h=0.45, toes=2, grow=0.08, fwd=0.12)
A.legs('hind.%', 1.05, 1.8, 1.9, w=0.85, d=0.85, key='B3', paw='DK', paw_h=0.45, toes=2, grow=0.08, fwd=0.12)
A.chain('tail', [(0, 2.7, 3.9), (0, 3.2, 3.2), (0, 3.35, 2.5)])
A.limb((0, 2.65, 3.95), (0, 3.2, 3.2), 0.5, 0.5, 'B3', 'tail1', extend=0.15)
A.b(2.95, 3.6, -0.32, 0.32, 2.3, 3.25, 'L1', 'tail2')
globals().update(A.module())
