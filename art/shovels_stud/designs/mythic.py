"""Mythic shovels (tiers 21 to 23): creatures of legend. Tentacles, storm wings, a dragon; strong glow and floating
pieces."""
from anatomy import Y0, Y1, bands, bar, blade, d_grip, edge, plate, point, shaft, spike
from kit import Shovel

E0, E1 = Y0 - 0.0625, Y1 + 0.0625


def krakens_grasp():
    S = Shovel('KrakensGrasp', "Kraken's Grasp", 'Mythic', mascot='Kraken', idea='a deep-sea blade with two purple tentacles clamped on its shoulders, a glowing-eyed head on the collar, a tentacle wound up the pole and two more curling off the handle')
    S.tones('T', '#17A39B')
    S.tones('P', '#8A55E0')
    S.col(SU='#FF9BD6', EY='#FFE94A')
    f0, f1 = Y0 - 0.3125, Y0 + 0.0625          # tentacles lie on the blade's front, sunk a hair into it
    g0, g1 = Y0 - 0.375, Y0 + 0.03125          # the lighter end pieces, at a depth of their own
    with blade(S, 2.75):
        plate(S, 'T1', -1.5, 1.5, 0.75, 2.75)
        point(S, 'T1', 1.5, 0.75, 0.75)
        edge(S, 'T2', 1.5, 0.75)
        bar(S, 'P1', (0.75, 2.875), (1.6875, 2.375), 0.5, f0, f1, name='Tentacle', sym=True)
        bar(S, 'P1', (1.6875, 2.375), (1.875, 1.5), 0.4375, f0, f1, name='Tentacle', sym=True)
        bar(S, 'P2', (1.875, 1.5), (2.3125, 1.1875), 0.3125, g0, g1, name='TentacleTip', sym=True)
        for (x, z) in ((1.8125, 2.125), (1.875, 1.75)):
            S.slab('SU', x - 0.0625, x + 0.0625, f0 - 0.0625, f0 + 0.0625, z - 0.0625, z + 0.0625, name='Sucker', sym=True)
    # the head on the collar
    S.slab('P1', -0.75, 0.75, -0.5625, 0.5625, 2.625, 3.25, name='Head')
    S.slab('EY', 0.25, 0.5, -0.625, -0.5, 2.875, 3.125, mat='neon', name='Eye', sym=True)
    shaft(S, 'P3', 3.125, 5.5)
    bands(S, 'SU', 3.5625, 2)
    # a tentacle winding up the pole, above the hand
    for i, z in enumerate((4.5625, 4.9375, 5.3125)):
        S.box('P1', (0.875, 0.875, 0.25), (0.0, 0.0, z), rot_deg=(0, 22 if i % 2 == 0 else -22, 0), name='Coil')
    top = d_grip(S, 'P1', 5.5, top='SU')
    # two tentacle tips curling up and out from the handle
    bar(S, 'P1', (0.75, top - 0.0625), (0.875, top + 0.4375), 0.25, -0.125, 0.125, name='Curl', sym=True)
    bar(S, 'P2', (0.875, top + 0.375), (1.3125, top + 0.5625), 0.25, -0.1875, 0.1875, name='CurlTip', sym=True)
    S.slab('SU', 0.6875, 0.8125, -0.25, -0.125, top + 0.125, top + 0.25, name='Sucker', sym=True)
    S.grip_z = 3.75
    return S


def thunderbird():
    S = Shovel('Thunderbird', 'Thunderbird', 'Mythic', mascot='Thunderbird', idea='a storm bird diving: a long blue point edged in lightning, wings swept down behind it with glowing tips, a cloud for a collar, another cloud and a bolt on the handle, two bolts in the air')
    S.tones('N', '#2A3A9C')
    S.col(EL='#FFE83D', YL='#FFD21F', WH='#F4F7FF', CL='#C9D4EE')
    with blade(S, 2.75):
        plate(S, 'N1', -1.5, 1.5, 1.75, 2.75)
        point(S, 'N1', 1.5, 1.75, 1.75)
        edge(S, 'EL', 1.5, 1.75, name='BoltEdge', mat='neon')
        # a bolt down the point
        f0, f1 = Y0 - 0.125, Y0 + 0.0625
        bar(S, 'EL', (0.3125, 1.6875), (-0.1875, 1.1875), 0.25, f0, f1, mat='neon', name='Bolt')
        bar(S, 'EL', (-0.25, 1.125), (0.25, 1.0), 0.1875, f0, f1, mat='neon', name='Bolt')
        bar(S, 'EL', (0.1875, 0.9375), (-0.0625, 0.4375), 0.1875, f0, f1, mat='neon', name='Bolt')
        # the wings, swept down behind the blade, each feather at its own depth and ending in a glowing point
        feathers = (((0.875, 2.875), (2.625, 2.0), 0.25), ((0.875, 2.75), (2.375, 1.25), 0.3125), ((0.875, 2.625), (1.9375, 0.625), 0.375))
        for a, b, y in feathers:
            bar(S, 'N1', a, b, 0.4375, y, y + 0.25, name='Feather', sym=True)
            spike(S, 'EL', b, (b[0] - a[0], b[1] - a[1]), 0.25, 0.5, y - 0.03125, y + 0.28125, mat='neon', name='FeatherTip', sym=True)
    # the cloud
    S.slab('WH', -0.75, 0.75, -0.5, 0.5, 2.625, 3.125, name='Cloud')
    S.slab('CL', 0.5, 1.125, -0.4375, 0.4375, 2.75, 3.25, name='Cloud', sym=True)
    S.slab('WH', -0.375, 0.375, -0.5625, 0.5625, 3.0, 3.25, name='Cloud')
    shaft(S, 'N1', 3.125, 5.5)
    bands(S, 'YL', 3.5625, 2)
    top = d_grip(S, 'N3', 5.5, top='YL')
    # a small cloud on the handle with a bolt jumping out of it
    S.slab('WH', -0.5625, 0.5625, -0.375, 0.375, top - 0.0625, top + 0.3125, name='TopCloud')
    S.slab('CL', 0.375, 0.875, -0.25, 0.25, top, top + 0.25, name='TopCloud', sym=True)
    spike(S, 'EL', (0.0, top + 0.3125), (0.2, 1), 0.125, 0.4375, -0.0625, 0.0625, mat='neon', name='TopBolt')
    # two bolts that float beside the handle
    for sx in (1, -1):
        S.box('EL', (0.25, 0.125, 0.5), (sx * 1.25, 0.0, 5.0), rot_deg=(0, sx * 25, 0), mat='neon', float=True, name='FloatBolt')
        S.box('EL', (0.25, 0.125, 0.5), (sx * 1.25, 0.0, 4.625), rot_deg=(0, sx * -25, 0), mat='neon', float=True, name='FloatBolt')
    S.grip_z = 3.75
    return S


