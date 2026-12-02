# Star Whale (imaginary, showpiece): Traits: a round whale whose back is a piece of night sky (navy with glowing star dots in two sizes, one constellation line of pale studs, a pink-violet nebula band), a wide flat fluke, a star-shaped spout on top of the head, a lavender-white belly with stepped throat grooves climbing a third of the flanks, big kind eyes that wrap the front corners, a smile.
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('StarWhale', move='swim', tier='showpiece', rarity='Legendary', title='Star Whale',
           note='A small whale that swims through the night sky')
A.tones('N', '23286e').tones('B', 'e6dcff').tones('V', 'e6a0e0')
A.pal(IR='4f9bff', SY='ffd23a', SW='ebe6ff', CN='f4f0ff', GV='9a8cc4').glows(ST='fff0a0')
A.smooth('SY', 'SW', 'CN', 'GV')
A.body(-1.2, 4.0)


def hull(y0, y1, hw, z0, zb, zt, bone, cap=0.35, cap2=0.0, side=0.35, inset=0.45, under=0.3, sy0=None, belly_step=True):
    """two-tone stepped section: lavender belly below zb (it climbs the flank), navy above, light caps on top,
    side steps split at zb, a darker underside plate"""
    A.b(y0 + inset, y1 - inset, -hw + inset, hw - inset, z0, z0 + under, 'B4', bone)
    A.b(y0, y1, -hw, hw, z0 + under, zb, 'B1', bone)
    A.b(y0, y1, -hw, hw, zb, zt, 'N1', bone)
    A.b(y0 + inset, y1 - inset, -hw + inset, hw - inset, zt, zt + cap, 'N2', bone)
    if cap2: A.b(y0 + 2 * inset, y1 - 2 * inset, -hw + 2 * inset, hw - 2 * inset, zt + cap, zt + cap + cap2, 'N2', bone)
    sy0 = y0 + inset if sy0 is None else sy0
    if belly_step: A.s(sy0, y1 - inset, hw, hw + side, z0 + under + 0.3, zb, 'B3', bone)
    A.s(sy0, y1 - inset, hw, hw + side, zb, zt - 0.3, 'N3', bone)


def star_top(x, y, z, big, bone):
    """a glowing star dot lying on a top face: a plus (big) or a square (small)"""
    if big:
        A.b(y - 0.19, y + 0.19, x - 0.55, x + 0.55, z, z + 0.06, 'ST', bone)
        A.b(y - 0.55, y + 0.55, x - 0.19, x + 0.19, z, z + 0.06, 'ST', bone)
    else:
        A.b(y - 0.22, y + 0.22, x - 0.22, x + 0.22, z, z + 0.06, 'ST', bone)


def star_side(x, y, z, big, bone):
    """a glowing star dot on a side face at x (its sign says which side)"""
    x0, x1 = sorted((x, x + (0.06 if x > 0 else -0.06)))
    if big:
        A.b(y - 0.55, y + 0.55, x0, x1, z - 0.19, z + 0.19, 'ST', bone)
        A.b(y - 0.19, y + 0.19, x0, x1, z - 0.55, z + 0.55, 'ST', bone)
    else:
        A.b(y - 0.22, y + 0.22, x0, x1, z - 0.22, z + 0.22, 'ST', bone)


# ---- head: the biggest block; a face slab in front, so forehead and chin step back round ----
A.bone('head', (0, -2.8, 4.3), (0, -2.8, 5.8))
hull(-7.6, -2.6, 3.2, 1.4, 3.4, 6.4, 'head', cap=0.35, cap2=0.3, sy0=-6.4)
A.b(-8.2, -7.6, -3.2, 3.2, 2.35, 3.4, 'B1', 'head'); A.b(-8.2, -7.6, -3.2, 3.2, 3.4, 5.9, 'N1', 'head')   # face slab
A.eyes(-8.2, 1.9, 3.85, w=1.25, h=1.4, blush=None, proud=0.08)             # big kind eyes on the front corners ...
A.eyes_side(3.2, -8.2, 3.85, d=1.15, h=1.4, proud=0.08)                    # ... wrapping round onto the sides
A.s(-8.25, -8.2, 1.2, 1.9, 3.45, 3.8, 'BL', 'head')                         # blush
A.b(-8.25, -8.2, -1.1, 1.1, 2.72, 2.94, 'DK', 'head')                       # smile across the chin ...
A.s(-8.25, -8.2, 1.1, 2.2, 2.9, 3.12, 'DK', 'head'); A.s(-8.25, -8.2, 2.2, 3.2, 3.08, 3.3, 'DK', 'head')
A.s(-8.2, -6.7, 3.2, 3.25, 3.08, 3.3, 'DK', 'head')                         # ... round the corner and curling up
A.s(-6.95, -6.7, 3.2, 3.25, 3.3, 3.72, 'DK', 'head')
for x in (0.55, 1.65):
    A.s(-7.65, -7.6, x - 0.11, x + 0.11, 1.75, 2.3, 'GV', 'head')          # throat grooves on the chin step
for z in (2.3, 2.78):
    A.s(-6.3, -3.15, 3.55, 3.6, z, z + 0.2, 'GV', 'head')                  # ... and along the belly
# ---- spout: a short water stem and a five-point star, turned a little toward the viewer ----
A.b(-6.25, -5.85, -0.22, 0.22, 7.0, 7.62, 'SW', 'head')                    # stem (smooth: narrower than a stud)
TH = -30.0; CO, SI = math.cos(math.radians(TH)), math.sin(math.radians(TH))
def star_part(u0, u1, v0, v1, key='SY', t=0.6, off=0.0):
    u = (u0 + u1) / 2
    A.rb((u * CO - off * SI, -6.05 + u * SI + off * CO, (v0 + v1) / 2), (u1 - u0, t, v1 - v0), key, 'head', rot=(0, 0, TH))
