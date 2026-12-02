"""Common shovels (tiers 1 to 4): humble, handmade, toy-like. Wood and plain colours, no collar work, no glow."""
from anatomy import Y0, Y1, bands, blade, d_grip, inlay, plate, point, shaft, socket, t_grip
from kit import Shovel


def rusty_spade():
    S = Shovel('RustySpade', 'Rusty Spade', 'Common', idea='the free starter: a dented rusty blade on a plain wooden pole')
    S.tones('R', '#C0602F')
    S.col(RP='#8F4424', BA='#F3E6CC')
    S.tones('W', '#C99355')
    with blade(S, 2.0):
        plate(S, 'R1', -1, 1, 1, 2)
        point(S, 'R1', 1, 1, 1)
        inlay(S, 'RP', -0.5, -0.125, 0.625, 0.875, name='Dent')
        inlay(S, 'R2', 0.125, 0.375, 0.5, 0.625, name='Scratch')
    socket(S, 'R3', 1.875, 2.5)
    shaft(S, 'W1', 2.25, 5.25)
    bands(S, 'BA', 4.375, 2)
    t_grip(S, 'W3', 5.25)
    S.grip_z = 3.75
    return S


def sandbox_scoop():
    S = Shovel('SandboxScoop', 'Sandbox Scoop', 'Common', mascot='Crab', idea="a kid's plastic sandbox shovel, grown up: red scoop, yellow pole, blue handle, and a little crab that came along from the sandbox")
    S.tones('R', '#F2473F')
    S.tones('Y', '#FFD23F')
    S.tones('B', '#2F8CF0')
    S.col(CR='#FF7A3D', EY='#22232B')
    with blade(S, 2.375):
        plate(S, 'R1', -1, 1, 0.25, 2.25)
        # the scoop's rim: a lip along the cutting edge and a wall up each side and across the back
        S.slab('R2', -1.125, 1.125, Y0 - 0.125, Y1, 0, 0.25, name='Lip')
        S.slab('R3', 1.0, 1.125, Y0 - 0.125, Y1, 0.25, 2.25, name='Wall', sym=True)
        S.slab('R3', -1.125, 1.125, Y0 - 0.125, Y1, 2.25, 2.375, name='BackWall')
    socket(S, 'Y3', 2.375, 2.875)
    shaft(S, 'Y1', 2.625, 4.625)
    top = d_grip(S, 'B1', 4.625, top='B2')
    # the crab
    S.slab('CR', -0.375, 0.375, -0.25, 0.25, top - 0.0625, top + 0.3125, name='Crab')
    S.slab('CR', 0.3125, 0.5625, -0.125, 0.125, top + 0.1875, top + 0.4375, name='CrabClaw', sym=True)
    S.slab('EY', 0.125, 0.25, -0.1875, -0.0625, top + 0.3125, top + 0.4375, name='CrabEye', sym=True)
    S.grip_z = 3.75
    return S


def carrot_digger():
    S = Shovel('CarrotDigger', 'Carrot Digger', 'Common', mascot='Bunny', idea='the blade is a big carrot, leaves and all, and two bunny ears stand on the handle')
    S.tones('C', '#FF8A24')
    S.tones('G', '#4CC043')
    S.tones('W', '#C99355')
    S.col(EW='#FFFFFF', EP='#FFB3C7')
    with blade(S, 2.5):
        plate(S, 'C1', -1, 1, 1.5, 2.5)
        point(S, 'C1', 1, 1.5, 1.5)
        inlay(S, 'C3', -0.5, -0.125, 1.0, 1.125, name='Ridge')
        inlay(S, 'C3', 0.125, 0.375, 0.625, 0.75, name='Ridge')
        inlay(S, 'C3', -0.25, -0.0625, 0.375, 0.5, name='Ridge')
    # the leafy top: a stub and three leaves that spread up round the shaft
    socket(S, 'G3', 2.375, 2.875, w=1.125)
    S.box('G1', (0.375, 0.25, 0.75), (0.875, 0.0, 2.875), rot_deg=(0, 32, 0), name='Leaf', sym=True)
    S.box('G2', (0.375, 0.25, 0.625), (0.0, -0.4375, 2.9375), name='Leaf')
    shaft(S, 'W1', 2.75, 4.25)
    top = d_grip(S, 'W3', 4.25, top='G1')
    # the bunny's ears
    S.box('EW', (0.3125, 0.25, 0.875), (0.4375, 0.0, top + 0.375), rot_deg=(0, 9, 0), name='Ear', sym=True)
    S.box('EP', (0.125, 0.125, 0.5), (0.4375, -0.125, top + 0.375), rot_deg=(0, 9, 0), name='EarInside', sym=True)
    S.grip_z = 3.75
    return S


def bone_digger():
    S = Shovel('BoneDigger', 'Bone Digger', 'Common', mascot='Dog', idea='a dog bone for a handle and a red collar with a gold tag')
    S.tones('B', '#F6ECD8')
    S.tones('W', '#B9794A')
    S.col(RD='#E23B3B', GO='#FFC83D')
    with blade(S, 2.5):
        plate(S, 'B1', -1, 1, 0.5, 2.5)
        S.slab('B1', -0.5, 0.5, Y0, Y1, 0, 0.5, name='Edge')
        S.tri('B1', (0.5, 0.5), (0.5, 0), (0, -0.5), Y0, Y1, name='Corner', sym=True)
    socket(S, 'B3', 2.375, 2.875)
    # the collar and its tag
    S.slab('RD', -0.5, 0.5, -0.5, 0.5, 2.875, 3.125, name='Collar')
    S.box('GO', (0.375, 0.125, 0.375), (0.0, -0.5625, 2.8125), rot_deg=(0, 45, 0), name='Tag')
    shaft(S, 'W1', 2.75, 5.0)
    # the bone: a bar with two knobs on each end
    z = 5.0
    S.slab('B1', -0.75, 0.75, -0.3125, 0.3125, z, z + 0.5, name='Bone')
    S.slab('B2', 0.625, 1.125, -0.375, 0.375, z - 0.25, z + 0.125, name='Knob', sym=True)
    S.slab('B2', 0.625, 1.125, -0.375, 0.375, z + 0.375, z + 0.75, name='Knob', sym=True)
    S.grip_z = 3.75
    return S


ALL = [rusty_spade, sandbox_scoop, carrot_digger, bone_digger]
