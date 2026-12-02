# Brachiosaurus (showpiece): Traits: front legs clearly longer than the hind legs, so the back steps down from high shoulders to the hips; a very long neck rising steeply in a gentle curve to a small head; a modest rounded bony arch over the snout in front of the eyes with a light coral-peach top; a blunt muzzle with pale peg-teeth lines, the mouth a little open; big friendly eyes that wrap the corners of the head so the face reads head-on; Legendary extra: a leafy treetop branch held crosswise in the mouth; pillar legs on short elephant feet, one claw on each front foot's inner toe; a short thick tail held off the ground with a slight curve; deep teal-blue hide with teal-navy bands across the back, neck, legs and tail, sand throat, chest and belly with scale rows.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Brachiosaurus', move='trot', tier='showpiece', rarity='Legendary', title='Brachiosaurus', note='Late Jurassic, about 154 to 150 million years ago')
A.tones('F', '3a7a8c').tones('C', 'e8dcb8').pal(MS='25566a', AC='f0a070', IR='6b4226', CL='f4ecd6', MO='c25a64', ST='7b5434', LF1='5fbf4a', LF2='3f9a3a')
A.smooth('ST', 'LF1', 'LF2')
A.body(-0.3, 10.2)


def block(y0, y1, hw, z0, z1, cap=0.4, side=2.0, climb=0.0):
    """one step of the torso: core, light top, cream belly (climbing up the flanks by `climb`), side steps"""
    A.b(y0, y1, -hw, hw, z0, z1, 'F1')
    A.b(y0 + .5, y1 - .5, -hw + .55, hw - .55, z1, z1 + cap, 'F2')
    if climb: A.b(y0 + .3, y1 - .3, -hw - .06, hw + .06, z0 - .45, z0 + climb, 'C1')
    else: A.b(y0 + .3, y1 - .3, -hw + .2, hw - .2, z0 - .45, z0, 'C1')
    A.s(y0 + .45, y1 - .45, hw, hw + .3, z0 + .5 + climb, z1 - side, 'F3')


def patch(y, w, hw, z1, cap=0.4, depth=1.4, bone='body', x=0.0, chw=None):
    """teal-navy band over the back: one box over the upper sides and the top edge, one over the light top"""
    chw = hw - .55 if chw is None else chw
    A.b(y, y + w, x - hw - .06, x + hw + .06, z1 - depth, z1 + .06, 'MS', bone)
    A.b(y, y + w, x - chw - .06, x + chw + .06, z1 + .1, z1 + cap + .06, 'MS', bone)


# ---- torso: three steps, high at the shoulders, low at the hips ----
block(-5.2, -1.2, 3.3, 8.0, 14.6)                  # shoulders
block(-1.6, 1.8, 3.15, 7.0, 13.2, climb=1.1)       # saddle: the cream belly shows between the legs
block(1.4, 4.6, 3.3, 5.9, 11.3)                    # hips
A.b(-5.5, -5.2, -2.4, 2.4, 8.6, 13.3, 'C1')        # cream chest ...
A.b(-5.75, -5.5, -1.7, 1.7, 9.0, 12.6, 'C2')       # ... with a lighter middle
for z in (9.5, 10.6, 11.7):
    A.b(-5.56, -5.5, -2.15, -1.7, z, z + 0.35, 'C3'); A.b(-5.56, -5.5, 1.7, 2.15, z, z + 0.35, 'C3')     # scale rows
    A.b(-5.81, -5.75, -1.45, 1.45, z, z + 0.35, 'C3')
for y, w in ((-4.6, 0.9), (-3.0, 0.7), (-1.9, 0.5)): patch(y, w, 3.3, 14.6)
for y, w in ((-0.6, 0.8), (0.65, 0.55)): patch(y, w, 3.15, 13.2)
for y, w in ((2.2, 0.7), (3.4, 0.6)): patch(y, w, 3.3, 11.3, depth=1.2)
A.b(4.6, 4.9, -2.8, 2.8, 6.4, 10.7, 'F3')          # rounded rump