star_part(-0.22, 0.22, 8.3, 8.8)                                           # top point
star_part(-1.05, 1.05, 7.9, 8.3)                                           # arms
star_part(-0.52, 0.52, 7.55, 7.9)                                          # waist
for sx in (1, -1):
    star_part(sx * 0.22, sx * 0.6, 7.25, 7.55)                             # legs
    star_part(sx * 0.42, sx * 0.8, 7.05, 7.25)
star_part(-0.22, 0.22, 7.65, 8.1, 'ST', t=0.04, off=-0.32); star_part(-0.22, 0.22, 7.65, 8.1, 'ST', t=0.04, off=0.32)   # glowing heart
# ---- the constellation on the head: three stars joined by pale studs; stars on the flanks ----
for (x, y, big) in ((-1.4, -3.6, True), (-0.1, -4.6, False), (1.3, -3.8, True)):
    star_top(x, y, 7.05, big, 'head')
for (x, y) in ((-0.85, -4.02), (-0.49, -4.3), (0.36, -4.34), (0.77, -4.1)):
    A.b(y - 0.13, y + 0.13, x - 0.13, x + 0.13, 7.05, 7.1, 'CN', 'head')
A.s(-5.85, -3.7, 3.55, 3.8, 3.75, 5.75, 'N3', 'head')                      # cheek bulge: a rounder head
star_side(-3.8, -4.7, 5.0, True, 'head'); star_side(-3.55, -3.4, 5.8, False, 'head')
star_side(3.8, -4.5, 4.7, True, 'head')

# ---- body: lower and narrower than the head ----
hull(-3.4, 0.9, 2.95, 1.75, 3.4, 5.75, 'body', cap=0.35, cap2=0.25)          # starts inside the head: no neck notch
for z in (2.3, 2.78):
    A.s(-0.85, 0.45, 3.3, 3.35, z, z + 0.2, 'GV')                          # belly grooves run on behind the flippers
# nebula band across the upper back, its edges ragged like a cloud, with a star in it
A.b(-1.75, -0.35, -3.37, 3.37, 4.3, 5.52, 'V1')
A.b(-1.65, -0.45, -3.02, 3.02, 5.4, 5.82, 'V1')
A.b(-1.55, -0.55, -2.57, 2.57, 5.75, 6.17, 'V2')
A.b(-1.45, -0.65, -2.12, 2.12, 6.1, 6.42, 'V2')
A.b(-1.4, -0.55, -3.37, -3.3, 3.75, 4.35, 'V1'); A.b(-1.6, -0.75, 3.3, 3.37, 3.8, 4.35, 'V1')   # a wisp below ...
A.b(-2.1, -1.7, -3.37, -3.3, 4.85, 5.35, 'V1'); A.b(-0.4, -0.05, 3.3, 3.37, 4.6, 5.15, 'V1')    # ... and lobes on the edges
star_side(-3.37, -1.05, 4.95, False, 'body')
# pectoral flippers: navy over lavender, long, stepping down and back below the belly
A.bone_lr('fin.%', (3.1, -1.6, 2.7), (4.1, 0.6, 1.6))
A.s(-2.45, -0.9, 3.0, 3.8, 2.25, 2.6, 'B1', 'fin.%'); A.s(-2.45, -0.9, 3.0, 3.8, 2.6, 2.98, 'N1', 'fin.%')
A.s(-2.1, 0.25, 3.8, 4.45, 1.98, 2.28, 'B1', 'fin.%'); A.s(-2.1, 0.25, 3.8, 4.45, 2.28, 2.62, 'N1', 'fin.%')
A.s(-0.35, 1.0, 3.95, 4.4, 1.88, 2.1, 'B1', 'fin.%'); A.s(-0.35, 1.0, 3.95, 4.4, 2.1, 2.36, 'N1', 'fin.%')

# ---- tail: two sections curving up and a wide flat fluke, tipped up ----
A.chain('tail', [(0, 0.8, 4.0), (0, 3.2, 4.3), (0, 5.3, 4.6), (0, 7.6, 4.9)])
hull(0.7, 3.3, 2.1, 2.5, 3.7, 5.2, 'tail1', cap=0.3, side=0.3, inset=0.4)
star_side(-2.4, 2.0, 4.55, False, 'tail1'); star_side(2.4, 2.0, 4.5, True, 'tail1')
star_top(0.6, 2.2, 5.5, False, 'tail1')
hull(3.1, 5.4, 1.35, 3.3, 4.1, 5.2, 'tail2', cap=0.25, side=0.25, inset=0.3, under=0.25, belly_step=False)
A.tilt((0, 5.3, 4.6), 10)
A.b(5.2, 6.1, -1.0, 1.0, 4.15, 4.55, 'B1', 'tail3'); A.b(5.2, 6.1, -1.0, 1.0, 4.55, 5.05, 'N1', 'tail3')   # stem
A.s(5.4, 6.8, 0.5, 2.4, 4.25, 4.55, 'B1', 'tail3'); A.s(5.4, 6.8, 0.5, 2.4, 4.55, 4.9, 'N1', 'tail3')    # inner lobes
A.s(5.9, 7.3, 2.4, 3.6, 4.35, 4.65, 'B1', 'tail3'); A.s(5.9, 7.3, 2.4, 3.6, 4.65, 4.98, 'N1', 'tail3')   # outer lobes
A.s(6.8, 7.7, 3.2, 4.1, 4.45, 4.95, 'N3', 'tail3')                                                         # swept tips
A.untilt()
globals().update(A.module())