def dragons_hoard():
    S = Shovel('DragonsHoard', "Dragon's Hoard", 'Mythic', mascot='Dragon', idea='an emerald blade edged in gold; a horned dragon head with glowing eyes rests its snout down the blade, wings spread wide, horn spines on the handle, its coins floating round it')
    S.tones('E', '#1FAE6B')
    S.col(ED='#0F7A4B', HN='#F5EBD7', EY='#FF9A1F', MB='#9BEFB2', TE='#FFFFFF')
    S.tones('G', '#FFC83D')
    s0, s1 = Y0 - 0.375, Y0 + 0.0625           # the snout lies down the top of the blade
    with blade(S, 2.75):
        plate(S, 'E1', -1.5, 1.5, 0.75, 2.75)
        point(S, 'E1', 1.5, 0.75, 0.75)
        edge(S, 'G1', 1.5, 0.75)
        S.slab('E2', -0.4375, 0.4375, s0, s1, 1.875, 2.8125, name='Snout')
        S.slab('G2', 0.125, 0.375, s0 - 0.0625, s0 + 0.0625, 2.0, 2.125, name='Nostril', sym=True)
        spike(S, 'TE', (0.3125, 1.875), (0, -1), 0.125, 0.3125, s0, s0 + 0.25, name='Fang', sym=True)
    # the head: a pale block over the collar, a dark brow, glowing eyes
    S.slab('E2', -0.6875, 0.6875, -0.5, 0.5, 2.625, 3.25, name='Head')
    S.slab('ED', -0.75, 0.75, -0.625, -0.5, 3.0, 3.25, name='Brow')
    S.slab('EY', 0.1875, 0.5625, -0.5625, -0.4375, 2.75, 3.0, mat='neon', name='Eye', sym=True)
    bar(S, 'HN', (0.5625, 3.125), (1.1875, 3.8125), 0.25, 0.0625, 0.3125, name='Horn', sym=True)
    spike(S, 'HN', (1.1875, 3.8125), (0.5, 0.55), 0.125, 0.5, 0.1875, 0.3125, name='HornTip', sym=True)
    # the wings: a dark arm and two pale panels of membrane a side, a claw at the tip. Each piece has its own depth.
    bar(S, 'ED', (0.5625, 2.9375), (2.5, 4.5), 0.25, 0.125, 0.4375, name='WingArm', sym=True)
    bar(S, 'MB', (0.9375, 2.8125), (2.4375, 4.0), 0.5, 0.1875, 0.3125, name='Membrane', sym=True)
    bar(S, 'MB', (1.375, 2.75), (2.375, 3.5), 0.4375, 0.25, 0.375, name='Membrane', sym=True)
    spike(S, 'HN', (2.5, 4.5), (0.3, 1), 0.125, 0.4375, 0.21875, 0.40625, name='WingClaw', sym=True)
    # the hoard: three coins that float round the handle
    S.box('G2', (0.5, 0.125, 0.5), (1.375, -0.25, 5.0), float=True, name='Coin')
    S.box('G2', (0.5, 0.125, 0.5), (-1.4375, 0.25, 5.5), float=True, name='Coin')
    S.box('G2', (0.4375, 0.125, 0.4375), (1.1875, 0.3125, 6.0), rot_deg=(0, 15, 0), float=True, name='Coin')
    shaft(S, 'ED', 3.125, 5.625)
    bands(S, 'G1', 3.5625, 2)
    top = d_grip(S, 'E1', 5.625, top='G1')
    for c in (-0.5625, 0.0, 0.5625):
        spike(S, 'HN', (c, top), (0, 1), 0.1875, 0.5 if c == 0 else 0.375, -0.1875, 0.1875, name='Spine')
    S.grip_z = 3.75
    return S


ALL = [krakens_grasp, thunderbird, dragons_hoard]
