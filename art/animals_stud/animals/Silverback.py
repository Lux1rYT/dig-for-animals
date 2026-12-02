# Silverback (monster, showpiece): Traits: 1 a giant gorilla knuckle-walking: bulky shoulders and long thick arms, fur laid as stepped shingles down to slate-black fists on the ground 2 a big roaring head: heavy brow ridge over small glowing amber eyes, flat nose, big white fangs, a domed crest; a silver saddle across the back 3 a bunch of yellow bananas in the right fist, leaf-green vine bands on both wrists. Charcoal-blue fur, slate-tan face, chest plate and palms.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Silverback', move='waddle', tier='showpiece', rarity='Legendary', title='Silverback',
           note='Giant knuckle-walking gorilla: silver saddle, roaring fanged face, a banana bunch in the right fist, vine bands on both wrists.')
A.tones('F', '3f4a62').tones('V', 'cdd5e0').tones('S', 'a69684').tones('K', '363942')
A.pal(NS='3a3340', MO='7a1e2a', TN='e8607a', TG='fffaf0', BN='ffd83a', BN2='f5b61e', BT='6b4a2a', VN='4fae3a', VN2='8fd44a')
A.glows(GL='ffa726')
A.smooth('BN', 'BN2', 'BT', 'TN', 'VN', 'VN2')
A.body(0.4, 7.0)

# ---- short legs under the hips, slate-black feet with three toes
A.legs('leg.%', 2.1, 3.1, 3.6, w=2.2, d=2.4, key='F1', paw='K1', paw_h=0.8, toes=0, grow=0.2, fwd=0.7)
for i in range(3):
    A.s(0.9, 1.25, 0.9 + i * 0.84, 1.6 + i * 0.84, 0.0, 0.55, 'K2', 'leg.%')
A.s(1.5, 4.65, 3.1, 3.7, 1.5, 5.2, 'F3', 'leg.%')                          # thighs

# ---- torso: a wide chest between the shoulders, a narrower belly that leaves a gap to each arm, low hips
A.b(-3.6, 1.4, -4.3, 4.3, 7.55, 12.4, 'F1')                                # barrel chest
A.b(-3.6, 1.4, -3.5, 3.5, 3.8, 7.6, 'F1')                                  # belly
A.b(-3.2, 1.0, -3.1, 3.1, 3.5, 3.8, 'F4')
A.b(0.4, 4.8, -3.3, 3.3, 3.2, 8.8, 'F1')                                   # hips
A.b(0.8, 4.4, -2.9, 2.9, 2.9, 3.2, 'F4')
A.b(-3.2, 1.3, -4.25, 4.25, 12.4, 13.1, 'F1')                              # the hump between the shoulders, three steps
A.b(-2.8, 0.7, -3.3, 3.3, 13.1, 13.7, 'F2')
A.b(-2.3, 0.1, -2.0, 2.0, 13.7, 14.1, 'F2')
A.s(-3.9, -3.55, 0.25, 3.3, 5.2, 7.0, 'S1')                                # chest plate: two pecs, a row under them
A.s(-3.8, -3.55, 0.25, 2.7, 4.1, 5.2, 'S3')
A.b(4.75, 4.98, -2.5, 2.5, 3.6, 5.2, 'F3')                                 # rump fur

# ---- the silver saddle across the back
A.b(1.4, 3.2, -4.0, 4.0, 7.6, 10.8, 'V1')                                  # the step of the back
A.b(1.7, 2.95, -3.4, 3.4, 10.8, 11.05, 'V2')
A.b(1.4, 1.65, -3.8, 3.8, 10.7, 12.3, 'V1')                                # up toward the shoulders
A.b(1.5, 5.0, -3.45, 3.45, 7.0, 9.05, 'V3')                                # down around the hips
A.b(4.8, 5.0, -1.5, 1.5, 6.0, 7.0, 'V3')

