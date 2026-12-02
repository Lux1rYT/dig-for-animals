# Dawn Dragon (showpiece, one of the rarest): an eastern dragon that walks on cloud. Traits: 1 a long lavender body in an S-curve (a hump behind the neck, a dip in the middle, the tail lifting again) with a row of rose dorsal fins and cream belly plates; 2 a raised head turned to its right with gold branching antlers, long gold whiskers and a cream mane ruff; 3 a glowing pearl under the right front claw, a rose and gold flame on the tail, white and pink cloud puffs under the feet and the dip of the body.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal


class Turned(Animal):
    """The kit's Animal plus a yaw. Boxes made between turn(o, rx, rz) and unturn() are pitched rx about X (+ = the front
    tips down, like tilt) and then turned rz about Z (- = the front swings to the animal's right), both through the point o."""
    _t = None

    def turn(self, o, rx=0.0, rz=0.0):
        self._t = (tuple(o), rx, rz); return self

    def unturn(self):
        self._t = None; return self

    def pt(self, p):
        """a point carried through the current turn (bones, limbs and spikes inside a turned group)"""
        if not self._t: return tuple(p)
        o, rx, rz = self._t; a, c = math.radians(rx), math.radians(rz)
        x, y, z = (p[i] - o[i] for i in range(3))
        y, z = y * math.cos(a) - z * math.sin(a), y * math.sin(a) + z * math.cos(a)
        x, y = x * math.cos(c) - y * math.sin(c), x * math.sin(c) + y * math.cos(c)
        return (o[0] + x, o[1] + y, o[2] + z)

    def b(self, y0, y1, x0, x1, z0, z1, key, bone='body'):
        if not self._t: return Animal.b(self, y0, y1, x0, x1, z0, z1, key, bone)
        c = self.pt(((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2))
        return self.rb(c, (abs(x1 - x0), abs(y1 - y0), abs(z1 - z0)), key, bone, rot=(self._t[1], 0, self._t[2]))


A = Turned('DawnDragon', move='trot', tier='showpiece', rarity='Mythic', title='Dawn Dragon',
           note='Eastern dragon walking on cloud: lavender scales, cream belly plates and mane, gold antlers, whiskers and claws, rose dorsal fins, a rose and gold tail flame, a glowing pearl under the right front claw.')
A.tones('L', 'b8a1f7').tones('C', 'fff0d2').tones('R', 'f783ac')
A.pal(GD='ffc93c', GD2='ffe58f', CL='ffc93c', IR='ffab2e', NS='4b3c80', MO='a03c64', CW='ffffff', CW2='f2edfb', CP='ffd9e5')
A.glows(PE='ffd866', GF='ffd45e')
A.smooth('GD', 'GD2', 'R1', 'R2')


def tube(bone, a, c, hw, h, fins=None, plates=2, side=True, cap=True, ext=1.25):
    """One stretch of the long body from a to c (x, y, z; the front end first): scale core, light cap, cream belly plates
    that wrap the lower flanks, a darker scale band on each side and rose dorsal fins (fins = [(place along it, size)])."""
    d = [c[i] - a[i] for i in range(3)]; run = math.hypot(d[0], d[1]); ln = math.hypot(run, d[2]); L = ln + ext
    x, y, z = [(a[i] + c[i]) / 2 for i in range(3)]
    if abs(d[0]) < 1e-9: A.turn((x, y, z), math.degrees(math.atan2(d[2], d[1])))
    else: A.turn((x, y, z), math.degrees(math.atan2(d[2], run)), math.degrees(math.atan2(-d[0], d[1])))
    y0, y1, z0, z1 = y - L / 2, y + L / 2, z - h / 2, z + h / 2
    A.b(y0, y1, x - hw, x + hw, z0, z1, 'L1', bone)
    if cap: A.b(y0 + .7, y1 - .7, x - hw + .45, x + hw - .45, z1, z1 + .28, 'L2', bone)
    if plates == 2:
        A.b(y0 + .55, y - .08, x - hw - .1, x + hw + .1, z0 - .4, z0 + .5, 'C1', bone)
        A.b(y + .08, y1 - .55, x - hw - .05, x + hw + .05, z0 - .28, z0 + .4, 'C1', bone)
    elif plates == 1:
        A.b(y0 + .5, y1 - .5, x - hw - .06, x + hw + .06, z0 - .3, z0 + .4, 'C1', bone)
    for sx in ((1, -1) if side else ()):
        A.b(y0 + .75, y1 - .75, x + sx * (hw - .05), x + sx * (hw + .26), z0 + .62, z + h * .14, 'L3', bone)
    for dy, fs in (((-ln / 4 - .05, 1.0), (ln / 4 + .05, .7)) if fins is None else fins):
        fy = y + dy; top = z1 + .28 + .62 * fs
        A.b(fy - .5 * fs, fy + .45 * fs, x - .3, x + .3, z1 + .05, top, 'R1', bone)
        if fs >= .85: A.b(fy - .05 * fs, fy + .5 * fs, x - .23, x + .23, top - .05, top + .53 * fs, 'R2', bone)
    A.unturn()


def claws(bone, x, y, z, sx=1):
    """three chunky gold claws: x = the paw's centre, y = its front edge, z = their underside"""
    for i in (-1, 0, 1): A.b(y - .85, y + .05, (x + i * .58 - .25) * sx, (x + i * .58 + .25) * sx, z, z + .55, 'CL', bone)


# chest: low, on short legs
A.body(-6.2, 4.6)
A.b(-7.6, -4.9, -1.8, 1.8, 2.95, 6.3, 'L1')
A.b(-8.0, -7.6, -1.35, 1.35, 3.3, 5.9, 'L1')
A.b(-8.3, -7.95, -1.0, 1.0, 3.4, 4.55, 'C1'); A.b(-8.23, -7.95, -0.82, 0.82, 4.65, 5.75, 'C1')      # chest plates

# neck: a long S up to the head
NB, NM, NT = (0, -6.4, 5.3), (0, -7.6, 8.2), (0, -7.3, 11.4)
A.bone('neck1', NB, NM); A.bone('neck2', NM, NT, 'neck1')
tube('neck1', NM, NB, 1.24, 2.4, fins=(), cap=False, ext=1.0)
tube('neck2', NT, NM, 1.2, 2.4, fins=((.55, .8),), cap=False, ext=0.8)

# head: turned a little to its right (the side the pearl is on)
HP = NT; YAW = -18.0; F = HP[1] - 1.9; K = HP[1] + 1.0; Z = HP[2] - 0.8      # head joint, face plane, back and underside of the skull
A.bone('head', HP, (0, HP[1], HP[2] + 1.6), 'neck2')
A.turn(HP, 0, YAW)
A.b(F, K, -1.7, 1.7, Z, Z + 3.0, 'L1', 'head')                                   # skull
A.b(F + .4, K - .4, -1.25, 1.25, Z + 3.0, Z + 3.28, 'L2', 'head')
A.b(F - 2.8, F, -1.1, 1.1, Z, Z + 1.45, 'L1', 'head')                            # long snout
A.b(F - 2.5, F, -.62, .62, Z + 1.45, Z + 1.65, 'L2', 'head')
A.b(F - 3.25, F - 2.55, -1.25, 1.25, Z + .45, Z + 1.75, 'L1', 'head')            # nose
A.s(F - 3.3, F - 3.25, .42, .88, Z + 1.05, Z + 1.47, 'NS', 'head')
A.b(F - 2.7, F + .2, -1.0, 1.0, Z - .3, Z + .06, 'MO', 'head')                   # mouth line, with a smile
A.s(F - .55, F - .15, 1.1, 1.18, Z - .05, Z + .42, 'MO', 'head')
A.s(F - 2.78, F - 2.38, .7, 1.1, Z - .55, Z + .02, 'TG', 'head')                # small fangs
A.bone('jaw', A.pt((0, F + .5, Z - .2)), A.pt((0, F - 2.6, Z - .4)), 'head')
A.b(F - 2.6, F + .5, -.7, .7, Z - .78, Z - .22, 'C1', 'jaw')
A.b(F - 1.9, F - 1.0, -.42, .42, Z - 1.3, Z - .73, 'C1', 'jaw'); A.b(F - 1.6, F - 1.1, -.27, .27, Z - 1.8, Z - 1.25, 'C3', 'jaw')   # beard
A.eyes(F, .5, Z + 1.68, w=1.2, h=1.05, iris='IR', blush=None)                     # eyes on the front ...
A.eyes_side(1.7, F + .02, Z + 1.68, d=.85, h=1.05, style='dot')                  # ... wrapping the corners, so the side view has an eye too
A.s(F - .32, F + .95, .35, 1.84, Z + 2.75, Z + 3.17, 'L3', 'head')                # level brows: proud, not angry
A.s(F - .05, F, 1.14, 1.64, Z + .86, Z + 1.28, 'BL', 'head')
A.s(F + 1.9, K + .55, 1.6, 2.55, Z - .3, Z + 2.5, 'C1', 'head')                  # cream mane ruff behind the head: at the sides ...
A.s(F + 2.2, K + .9, 2.5, 3.05, Z + .2, Z + 1.9, 'C1', 'head')
A.s(F + 1.7, K + .2, 1.25, 2.1, Z - 1.1, Z - .25, 'C3', 'head')
A.b(K - .4, K + .9, -1.45, 1.45, Z + .6, Z + 3.75, 'C2', 'head')                 # ... and down the back of the neck
A.b(K + .6, K + 1.6, -1.1, 1.1, Z - .3, Z + 2.8, 'C1', 'head')
A.b(K + 1.3, K + 2.1, -.75, .75, Z - 1.0, Z + 1.6, 'C3', 'head')
for sx, s in ((1, 'L'), (-1, 'R')):
    P = lambda x, y, z: A.pt((x * sx, y, z))
    A.limb(P(.95, K - 1.0, Z + 2.9), P(1.65, K - .4, Z + 4.25), .85, .85, 'GD', 'head')              # antlers: the beam
    A.limb(P(1.6, K - .45, Z + 4.1), P(2.05, K + .05, Z + 4.7), .62, .62, 'GD', 'head')
    A.limb(P(2.0, K, Z + 4.63), P(2.2, K + .25, Z + 4.92), .42, .42, 'GD2', 'head')
    A.limb(P(1.2, K - .75, Z + 3.4), P(2.3, K - 1.6, Z + 4.3), .6, .6, 'GD', 'head')                 # front tine
    A.limb(P(2.2, K - 1.52, Z + 4.2), P(2.6, K - 1.85, Z + 4.6), .4, .4, 'GD2', 'head')
    A.limb(P(1.65, K - .4, Z + 4.05), P(1.5, K - .7, Z + 4.85), .52, .52, 'GD', 'head')              # top tine
    A.bone('ear.' + s, P(1.6, F + 1.3, Z + 2.2), P(2.9, F + 2.5, Z + 2.9), 'head')                   # rose ear fins
    A.limb(P(1.6, F + 1.3, Z + 2.2), P(2.9, F + 2.5, Z + 2.9), .45, .95, 'R1', 'ear.' + s)
    A.limb(P(2.7, F + 2.32, Z + 2.8), P(3.05, F + 2.66, Z + 3.1), .4, .6, 'R2', 'ear.' + s)
    w = [P(1.2, F - 2.85, Z + .8), P(2.55, F - 2.5, Z + 1.3), P(3.45, F + .2, Z - .3), P(3.6, F + 2.1, Z - .55), P(3.45, F + 2.9, Z + .05)]
    A.bone('antenna.' + s, w[0], w[1], 'head')                                                       # long trailing whiskers
    for i, t in enumerate((.5, .46, .42, .4)):
        A.limb(w[i], w[i + 1], t, t, 'GD' if i < 3 else 'GD2', 'antenna.' + s, extend=.2)
A.unturn()

# front legs: the left one on the cloud, the right one raised onto the pearl
A.bone_lr('leg.%', (2.35, -6.3, 4.3), (2.35, -6.3, 0.7))
A.b(-7.4, -5.2, 1.75, 3.15, 2.7, 5.5, 'L3', 'leg.L')
A.b(-7.05, -5.55, 1.6, 3.0, 1.2, 2.75, 'L1', 'leg.L')
A.b(-7.5, -5.4, 1.45, 3.15, .65, 1.25, 'L4', 'leg.L')
claws('leg.L', 2.3, -7.5, .68)
PC = (-2.45, -7.9, 1.85)
for dx, dy, dz in ((.85, 1.25, .85), (1.25, .85, .85), (.85, .85, 1.25)):                             # the pearl: a stepped ball
    A.b(PC[1] - dy, PC[1] + dy, PC[0] - dx, PC[0] + dx, PC[2] - dz, PC[2] + dz, 'PE', 'leg.R')
A.b(-7.5, -5.2, -3.15, -1.75, 3.7, 5.5, 'L3', 'leg.R')
A.b(-8.6, -7.2, -3.1, -1.7, 3.55, 4.25, 'L1', 'leg.R')
A.b(-9.0, -6.9, -3.25, -1.65, 3.05, 3.65, 'L4', 'leg.R')
claws('leg.R', 2.45, -9.0, 2.7, -1)
A.s(-5.25, -4.6, 2.25, 2.75, 3.4, 4.9, 'R1', 'leg.%')                                                  # elbow fins
A.s(-7.05, -5.65, 3.1, 3.3, 4.0, 5.2, 'L1', 'leg.%')                                                 # a raised scale on each thigh

# the long body: up over a hump behind the neck, down into the dip, up again over the hips
S = [(0, -5.4, 4.9), (0, -3.6, 6.2), (0, -1.7, 6.3), (0, .1, 4.9), (0, 2.3, 3.1), (0, 4.9, 3.2), (0, 7.8, 4.9)]
A.chain('seg', S)
G = ((1.7, 3.2), (1.66, 3.1), (1.74, 3.3)) * 2                                    # girths: neighbours never share a face plane
tube('seg1', S[0], S[1], *G[0], fins=((.25, 1.0), (1.2, .7)))
for i in range(1, 6): tube('seg%d' % (i + 1), S[i], S[i + 1], *G[i])
# the tail lifts and curls to the left
T = [S[-1], (1.1, 9.6, 6.2), (2.6, 11.0, 7.8), (4.2, 11.8, 9.4), (4.2, 12.3, 13.9)]
A.chain('tail', T, 'seg6')
tube('tail1', T[0], T[1], 1.35, 2.6, fins=((0, .9),), plates=1)
tube('tail2', T[1], T[2], 1.05, 2.05, fins=((0, .7),), plates=1, side=False, ext=.8)
tube('tail3', T[2], T[3], .8, 1.55, fins=(), plates=1, side=False, ext=.6)

# hind legs
A.bone_lr('hind.%', (2.35, 7.3, 4.2), (2.35, 7.3, 0.7), 'seg6')
A.s(6.2, 8.5, 1.65, 3.2, 2.5, 5.3, 'L3', 'hind.%')
A.s(6.6, 8.1, 1.6, 3.0, 1.2, 2.55, 'L1', 'hind.%')
A.s(6.15, 8.25, 1.45, 3.15, .65, 1.25, 'L4', 'hind.%')
for sx, s in ((1, 'L'), (-1, 'R')): claws('hind.' + s, 2.3, 6.15, .68, sx)
A.s(8.45, 9.1, 2.25, 2.75, 3.2, 4.6, 'R1', 'hind.%')
A.s(6.6, 8.1, 3.15, 3.35, 3.3, 4.9, 'L1', 'hind.%')

# tail flame: a gold cuff, a tall rose tongue that leans back to a glowing tip, a gold heart, shorter gold tongues before and behind
TP = T[3]
A.turn(TP, 84)
def fl(u0, u1, x0, x1, w0, w1, key): A.b(TP[1] + u0, TP[1] + u1, TP[0] + x0, TP[0] + x1, TP[2] + w0, TP[2] + w1, key, 'tail4')
fl(-.4, .3, -.95, .95, -.95, .95, 'GD')
fl(.2, 1.5, -1.05, 1.05, -1.15, 1.15, 'R1')
fl(1.3, 2.5, -.9, .9, -1.3, .7, 'R1')
fl(2.3, 3.4, -.65, .65, -1.4, .05, 'R2')
fl(3.2, 4.0, -.45, .45, -1.6, -.55, 'R2')
fl(3.8, 4.6, -.28, .28, -1.85, -1.15, 'GF')
fl(.5, 2.0, -.6, .6, 1.1, 1.7, 'GD'); fl(1.8, 2.7, -.35, .35, .95, 1.5, 'GD2')
fl(.4, 1.4, -.6, .6, -1.8, -1.1, 'GD')
for sx in (1, -1): fl(.6, 1.9, sx * 1.0, sx * 1.17, -.6, .5, 'GD2')
A.unturn()

# clouds (z0, z1 = bottom, top), each on the joint above it so a swaying body keeps its feet on its cloud:
# under the front feet and the pearl, under the dip of the body, under the hind feet and the tail
for bone, puffs in (
        ('root', ((-8.7, -4.8, -.7, 3.9, 0, .7, 'CW'), (-9.6, -6.2, -4.2, -.4, 0, .62, 'CP'),
                  (-9.5, -8.2, -.9, 1.4, 0, .95, 'CW2'), (-9.2, -8.5, -.5, .9, .95, 1.3, 'CW'),
                  (-7.0, -5.0, 3.3, 4.5, 0, 1.25, 'CW'), (-6.6, -5.4, 3.5, 4.3, 1.25, 1.7, 'CW2'),
                  (-6.2, -4.4, -4.25, -3.1, 0, 1.3, 'CW'), (-5.9, -4.8, -4.05, -3.35, 1.3, 1.75, 'CP'),
                  (-4.9, -3.3, -1.6, 1.9, 0, 1.0, 'CP'))),
        ('seg5', ((1.5, 4.8, -3.4, 3.3, 0, .72, 'CW'), (2.2, 4.6, -2.5, 2.4, .72, 1.3, 'CW2'), (.5, 2.0, .6, 2.8, 0, .5, 'CW2'),
                  (2.0, 4.2, -4.25, -2.8, 0, 1.45, 'CP'), (2.4, 3.8, -4.05, -3.15, 1.45, 1.95, 'CW2'),
                  (2.6, 4.7, 2.8, 4.3, 0, 1.3, 'CP'), (3.0, 4.4, 3.0, 4.1, 1.3, 1.7, 'CW'))),
        ('seg6', ((5.4, 9.5, -3.9, 3.8, 0, .7, 'CW'),
                  (8.0, 9.7, -4.25, -3.3, 0, 1.1, 'CP'), (8.9, 10.6, -2.6, 1.6, 0, .5, 'CW2'),
                  (7.6, 9.7, 3.3, 4.5, 0, 1.2, 'CP'), (8.0, 9.3, 3.5, 4.3, 1.2, 1.6, 'CW2'),
                  (10.1, 12.6, 1.4, 4.6, 0, .85, 'CW'), (10.8, 12.1, 2.1, 3.8, .85, 1.35, 'CP')))):
    for y0, y1, x0, x1, z0, z1, k in puffs: A.b(y0, y1, x0, x1, z0, z1, k, bone)
globals().update(A.module())
