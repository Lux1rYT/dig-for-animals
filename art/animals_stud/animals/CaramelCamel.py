# Caramel Camel (imaginary, ground, Rare): Traits: 1 two big glossy caramel humps (stepped, a light shine on top), the
# caramel pouring over the back's edges and running down the flanks in drips that end in round drops (the Rare second
# material, with the tail tuft); 2 a long neck dipping forward and curving up (a camel's U), a shaggy cream beard under
# the throat, a long head with a droopy split lip, slit eyes glowing amber under heavy brows (a camel's lids) and small
# round ears; 3 a wafer-biscuit coat: raised light ridges in a grid on both flanks, long legs with knobbly knees and wide
# two-toed pads. Glow (Rare): the eyes only.
# On the roster since 2026-12-07 (Wafer Cliffs, Rare, 1 in 160; Max let the animals chat pick): see the vault note
# "Dig for Animals - Imaginary Animals (sample of three)".
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('CaramelCamel', move='trot', rarity='Rare', title='Caramel Camel',
           note="A camel that stores caramel in its humps for the long walk over the wafer cliffs")
A.tones('W', 'e8c07a').tones('K', 'b85c1a').pal(BE='fff8ea', IR='4a2a1a').glows(GL='ffa21f')
A.smooth('K1', 'K2', 'K3', 'K4')                                           # caramel is glossy: no studs
B, TOP = 4.0, 6.5                                                          # the body's underside and its back
A.body(0.2, 5.2)

# ---- long legs, knobbly knees, wide two-toed pads ----
A.legs('leg.%', 0.85, -1.5, B + 0.3, w=0.75, d=0.75, key='W1', paw='W3', paw_h=0.45, toes=2, grow=0.12, fwd=0.15)
A.legs('hind.%', 0.85, 1.9, B + 0.3, w=0.75, d=0.75, key='W1', paw='W3', paw_h=0.45, toes=2, grow=0.12, fwd=0.15)
A.s(-1.95, -1.05, 0.4, 1.3, 1.9, 2.45, 'W3', 'leg.%')                      # knees
A.s(1.45, 2.35, 0.4, 1.3, 1.9, 2.45, 'W3', 'hind.%')

# ---- the body, a wafer grid of light ridges on the flanks ----
A.b(-2.3, 2.5, -1.35, 1.35, B, TOP, 'W1')
A.b(-2.6, -2.3, -0.95, 0.95, B + 0.4, TOP - 0.3, 'W1')                     # chest
A.b(2.5, 2.8, -0.95, 0.95, B + 0.4, TOP - 0.4, 'W1')                       # rump
A.b(-1.9, 2.1, -1.1, 1.1, B - 0.25, B + 0.05, 'W4')                        # belly
A.s(-1.95, 2.15, 1.35, 1.55, B + 0.35, TOP - 0.2, 'W3')                    # side steps
for y in (-1.25, 0.1, 1.45):                                               # the grid: three upright ridges ...
    A.s(y - 0.14, y + 0.14, 1.5, 1.62, B + 0.4, TOP - 0.25, 'W2')
A.s(-1.9, 2.1, 1.5, 1.62, 5.12, 5.38, 'W2')                                # ... and one along


# ---- two caramel humps pouring over the back's edges, drips down the flanks (not mirrored) ----
def hump(yc):
    A.b(yc - 1.05, yc + 1.05, -1.45, 1.45, TOP - 0.15, TOP + 0.5, 'K1')    # the pour over the back
    A.b(yc - 0.8, yc + 0.8, -1.05, 1.05, TOP + 0.5, TOP + 1.35, 'K1')
    A.b(yc - 0.5, yc + 0.5, -0.62, 0.62, TOP + 1.35, TOP + 1.9, 'K1')
    A.b(yc - 0.28, yc + 0.28, -0.34, 0.34, TOP + 1.9, TOP + 2.05, 'K2')   # shine


hump(-1.05); hump(1.4)
for yd, sx, zb in ((-1.55, 1, 5.35), (-0.55, 1, 5.75), (1.05, 1, 5.05), (-1.2, -1, 5.55), (1.8, -1, 5.2)):
    A.b(yd - 0.17, yd + 0.17, 1.38 * sx, 1.66 * sx, zb, TOP + 0.2, 'K1')                  # a drip ...
    A.b(yd - 0.25, yd + 0.25, 1.4 * sx, 1.72 * sx, zb - 0.38, zb + 0.06, 'K1')            # ... ending in a drop

# ---- the neck: forward and down, then up (a camel's U); a shaggy cream beard under the throat ----
P = [(0, -2.2, 5.9), (0, -3.6, 5.2), (0, -4.6, 6.1), (0, -5.0, 7.3)]
A.chain('neck', P)
for i, (w, d) in enumerate(((1.5, 1.6), (1.3, 1.4), (1.15, 1.25))):
    A.limb(P[i], P[i + 1], w, d, 'W1', 'neck%d' % (i + 1), extend=0.35)
A.b(-3.3, -2.4, -0.62, 0.62, 4.25, 5.2, 'BE', 'neck1')                     # beard
A.b(-3.95, -3.25, -0.5, 0.5, 4.3, 4.95, 'BE', 'neck2')

# ---- head: long, a droopy split upper lip, slit eyes under heavy brows, small round ears; the top stays plain ----
FY = -6.0                                                                  # the face plane above the muzzle
A.bone('head', P[3], (0, -5.0, 8.6), 'neck3')
A.loaf(FY, -4.3, 1.0, 6.7, 8.35, 'W', bone='head', front=0, side=0.15, back=0.2, belly=0.2)
A.b(-7.2, -5.95, -0.72, 0.72, 6.55, 7.5, 'W1', 'head')                     # long muzzle
A.b(-7.36, -6.85, -0.64, 0.64, 6.42, 7.05, 'W3', 'head')                   # droopy upper lip ...
A.b(-7.4, -7.34, -0.05, 0.05, 6.5, 7.0, 'DK', 'head')                      # ... split in the middle
A.s(-7.24, -6.98, 0.22, 0.5, 7.5, 7.6, 'DK', 'head')                       # nostril slits on top
A.eyes_glow(FY, 0.25, 7.55, w=0.62, h=0.45, brow='K3')                    # slit eyes under heavy caramel brows (lids)
A.bone_lr('ear.%', (0.75, -4.7, 8.2), (1.15, -4.6, 8.75), 'head')
A.s(-4.95, -4.55, 0.45, 1.0, 7.95, 8.6, 'W1', 'ear.%')
A.s(-4.99, -4.9, 0.57, 0.88, 8.1, 8.45, 'W4', 'ear.%')

# ---- thin tail with a caramel tuft ----
A.chain('tail', [(0, 2.75, 6.0), (0, 3.1, 4.8), (0, 3.15, 3.9)])
A.limb((0, 2.7, 6.05), (0, 3.1, 4.8), 0.42, 0.42, 'W3', 'tail1')
A.b(2.85, 3.4, -0.3, 0.3, 3.6, 4.85, 'K1', 'tail2')
globals().update(A.module())
