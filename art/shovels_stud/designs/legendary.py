"""Legendary shovels (tiers 17 to 20): big beasts. Tusks, horns, wings, a living chest; glow cores and the first
floating pieces."""
from anatomy import Y0, Y1, band, bands, bar, blade, d_grip, edge, plate, point, shaft, spike, t_grip, tooth
from kit import Shovel

E0, E1 = Y0 - 0.0625, Y1 + 0.0625


def mammoth_tusk():
    S = Shovel('MammothTusk', 'Mammoth Tusk', 'Legendary', mascot='Mammoth', idea='a mammoth: a broad square slate blade with its trunk hanging down the middle, a shaggy fur collar with two big ears, curving ivory tusks at the sides and more tusk on the handle')
    S.tones('S', '#6283A8')
    S.col(LP='#CFDBEA', I1='#FFF6DF', I3='#E6D9B8')
    S.tones('F', '#7A4B2E')
    S.tones('W', '#5C3A24')
    with blade(S, 2.75):
        plate(S, 'S1', -1.5, 1.5, 0.75, 2.75)
        S.slab('S1', -1.5, 1.5, Y0, Y1, 0.25, 0.75, name='Edge')
        S.slab('LP', -1.5625, 1.5625, E0, E1, 0, 0.25, name='Lip')
        # the trunk hangs down the middle of the blade and curls forward at its end
        S.slab('F1', -0.3125, 0.3125, Y0 - 0.375, Y0 + 0.0625, 1.625, 2.8125, name='Trunk')
        S.slab('F2', -0.25, 0.25, Y0 - 0.6875, Y0 - 0.3125, 1.5625, 1.8125, name='TrunkTip')
    # the fur collar, its fringe and the ears
    S.slab('F1', -0.875, 0.875, -0.5, 0.5, 2.625, 3.25, name='Fur')
    for c in (-0.625, 0.625):
        spike(S, 'F3', (c, 2.625), (0, -1), 0.25, 0.375, -0.5, -0.25, name='Fringe')
    S.slab('F1', 0.875, 1.5, 0.0, 0.25, 2.75, 3.5, name='MammothEar', sym=True)
    S.slab('F2', 0.9375, 1.4375, -0.0625, 0.0625, 2.8125, 3.4375, name='EarInside', sym=True)
    # the tusks: out from the collar, down the blade's edges, tips turning in (their own depth, so no face is shared)
    bar(S, 'I1', (0.75, 2.9375), (1.6875, 2.5), 0.375, -0.4375, -0.0625, name='Tusk', sym=True)
    bar(S, 'I1', (1.6875, 2.5), (1.8125, 1.5625), 0.375, -0.4375, -0.0625, name='Tusk', sym=True)
    spike(S, 'I3', (1.8125, 1.625), (-0.35, -1), 0.1875, 0.75, -0.375, -0.125, name='TuskTip', sym=True)
    shaft(S, 'W1', 3.125, 6.25)
    bands(S, 'F3', 3.5625, 2)
    band(S, 'F3', 5.75)
    top = t_grip(S, 'I1', 6.25, w=2.0, caps='F1')
    spike(S, 'I3', (0.75, top), (0.3, 1), 0.1875, 0.5, -0.1875, 0.1875, name='HandleTusk', sym=True)
    S.grip_z = 3.75
    return S


