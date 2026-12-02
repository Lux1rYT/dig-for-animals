# Core Dragon (showpiece, the rarest): Traits: obsidian dragon with a glowing chest core and lava underside, raised wings (finger bones, red membrane, glowing scalloped edge), swept-back ember-tipped horns, lava-tipped spines, spade tail blade.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('CoreDragon', move='trot', tier='showpiece', rarity='Secret', title='Core Dragon')
A.tones('K', '3d313f').tones('M', 'a8242e').pal(LV='ff7a1e', LV2='ffb43a', HN='6f5f6a', HN2='b4a4aa', CL='efe2d0', TG='fffaf0', MO='7a1418').glows(GL='ffe45a')
A.smooth('LV', 'LV2')
A.body(0.5, 6.5)
A.legs('leg.%', 2.3, -2.9, 4.6, w=2.0, d=2.0, key='K1', paw='K3', paw_h=0.7, toes=3, claw='CL', grow=0.15, fwd=0.4)
A.legs('hind.%', 2.4, 3.6, 4.8, w=2.2, d=2.4, key='K1', paw='K3', paw_h=0.7, toes=3, claw='CL', grow=0.15, fwd=0.4)
A.s(-4.0, -1.8, 2.8, 3.45, 4.2, 7.4, 'K3', 'leg.%')                        # shoulders
A.s(2.3, 5.0, 2.8, 3.6, 4.0, 7.7, 'K3', 'hind.%')                          # haunches
A.loaf(-4.2, 5.0, 2.8, 4.0, 9.0, 'K', belly_key='LV', cap2=0.4, side=0)
A.b(-4.76, -4.5, -1.2, 1.2, 5.4, 7.6, 'GL')                                # the core
A.s(-4.82, -4.5, 1.2, 1.75, 5.1, 7.9, 'K2')
A.b(-4.82, -4.5, -1.2, 1.2, 7.6, 8.0, 'K2'); A.b(-4.82, -4.5, -1.2, 1.2, 5.0, 5.4, 'K2')
for y, z0, z1 in ((-1.0, 5.0, 7.6), (0.4, 5.6, 8.2), (1.7, 4.8, 7.0)):
    A.s(y, y + 0.16, 2.8, 2.87, z0, z1, 'LV')                              # lava cracks on the flanks
A.s(-0.84, 0.4, 2.8, 2.9, 7.5, 7.66, 'LV2')
for i, y in enumerate((-2.9, -1.7, -0.5, 0.7, 1.9, 3.1)):                  # back spines, lava tips
    h = 1.3 - 0.12 * abs(i - 2)
    A.b(y, y + 0.8, -0.3, 0.3, 9.4, 9.4 + h, 'K3')
    A.b(y + 0.2, y + 0.6, -0.22, 0.22, 9.4 + h, 9.75 + h, 'LV')
A.bone('neck1', (0, -3.8, 8.2), (0, -6.6, 11.4))
A.limb((0, -3.4, 7.8), (0, -6.8, 11.6), 2.6, 2.6, 'K1', 'neck1')
A.limb((0, -4.5, 6.9), (0, -7.6, 10.5), 1.6, 0.9, 'LV', 'neck1')           # throat
A.rb((0, -4.3, 10.6), (0.5, 0.9, 1.5), 'K3', 'neck1', rot=(-42, 0, 0))
A.bone('neck2', (0, -6.6, 11.4), (0, -8.6, 14.4), 'neck1')
A.limb((0, -6.5, 11.2), (0, -8.8, 14.6), 2.2, 2.2, 'K1', 'neck2')
A.limb((0, -7.5, 10.5), (0, -9.6, 13.7), 1.3, 0.8, 'LV', 'neck2')
A.rb((0, -6.3, 13.4), (0.5, 0.9, 1.4), 'K3', 'neck2', rot=(-36, 0, 0))
A.bone('head', (0, -8.6, 14.4), (0, -8.6, 16.2), 'neck2')
A.b(-12.4, -8.2, -1.9, 1.9, 13.6, 16.2, 'K1', 'head')                      # skull
A.b(-12.0, -8.6, -1.4, 1.4, 16.2, 16.55, 'K2', 'head')
A.b(-15.4, -12.4, -1.4, 1.4, 13.9, 15.5, 'K1', 'head')                     # snout
A.b(-15.0, -12.4, -0.9, 0.9, 15.5, 15.8, 'K2', 'head')
A.b(-15.9, -15.4, -1.1, 1.1, 14.0, 15.2, 'K1', 'head')
A.s(-15.96, -15.9, 0.35, 0.75, 14.7, 15.0, 'GL', 'head')                   # glowing nostrils
A.b(-15.3, -9.0, -1.1, 1.1, 13.5, 13.95, 'MO', 'head')                     # mouth
for y in (-15.2, -14.5, -13.8, -13.1):
    A.s(y, y + 0.38, 1.22, 1.42, 13.25, 13.9, 'TG', 'head')
for y in (-12.2, -11.5):
    A.s(y, y + 0.38, 1.22, 1.62, 13.1, 13.6, 'TG', 'head')
