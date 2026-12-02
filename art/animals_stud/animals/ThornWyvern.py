# Thorn Wyvern (monster, showpiece): Traits: 1 walks on its wings: bat wings planted on the wrists like props, coral membranes, a big claw at each wrist 2 a row of hooked mustard thorns down the back (biggest over the shoulders) and a whip tail curling up into a spiked club 3 a wedge head held low with a wide grin full of teeth, swept-back mustard horns, glowing amber eyes. Deep teal, cream belly, two hind legs.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('ThornWyvern', move='crawl', tier='showpiece', rarity='Legendary', title='Thorn Wyvern',
           note='Low prowling dragon that walks on its planted bat wings: wrist claws, coral membranes, hooked mustard thorns down the back, a wedge head with a wide toothy grin, a whip tail with a spiked club.')
A.tones('T', '12798a').tones('C', 'f6e7c1').tones('M', 'ff7a66').tones('H', 'e0aa2a')
A.pal(CL='f2ecdc', TG='fffaf0', MO='7a1e2a')
A.glows(GL='ffb52e')
A.smooth('H1', 'H2', 'T4')
A.body(0.0, 4.0)

# ---- low body, cream belly, sprawled hind legs
A.legs('hind.%', 3.0, 1.6, 3.4, w=1.7, d=2.0, key='T1', paw='T3', paw_h=0.6, toes=2, claw='CL', grow=0.15, fwd=0.5)
A.s(0.2, 3.0, 2.7, 3.7, 2.4, 5.2, 'T3', 'hind.%')                          # haunches
A.loaf(-4.2, 3.0, 2.7, 1.8, 6.2, 'T', belly_key='C1', cap2=0.35, side=0)
A.b(-4.1, 2.9, -2.78, 2.78, 1.85, 3.0, 'C1')                               # the cream belly climbs a quarter of the flank
for y in (-1.2, 0.6):
    A.b(y, y + 0.7, -2.78, 2.78, 3.6, 5.95, 'T4')                          # dark bands over the back

def thorn(y, z, h, w, t, bone='body', big=True):
    """a hooked thorn on the centre line: a wide base, a step leaning back, a pale tip"""
    m = 0.5 if big else 0.58
    A.b(y, y + w, -t, t, z - 0.05, z + h * m, 'H1', bone)
    if big: A.b(y + w * 0.3, y + w * 1.05, -t * 0.72, t * 0.72, z + h * m, z + h * 0.82, 'H1', bone)
    A.b(y + w * 0.6, y + w * 1.15, -max(t * 0.45, 0.2), max(t * 0.45, 0.2), z + h * (0.82 if big else m), z + h, 'H2', bone)
thorn(-3.2, 6.55, 3.4, 1.5, 0.6)                                           # the row down the back, biggest over the shoulders
thorn(-1.6, 6.55, 3.0, 1.35, 0.55)
thorn(0.0, 6.55, 2.3, 1.15, 0.48)
thorn(1.3, 6.55, 1.7, 0.9, 0.42, big=False)
thorn(2.15, 6.2, 1.3, 0.7, 0.36, big=False)

