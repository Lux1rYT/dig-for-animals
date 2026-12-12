# Moon Tardigrade (imaginary, space, Uncommon): Traits: 1 a plump water bear: a barrel of four rounded cheddar segments
# with deep dark creases between them, on eight stubby legs (four pairs) with wide pads and dark hooked claws; 2 a round
# pale mouth tube with a dark hole at the front, two pale slit eyes in dark sockets under brows (fierce, not glowing) on
# the head segment's upper corners; 3 crater spots (the Uncommon marking set): dark pits with a lighter rim on the back
# and flanks, like the cheese moon's holes, not mirrored. No glow (Uncommon).
# On the roster since 2026-12-07 (Cheddar Moon, Uncommon, 1 in 10; Max let the animals chat pick): see the vault note
# "Dig for Animals - Imaginary Animals (sample of three)".
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('MoonTardigrade', move='scuttle', rarity='Uncommon', title='Moon Tardigrade',
           note="A water bear that sleeps out the vacuum in the cheese moon's holes")
A.tones('C', 'f2a541').pal(RG='fff1cf', IR='3a2420')                      # cheddar body, a pale mouth ring
A.smooth('RG')
A.body(0.2, 2.2)

# ---- the barrel: four rounded segments (two crossed boxes each, a light top), a dark core showing in the creases ----
SEG = ((-2.7, -1.35, 1.45, 1.0, 3.2), (-1.25, 0.1, 1.65, 0.95, 3.5), (0.2, 1.55, 1.65, 0.95, 3.5), (1.65, 3.0, 1.5, 1.0, 3.3))
A.bone('head', (0, -1.3, 2.2), (0, -1.3, 3.6))
for k, (y0, y1, hw, z0, z1) in enumerate(SEG):
    bn = 'head' if k == 0 else 'body'
    A.b(y0, y1, -hw, hw, z0 + 0.32, z1 - 0.32, 'C1', bn)                    # wide and short ...
    A.b(y0 + 0.12, y1 - 0.12, -hw + 0.3, hw - 0.3, z0, z1 - 0.27, 'C1', bn)  # ... crossed with narrow and tall
    A.b(y0 + 0.22, y1 - 0.22, -hw + 0.42, hw - 0.42, z1 - 0.3, z1, 'C2', bn)  # light top
A.b(-1.5, 2.85, -1.38, 1.38, 1.22, 3.22, 'C4')                             # dark core: the creases between the segments
A.b(-1.6, -0.95, -1.05, 1.05, 1.4, 2.95, 'C4', 'head')                     # neck box, inside the first crease

# ---- the mouth tube (round: two crossed boxes) with a dark hole; pale slit eyes with brows on the upper corners ----
A.b(-3.25, -2.6, -0.62, 0.62, 1.62, 2.58, 'RG', 'head')
A.b(-3.2, -2.6, -0.44, 0.44, 1.44, 2.76, 'RG', 'head')
A.b(-3.3, -3.22, -0.27, 0.27, 1.86, 2.34, 'DK', 'head')
A.eyes_glow(-2.7, 0.72, 2.0, w=0.66, h=0.58, key='RG', brow='C3')          # RG is plain here: no glow on an Uncommon

# ---- eight stubby legs, a wide pad and three dark hooked claws each ----
for i, y in enumerate((-2.0, -0.55, 0.9, 2.35)):
    for sx, s in ((1, 'L'), (-1, 'R')):
        l = 'leg%d.%s' % (i + 1, s)
        A.bone(l, (1.15 * sx, y, 1.4), (1.75 * sx, y, 0.0))
        A.limb((1.05 * sx, y, 1.55), (1.72 * sx, y - 0.05, 0.38), 0.82, 0.82, 'C1', l, extend=0.2)
        A.b(y - 0.48, y + 0.42, 1.3 * sx, 2.16 * sx, 0.0, 0.36, 'C3', l)          # pad
        for cx in (1.42, 1.72, 2.02):
            A.b(y - 0.66, y - 0.43, (cx - 0.1) * sx, (cx + 0.1) * sx, 0.0, 0.3, 'DK', l)   # hooked claws, at the pad's front


# ---- crater spots: a lighter rim and a dark pit, on the top and on the flanks, not mirrored ----
def crater_top(y, x, z, r, rim):
    A.b(y - r, y + r, x - r, x + r, z - 0.04, z + 0.05, rim)
    A.b(y - r * 0.55, y + r * 0.55, x - r * 0.55, x + r * 0.55, z, z + 0.09, 'C4')


def crater_side(y, sx, X, z, r):
    A.b(y - r, y + r, (X - 0.03) * sx, (X + 0.08) * sx, z - r, z + r, 'C2')
    A.b(y - r * 0.55, y + r * 0.55, (X + 0.04) * sx, (X + 0.12) * sx, z - r * 0.55, z + r * 0.55, 'C4')


crater_top(-0.45, 0.45, 3.5, 0.42, 'C1')
crater_top(1.05, -0.55, 3.5, 0.34, 'C1')
crater_top(2.4, 0.3, 3.3, 0.3, 'C1')
crater_side(-0.75, 1, 1.65, 2.3, 0.36)
crater_side(0.95, -1, 1.65, 2.05, 0.42)
crater_side(2.35, 1, 1.5, 2.4, 0.28)
globals().update(A.module())