# ---- head (built at 1 : 1, shown 1.25 times bigger about the neck): crest, brow ridge, amber eyes, flat nose, roar
A.bone('head', (0, -3.0, 10.4), (0, -3.0, 12.2))
A.head_scale(1.25, (0, -3.0, 10.4))
A.b(-6.2, -2.2, -2.9, 2.9, 10.2, 14.0, 'F1', 'head')                       # skull
A.b(-5.6, -1.9, -2.1, 2.1, 14.0, 14.5, 'F1', 'head')                       # domed crest, three steps
A.b(-4.9, -1.8, -1.4, 1.4, 14.5, 14.9, 'F2', 'head')
A.b(-4.2, -1.9, -0.7, 0.7, 14.9, 15.2, 'F2', 'head')
A.b(-6.5, -6.15, -2.3, 2.3, 10.0, 12.5, 'S1', 'head')                      # slate-tan face
A.b(-7.3, -6.1, -2.75, 2.75, 12.2, 13.2, 'F3', 'head')                     # heavy brow ridge, deep over the eyes
A.b(-7.35, -6.1, -0.8, 0.8, 11.9, 12.25, 'F3', 'head')
A.eyes_glow(-6.5, 0.55, 11.35, w=1.2, h=0.7, key='GL', bone='head', brow=None)
A.b(-7.3, -6.25, -2.1, 2.1, 9.9, 10.85, 'S2', 'head')                      # muzzle
A.b(-7.5, -6.4, -1.0, 1.0, 10.65, 11.4, 'NS', 'head')                      # flat nose
A.s(-7.55, -7.45, 0.22, 0.75, 10.75, 11.12, 'DK', 'head')
A.s(-6.15, -2.3, 2.1, 2.85, 7.8, 10.25, 'F3', 'head')                      # jowls beside the open mouth
A.b(-6.2, -3.9, -2.12, 2.12, 7.9, 10.22, 'MO', 'head')                     # the back of the mouth
A.s(-6.7, -6.1, 1.94, 2.06, 8.2, 9.95, 'MO', 'head')                       # its corners
A.s(-7.25, -6.7, 1.35, 1.95, 8.85, 9.95, 'TG', 'head')                     # upper fangs
A.s(-7.25, -6.85, 0.08, 0.6, 9.45, 9.95, 'TG', 'head')
A.s(-5.3, -2.5, 2.85, 3.35, 9.0, 12.2, 'F3', 'head')                       # cheek fur, two shingle rows
A.s(-4.7, -3.3, 3.3, 3.7, 9.6, 11.2, 'F1', 'head')
A.s(-4.5, -3.6, 2.85, 3.4, 12.3, 13.3, 'S3', 'head')                       # small ears
A.bone('jaw', (0, -3.5, 9.7), (0, -6.5, 8.0), 'head')
A.tilt((0, -3.5, 9.7), 30)                                                 # the jaw hangs open in a roar
A.b(-7.2, -3.3, -2.05, 2.05, 8.7, 9.7, 'F3', 'jaw')                        # bearded lower jaw
A.b(-6.8, -3.9, -1.6, 1.6, 8.4, 8.75, 'F4', 'jaw')
A.b(-7.25, -6.85, -2.1, 2.1, 9.4, 9.72, 'S2', 'jaw')                       # lower lip
A.b(-6.9, -3.9, -1.75, 1.75, 9.65, 9.8, 'MO', 'jaw')
A.b(-6.5, -4.3, -0.85, 0.85, 9.75, 10.0, 'TN', 'jaw')                      # tongue
A.s(-7.18, -6.65, 0.68, 1.25, 9.65, 10.55, 'TG', 'jaw')                    # lower fangs
A.s(-7.18, -6.8, 0.08, 0.5, 9.65, 10.05, 'TG', 'jaw')
A.untilt()

# ---- arms: the fur lies in shingle rows from the shoulder to the wrist (each row a recessed band and a proud hem),
#      a vine band at the wrist, the slate-black fist on the ground with the tan palm on the inside
def shingle(a, sx, x0, x1, y0, y1, z0, z1, lip=0.3, hem=0.45, xin=0.05):
    A.b(y0, y1, x0 * sx, x1 * sx, z0, z1, 'F3', a)
    A.b(y0 - lip, y1 + lip, (x0 - xin) * sx, (x1 + lip) * sx, z0, z0 + hem, 'F1', a)
