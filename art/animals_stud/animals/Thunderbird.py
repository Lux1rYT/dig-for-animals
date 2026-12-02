# Thunderbird (showpiece, Mythic): a storm bird of legend perched on its own storm cloud. Traits: 1 huge raised wings, storm blue on top, whose long outer feathers are solid yellow zigzag lightning bolts with glowing tips; 2 a storm-dark indigo body under a pale gold head with a silver hooked beak open in a screech, glowing eyes and a zigzag crest; 3 a forked lightning-bolt tail and gold feet whose dark talons grip a stepped grey-white storm cloud.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Thunderbird', move='flap', tier='showpiece', rarity='Mythic', title='Thunderbird', note='A storm bird of legend')
A.tones('B', '36478a').tones('W', '5a6fb0').tones('G', 'ffcf3a').tones('C', 'd5dae6')
A.pal(Y1='fff27a', BK='b8c0d2', BK2='dfe4ee', BK3='6a7390', CL='2b2430', MO='8a2c3c').glows(GL='fff27a')
A.smooth('Y1')                                                             # the bolts are clean energy, narrower than a stud
A.body(0.2, 4.2)


def lerp(p, q, t): return tuple(p[i] + (q[i] - p[i]) * t for i in range(3))
def at(x, p, q): return lerp(p, q, (x - p[0]) / (q[0] - p[0]))          # the point of the arm p -> q at this x


def stroke(p, q, y, w, t, key, bone, sx, ext=0.0):
    """a flat bar from p to q (x, z) in the plane y .. y + t, w wide: one stroke of a lightning bolt"""
    (x0, z0), (x1, z1) = p, q
    ry = math.degrees(math.atan2(x0 - x1, z0 - z1))
    A.rb(((x0 + x1) / 2 * sx, y + t / 2, (z0 + z1) / 2), (w, t, math.hypot(x1 - x0, z1 - z0) + ext), key, bone, rot=(0, ry * sx, 0))


# ---- the storm cloud: stepped grey-white puffs with a dark underside, on the root so it stays put ----
def puff(y0, y1, x0, x1, h, top=0.3):
    A.b(y0, y1, x0, x1, 0, h, 'C1', 'root')
    A.b(y0 - .07, y1 + .07, x0 - .07, x1 + .07, 0, .45, 'C4', 'root')                 # dark underside band
    A.b(y0 + top, y1 - top, x0 + top, x1 - top, h - .05, h + .4, 'C2', 'root')        # light top


puff(-2.4, 2.4, -2.2, 2.2, 1.5, top=0.45)                                  # the core: the bird stands on its top
puff(-1.8, 1.0, 2.1, 3.3, 1.2)
puff(-0.8, 1.9, -3.3, -2.1, 1.35)
puff(-3.1, -2.3, -1.6, 1.0, 1.0)
puff(2.3, 3.4, -1.3, 1.9, 1.15)
A.b(0.5, 2.15, -1.7, -0.35, 1.8, 2.5, 'C1', 'root')                       # higher puffs on top, behind the feet
A.b(0.65, 1.95, -1.5, -0.6, 2.45, 2.75, 'C2', 'root')
A.b(0.9, 2.6, 0.3, 1.65, 1.8, 2.3, 'C1', 'root')
A.b(-0.45, 1.25, -2.85, -1.95, 1.3, 2.05, 'C1', 'root')
for p, q, w in (((3.25, 1.15), (3.85, 0.85), 0.45), ((3.85, 0.85), (3.45, 0.66), 0.36), ((3.45, 0.66), (4.1, 0.38), 0.36)):
    stroke(p, q, 0.35, w, 0.4, 'Y1', 'root', -1, ext=0.3)                   # a spark zapping out of the cloud's right side

# ---- legs: dark feathered thighs and gold shanks on the leg bones; the gold feet and dark talons grip the cloud, so they
#      stay on the root with it (the shank is sunk into the foot, so it stays on it while the legs swing in the clips) ----
for sx, s in ((1, 'L'), (-1, 'R')):
    lg = 'leg.' + s
    A.bone(lg, (1.0 * sx, 0.0, 4.0), (1.0 * sx, -0.9, 1.9))
    A.b(-1.1, 0.7, 0.35 * sx, 1.7 * sx, 3.0, 4.5, 'B3', lg)                              # feathered thigh
    A.b(-1.25, -0.6, 0.72 * sx, 1.38 * sx, 1.85, 3.05, 'G1', lg)                         # shank
    A.b(-1.95, -0.2, 0.3 * sx, 1.8 * sx, 1.8, 2.15, 'G1', 'root')                        # foot
    for cx, ln in ((0.47, 0.55), (1.05, 0.66), (1.63, 0.55)):                          # talons hooked over the edge
        A.b(-1.75 - ln, -1.85, (cx - .2) * sx, (cx + .2) * sx, 1.7, 2.1, 'CL', 'root')
        A.b(-1.9 - ln, -1.6 - ln, (cx - .14) * sx, (cx + .14) * sx, 1.3, 1.95, 'CL', 'root')
    A.b(-0.25, 0.4, 0.88 * sx, 1.24 * sx, 1.6, 2.0, 'CL', 'root')                        # back talon

