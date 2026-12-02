# Diamond Rhino (showpiece): Traits: deep steel-blue hide in three overlapping shields (a high shoulder hump, a low saddle, the hips) with silver rims and glowing cracks, a giant faceted diamond horn with a glowing tip, a crest of diamond crystals along the whole back, glowing eyes that wrap the corners of the face, a forehead gem, diamond toenails.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('DiamondRhino', move='trot', tier='showpiece', rarity='Legendary', title='Diamond Rhino')
A.tones('H', '5f8cc2').pal(HD='2c4468', TR='e6f0fa', D1='c4f5ff', D2='ecfdff', CL='c4f5ff').glows(DG='7ff0ff')
A.smooth('D1', 'D2', 'TR')
A.body(0.2, 6.0)
A.legs('leg.%', 2.2, -3.4, 3.95, w=2.2, d=2.2, key='H1', paw='H3', paw_h=0.7, toes=3, claw='CL', grow=0.12, fwd=0.3)
A.legs('hind.%', 2.2, 3.6, 3.95, w=2.2, d=2.2, key='H1', paw='H3', paw_h=0.7, toes=3, claw='CL', grow=0.12, fwd=0.3)
A.b(-5.0, 5.2, -3.25, 3.25, 3.3, 8.4, 'HD')                                  # the dark hide under the shields
A.b(-4.4, 4.6, -2.9, 2.9, 2.95, 3.3, 'H4')
shields = ((-5.3, -1.2, 3.9, 3.7, 9.4), (-1.6, 2.2, 3.55, 4.7, 8.6), (1.8, 5.5, 3.78, 3.9, 9.0))   # shoulder hump, saddle, hips: y0, y1, half width, bottom, top
for i, (y0, y1, hw, z0, top) in enumerate(shields):
    A.b(y0, y1, -hw, hw, z0, top, 'H1')
    A.b(y0 + 0.4, y1 - 0.4, -hw + 0.65, hw - 0.65, top, top + 0.4, 'H2')
    A.s(y0 + 0.5, y1 - 0.5, hw, hw + 0.25, z0 + 0.8, top - 0.9, 'H3')
    A.s(y0 + 0.1, y1 - 0.1, hw, hw + 0.09, z0, z0 + 0.42, 'TR')            # silver rim along the lower edge
    m = (y0 + y1) / 2; x = hw + 0.25                                        # glowing cracks
    A.s(m - 0.5, m - 0.36, x, x + 0.07, z0 + 1.2, top - 1.3, 'DG')
    A.s(m - 0.5, m + 0.5, x, x + 0.07, top - 2.6, top - 2.46, 'DG')
    A.s(m + 0.36, m + 0.5, x, x + 0.07, z0 + 1.9, top - 2.46, 'DG')
crest = ((-4.5, 2.0, 0), (-3.7, 3.1, 10), (-2.8, 4.0, -8), (-1.9, 2.6, 8), (-0.6, 2.0, -10), (0.5, 2.8, 8), (1.4, 1.9, -8), (2.9, 3.3, 9), (3.9, 2.4, -9), (4.7, 1.6, 0))
for i, (y, h, r) in enumerate(crest):
    x = 0.45 if i % 2 else -0.45; z = 9.6 if y < -1.5 else 8.8 if y < 2.1 else 9.2
    A.rb((x, y, z + h / 2), (0.9, 0.9, h), 'D1', rot=(-6, r, 0))            # the diamond crest
    A.rb((x + r * 0.0085 * h, y + 0.05 * h, z + h * 1.08), (0.52, 0.52, h * 0.3), 'DG', rot=(-6, r, 0))
A.bone('head', (0, -5.2, 6.4), (0, -5.2, 8.2))
A.b(-6.5, -5.0, -2.4, 2.4, 4.6, 8.2, 'H1', 'head')                         # neck
A.b(-10.0, -6.2, -2.3, 2.3, 4.4, 8.0, 'H1', 'head')                        # skull
A.b(-9.6, -6.6, -1.8, 1.8, 8.0, 8.35, 'H2', 'head')
A.s(-9.4, -6.8, 2.3, 2.55, 4.8, 6.2, 'H3', 'head')                         # cheek plates
A.s(-9.3, -6.9, 2.55, 2.63, 4.8, 5.15, 'TR', 'head')
A.b(-12.4, -10.0, -1.9, 1.9, 3.9, 6.9, 'H1', 'head')                       # snout
A.b(-12.9, -12.4, -1.6, 1.6, 4.0, 6.2, 'H3', 'head')                       # muzzle plate
A.b(-12.96, -12.9, -1.3, 1.3, 4.6, 4.75, 'DK', 'head')                     # mouth, corners turned up
A.s(-12.96, -12.9, 1.3, 1.45, 4.75, 4.98, 'DK', 'head')
A.s(-12.96, -12.9, 0.5, 1.0, 5.5, 5.8, 'DK', 'head')
A.spike((0, -11.6, 6.7), (0, -0.35, 1.0), 5.2, 1.8, 'D1', 'DG', 'head')    # the diamond horn
A.spike((0, -9.9, 6.8), (0, -0.2, 1.0), 2.4, 1.1, 'D1', 'D2', 'head')
A.b(-9.2, -8.4, -0.42, 0.42, 8.35, 8.8, 'DG', 'head')                      # forehead gem
A.b(-9.35, -8.25, -0.6, 0.6, 8.3, 8.5, 'TR', 'head')
A.bone_lr('ear.%', (2.0, -7.0, 8.0), (2.4, -7.0, 9.3), 'head')
A.s(-7.4, -6.8, 1.55, 2.5, 7.9, 9.2, 'H1', 'ear.%')
A.s(-7.46, -7.4, 1.75, 2.3, 8.2, 9.0, 'HD', 'ear.%')
A.eyes_glow(-9.6, 0, 6.5, w=1.35, h=0.8, key='DG', side=2.3, brow='HD')    # eyes on the sides ...
A.eyes_glow(-10.0, 0.85, 7.02, w=1.2, h=0.62, key='DG', brow='HD')         # ... and on the front, above the snout
A.bone('tail1', (0, 5.5, 7.8), (0, 5.9, 5.0))
A.b(5.45, 5.95, -0.35, 0.35, 5.4, 8.0, 'H3', 'tail1')
A.b(5.4, 6.0, -0.5, 0.5, 4.6, 5.4, 'D1', 'tail1')
globals().update(A.module())