A.s(-15.9, -15.65, 0.55, 0.85, 13.4, 14.0, 'TG', 'head')
A.bone('jaw', (0, -8.8, 13.7), (0, -15.0, 13.2), 'head')
A.b(-15.0, -8.6, -1.2, 1.2, 12.9, 13.55, 'K3', 'jaw')
A.b(-14.6, -9.0, -0.9, 0.9, 12.65, 12.9, 'LV', 'jaw')
A.eyes_glow(-12.0, 0, 15.0, w=1.3, h=0.7, key='GL', side=1.9, brow='K2')
A.spikes((1.2, -8.8, 16.0), (0.35, 0.9, 0.75), 4.4, 0.85, 'HN', 'LV', 'head')      # swept-back horns
A.spikes((1.85, -9.3, 14.3), (0.9, 0.6, -0.1), 1.9, 0.6, 'HN', 'HN2', 'head')      # cheek horns
A.spikes((1.0, -11.2, 16.1), (0.2, 0.3, 1.0), 1.1, 0.5, 'HN', 'HN2', 'head')       # brow horns
A.chain('tail', [(0, 5.0, 6.8), (0, 8.4, 6.2), (0, 11.6, 5.4), (0, 14.4, 4.8), (0, 17.0, 4.6), (0, 19.3, 4.7)])
A.b(5.0, 8.4, -2.0, 2.0, 4.6, 8.2, 'K1', 'tail1'); A.b(5.2, 8.2, -1.4, 1.4, 4.3, 4.6, 'LV', 'tail1')
A.b(8.4, 11.6, -1.5, 1.5, 4.2, 7.2, 'K1', 'tail2'); A.b(8.6, 11.4, -1.0, 1.0, 3.95, 4.2, 'LV', 'tail2')
A.b(11.6, 14.4, -1.0, 1.0, 3.9, 6.2, 'K1', 'tail3')
A.b(14.4, 17.0, -0.65, 0.65, 3.9, 5.5, 'K3', 'tail4')
A.b(17.0, 19.3, -0.4, 0.4, 4.0, 5.2, 'K3', 'tail5')
A.b(19.3, 21.6, -1.5, 1.5, 4.2, 5.0, 'LV', 'tail5')                        # spade blade
A.b(19.9, 21.0, -2.1, 2.1, 4.3, 4.9, 'LV', 'tail5')
A.b(21.6, 22.7, -0.75, 0.75, 4.3, 4.9, 'LV2', 'tail5')
for y, z, bn in ((5.6, 8.2, 'tail1'), (7.0, 8.2, 'tail1'), (9.0, 7.2, 'tail2'), (10.4, 7.2, 'tail2'), (12.2, 6.2, 'tail3'), (13.4, 6.2, 'tail3'), (15.2, 5.5, 'tail4')):
    A.b(y, y + 0.7, -0.26, 0.26, z, z + 0.85, 'K3', bn)
    A.b(y + 0.18, y + 0.52, -0.2, 0.2, z + 0.85, z + 1.12, 'LV', bn)
for sx, s in ((1, 'L'), (-1, 'R')):                                        # wings
    wi, wo = 'wing.' + s, 'wingtip.' + s
    A.bone(wi, (2.6 * sx, -0.8, 8.8), (7.0 * sx, -0.8, 14.0))
    A.bone(wo, (7.0 * sx, -0.8, 14.0), (13.3 * sx, -0.8, 13.7), wi)
    A.limb((2.4 * sx, -0.8, 8.6), (7.1 * sx, -0.8, 14.2), 1.0, 1.0, 'K1', wi)                 # arm
    A.limb((7.0 * sx, -0.8, 14.1), (13.4 * sx, -0.8, 13.7), 0.75, 0.75, 'K1', wo)             # leading finger
    A.limb((7.0 * sx, -0.8, 14.0), (12.4 * sx, -0.8, 9.6), 0.6, 0.6, 'K3', wo)
    A.limb((7.0 * sx, -0.8, 14.0), (9.6 * sx, -0.8, 6.6), 0.6, 0.6, 'K3', wo)
    A.spike((7.0 * sx, -0.8, 14.3), (0.2 * sx, 0, 1.0), 1.4, 0.55, 'HN', 'HN2', wi)           # wing claw
    cols = ((2.8, 4.2, 6.4, 9.9), (4.2, 5.6, 5.9, 11.6), (5.6, 7.0, 5.8, 13.2), (7.0, 8.4, 6.2, 14.0), (8.4, 9.8, 6.8, 13.95),
            (9.8, 11.2, 8.0, 13.85), (11.2, 12.6, 9.4, 13.75), (12.6, 13.4, 12.2, 13.7))
    for i, (x0, x1, z0, z1) in enumerate(cols):
        bn = wi if i < 3 else wo
        A.b(-0.95, -0.65, x0 * sx, x1 * sx, z0, z1, 'M1' if i % 2 == 0 else 'M3', bn)          # membrane
        A.b(-1.0, -0.6, (x0 + 0.05) * sx, (x1 - 0.05) * sx, z0 - 0.38, z0, 'GL', bn)           # glowing scalloped edge
globals().update(A.module())