def frost_fang():
    S = Shovel('FrostFang', 'Frost Fang', 'Legendary', mascot='Yeti', idea='a yeti: a blade of ice with icicle fangs and a glowing snowflake, a blue face in white fur with ice growing off its shoulders, ice horns on a furry handle and shards of ice floating round it')
    S.tones('I', '#A6E9FF')
    S.col(DP='#4FB8F0', WH='#FFFFFF', GL='#7FF2FF', NV='#2B4C7E')
    f0, f1 = Y0 - 0.125, Y0 + 0.0625
    with blade(S, 2.75):
        plate(S, 'I1', -1, 1, 0.75, 2.75, studs='back')
        spike(S, 'DP', (0, 0.75), (0, -1), 0.4375, 0.75, name='Icicle', mat='glass')
        spike(S, 'DP', (0.6875, 0.75), (0, -1), 0.3125, 0.625, name='Icicle', sym=True, mat='glass')
        S.slab('WH', -1.0625, 1.0625, E0, E1, 2.5625, 2.8125, name='Snow')
        S.slab('WH', -0.875, -0.5, E0, E1, 2.3125, 2.5625, name='Snow')
        S.slab('WH', 0.25, 0.75, E0, E1, 2.4375, 2.5625, name='Snow')
        # the snowflake: three bars through one point
        bar(S, 'GL', (0, 1.0), (0, 2.125), 0.1875, f0, f1, mat='neon', name='Snowflake')
        bar(S, 'GL', (-0.5, 1.25), (0.5, 1.875), 0.1875, f0, f1, mat='neon', name='Snowflake')
        bar(S, 'GL', (-0.5, 1.875), (0.5, 1.25), 0.1875, f0, f1, mat='neon', name='Snowflake')
    S.slab('WH', -0.625, 0.625, -0.5, 0.5, 2.625, 3.25, name='Fur')
    # the yeti's blue face on the fur, and ice growing off its shoulders
    S.slab('DP', -0.375, 0.375, -0.5625, -0.4375, 2.75, 3.125, name='YetiFace')
    S.slab('NV', 0.125, 0.25, -0.625, -0.5, 2.9375, 3.0625, name='YetiEye', sym=True)
    S.slab('WH', 0.0625, 0.1875, -0.625, -0.5, 2.6875, 2.8125, name='YetiFang', sym=True)
    spike(S, 'DP', (0.625, 3.0), (1, 0.7), 0.1875, 0.75, -0.1875, 0.1875, name='IceSpike', sym=True, mat='glass')
    spike(S, 'DP', (0.625, 2.8125), (1, -0.15), 0.1875, 0.5, -0.125, 0.125, name='IceSpike', sym=True, mat='glass')
    shaft(S, 'NV', 3.125, 6.0)
    bands(S, 'WH', 3.5625, 2)
    top = t_grip(S, 'WH', 6.0, w=2.0, d=0.875)
    spike(S, 'DP', (0.75, top), (0.45, 1), 0.1875, 0.75, -0.1875, 0.1875, name='Horn', sym=True)
    # shards of ice that float round the handle
    S.box('DP', (0.25, 0.25, 0.5), (1.25, 0.25, 4.625), rot_deg=(0, 20, 0), mat='glass', float=True, name='IceShard')
    S.box('DP', (0.25, 0.25, 0.5), (-1.3125, -0.25, 5.125), rot_deg=(0, -20, 0), mat='glass', float=True, name='IceShard')
    S.box('DP', (0.25, 0.25, 0.375), (1.125, 0.3125, 5.625), rot_deg=(0, 30, 0), mat='glass', float=True, name='IceShard')
    S.grip_z = 3.75
    return S


