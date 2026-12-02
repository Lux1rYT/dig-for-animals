"""Rare shovels (tiers 9 to 12): stronger shapes, two-colour blades, guards and fins. Still no glow."""
from anatomy import Y0, Y1, band, bands, bar, blade, d_grip, edge, inlay, plate, point, shaft, socket, spike, tooth
from kit import Shovel

E0, E1 = Y0 - 0.0625, Y1 + 0.0625


def field_spade():
    S = Shovel('FieldSpade', 'Field Spade', 'Rare', idea="an explorer's steel spade with brass trim, a brass compass on the collar and a pith helmet hung on the handle, straight out of the dig journal")
    S.tones('S', '#AEBBCB')
    S.tones('L', '#8B5A32')
    S.col(BR='#E3B23C', CF='#F7F1DD', ND='#E23B3B', OL='#8E9B58', KH='#E3D09A', KD='#C4AE74')
    S.tones('W', '#A8733F')
    with blade(S, 2.75):
        plate(S, 'S1', -1, 1, 0.75, 2.75)
        point(S, 'S1', 1, 0.75, 0.75)
        edge(S, 'S2', 1, 0.75)
        S.slab('BR', -1.0625, 1.0625, E0, E1, 2.625, 2.8125, name='BrassTrim')
    socket(S, 'S3', 2.625, 3.25, w=1.0)
    # the compass: a brass case, a pale face and a red needle
    S.slab('BR', -0.4375, 0.4375, -0.625, -0.375, 2.375, 3.25, name='Compass')
    S.slab('CF', -0.3125, 0.3125, -0.6875, -0.5625, 2.5, 3.125, name='CompassFace')
    S.box('ND', (0.125, 0.125, 0.5), (0.0, -0.6875, 2.8125), rot_deg=(0, 35, 0), name='Needle')
    shaft(S, 'W1', 3.125, 4.875)
    bands(S, 'OL', 3.5, 2)
    band(S, 'L1', 4.375)
    top = d_grip(S, 'L1', 4.875, top='BR')
    # the pith helmet: a brim, a dome, a leather band
    S.slab('KH', -0.875, 0.875, -0.5625, 0.5625, top - 0.0625, top + 0.0625, name='HelmetBrim')
    S.slab('KH', -0.5625, 0.5625, -0.4375, 0.4375, top + 0.0625, top + 0.4375, name='Helmet')
    S.slab('L1', -0.625, 0.625, -0.5, 0.5, top + 0.125, top + 0.25, name='HelmetBand')
    S.slab('KD', -0.375, 0.375, -0.3125, 0.3125, top + 0.4375, top + 0.5625, name='HelmetTop')
    S.grip_z = 3.75
    return S


def bumble_dipper():
    S = Shovel('BumbleDipper', 'Bumble Dipper', 'Rare', mascot='Bee', idea='a bee: yellow and black stripes down to a stinger, honey dripping from the collar, two little wings, antennae on the handle')
    S.tones('Y', '#FFD21F')
    S.col(K1='#2B2B33', K2='#4A4A55')
    S.tones('H', '#FFA91F')
    S.col(WG='#EAF6FF')
    with blade(S, 2.75):
        plate(S, 'Y1', -1, 1, 1.75, 2.75)
        plate(S, 'K1', -1, 1, 0.75, 1.75)
        point(S, 'Y1', 1, 0.75, 0.5)
        S.box('K1', (0.5, 0.5, 0.5), (0.0, 0.0, 0.3536), rot_deg=(0, 45, 0), name='Stinger')
        # honey running down from the collar, between and beside the studs
        S.slab('H1', -0.125, 0.125, Y0 - 0.125, Y0 + 0.125, 2.3125, 2.8125, name='Drip')
        S.slab('H1', 0.875, 1.125, Y0 - 0.125, Y0 + 0.125, 2.4375, 2.8125, name='Drip')
        S.slab('H1', -1.125, -0.875, Y0 - 0.125, Y0 + 0.125, 2.5625, 2.8125, name='Drip')
    S.slab('H1', -1.0625, 1.0625, -0.4375, 0.4375, 2.625, 2.875, name='Honey')
    S.slab('H3', -0.5, 0.5, -0.5, 0.5, 2.875, 3.25, name='Collar')
    S.box('WG', (1.0, 0.125, 0.5), (1.0625, 0.3125, 3.0), rot_deg=(0, -20, 0), name='Wing', sym=True)
    shaft(S, 'Y1', 3.125, 4.875)
    bands(S, 'K1', 3.375, 3, h=0.25, gap=0.25)
    top = d_grip(S, 'K1', 4.875, top='Y1')
    # antennae
    S.box('K1', (0.125, 0.125, 0.5), (0.5, 0.0, top + 0.1875), rot_deg=(0, 25, 0), name='Antenna', sym=True)
    S.slab('Y2', 0.5, 0.75, -0.125, 0.125, top + 0.3125, top + 0.5625, name='AntennaTip', sym=True)
    S.grip_z = 3.75
    return S


