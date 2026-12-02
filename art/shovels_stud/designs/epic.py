"""Epic shovels (tiers 13 to 16): treasures. Faces and big guards, gold, and the first small glow accents."""
from anatomy import Y0, Y1, band, bands, bar, blade, d_grip, edge, inlay, plate, point, shaft, socket, spike, t_grip, tooth
from kit import Shovel

E0, E1 = Y0 - 0.0625, Y1 + 0.0625


def panda_bamboo():
    S = Shovel('PandaBamboo', 'Panda Bamboo', 'Epic', mascot='Panda', idea='a panda face on the blade, ears and all, on a pole of green bamboo')
    S.col(WH='#FAFAF5', BK='#2A2A30', PK='#FF9DB5', GT='#FFFFFF', CU='#E4F0B0')
    S.tones('G', '#7CC242')
    S.col(GD='#4E9A2E')
    with blade(S, 2.5):
        plate(S, 'WH', -1, 1, 0.5, 2.5, studs='back')
        S.slab('WH', -0.5, 0.5, Y0, Y1, 0, 0.5, name='Edge')
        tooth(S, 'WH', (0.5, 0.5), (0.5, 0), (0, -0.5), name='Corner', sym=True)
        S.slab('BK', 0.625, 1.125, E0, E1, 2.375, 2.875, name='Ear', sym=True)
        S.box('BK', (0.5, 0.125, 0.625), (0.5, Y0, 1.75), rot_deg=(0, -18, 0), name='EyePatch', sym=True)
        S.slab('GT', 0.375, 0.5, Y0 - 0.125, Y0, 1.75, 1.875, name='EyeGlint', sym=True)
        S.slab('BK', -0.1875, 0.1875, E0, Y0 + 0.0625, 1.0625, 1.3125, name='Nose')
        S.slab('PK', 0.625, 0.875, E0, Y0 + 0.0625, 0.875, 1.125, name='Cheek', sym=True)
    socket(S, 'GD', 2.375, 2.75)
    shaft(S, 'G1', 2.625, 6.0)
    for z in (3.125, 3.875, 4.625, 5.375):
        band(S, 'GD', z, h=0.125)
    S.box('G2', (0.5, 0.125, 0.25), (0.5625, 0.0, 4.875), rot_deg=(0, -35, 0), name='BambooLeaf')
    S.box('G2', (0.4375, 0.125, 0.25), (-0.5, 0.0, 5.5625), rot_deg=(0, 35, 0), name='BambooLeaf')
    top = t_grip(S, 'G1', 6.0, caps='CU')
    # a small panda looks over the handle
    S.slab('WH', -0.375, 0.375, -0.3125, 0.3125, top - 0.0625, top + 0.5625, name='PandaHead')
    S.slab('BK', 0.25, 0.5, -0.125, 0.125, top + 0.4375, top + 0.6875, name='PandaEar', sym=True)
    S.slab('BK', 0.0625, 0.3125, -0.375, -0.25, top + 0.1875, top + 0.4375, name='PandaEye', sym=True)
    S.slab('BK', -0.0625, 0.0625, -0.375, -0.25, top + 0.0625, top + 0.1875, name='PandaNose')
    S.grip_z = 3.75
    return S


def stag_antler():
    S = Shovel('StagAntler', 'Stag Antler', 'Epic', mascot='Stag', idea='a green leaf of a blade, a furry collar with two ears, and a pair of branching antlers with softly glowing tips rising from the handle')
    S.tones('G', '#2F9A62')
    S.col(VN='#A6EBA8', MT='#9DFFD0')
    S.tones('A', '#EAD3A8')
    S.tones('F', '#7A4E2C')
    S.tones('W', '#6B4226')
    with blade(S, 2.75):
        plate(S, 'G1', -1, 1, 1.0, 2.0)
        point(S, 'G1', 1, 1.0, 1.0)
        S.slab('G1', -0.375, 0.375, Y0, Y1, 2.0, 2.75, name='Blade')
        tooth(S, 'G1', (0.375, 2.0), (0.625, 0), (0, 0.75), name='Shoulder', sym=True)
        inlay(S, 'VN', -0.0625, 0.0625, 0.25, 2.625, name='Vein')
        bar(S, 'VN', (0.0625, 0.4375), (0.4375, 0.8125), 0.125, Y0 - 0.0625, Y0 + 0.0625, name='Vein', sym=True)
    S.slab('F1', -0.5625, 0.5625, -0.5, 0.5, 2.625, 3.125, name='Collar')
    S.box('F2', (0.3125, 0.125, 0.5), (0.8125, 0.0, 3.0), rot_deg=(0, 55, 0), name='Ear', sym=True)
    shaft(S, 'W1', 3.0, 4.75)
    bands(S, 'F3', 3.5625, 2)
    top = d_grip(S, 'F1', 4.75, top='G1')
    # antlers: a beam and two tines a side, each ending in a small glowing tip
    z = top - 0.0625
    bar(S, 'A1', (0.5, z), (1.125, z + 1.125), 0.25, -0.125, 0.125, name='Antler', sym=True)
    bar(S, 'A1', (0.8125, z + 0.5625), (0.5625, z + 1.1875), 0.25, -0.125, 0.125, name='Tine', sym=True)
    bar(S, 'A1', (0.9375, z + 0.75), (1.5625, z + 1.0), 0.25, -0.125, 0.125, name='Tine', sym=True)
    for (x, dz) in ((1.1875, 1.25), (0.5, 1.3125), (1.6875, 1.0625)):
        S.slab('MT', x - 0.125, x + 0.125, -0.1875, 0.1875, z + dz - 0.125, z + dz + 0.125, mat='neon', name='AntlerTip', sym=True)
    S.grip_z = 3.75
    return S