# ---- legs: long front pillars, shorter hind legs ----
for sx, s in ((1, 'L'), (-1, 'R')):
    b = 'leg.' + s
    A.bone(b, (2.5 * sx, -3.3, 9.4), (2.5 * sx, -3.3, 0.0))
    A.b(-4.55, -2.05, 1.25 * sx, 3.75 * sx, 4.4, 9.8, 'F1', b)             # upper leg
    A.b(-4.4, -2.2, 1.4 * sx, 3.6 * sx, 1.1, 4.4, 'F1', b)                 # forearm pillar
    A.b(-4.65, -1.95, 1.15 * sx, 3.85 * sx, 3.9, 4.4, 'F3', b)             # elbow band
    for y0, z1 in ((-4.1, 7.5), (-3.0, 7.2)):
        A.b(y0, y0 + 0.5, 3.75 * sx, 3.81 * sx, 5.4, z1, 'MS', b)          # the bands run down the shoulder
    A.b(-4.8, -1.9, 1.15 * sx, 3.85 * sx, 0.0, 1.1, 'F3', b)               # short elephant foot
    A.b(-4.6, -2.1, 1.3 * sx, 3.7 * sx, 1.1, 1.35, 'F2', b)                # foot rim
    for gx in (2.25, 3.05):
        A.b(-4.85, -4.8, (gx - .05) * sx, (gx + .05) * sx, 0.0, 0.85, 'DK', b)   # toe grooves
    A.b(-5.15, -4.8, 1.25 * sx, 1.7 * sx, 0.25, 1.0, 'CL', b)             # the inner toe's claw
    A.b(-5.45, -5.15, 1.3 * sx, 1.65 * sx, 0.05, 0.62, 'CL', b)
    h = 'hind.' + s
    A.bone(h, (2.55 * sx, 3.0, 6.9), (2.55 * sx, 3.0, 0.0))
    A.b(1.5, 4.5, 1.25 * sx, 3.85 * sx, 3.4, 7.3, 'F1', h)                 # thigh
    A.b(1.9, 4.1, 3.85 * sx, 4.1 * sx, 4.0, 7.0, 'F3', h)                  # haunch
    for y0, z0 in ((2.25, 4.9), (3.35, 5.2)):
        A.b(y0, y0 + 0.45, 4.1 * sx, 4.16 * sx, z0, 6.8, 'MS', h)          # bands on the thigh
    A.b(1.95, 4.05, 1.45 * sx, 3.65 * sx, 1.0, 3.4, 'F1', h)               # shin
    A.b(1.8, 4.2, 1.3 * sx, 3.8 * sx, 2.9, 3.4, 'F3', h)                   # knee band
    A.b(1.6, 4.4, 1.2 * sx, 3.9 * sx, 0.0, 1.0, 'F3', h)                   # foot
    A.b(1.8, 4.2, 1.35 * sx, 3.75 * sx, 1.0, 1.25, 'F2', h)                # foot rim
    for cx in (1.7, 2.45, 3.2):
        A.b(1.25, 1.6, (cx - .22) * sx, (cx + .22) * sx, 0.0, 0.45, 'CL', h)  # toenails

# ---- neck: three bones rising steeply, sand throat with scale rows, teal-navy bands on the back half ----
def nk(a, c, w, d, key, bone, off=0.0, t0=0.0, t1=1.0, ext=0.0):
    L = math.dist(a, c); n = (0, (c[2] - a[2]) / L, -(c[1] - a[1]) / L)      # toward the back of the neck
    p = lambda t: tuple(a[i] + (c[i] - a[i]) * t + n[i] * off for i in range(3))
    A.limb(p(t0), p(t1), w, d, key, bone, ext)