# ---- torso: storm-dark indigo, a storm-blue chest ----
A.loaf(-1.3, 1.5, 1.5, 3.4, 7.8, 'B', front=0)
A.b(-1.85, -1.25, -1.15, 1.15, 5.5, 7.45, 'W1')                           # rounded breast: wide on top ...
A.b(-1.7, -1.25, -0.8, 0.8, 4.0, 5.55, 'W1')                               # ... narrow toward the belly
A.b(-2.1, -1.8, -0.65, 0.65, 5.85, 7.1, 'W2')

# ---- neck and head: pale gold head, silver hooked beak open in a screech, glowing eyes front and side ----
A.bone('neck1', (0, -0.5, 7.3), (0, -1.1, 8.7))
A.b(-1.7, 0.5, -1.0, 1.0, 7.3, 9.0, 'B1', 'neck1')
A.bone('head', (0, -1.1, 8.7), (0, -1.1, 10.5), 'neck1')
A.head_scale(1.12, (0, -1.1, 8.7))                                        # a bigger head reads from far
A.b(-3.2, -0.5, -1.55, 1.55, 8.65, 10.8, 'G1', 'head')                     # skull
A.b(-2.95, -0.55, -1.3, 1.3, 8.2, 8.7, 'G4', 'head')                       # stepped jaw line underneath
A.b(-2.8, -0.9, -1.15, 1.15, 10.8, 11.1, 'G2', 'head')
A.b(-0.55, -0.15, -1.2, 1.2, 8.5, 10.4, 'G3', 'head')                      # back of the head
A.s(-2.9, -0.8, 1.5, 1.65, 8.75, 9.35, 'G3', 'head')                       # cheek steps
A.limb((0, -0.5, 9.7), (0, 0.85, 8.35), 1.0, 0.5, 'G1', 'head', extend=0.3)               # jagged hackles down the nape
for sx in (1, -1):
    A.limb((0.8 * sx, -0.7, 9.4), (1.15 * sx, 0.5, 8.05), 0.7, 0.45, 'G3', 'head', extend=0.3)
A.b(-4.4, -3.15, -0.55, 0.55, 9.3, 10.15, 'BK', 'head')                    # hooked beak
A.b(-4.85, -4.4, -0.4, 0.4, 8.65, 10.0, 'BK3', 'head')
A.b(-4.2, -3.15, -0.35, 0.35, 10.15, 10.35, 'BK2', 'head')
A.b(-3.95, -3.15, -0.4, 0.4, 8.85, 9.35, 'MO', 'head')                     # open mouth
A.bone('jaw', (0, -3.15, 9.2), (0, -4.3, 9.0), 'head')
A.tilt((0, -3.15, 9.2), 20)
A.b(-4.25, -3.1, -0.45, 0.45, 8.8, 9.2, 'BK', 'jaw')
A.untilt()
A.eyes_glow(-3.05, 0, 9.6, w=1.05, h=0.55, key='GL', side=1.55, brow='B1')
A.eyes_glow(-3.2, 0.72, 9.6, w=0.75, h=0.55, key='GL', brow='B1')
for x, k in ((0, 1.0), (0.5, 0.7), (-0.5, 0.7)):                          # crest: three zigzag plumes swept back, the middle one tallest
    c = [(x, -2.0, 10.9), (x * 1.2, -2.0 + 1.4 * k, 10.9 + 1.05 * k), (x * 1.3, -1.45 + 1.4 * k, 10.45 + 1.05 * k), (x * 1.5, -1.45 + 2.85 * k, 10.85 + 1.45 * k)]
    A.limb(c[0], c[1], 0.75 if x == 0 else 0.6, 0.6, 'B1', 'head', extend=0.35)
    A.limb(c[1], c[2], 0.6 if x == 0 else 0.5, 0.55, 'B1', 'head', extend=0.35)
    A.limb(c[2], c[3], 0.55 if x == 0 else 0.45, 0.5, 'Y1' if x == 0 else 'B1', 'head', extend=0.2)   # one bright tip, not a crown

