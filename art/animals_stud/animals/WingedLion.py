# Winged Lion (monster, showpiece, Legendary): Traits: a proud lion standing square with its head high; a big layered mane in deep amber with cream streaks around a broad face with a cream muzzle, a pink nose, a calm closed smile and amber eyes; two large raised, half-spread wings of cream-white feathers in three overlapping rows with gold tips; tawny body, cream belly, tail held up with a dark tuft; a gold collar with one glowing turquoise gem and gold anklets on the front legs.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('WingedLion', move='trot', tier='showpiece', rarity='Legendary', title='Winged Lion',
           note='Proud lion with a big layered amber mane and cream streaks, a calm face, raised cream-white wings with gold tips, a gold collar with a glowing turquoise gem, gold anklets, tail held up.')
A.tones('T', 'dba25c').tones('C', 'ffeccb').tones('M', 'c8701c').tones('W', 'fff8ea')
A.pal(GD='ffd23f', TU='5a3218', NS='f48fa6', MO='6a3a26', IR='ffb02e', PK='f7a8b4', ST='ffeccb').glows(GM='3fe8d8')
A.smooth('GD', 'ST')
A.body(0.9, 5.6)

# ---- standing square and heavy: a long deep torso on four thick legs with big paws, gold anklets in front
A.legs('leg.%', 1.7, -2.6, 3.9, w=2.2, d=2.2, key='T1', paw='T3', paw_h=0.85, toes=3, grow=0.3, fwd=0.55)
A.legs('hind.%', 1.7, 4.4, 3.9, w=2.2, d=2.2, key='T1', paw='T3', paw_h=0.85, toes=3, grow=0.3, fwd=0.55)
A.s(-3.85, -1.4, 2.45, 3.15, 3.6, 7.1, 'T3', 'leg.%')                      # shoulders
A.s(3.1, 5.75, 2.45, 3.3, 3.4, 7.0, 'T3', 'hind.%')                        # haunches
A.s(-3.8, -1.4, 0.5, 2.9, 1.25, 1.95, 'GD', 'leg.%')                       # gold anklets
A.loaf(-3.4, 5.6, 2.5, 3.5, 7.9, 'T', belly=0.45, belly_key='C1', cap2=0.3, side=0, front=0)

# ---- deep chest, gold collar with one glowing gem
A.b(-5.2, -3.3, -2.1, 2.1, 3.9, 8.3, 'T1')
A.b(-5.5, -5.2, -1.6, 1.6, 4.0, 6.35, 'C1')                                # cream bib
A.b(-5.75, -5.15, -2.35, 2.35, 6.3, 7.1, 'GD')                             # collar
A.s(-5.2, -3.35, 2.05, 2.35, 6.3, 7.1, 'GD')
A.b(-5.95, -5.7, -0.75, 0.75, 6.0, 7.3, 'GD')                              # setting
A.b(-6.1, -5.9, -0.5, 0.5, 6.2, 7.1, 'GM')                                 # turquoise gem

# ---- head held high: broad face, cream muzzle, pink nose, calm smile, amber eyes
A.bone('head', (0, -4.2, 8.4), (0, -4.2, 10.2))
A.b(-5.6, -3.0, -1.7, 1.7, 7.9, 10.0, 'T1', 'head')                        # neck
A.b(-7.4, -4.2, -2.2, 2.2, 9.2, 12.3, 'T1', 'head')                        # broad skull
A.b(-8.6, -7.4, -1.35, 1.35, 9.25, 10.85, 'C1', 'head')                    # cream muzzle
A.b(-8.35, -7.4, -0.6, 0.6, 10.85, 11.25, 'T2', 'head')                    # bridge of the nose
A.b(-8.8, -8.55, -0.5, 0.5, 10.4, 10.95, 'NS', 'head')                     # pink nose
A.b(-8.66, -8.6, -0.07, 0.07, 9.95, 10.4, 'MO', 'head')                    # closed smile
A.b(-8.66, -8.6, -0.8, 0.8, 9.8, 9.95, 'MO', 'head')
A.s(-8.66, -8.6, 0.8, 0.95, 9.9, 10.15, 'MO', 'head')
A.s(-8.66, -8.6, 0.62, 0.76, 10.3, 10.44, 'MO', 'head')                    # whisker dots
A.s(-8.66, -8.6, 0.95, 1.09, 10.48, 10.62, 'MO', 'head')
A.bone('jaw', (0, -7.4, 9.3), (0, -8.4, 9.1), 'head')
A.b(-8.4, -7.3, -1.05, 1.05, 8.9, 9.28, 'C3', 'jaw')                       # chin
A.eyes(-7.4, 0.75, 10.9, w=1.1, h=1.1, iris='IR', blush=None)
A.s(-7.58, -7.4, 0.65, 1.95, 11.8, 12.08, 'T3', 'head')                    # calm lids
A.ears_round(1.75, -7.1, -6.5, 12.2, w=1.3, h=1.1, key='T1', inner='PK')