def lions_mane():
    S = Shovel('LionsMane', "Lion's Mane", 'Epic', mascot='Lion', idea='a big golden blade under a fiery mane with a red gem at its heart; two round ears and a tail tuft on the handle')
    S.tones('G', '#FFC83D')
    S.tones('M', '#E2701E')
    S.col(MD='#B5501A', RD='#F0283F', TN='#E9B455')
    S.tones('W', '#7A4E2C')
    with blade(S, 2.75):
        plate(S, 'G1', -1.5, 1.5, 0.75, 2.75)
        point(S, 'G1', 1.5, 0.75, 0.75)
        edge(S, 'G2', 1.5, 0.75)
    # the mane: a block with spikes fanning out to the sides
    S.slab('M1', -0.75, 0.75, -0.5, 0.5, 2.625, 3.25, name='Mane')
    spike(S, 'M1', (0.75, 2.9375), (1, 0), 0.3125, 0.875, -0.25, 0.25, name='ManeSpike', sym=True)
    spike(S, 'MD', (0.75, 3.125), (1, 1), 0.3125, 0.6875, -0.375, 0.125, name='ManeSpike', sym=True)
    spike(S, 'MD', (0.6875, 2.6875), (1, -1), 0.3125, 0.6875, -0.46875, -0.28125, name='ManeSpike', sym=True)
    S.box('RD', (0.375, 0.125, 0.375), (0.0, -0.5625, 2.9375), rot_deg=(0, 45, 0), mat='neon', name='Gem')
    shaft(S, 'W1', 3.125, 5.0)
    bands(S, 'G1', 3.5625, 2)
    top = d_grip(S, 'W3', 5.0, top='M1')
    # ears and the tail's tuft
    S.slab('TN', 0.5, 0.875, -0.1875, 0.1875, top - 0.0625, top + 0.3125, name='LionEar', sym=True)
    S.slab('TN', -0.125, 0.125, -0.125, 0.125, top - 0.0625, top + 0.4375, name='Tail')
    S.box('MD', (0.5, 0.5, 0.5), (0.0, 0.0, top + 0.6875), rot_deg=(0, 45, 0), name='TailTuft')
    S.grip_z = 3.75
    return S


def unicorn_horn():
    S = Shovel('UnicornHorn', 'Unicorn Horn', 'Epic', mascot='Unicorn', idea='a white blade rimmed in lilac with a long golden horn down its middle that pokes out past the tip and glows; two ears and a rainbow mane stand on the handle')
    S.col(WH='#FFFFFF', WS='#E4E6F2', PK='#FF9AD5', YL='#FFE680', MN='#8FF0C8', SK='#8ECBFF', LI='#C8A6FF', GN='#FFF0A8')
    S.tones('G', '#FFD45A')
    h0, h1 = Y0 - 0.25, Y0 + 0.0625            # the horn lies on the blade's front
    with blade(S, 2.75):
        plate(S, 'WH', -1, 1, 0.75, 2.75, studs='back')
        S.slab('WH', -0.5, 0.5, Y0, Y1, 0.375, 0.75, name='Edge')
        tooth(S, 'WH', (0.5, 0.75), (0.5, 0), (0, -0.375), name='Corner', sym=True)
        S.slab('LI', 1.0, 1.125, E0, E1, 0.75, 2.75, name='Rim', sym=True)
        spike(S, 'G1', (0, 2.625), (0, -1), 0.375, 2.625, h0, h1, name='Horn')
        for z, w in ((2.0, 0.3125), (1.375, 0.25), (0.8125, 0.1875)):
            bar(S, 'G3', (-w, z - 0.0625), (w, z + 0.0625), 0.125, h0 - 0.0625, h0 + 0.0625, name='HornBand')
        S.box('GN', (0.25, 0.4375, 0.25), (0.0, (h0 + h1) / 2, 0.1768), rot_deg=(0, 45, 0), mat='neon', name='HornTip')
    socket(S, 'WS', 2.5, 3.125)
    S.slab('G1', -0.5, 0.5, -0.4375, 0.4375, 2.75, 3.0, name='Collar')
    shaft(S, 'WS', 3.0, 5.0)
    bands(S, 'G1', 3.5625, 2)
    top = d_grip(S, 'WH', 5.0, top='G1')
    # the mane: a crest of five pastel blocks across the handle, tallest in the middle, and an ear at each end
    for i, (k, c, h) in enumerate((('PK', -0.5, 0.375), ('YL', -0.25, 0.5), ('MN', 0.0, 0.625), ('SK', 0.25, 0.5), ('LI', 0.5, 0.375))):
        d = 0.1875 if i % 2 == 0 else 0.25
        S.slab(k, c - 0.125, c + 0.125, -d, d, top - 0.0625, top - 0.0625 + h, name='ManeLock')
    spike(S, 'WH', (0.8125, top), (0.2, 1), 0.125, 0.4375, -0.125, 0.125, name='Ear', sym=True)
    S.grip_z = 3.75
    return S


ALL = [panda_bamboo, stag_antler, lions_mane, unicorn_horn]