for sx, s in ((1, 'L'), (-1, 'R')):
    a = 'arm.' + s
    A.bone(a, (5.9 * sx, -0.8, 11.8), (6.3 * sx, -3.6, 1.2))
    A.b(-2.3, 0.8, 4.7 * sx, 7.2 * sx, 13.7, 14.1, 'F2', a)                # bulky shoulder: a cap and three rows
    shingle(a, sx, 4.2, 7.6, -2.8, 1.25, 12.4, 13.7, hem=0.5)
    shingle(a, sx, 4.2, 7.75, -2.95, 1.35, 11.1, 12.4, hem=0.5)
    shingle(a, sx, 4.2, 7.9, -3.1, 1.5, 9.8, 11.1, hem=0.5)
    shingle(a, sx, 4.95, 7.35, -2.8, 0.3, 7.15, 9.85, xin=0.1)              # upper arm
    shingle(a, sx, 4.8, 7.7, -4.1, -0.4, 5.95, 7.2, lip=0.35, xin=0.1)      # forearm: three rows narrowing to the wrist
    shingle(a, sx, 4.9, 7.55, -4.0, -0.5, 4.75, 5.95, lip=0.35, xin=0.1)
    shingle(a, sx, 5.0, 7.4, -3.9, -0.6, 3.55, 4.75, lip=0.35, xin=0.1)
    A.b(-3.7, -0.8, 5.1 * sx, 7.2 * sx, 2.4, 3.6, 'F4', a)                # wrist
    A.b(-3.9, -0.6, 4.95 * sx, 7.4 * sx, 2.45, 2.85, 'VN', a)               # vine: two strands and two leaves
    A.b(-3.85, -0.65, 5.0 * sx, 7.35 * sx, 3.0, 3.4, 'VN', a)
    A.rb((7.65 * sx, -2.2, 3.45), (1.0, 0.6, 0.3), 'VN2', a, rot=(0, -32 * sx, 0))
    A.rb((5.25 * sx, -4.15, 2.95), (0.6, 1.0, 0.3), 'VN2', a, rot=(-30, 0, 0))
    A.b(-5.2, -1.8, 4.7 * sx, 8.0 * sx, 0.0, 2.5, 'K1', a)                 # fist
    A.b(-5.9, -5.15, 4.8 * sx, 7.9 * sx, 0.0, 1.7, 'K3', a)                # the fingers folded under: a step down in front
    for i in range(4):                                                     # knuckles
        x0 = 4.9 + i * 0.76
        A.b(-6.25, -5.85, x0 * sx, (x0 + 0.62) * sx, 0.0, 1.05, 'K2', a)
    A.b(-5.0, -3.6, 4.25 * sx, 4.75 * sx, 1.0, 2.1, 'K3', a)               # thumb
    A.b(-4.9, -2.2, 4.55 * sx, 4.72 * sx, 0.2, 1.5, 'S1', a)               # the tan palm shows only on the inside
    A.b(-1.85, -1.65, 5.1 * sx, 7.6 * sx, 0.25, 1.6, 'S1', a)

# ---- the banana bunch in the right fist
YAW, LEAN = math.radians(25), math.radians(18)
FAN, NRM, CROWN = (math.cos(YAW), -math.sin(YAW), 0), (-math.sin(YAW), -math.cos(YAW), 0), (-6.3, -5.05, 2.7)
def banana(th, L1=1.9, L2=1.7, w=0.95):
    """one banana: two segments curving up from the crown, a dark tip"""
    def d(t):
        t = math.radians(t)
        return tuple(math.sin(t) * FAN[i] + math.cos(t) * (math.cos(LEAN) * (0, 0, 1)[i] + math.sin(LEAN) * NRM[i]) for i in range(3))
    d1, d2 = d(th), d(th * 0.35)
    p0 = tuple(CROWN[i] + d1[i] * 0.2 for i in range(3))
    p1 = tuple(p0[i] + d1[i] * L1 for i in range(3))
    p2 = tuple(p1[i] + d2[i] * L2 for i in range(3))
    p3 = tuple(p2[i] + d2[i] * 0.4 for i in range(3))
    A.limb(p0, p1, w, w * 0.9, 'BN2', 'arm.R', extend=0.25)
    A.limb(p1, p2, w * 0.9, w * 0.82, 'BN', 'arm.R', extend=0.25)
    A.limb(p2, p3, w * 0.45, w * 0.45, 'BT', 'arm.R')
A.b(-5.55, -4.55, -6.85, -5.75, 2.45, 2.95, 'BT', 'arm.R')                 # the stalk in the fist
for th in (-40, -14, 14, 40):
    banana(th)
globals().update(A.module())
