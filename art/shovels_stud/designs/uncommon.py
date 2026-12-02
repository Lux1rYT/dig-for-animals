"""Uncommon shovels (tiers 5 to 8): proper tools with a critter touch. First collars and faces, still no glow.
Each has its animal sitting on the handle, because the top is what the player's own camera sees."""
from anatomy import Y0, Y1, band, bands, bar, blade, d_grip, plate, shaft, socket, spike, t_grip, tooth
from kit import Shovel

E0, E1 = Y0 - 0.0625, Y1 + 0.0625


def duck_bill():
    S = Shovel('DuckBill', 'Duck Bill', 'Uncommon', mascot='Duck', idea='the blade is a big orange bill under a white duck head with a green neck ring; a yellow duckling rides on the handle')
    S.tones('O', '#FFA51F')
    S.col(WH='#FFFFFF', WS='#DDE3EA', EY='#22232B', GN='#2FA35B', YE='#FFE04A', YD='#F5C92A')
    S.tones('W', '#C99355')
    with blade(S, 2.5):
        plate(S, 'O1', -1, 1, 0.5, 2.5)
        # the bill flares at its tip and ends in a darker nail
        S.slab('O2', -1.375, 1.375, E0, E1, 0.25, 0.625, name='Flare')
        S.slab('O3', -1.0, 1.0, E0, E1, 0, 0.25, name='Nail')
        tooth(S, 'O2', (1.0, 0.25), (0.375, 0), (0, -0.25), E0, E1, name='FlareCorner', sym=True)
    # the head: white block, two eyes, a green neck ring
    S.slab('WH', -0.625, 0.625, -0.5, 0.5, 2.375, 3.0, name='Head')
    S.slab('EY', 0.25, 0.5, -0.5625, -0.4375, 2.625, 2.875, name='Eye', sym=True)
    S.slab('GN', -0.4375, 0.4375, -0.4375, 0.4375, 3.0, 3.25, name='NeckRing')
    shaft(S, 'W1', 2.875, 4.75)
    band(S, 'WS', 3.625)
    top = d_grip(S, 'WH', 4.75, top='YD')
    # the duckling
    S.slab('YE', -0.4375, 0.3125, -0.25, 0.25, top - 0.0625, top + 0.3125, name='Duckling')
    S.slab('YE', 0.25, 0.625, -0.1875, 0.1875, top + 0.25, top + 0.625, name='DucklingHead')
    S.slab('O1', 0.625, 0.875, -0.125, 0.125, top + 0.3125, top + 0.4375, name='DucklingBeak')
    S.slab('EY', 0.375, 0.5, -0.25, -0.125, top + 0.4375, top + 0.5625, name='DucklingEye')
    tooth(S, 'YD', (-0.4375, top + 0.3125), (0, 0.25), (0.25, 0), -0.1875, 0.1875, name='DucklingTail')
    S.grip_z = 3.75
    return S


def mole_claw():
    S = Shovel('MoleClaw', 'Mole Claw', 'Uncommon', mascot='Mole', idea="a mole's paw for a blade, three big claws along its edge, and the mole itself peeking over the handle")
    S.tones('M', '#8A6F63')
    S.tones('K', '#F6E9CB')
    S.col(PK='#FF8FA8', EY='#22232B')
    S.tones('W', '#C99355')
    with blade(S, 2.625):
        plate(S, 'M1', -1, 1, 0.625, 2.625)
        S.slab('K1', -1.0625, 1.0625, E0, E1, 0.5, 0.875, name='ClawBed')
        for c in (-0.6875, 0.0, 0.6875):
            spike(S, 'K3', (c, 0.5625), (0, -1), 0.3125, 0.5625, E0 - 0.03125, E1 + 0.03125, name='Claw')
    S.slab('M3', -0.625, 0.625, -0.5, 0.5, 2.5, 3.125, name='Cuff')
    shaft(S, 'W1', 3.0, 4.75)
    bands(S, 'M3', 3.5625, 2)
    top = d_grip(S, 'M3', 4.75, top='M1')
    # the mole: head, pink nose, eyes, two paws on the bar
    S.slab('M1', -0.4375, 0.4375, -0.4375, 0.3125, top - 0.0625, top + 0.5625, name='MoleHead')
    S.slab('PK', -0.1875, 0.1875, -0.5625, -0.4375, top + 0.0625, top + 0.3125, name='MoleNose')
    S.slab('EY', 0.1875, 0.3125, -0.5, -0.375, top + 0.3125, top + 0.4375, name='MoleEye', sym=True)
    S.slab('PK', 0.5, 0.75, -0.4375, -0.3125, top - 0.1875, top + 0.0625, name='MolePaw', sym=True)
    S.grip_z = 3.75
    return S