# ---- neck and the wedge head, held low: brow turrets, horns, a wide grin
A.bone('neck1', (0, -4.2, 4.2), (0, -5.6, 3.9))
A.b(-6.2, -4.3, -2.0, 2.0, 3.2, 5.4, 'T1', 'neck1')
A.b(-6.15, -4.4, -1.9, 1.9, 2.2, 3.25, 'C1', 'neck1')                      # cream throat
A.bone('head', (0, -5.8, 3.8), (0, -5.8, 5.4), 'neck1')
A.b(-8.6, -5.4, -3.4, 3.4, 2.7, 5.4, 'T1', 'head')                         # skull
A.b(-10.4, -8.6, -3.0, 3.0, 2.7, 4.7, 'T1', 'head')                        # snout, stepping down and in to the tip
A.b(-11.4, -10.4, -2.6, 2.6, 2.7, 4.2, 'T1', 'head')
A.b(-8.2, -5.8, -2.6, 2.6, 5.4, 5.7, 'T2', 'head')
A.b(-10.2, -8.6, -2.2, 2.2, 4.7, 4.95, 'T2', 'head')
A.s(-11.45, -11.4, 0.8, 1.4, 3.45, 3.85, 'DK', 'head')                     # nostrils
A.s(-8.7, -6.8, 1.5, 3.55, 5.0, 6.4, 'T3', 'head')                         # brow turrets that carry the eyes
A.eyes_glow(-8.7, 1.75, 5.35, w=1.45, h=0.68, key='GL', bone='head', brow='T4')
A.eyes_glow(-8.3, 0, 5.35, w=1.2, h=0.6, key='GL', side=3.55, bone='head', brow=None)
A.spikes((2.4, -6.2, 6.0), (0.42, 0.78, 0.52), 4.8, 1.2, 'H1', 'H2', 'head')       # horns swept back
A.s(-6.9, -5.9, 3.3, 4.25, 3.2, 4.15, 'H1', 'head')                        # cheek thorns
A.s(-6.45, -5.7, 4.15, 5.0, 3.4, 3.95, 'H2', 'head')
A.b(-11.25, -6.0, -2.52, 2.52, 1.3, 2.75, 'MO', 'head')                   # the inside of the grin
A.s(-8.5, -7.2, 3.4, 3.46, 2.7, 3.4, 'MO', 'head')                         # its corners turn up
A.s(-8.66, -8.6, 3.02, 3.38, 2.7, 3.3, 'MO', 'head')
A.s(-11.55, -11.2, 0.1, 0.65, 2.0, 2.75, 'TG', 'head')                     # upper teeth: four in front, a fang on each corner, one a side
A.s(-11.55, -11.2, 1.55, 2.15, 2.0, 2.75, 'TG', 'head')
A.s(-10.55, -9.85, 2.45, 3.12, 1.55, 2.75, 'TG', 'head')
A.s(-9.6, -9.05, 2.82, 3.12, 2.1, 2.75, 'TG', 'head')
A.bone('jaw', (0, -5.8, 2.7), (0, -11.0, 1.8), 'head')
A.tilt((0, -5.8, 2.7), 14)                                                 # the jaw hangs open in a grin
A.b(-11.5, -5.6, -2.55, 2.55, 2.0, 2.6, 'T3', 'jaw')                       # lip
A.b(-11.4, -5.9, -2.4, 2.4, 1.5, 2.05, 'C1', 'jaw')                        # cream chin
A.s(-11.52, -11.05, 0.8, 1.4, 2.55, 3.4, 'TG', 'jaw')                      # lower fangs
A.s(-8.95, -8.5, 2.36, 2.6, 2.55, 3.05, 'TG', 'jaw')
A.untilt()

