"""The Secret shovel (tier 24): the only one allowed a rainbow."""
from anatomy import Y0, Y1, bands, blade, d_grip, edge, plate, point, shaft, spike
from kit import Shovel

E0, E1 = Y0 - 0.0625, Y1 + 0.0625
RAINBOW = ('RD', 'OR', 'YE', 'GR', 'BL', 'VI')


def wild_crown():
    S = Shovel('WildCrown', 'Wild Crown', 'Secret', mascot='Every animal', idea='the crown of the dig: a blade of six rainbow bricks framed in gold with a paw print in white light, a crown for a guard and a second crown on the handle, a rainbow pole and four lights in orbit')
    S.col(WH='#FFFFFF', WS='#E8ECF5', RD='#FF4D5E', OR='#FF9A2E', YE='#FFE14A', GR='#4CD964', BL='#3EA8FF', VI='#A86BFF')
    S.tones('G', '#FFC83D')
    f0, f1 = Y0 - 0.125, Y0 + 0.0625
    with blade(S, 2.75):
        # six one-stud bricks, one for each colour of the rainbow (front smooth for the paw print, studs behind)
        for k, x, z in (('RD', -1.5, 1.75), ('OR', -0.5, 1.75), ('YE', 0.5, 1.75), ('GR', -1.5, 0.75), ('BL', -0.5, 0.75), ('VI', 0.5, 0.75)):
            plate(S, k, x, x + 1, z, z + 1, studs='back')
        point(S, 'G1', 1.5, 0.75, 0.75)
        edge(S, 'G2', 1.5, 0.75)
        S.slab('G1', 1.5, 1.625, Y0 - 0.125, Y1 + 0.125, 0.75, 2.75, name='GoldRim', sym=True)
        # the paw print, in white light: a big pad and four toes in an arc
        S.slab('WH', -0.625, 0.625, f0, f1, 0.9375, 1.6875, mat='neon', name='PawPad')
        S.slab('WH', -1.1875, -0.75, f0, f1, 1.5, 1.9375, mat='neon', name='PawToe')
        S.slab('WH', -0.5625, -0.125, f0, f1, 1.875, 2.3125, mat='neon', name='PawToe')
        S.slab('WH', 0.125, 0.5625, f0, f1, 1.875, 2.3125, mat='neon', name='PawToe')
        S.slab('WH', 0.75, 1.1875, f0, f1, 1.5, 1.9375, mat='neon', name='PawToe')
    # the crown on the collar: a band, a row of points in front and behind, three gems
    S.slab('G1', -1.0, 1.0, -0.5625, 0.5625, 2.625, 3.0, name='Crown')
    for y0, y1 in ((-0.5625, -0.3125), (0.3125, 0.5625)):
        spike(S, 'G2', (0.8125, 3.0), (0, 1), 0.1875, 0.5, y0, y1, name='CrownPoint', sym=True)
        spike(S, 'G2', (0.40625, 3.0), (0, 1), 0.1875, 0.25, y0, y1, name='CrownPoint', sym=True)
        spike(S, 'G2', (0.0, 3.0), (0, 1), 0.1875, 0.25, y0, y1, name='CrownPoint')
    S.slab('RD', -0.125, 0.125, -0.625, -0.5, 2.6875, 2.9375, mat='neon', name='CrownGem')
    S.slab('BL', 0.5, 0.75, -0.625, -0.5, 2.6875, 2.9375, mat='neon', name='CrownGem')
    S.slab('GR', -0.75, -0.5, -0.625, -0.5, 2.6875, 2.9375, mat='neon', name='CrownGem')
    # the rainbow pole
    shaft(S, 'WH', 2.875, 5.5)
    bands(S, None, 3.4375, 5, keys=RAINBOW)
    top = d_grip(S, 'G1', 5.5, top='WH')
    # the crown on the handle: a band and three points, a gem on each
    S.slab('G1', -0.75, 0.75, -0.4375, 0.4375, top - 0.0625, top + 0.1875, name='TopCrown')
    for c, k in ((-0.5625, 'BL'), (0.0, 'RD'), (0.5625, 'GR')):
        h = 0.5 if c == 0 else 0.375
        spike(S, 'G2', (c, top + 0.1875), (0, 1), 0.1875, h, -0.1875, 0.1875, name='TopCrownPoint')
        S.slab(k, c - 0.0625, c + 0.0625, -0.5, -0.375, top, top + 0.125, mat='neon', name='TopCrownGem')
    # four lights that float round the handle
    for k, x, y, z in (('RD', 1.375, -0.3125, 4.375), ('BL', -1.375, 0.3125, 4.75), ('YE', 1.25, 0.375, 5.125), ('GR', -1.25, -0.375, 5.5)):
        S.box(k, (0.5, 0.5, 0.5), (x, y, z), mat='neon', float=True, name='OrbitLight')
    S.grip_z = 3.75
    return S


ALL = [wild_crown]
