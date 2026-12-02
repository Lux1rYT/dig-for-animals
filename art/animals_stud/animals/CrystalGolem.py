# Crystal Golem (monster, showpiece): Traits: a mossy stone giant shaped like a wedge: narrow waist, wide chest, boulder shoulders standing higher than its small head; glowing slit eyes under a heavy brow, a glowing core in its chest, one huge stone fist and one arm that ends in a cluster of purple crystals with glowing tips, crystals and moss on its shoulders.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('CrystalGolem', move='waddle', tier='showpiece', rarity='Legendary', title='Crystal Golem')
A.tones('S', '93a097').tones('M', '5fae4a').pal(X1='b47aff', X2='e2c8ff', SD='4f5a53').glows(XG='e9b8ff', CG='ff7ad9')
A.smooth('X1', 'X2')
A.body(0.0, 5.6)
A.legs('leg.%', 2.1, 0.2, 3.4, w=2.3, d=2.6, key='S1', paw='S3', paw_h=0.9, toes=0, grow=0.25, fwd=0.6)
A.b(-1.7, 1.9, -2.5, 2.5, 2.9, 4.6, 'S3')                                  # hips
A.b(-2.0, 2.2, -2.7, 2.7, 4.5, 6.6, 'S1')                                  # narrow waist
A.b(-2.6, 2.8, -3.7, 3.7, 6.5, 10.0, 'S1')                                 # wide chest
A.b(-2.1, 2.3, -3.1, 3.1, 10.0, 10.5, 'S2')
A.b(-2.86, -2.6, -1.2, 1.2, 7.2, 9.0, 'CG')                                # the glowing core
A.s(-2.92, -2.6, 1.2, 1.75, 6.9, 9.3, 'S3'); A.b(-2.92, -2.6, -1.2, 1.2, 9.0, 9.35, 'S3'); A.b(-2.92, -2.6, -1.2, 1.2, 6.85, 7.2, 'S3')
for (x0, x1, z0, z1) in ((-2.3, -2.14, 4.9, 6.2), (-2.3, -1.2, 4.9, 5.06), (1.3, 1.46, 5.2, 6.4), (1.3, 2.3, 5.8, 5.96)):
    A.b(-2.07, -2.0, x0, x1, z0, z1, 'SD')                                  # cracks in the waist
A.bone('head', (0, -1.0, 10.3), (0, -1.0, 12.0))
A.b(-2.9, -0.3, -1.5, 1.5, 9.8, 12.2, 'S1', 'head')                        # head
A.b(-3.2, -2.4, -1.7, 1.7, 11.3, 12.0, 'S3', 'head')                       # heavy brow
A.b(-2.4, -0.7, -1.0, 1.0, 12.2, 12.5, 'M1', 'head')                       # moss cap
A.b(-3.0, -2.9, -1.1, 1.1, 9.9, 10.25, 'SD', 'head')                       # mouth slot
A.eyes_glow(-2.9, 0.22, 10.5, w=1.15, h=0.72, key='XG', brow=None)
for sx, s in ((1, 'L'), (-1, 'R')):
    a = 'arm.' + s
    A.bone(a, (5.0 * sx, 0.0, 9.6), (5.8 * sx, -0.6, 1.4))
    A.b(-1.7, 1.9, 3.5 * sx, 7.2 * sx, 8.3, 11.5, 'S1', a)                 # boulder shoulder, higher than the head's chin
    A.b(-1.2, 1.4, 4.4 * sx, 6.7 * sx, 11.5, 11.9, 'M1', a)
    A.b(-1.0, 1.2, 5.0 * sx, 6.5 * sx, 5.4, 8.4, 'S3', a)                  # upper arm, clear of the waist
    for (x, y, h, r) in ((5.9, 0.9, 2.3, 14), (5.2, -0.5, 1.6, -10), (6.6, 0.1, 1.3, 20)):   # crystals on the shoulder
        A.rb((x * sx, y, 11.7 + h / 2), (0.8, 0.8, h), 'X1', a, rot=(-6, r * sx, 0))
        A.rb((x * sx + r * sx * 0.0085 * h, y + 0.05 * h, 11.7 + h * 1.07), (0.46, 0.46, h * 0.3), 'XG', a, rot=(-6, r * sx, 0))
A.b(-2.4, 1.6, 4.4, 7.6, 0.9, 5.5, 'S1', 'arm.L')                          # stone fist
for cy in (-1.8, -0.6, 0.6):
    A.b(cy - 0.45, cy + 0.45, 7.6, 7.9, 1.3, 2.9, 'S3', 'arm.L')           # knuckles
A.b(-2.47, -2.4, 4.9, 7.1, 3.1, 3.3, 'SD', 'arm.L')
A.b(-1.7, 1.1, -7.0, -4.8, 3.2, 5.5, 'X1', 'arm.R')                        # the crystal arm
for (x, y, dx, dy, L) in ((-5.9, -0.3, 0.0, -0.15, 3.1), (-6.9, 0.2, -0.35, 0.0, 2.6), (-5.0, 0.4, 0.3, 0.1, 2.5), (-5.7, -1.3, 0.0, -0.55, 2.4), (-6.1, 0.9, -0.1, 0.45, 2.1)):
    A.spike((x, y, 3.4), (dx, dy, -1.0), L, 1.1, 'X1', 'XG', 'arm.R')
globals().update(A.module())