# ---- wings: raised and swept back; storm-blue arms and coverts, indigo inner feathers, four lightning bolts outside ----
S, W, T = (1.5, 0.4, 7.0), (6.3, 1.6, 10.2), (11.3, 3.4, 12.0)


def bolt(x, y, top, bot, zig, sx, bone):
    """a lightning-bolt feather: a long stroke down and out, a short jog back in, a long stroke out to a glowing point"""
    B, C, D = (x + .55, zig), (x - .25, zig - .35), (x + .5, bot)
    k = 1 - .75 / math.dist(C, D); E = (C[0] + (D[0] - C[0]) * k, C[1] + (D[1] - C[1]) * k)
    stroke((x, top), B, y, .78, .46, 'Y1', bone, sx, ext=.35)
    stroke(B, C, y + .02, .58, .44, 'Y1', bone, sx, ext=.5)
    stroke(C, E, y, .7, .46, 'Y1', bone, sx, ext=.3)
    stroke(E, D, y + .06, .44, .34, 'GL', bone, sx, ext=.1)


for sx, s in ((1, 'L'), (-1, 'R')):
    wi, wo = 'wing.' + s, 'wingtip.' + s
    P = lambda p: (p[0] * sx, p[1], p[2])
    A.bone(wi, P(S), P(W))
    A.bone(wo, P(W), P(T), wi)
    A.limb(P((1.2, 0.4, 6.8)), P((6.5, 1.65, 10.26)), 1.3, 1.0, 'W1', wi)
    A.limb(P((6.1, 1.55, 10.15)), P((11.4, 3.43, 12.04)), 1.1, 0.8, 'W1', wo)
    for i, (x, bot) in enumerate(((2.4, 6.0), (3.5, 5.7), (4.6, 5.4), (5.7, 5.1))):     # inner feathers
        _, y, z = at(x, S, W); dy = (0.1 if i % 2 else -0.05) - 0.24
        A.b(y + dy, y + dy + .48, (x - .5) * sx, (x + .5) * sx, z - 1.1, z + .05, 'W3', wi)
        A.b(y + dy + .05, y + dy + .5, (x - .48) * sx, (x + .48) * sx, bot, z - 1.1, 'B1', wi)
    for i, (x, bot, zig) in enumerate(((6.85, 4.6, 7.8), (8.2, 4.4, 7.0), (9.55, 4.9, 8.5), (10.9, 5.9, 7.7))):   # lightning bolts
        _, y, z = at(x, W, T); dy = (0.1 if i % 2 else -0.05) - 0.24
        A.b(y + dy, y + dy + .48, (x - .5) * sx, (x + .5) * sx, z - .95, z + .05, 'W3', wo)
        bolt(x, y + dy + .03, z - .85, bot, zig, sx, wo)

# ---- tail: a storm-blue fan that forks into two lightning bolts ----
A.chain('tail', [(0, 1.3, 4.3), (0, 3.9, 3.6), (0, 5.6, 3.6), (0, 7.6, 3.6)])
A.limb((0, 1.1, 4.6), (0, 4.1, 3.6), 2.1, 0.55, 'W1', 'tail1')
for sx, k in ((1, 1.0), (-1, 0.82)):                                     # the right fork is the shorter one
    A.limb((0.75 * sx, 1.3, 4.35), (1.35 * sx, 3.9, 3.45), 0.9, 0.48, 'B1', 'tail1')
    F = [(0.4 * sx, 3.7, 3.8)] + [(x * sx, 3.7 + (y - 3.7) * k, z) for x, y, z in ((1.0, 4.9, 4.5), (1.35, 5.6, 3.5), (1.95, 7.1, 4.2), (2.25, 7.8, 3.8))]
    A.limb(F[0], F[1], 0.62, 0.5, 'Y1', 'tail2', extend=0.3)
    A.limb(F[1], F[2], 0.62, 0.5, 'Y1', 'tail2', extend=0.3)
    A.limb(F[2], F[3], 0.55, 0.48, 'Y1', 'tail3', extend=0.3)
    A.limb(F[3], F[4], 0.42, 0.4, 'GL', 'tail3', extend=0.15)
globals().update(A.module())