def turtle_shell():
    S = Shovel('TurtleShell', 'Turtle Shell', 'Uncommon', mascot='Turtle', idea='a green shell with a pale rim, four little feet and a tail for the tip; a baby turtle sits on the handle')
    S.tones('G', '#3FA650')
    S.tones('L', '#9AD86E')
    S.tones('Y', '#F4E08A')
    S.tones('W', '#C99355')
    with blade(S, 3.0):
        plate(S, 'G1', -1, 1, 0.75, 2.75)
        S.slab('Y1', 1.0, 1.25, E0, E1, 0.75, 2.75, name='Rim', sym=True)
        S.slab('Y1', -1.0, 1.0, E0, E1, 2.75, 3.0, name='Rim')
        S.slab('Y1', -1.0, 1.0, E0, E1, 0.5, 0.75, name='Rim')
        tooth(S, 'Y1', (1.0, 2.75), (0.25, 0), (0, 0.25), E0, E1, name='RimCorner', sym=True)
        tooth(S, 'Y1', (1.0, 0.75), (0.25, 0), (0, -0.25), E0, E1, name='RimCorner', sym=True)
        spike(S, 'L1', (0, 0.5), (0, -1), 0.25, 0.5, name='Tail')
        S.slab('L1', 1.1875, 1.5625, Y0 - 0.125, Y1 + 0.125, 2.125, 2.5, name='Foot', sym=True)
        S.slab('L1', 1.1875, 1.5625, Y0 - 0.125, Y1 + 0.125, 1.0, 1.375, name='Foot', sym=True)
    socket(S, 'L3', 2.875, 3.25, name='Neck')
    shaft(S, 'W1', 3.125, 4.75)
    bands(S, 'G3', 3.5625, 2)
    top = d_grip(S, 'G1', 4.75, top='Y1')
    # the baby turtle: a rim, a shell, a head
    S.slab('Y1', -0.5625, 0.5625, -0.4375, 0.4375, top - 0.0625, top + 0.0625, name='BabyRim')
    S.slab('G1', -0.4375, 0.4375, -0.3125, 0.3125, top + 0.0625, top + 0.4375, name='BabyShell')
    S.slab('G2', -0.25, 0.25, -0.1875, 0.1875, top + 0.4375, top + 0.5625, name='BabyShellTop')
    S.slab('L1', 0.5625, 0.8125, -0.125, 0.125, top + 0.0625, top + 0.3125, name='BabyHead')
    S.grip_z = 3.75
    return S


def beaver_paddle():
    S = Shovel('BeaverPaddle', 'Beaver Paddle', 'Uncommon', mascot='Beaver', idea='a wide flat beaver tail for a blade, buck teeth above it, and a gnawed log for a pole with a twig still on it')
    S.tones('T', '#5E3D2B')
    S.tones('F', '#C8792F')
    S.col(WH='#FFFFFF', NO='#2B2420', GR='#5CC24A')
    S.tones('K', '#8A5E3C')
    S.tones('C', '#EBC98F')
    with blade(S, 2.5):
        plate(S, 'T1', -1.5, 1.5, 0.5, 2.5)
        S.slab('T1', -1.0, 1.0, Y0, Y1, 0, 0.5, name='Edge')
        tooth(S, 'T1', (1.0, 0.5), (0.5, 0), (0, -0.5), name='Corner', sym=True)
    # the beaver: a furry block with a nose, two buck teeth and small ears
    S.slab('F1', -0.75, 0.75, -0.5, 0.5, 2.375, 3.125, name='Body')
    S.slab('WH', 0.0625, 0.3125, -0.625, -0.5, 2.375, 2.75, name='BuckTooth', sym=True)
    S.slab('NO', -0.1875, 0.1875, -0.625, -0.5, 2.75, 3.0, name='Nose')
    S.slab('F3', 0.5, 0.75, -0.125, 0.125, 3.125, 3.375, name='Ear', sym=True)
    shaft(S, 'K1', 3.0, 5.5)
    band(S, 'C1', 4.5, h=0.125)
    band(S, 'C1', 5.0, h=0.125)
    top = t_grip(S, 'K1', 5.5, caps='C1')
    # a twig with one leaf
    bar(S, 'K3', (0.375, top - 0.0625), (0.6875, top + 0.4375), 0.125, -0.0625, 0.0625, name='Twig')
    S.box('GR', (0.375, 0.1875, 0.25), (0.875, 0.0, top + 0.5), rot_deg=(0, -25, 0), name='TwigLeaf')
    S.grip_z = 3.75
    return S


ALL = [duck_bill, mole_claw, turtle_shell, beaver_paddle]