P = [(0, -4.0, 13.0), (0, -5.95, 16.45), (0, -7.05, 19.45), (0, -7.5, 21.8)]
A.chain('neck', P)
for i, (w, d) in enumerate(((3.2, 3.4), (2.65, 2.85), (2.2, 2.4))):
    bn = 'neck%d' % (i + 1)
    nk(P[i], P[i + 1], w, d, 'F1', bn, ext=0.9)
    nk(P[i], P[i + 1], w - 0.8, 0.6, 'C1', bn, off=-d / 2 + 0.25, ext=0.9)        # throat
    for t in (0.3, 0.75):
        nk(P[i], P[i + 1], w - 1.2, 0.1, 'C3', bn, off=-d / 2 - 0.08, t0=t - 0.05, t1=t + 0.05)   # throat scale rows
    L = math.dist(P[i], P[i + 1])
    for t, hb in ((0.28, 0.28), (0.72, 0.22)):                                    # bands 0.56 and 0.44 studs wide
        nk(P[i], P[i + 1], w + 0.12, d / 2 + 0.1, 'MS', bn, off=d / 4 + 0.03, t0=t - hb / L, t1=t + hb / L)

# ---- head: skull with eye bulges, blunt muzzle, the bony arch with a coral-peach top ----
A.bone('head', (0, -7.5, 21.8), (0, -7.5, 23.4), 'neck3')
A.tilt((0, -7.5, 21.8), 6)                                                  # the head dips a little: a gentle giant looking down
A.b(-9.7, -7.0, -1.4, 1.4, 21.4, 23.1, 'F1', 'head')                        # skull
A.b(-9.3, -7.3, -1.0, 1.0, 23.1, 23.35, 'F2', 'head')
A.s(-9.3, -7.3, 1.4, 1.6, 21.5, 22.0, 'F3', 'head')                         # cheeks
A.b(-11.9, -9.7, -1.15, 1.15, 21.4, 22.8, 'F1', 'head')                     # snout
A.b(-12.15, -11.9, -0.95, 0.95, 21.6, 22.6, 'F1', 'head')                   # blunt muzzle
A.s(-12.2, -12.15, 0.35, 0.65, 22.25, 22.45, 'DK', 'head')                  # nostrils
A.b(-12.0, -11.85, -1.0, 1.0, 21.4, 21.6, 'TG', 'head')                     # peg teeth line
A.s(-11.85, -10.5, 1.15, 1.2, 21.4, 21.6, 'TG', 'head')
A.b(-11.55, -9.2, -0.95, 0.95, 22.8, 23.7, 'F1', 'head')                    # the bony arch: rounded steps ...
A.b(-11.3, -9.45, -0.75, 0.75, 23.7, 24.15, 'AC', 'head')                   # ... with a warm top
A.b(-11.0, -9.75, -0.45, 0.45, 24.15, 24.33, 'F2', 'head')
A.b(-11.62, -11.55, -0.6, 0.6, 23.05, 23.65, 'AC', 'head')
A.s(-9.9, -8.5, 1.05, 1.9, 22.0, 23.4, 'F1', 'head')                        # eye bulges
A.eyes_side(1.9, -9.9, 22.1, d=1.25, h=1.2, iris='IR')                      # big eyes on the sides ...
A.eyes(-9.9, 1.12, 22.1, w=0.86, h=1.2, iris='IR', blush=None)              # ... wrapping round to the front
A.b(-11.85, -8.4, -0.9, 0.9, 21.34, 21.4, 'MO', 'head')                    # palate
A.bone('jaw', A.tp((0, -8.1, 21.4)), A.tp((0, -11.9, 21.2)), 'head')
A.tilt((0, -8.1, 21.4), 9)                                                  # mouth a little open: a gentle smile
A.b(-11.95, -8.1, -1.05, 1.05, 20.95, 21.4, 'F3', 'jaw')
A.b(-11.6, -8.4, -0.7, 0.7, 20.75, 20.95, 'C1', 'jaw')
A.b(-11.6, -8.5, -0.8, 0.8, 21.4, 21.46, 'MO', 'jaw')                      # mouth floor
A.b(-12.0, -11.8, -0.95, 0.95, 21.4, 21.56, 'TG', 'jaw')                   # lower peg teeth line
A.untilt()
# Legendary extra: a leafy branch from the treetops, held crosswise in the mouth (on the jaw bone, clamped between the
# jaws); leaf clusters at the ends and beside the jaw stay below the eye line, so both eyes still show head-on
A.b(-10.55, -10.1, -3.0, 3.0, 21.0, 21.45, 'ST', 'jaw')                   # brown stem
for y0, y1, x0, x1, z0, z1, k in (
        (-10.95, -9.75, 2.35, 3.15, 21.1, 21.75, 'LF2'), (-10.8, -9.9, 2.6, 3.45, 21.75, 22.15, 'LF1'),        # left end: a spray stepping up and out
        (-10.65, -10.05, 2.95, 3.6, 22.15, 22.45, 'LF2'), (-10.7, -10.05, 2.45, 2.95, 20.75, 21.1, 'LF1'),
        (-10.95, -9.75, -3.15, -2.35, 20.7, 21.35, 'LF2'), (-10.8, -9.9, -3.45, -2.6, 20.3, 20.7, 'LF1'),     # right end: drooping down and out
        (-10.65, -10.05, -3.6, -2.95, 20.0, 20.3, 'LF2'), (-10.7, -10.1, -2.9, -2.45, 21.35, 21.65, 'LF1'),
        (-10.75, -10.0, 1.25, 1.75, 21.35, 21.7, 'LF1'), (-10.6, -10.15, 1.3, 1.7, 20.65, 21.0, 'LF2'),        # small leaves by the mouth corners,
        (-10.75, -9.95, -1.8, -1.25, 20.5, 21.1, 'LF1'), (-10.6, -10.1, -1.7, -1.35, 20.2, 20.5, 'LF2')):      # all below the eye line
    A.b(y0, y1, x0, x1, z0, z1, k, 'jaw')