def treasure_chomper():
    S = Shovel('TreasureChomper', 'Treasure Chomper', 'Legendary', mascot='Mimic', idea='a treasure chest that bites: teeth, a tongue and glowing eyes, on a gold blade; its handle is the key, with a ruby on top, and coins float round it')
    S.tones('W', '#9A5B2E')
    S.tones('G', '#FFC83D')
    S.col(TE='#FFFFFF', TG='#F0486A', EY='#FFE94A', DK='#2E1B10', WD='#6E3F1F', IR='#5E6878', IL='#8793A6', RB='#F0283F')
    with blade(S, 2.0):
        plate(S, 'G1', -1, 1, 1.0, 2.0)
        point(S, 'G1', 1, 1.0, 1.0)
        edge(S, 'G2', 1, 1)
    # the chest
    S.slab('W1', -0.875, 0.875, -0.5625, 0.5625, 1.875, 2.5, name='Chest')
    S.slab('DK', -0.8125, 0.8125, -0.5, 0.5, 2.5, 2.75, name='Mouth')
    S.slab('W1', -0.875, 0.875, -0.5625, 0.5625, 2.75, 3.125, name='Lid')
    S.slab('W2', -0.6875, 0.6875, -0.4375, 0.4375, 3.125, 3.25, name='LidTop')
    S.slab('G1', 0.5, 0.75, -0.625, 0.625, 1.8125, 2.5625, name='Strap', sym=True)
    S.slab('G1', 0.5, 0.75, -0.625, 0.625, 2.6875, 3.1875, name='Strap', sym=True)
    for c in (-0.375, -0.125, 0.125, 0.375):
        spike(S, 'TE', (c, 2.8125), (0, -1), 0.125, 0.25, -0.53125, -0.40625, name='Tooth')
    S.slab('TG', -0.1875, 0.1875, -0.6875, -0.5625, 2.0625, 2.5625, name='Tongue')
    S.slab('EY', 0.125, 0.5, -0.625, -0.5, 2.875, 3.0, mat='neon', name='Eye', sym=True)
    # coins that float round the chest
    S.box('G2', (0.5, 0.125, 0.5), (1.5, -0.25, 2.875), float=True, name='Coin')
    S.box('G2', (0.5, 0.125, 0.5), (-1.4375, 0.25, 3.5), float=True, name='Coin')
    S.box('G2', (0.4375, 0.125, 0.4375), (1.25, 0.3125, 4.25), rot_deg=(0, 15, 0), float=True, name='Coin')
    shaft(S, 'WD', 3.0, 5.375)
    bands(S, 'G1', 3.5625, 2)
    # the key: an iron bow with a ruby on top
    top = d_grip(S, 'IR', 5.375, top='IL')
    S.box('RB', (0.5, 0.375, 0.5), (0.0, 0.0, top + 0.25), rot_deg=(0, 45, 0), mat='neon', name='Ruby')
    S.grip_z = 3.75
    return S


def griffin_wing():
    S = Shovel('GriffinWing', 'Griffin Wing', 'Legendary', mascot='Griffin', idea='a white blade with a golden beak for a point, two great feathered wings on gold shoulders, and a crest of feathers on the handle')
    S.col(WH='#FFFFFF', WS='#DCE6F2', SK='#5BB8FF', SG='#9EDBFF', BK='#FFB52E', BD='#E08A12')
    S.tones('G', '#FFC83D')
    with blade(S, 2.75):
        plate(S, 'WH', -1, 1, 0.75, 2.75)
        point(S, 'BK', 1, 0.75, 0.75, name='Beak')
        edge(S, 'BD', 1, 0.75)
    S.slab('G1', -0.5, 0.5, -0.4375, 0.4375, 2.625, 3.25, name='Collar')
    S.box('SG', (0.375, 0.125, 0.375), (0.0, -0.5, 2.9375), rot_deg=(0, 45, 0), mat='neon', name='Gem')
    S.slab('G1', 0.5, 1.125, -0.1875, 0.4375, 2.6875, 3.1875, name='Shoulder', sym=True)
    # the wings: three feathers a side, longest on top, each with a sky-blue tip. Every feather has its own depth
    # so no two of them share a face.
    feathers = (((0.5, 3.0), (2.375, 4.125), 'WH', 0.0), ((0.5, 2.875), (2.125, 3.375), 'WS', 0.0625), ((0.5, 2.75), (1.75, 2.625), 'WH', 0.125))
    for a, b, key, y in feathers:
        bar(S, key, a, b, 0.5, y, y + 0.25, name='Feather', sym=True)
        dx, dz = b[0] - a[0], b[1] - a[1]
        n = (dx * dx + dz * dz) ** 0.5
        tip = (b[0] + dx / n * 0.375, b[1] + dz / n * 0.375)
        bar(S, 'SK', b, tip, 0.625, y - 0.03125, y + 0.28125, name='FeatherTip', sym=True)
    shaft(S, 'WS', 3.125, 5.375)
    bands(S, 'G1', 3.5625, 2)
    top = d_grip(S, 'G1', 5.375, top='G2')
    # the crest
    spike(S, 'WH', (0.0, top), (0, 1), 0.1875, 0.75, -0.125, 0.125, name='Crest')
    spike(S, 'SK', (0.5, top), (0.35, 1), 0.1875, 0.5, -0.125, 0.125, name='Crest', sym=True)
    S.grip_z = 3.75
    return S


ALL = [mammoth_tusk, frost_fang, treasure_chomper, griffin_wing]