def flamingo():
    S = Shovel('Flamingo', 'Flamingo', 'Rare', mascot='Flamingo', idea='a flamingo: a pink wing of a blade with dark feather edges and a black tip, a long pink neck for a pole, and its head and hooked beak for the handle')
    S.tones('P', '#FF7FB0')
    S.col(DP='#F0508E', BK='#2B2B33', WH='#FFF4EA', EY='#22232B')
    with blade(S, 2.5):
        plate(S, 'P1', -1, 1, 1.5, 2.5)
        point(S, 'P2', 1, 1.5, 1.5)
        edge(S, 'DP', 1, 1.5, name='FeatherEdge')
        # a second row of feathers and the black flight feathers at the tip
        bar(S, 'DP', (0, 0.75), (0.5, 1.5), 0.125, Y0 - 0.0625, Y0 + 0.0625, name='Feather', sym=True)
        bar(S, 'BK', (0, 0), (0.4375, 0.65625), 0.1875, Y0 - 0.125, Y1 + 0.125, name='BlackTip', sym=True)
    socket(S, 'P3', 2.375, 2.875)
    shaft(S, 'P1', 2.75, 5.5)
    band(S, 'DP', 4.375)
    # the head, looking to the right, with its hooked beak
    S.slab('P1', -0.4375, 0.4375, -0.375, 0.375, 5.5, 6.25, name='Head')
    S.slab('WH', 0.4375, 0.9375, -0.25, 0.25, 5.625, 6.0, name='Beak')
    tooth(S, 'BK', (0.9375, 6.0), (0.375, 0), (0, -0.5), -0.25, 0.25, name='BeakTip')
    S.slab('EY', 0.0, 0.25, -0.4375, -0.3125, 5.875, 6.125, name='Eye')
    S.slab('EY', 0.0, 0.25, 0.3125, 0.4375, 5.875, 6.125, name='Eye')
    S.slab('P2', -0.3125, 0.0625, -0.125, 0.125, 6.25, 6.5, name='Crest')
    S.grip_z = 3.75
    return S


def shark_bite():
    S = Shovel('SharkBite', 'Shark Bite', 'Rare', mascot='Shark', idea='a shark nose-down: blue back, white jaw, a row of teeth for the cutting edge, fins on the sides, and its back fin cutting up out of the handle')
    S.tones('B', '#4F8FD0')
    S.col(WH='#F4F8FB', EY='#1B1F2A')
    S.tones('N', '#2D4F86')
    with blade(S, 2.5):
        S.slab('B1', -0.75, 0.75, Y0, Y1, 2.0, 2.5, name='Brow')
        tooth(S, 'B1', (0.75, 2.0), (0.25, 0), (0, 0.5), name='BrowCorner', sym=True)
        plate(S, 'B1', -1, 1, 1.0, 2.0)
        S.slab('WH', -1.0625, 1.0625, E0, E1, 0.5, 1.0, name='Jaw')
        for c in (-0.75, -0.25, 0.25, 0.75):
            spike(S, 'WH', (c, 0.5), (0, -1), 0.25, 0.5, E0, E1, name='Tooth')
        inlay(S, 'EY', 0.375, 0.625, 2.125, 2.375, name='Eye')
        inlay(S, 'EY', -0.625, -0.375, 2.125, 2.375, name='Eye')
        tooth(S, 'B3', (1.0, 2.0), (0.625, 0), (0, -0.75), name='SideFin', sym=True)
    socket(S, 'N1', 2.375, 3.0)
    shaft(S, 'N1', 2.875, 4.875)
    bands(S, 'B2', 3.5625, 2)
    top = d_grip(S, 'N1', 4.875, top='B2')
    # the back fin
    tooth(S, 'B1', (-0.375, top - 0.0625), (0, 0.9375), (0.875, 0), -0.125, 0.125, name='BackFin')
    S.grip_z = 3.75
    return S


ALL = [field_spade, bumble_dipper, flamingo, shark_bite]