A.untilt()

# ---- tail: short and thick, held off the ground, curving a little to the right ----
A.chain('tail', [(0, 4.6, 8.9), (-0.2, 6.6, 8.6), (-0.6, 8.4, 8.2), (-1.1, 9.8, 7.8), (-1.6, 10.9, 7.6)])
A.b(4.5, 6.7, -2.2, 2.2, 6.8, 10.2, 'F1', 'tail1')
A.b(4.9, 6.3, -1.6, 1.6, 10.2, 10.5, 'F2', 'tail1')
A.b(4.8, 6.4, -1.7, 1.7, 6.5, 6.8, 'C1', 'tail1')
A.b(6.7, 8.5, -1.85, 1.25, 7.0, 9.5, 'F1', 'tail2')
A.b(7.0, 8.2, -1.35, 0.75, 9.5, 9.75, 'F2', 'tail2')
A.b(6.9, 8.3, -1.4, 0.8, 6.75, 7.0, 'C1', 'tail2')
A.b(8.5, 9.9, -1.7, 0.1, 7.1, 8.7, 'F1', 'tail3')
A.b(8.7, 9.7, -1.25, -0.35, 8.7, 8.9, 'F2', 'tail3')
A.b(8.7, 9.7, -1.3, -0.3, 6.9, 7.1, 'C1', 'tail3')
A.b(9.9, 11.0, -2.05, -0.75, 7.2, 8.3, 'F3', 'tail4')
patch(5.3, 0.6, 2.2, 10.2, cap=0.3, depth=1.4, bone='tail1', chw=1.6)
patch(7.3, 0.5, 1.55, 9.5, cap=0.25, depth=1.1, bone='tail2', x=-0.3, chw=1.05)
patch(9.05, 0.45, 0.9, 8.7, cap=0.2, depth=0.8, bone='tail3', x=-0.8, chw=0.45)
globals().update(A.module())