# ---- the mane: three rings of overlapping locks, darkest by the face, cream streaks; it stops above the collar
A.b(-6.9, -5.5, -2.0, 2.0, 12.25, 13.5, 'M3', 'head')                      # ring 1, around the face
A.s(-6.75, -5.6, 1.6, 3.2, 11.4, 13.0, 'M3', 'head')
A.s(-6.85, -5.6, 2.15, 3.7, 9.4, 11.7, 'M3', 'head')
A.s(-6.7, -5.6, 1.7, 3.3, 8.0, 9.7, 'M3', 'head')
A.b(-6.95, -5.7, -1.8, 1.8, 7.4, 9.1, 'M4', 'head')                        # beard
A.b(-5.8, -4.2, -2.7, 2.7, 12.8, 14.4, 'M1', 'head')                       # ring 2, the widest
A.b(-5.6, -4.4, -2.2, 2.2, 14.4, 14.6, 'M2', 'head')
A.s(-5.7, -4.2, 2.3, 4.2, 12.0, 13.8, 'M1', 'head')
A.s(-5.8, -4.2, 3.2, 5.0, 9.2, 12.3, 'M1', 'head')
A.s(-5.7, -4.2, 2.6, 4.5, 7.6, 9.6, 'M1', 'head')
A.s(-5.6, -4.3, 2.2, 3.5, 7.2, 8.0, 'M4', 'head')                          # lowest locks, just above the collar
A.b(-4.4, -2.4, -2.3, 2.3, 12.4, 13.9, 'M3', 'head')                       # ring 3, behind
A.s(-4.4, -2.4, 2.2, 4.4, 8.4, 12.9, 'M3', 'head')
A.s(-4.3, -2.5, 1.85, 3.8, 7.2, 8.6, 'M3', 'head')
A.b(-2.6, -0.6, -1.9, 1.9, 8.0, 11.6, 'M1', 'head')                        # nape
A.b(-0.8, 0.9, -1.3, 1.3, 7.85, 9.6, 'M3')                                 # withers
A.b(0.7, 1.9, -0.8, 0.8, 8.05, 8.8, 'M1')
A.s(-6.95, -6.3, 2.75, 3.15, 9.6, 11.5, 'ST', 'head')                      # cream streaks
A.s(-5.9, -5.2, 4.25, 4.7, 9.5, 11.7, 'ST', 'head')
A.s(-5.85, -5.2, 3.35, 3.8, 7.45, 9.0, 'ST', 'head')
A.s(-5.9, -5.2, 1.15, 1.6, 13.5, 14.5, 'ST', 'head')
A.b(-7.05, -6.4, -0.4, 0.4, 7.25, 8.7, 'ST', 'head')
A.s(-5.3, -4.9, 5.0, 5.12, 9.6, 11.9, 'ST', 'head')                        # ... and on the mane's sides
A.s(-3.7, -3.3, 4.4, 4.52, 8.8, 12.0, 'ST', 'head')

# ---- wings: raised high, half spread and swept back; three rows of feathers, each standing proud of the one below
TH = 32.0; CT, ST = math.cos(math.radians(TH)), math.sin(math.radians(TH))
def wpt(s, z, f=0.0, sx=1):
    """a point on a wing: s studs along the span, z up, f toward the wing's front face"""
    return ((2.2 + (s - 2.0) * CT + f * ST) * sx, -0.9 + (s - 2.0) * ST - f * CT, z)
def feather(s, z0, z1, w, t, key, bone, f, sx):
    A.rb(wpt(s, (z0 + z1) / 2, f, sx), (w, t, z1 - z0), key, bone, rot=(0, 0, TH * sx))
for sx, sd in ((1, 'L'), (-1, 'R')):
    wi, wo = 'wing.' + sd, 'wingtip.' + sd
    A.bone(wi, wpt(2.0, 7.6, 0.3, sx), wpt(6.3, 13.4, 0.3, sx))
    A.bone(wo, wpt(6.3, 13.4, 0.3, sx), wpt(12.0, 15.2, 0.3, sx), wi)
    A.limb(wpt(1.8, 7.4, 0.3, sx), wpt(6.4, 13.5, 0.3, sx), 1.5, 0.95, 'T1', wi)
    A.limb(wpt(6.2, 13.3, 0.3, sx), wpt(12.1, 15.25, 0.3, sx), 1.4, 0.8, 'T1', wo)
    for (s, L, bone) in ((2.9, 3.4, wi), (4.0, 4.3, wi), (5.1, 5.2, wi), (6.7, 6.0, wo), (7.8, 6.2, wo), (8.9, 5.8, wo), (10.0, 5.0, wo), (11.1, 3.8, wo)):
        top = 7.4 + (s - 1.8) * 1.333 if bone == wi else 13.3 + (s - 6.2) * 0.33
        a0 = top - 1.5; b0 = a0 - 0.42 * L; c0 = a0 - 0.82 * L; t0 = a0 - L
        feather(s, a0, top + 0.05, 1.08, 0.5, 'C3', bone, 0.64, sx)        # coverts
        feather(s, b0, a0 + 0.4, 1.0, 0.5, 'C1', bone, 0.32, sx)           # middle row
        feather(s, c0, b0 + 0.4, 0.9, 0.5, 'W1', bone, 0.0, sx)            # long flight feathers
        feather(s, t0, c0 + 0.05, 0.8, 0.4, 'GD', bone, 0.0, sx)           # gold tips

# ---- tail held up in an S and swung to one side, dark tuft
A.chain('tail', [(0, 5.6, 6.9), (0.6, 7.2, 8.2), (1.8, 8.2, 10.6), (3.2, 8.6, 12.3)])
A.limb((0, 5.4, 6.8), (0.6, 7.3, 8.3), 0.7, 0.7, 'T1', 'tail1')
A.limb((0.55, 7.1, 8.05), (1.8, 8.25, 10.7), 0.65, 0.65, 'T1', 'tail2')
A.limb((1.7, 8.15, 10.45), (3.2, 8.6, 12.3), 0.6, 0.6, 'T4', 'tail3')
A.limb((3.0, 8.5, 12.0), (4.3, 8.9, 13.3), 1.3, 1.3, 'TU', 'tail3')
A.limb((4.2, 8.85, 13.15), (4.9, 9.0, 13.9), 0.75, 0.75, 'TU', 'tail3')
globals().update(A.module())