# ---- wings: the arm is a prop planted on the wrist, the hand folds back as a fan
for sx, s in ((1, 'L'), (-1, 'R')):
    wi, wo = 'wing.' + s, 'wingtip.' + s
    A.bone(wi, (2.8 * sx, -3.2, 5.6), (6.2 * sx, -2.8, 8.2))
    A.bone(wo, (9.2 * sx, -4.4, 1.2), (10.7 * sx, 3.8, 6.8), wi)
    A.b(-4.5, -1.9, 2.5 * sx, 3.6 * sx, 3.2, 6.6, 'T3', wi)                              # shoulder
    A.limb((2.6 * sx, -3.2, 5.4), (6.3 * sx, -2.8, 8.3), 1.5, 1.5, 'T1', wi)             # upper arm
    A.limb((6.1 * sx, -2.8, 8.1), (9.2 * sx, -4.4, 1.3), 1.3, 1.3, 'T1', wi)             # forearm, leaning forward onto the wrist
    A.b(-3.7, -1.9, 5.45 * sx, 7.1 * sx, 7.4, 9.1, 'T3', wi)                              # elbow and its thorn
    A.b(-3.2, -2.4, 6.9 * sx, 7.7 * sx, 8.6, 9.4, 'H1', wi)
    A.b(-3.05, -2.55, 7.4 * sx, 8.1 * sx, 9.2, 9.9, 'H2', wi)
    A.b(-5.5, -3.3, 8.2 * sx, 10.2 * sx, 0.0, 1.6, 'T3', wi)                             # wrist on the ground
    A.spike((9.2 * sx, -5.4, 1.45), (0.12 * sx, -1.0, -0.3), 2.6, 1.05, 'CL', None, wi)  # the wrist claw
    web = ((3.5, 4.5, 4.4, 6.4, -3.06), (4.5, 5.4, 4.0, 7.1, -2.95), (5.4, 6.3, 3.9, 7.8, -2.84), (6.3, 7.1, 3.3, 6.9, -3.07), (7.1, 7.9, 2.5, 5.0, -3.49),
           (7.9, 8.6, 1.6, 3.2, -3.89))
    for i, (x0, x1, z0, z1, yc) in enumerate(web):                                       # membrane under the arm
        A.b(yc - 0.25, yc + 0.25, x0 * sx, x1 * sx, z0, z1, 'M1' if i % 2 == 0 else 'M3', wi)
    for i, (x0, x1, z0, z1) in enumerate(((7.1, 7.9, 5.3, 7.5), (7.9, 8.7, 3.4, 6.6), (8.7, 9.5, 1.6, 5.7))):    # and the sail outside the forearm
        A.b(-4.0, -3.6, x0 * sx, x1 * sx, z0, z1, 'M1' if i % 2 == 0 else 'M3', wi)
    fx = lambda y: 9.2 + 0.19 * (y + 4.2)                                                # the folded hand: splayed a little outward as it runs back
    for ty, tz, d in ((3.8, 6.8, 0.7), (5.4, 4.2, 0.6), (4.4, 1.9, 0.6)):                # three finger bones, wider than the membrane they carry
        A.limb((9.2 * sx, -4.2, 1.4), (fx(ty) * sx, ty, tz), 0.85, d, 'T3', wo)
    fan = ((-0.8, 0.4, 1.55, 4.1), (0.4, 1.6, 1.6, 4.9), (1.6, 2.8, 1.7, 5.7), (2.8, 3.8, 1.9, 6.3), (3.8, 4.7, 2.3, 5.3), (4.7, 5.4, 3.3, 4.4))
    for i, (y0, y1, z0, z1) in enumerate(fan):
        xc = fx((y0 + y1) / 2)
        A.b(y0, y1, (xc - 0.2) * sx, (xc + 0.2) * sx, z0, z1, 'M1' if i % 2 == 0 else 'M3', wo)

# ---- whip tail curling up and to one side into a spiked club
A.chain('tail', [(0, 3.0, 4.2), (0, 5.0, 3.7), (-0.5, 6.8, 3.9), (-1.5, 8.1, 4.9), (-2.4, 8.7, 6.3), (-2.8, 8.9, 7.6)])
A.b(3.0, 5.0, -1.7, 1.7, 2.3, 5.3, 'T1', 'tail1')
A.b(3.1, 4.95, -1.72, 1.72, 2.05, 2.9, 'C1', 'tail1')
A.limb((0, 4.8, 3.75), (-0.55, 6.9, 3.9), 2.4, 2.2, 'T1', 'tail2')
A.limb((-0.45, 6.7, 3.85), (-1.55, 8.2, 5.0), 1.7, 1.6, 'T1', 'tail3')
A.limb((-1.45, 8.0, 4.8), (-2.45, 8.75, 6.4), 1.2, 1.1, 'T3', 'tail4')
A.limb((-2.35, 8.65, 6.2), (-2.8, 8.9, 7.2), 0.9, 0.85, 'T3', 'tail5')
thorn(3.5, 5.3, 1.1, 0.75, 0.34, 'tail1', big=False)
A.b(7.9, 9.9, -3.85, -1.75, 6.9, 8.8, 'T3', 'tail5')                       # the club and its four spikes
A.spike((-2.8, 8.9, 8.7), (0, 0.12, 1), 1.5, 0.85, 'H1', 'H2', 'tail5')
A.spike((-2.8, 9.8, 7.85), (0, 1, 0.2), 1.4, 0.85, 'H1', 'H2', 'tail5')
A.spike((-1.8, 8.9, 7.85), (1, 0, 0.15), 1.4, 0.85, 'H1', 'H2', 'tail5')
A.spike((-3.8, 8.9, 7.85), (-1, 0, 0.15), 1.4, 0.85, 'H1', 'H2', 'tail5')
globals().update(A.module())
