# Peacock Deer: Traits: an upright half-circle fan of seven emerald-and-teal feathers standing behind it, each ending in an eye spot (a gold ring round a glowing blue centre); a slender royal-blue deer with a teal-green sheen on its neck and a cream belly and muzzle; golden antlers and a crest of three tufts.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('PeacockDeer', move='trot', rarity='Epic', title='Peacock Deer',
           note='A deer with a peacock tail: the fan of seven feathers stands upright behind it, one tail bone per feather.')
A.tones('F', '2843ba').tones('T', '17a7a0').tones('G', '1fb364').tones('C', 'f6ecd0').pal(GD='f6c53a', GD2='ffe58a', IR='ffcf3a').glows(BG='2244ff')
A.smooth('GD', 'GD2')
def add(a, b, k=1.0): return tuple(a[i] + b[i] * k for i in range(3))
A.body(0.1, 3.8)
A.legs('leg.%', 0.75, -1.3, 3.1, w=0.7, d=0.7, key='F1', paw='F4', paw_h=0.45, toes=0, grow=0.05, fwd=0.1)
A.legs('hind.%', 0.75, 1.5, 3.1, w=0.7, d=0.7, key='F1', paw='F4', paw_h=0.45, toes=0, grow=0.05, fwd=0.1)
A.loaf(-1.8, 2.0, 1.2, 2.6, 4.9, 'F', belly=0.5, belly_key='C1')        # the cream belly is deep enough to show from the side
A.s(1.0, 1.9, 1.2, 1.55, 3.3, 4.5, 'F3', 'hind.%')                         # haunch
A.b(-2.16, -1.75, -0.6, 0.6, 2.95, 3.75, 'C1')                             # cream chest
A.b(2.3, 2.36, -0.5, 0.5, 3.45, 4.05, 'C1')                                # cream rump patch under the fan
A.bone('neck1', (0, -1.5, 4.4), (0, -2.3, 6.3))
A.limb((0, -1.4, 4.1), (0, -2.35, 6.4), 1.15, 1.15, 'F1', 'neck1')
A.limb((0, -2.12, 4.2), (0, -2.83, 5.93), 0.95, 0.4, 'T1', 'neck1')        # the sheen: teal down the throat ...
A.limb((0, -2.56, 4.65), (0, -2.92, 5.53), 0.5, 0.3, 'G1', 'neck1')        # ... with a green glint on it ...
A.limbs((0.595, -1.59, 4.56), (0.595, -2.28, 6.23), 0.3, 0.7, 'T1', 'neck1')   # ... and teal on the sides
A.bone('head', (0, -2.3, 6.3), (0, -2.3, 7.8), 'neck1')
A.loaf(-4.0, -1.9, 1.3, 5.9, 7.9, 'F', bone='head', front=0, side=0)
A.b(-4.9, -4.0, -0.75, 0.75, 6.0, 6.9, 'C1', 'head')                       # muzzle
A.b(-5.05, -4.9, -0.3, 0.3, 6.55, 6.9, 'NS', 'head')
A.b(-4.96, -4.9, -0.3, 0.3, 6.18, 6.32, 'DK', 'head')                      # mouth
A.eyes(-4.0, 0.35, 6.75, w=0.8, h=0.85, blush=None)
A.bone_lr('ear.%', (1.3, -2.6, 7.2), (2.4, -2.6, 7.5), 'head')
A.s(-2.9, -2.4, 1.3, 2.3, 6.95, 7.45, 'F1', 'ear.%')
A.s(-2.96, -2.9, 1.45, 2.15, 7.0, 7.4, 'C1', 'ear.%')
for sx in (1, -1):                                                         # golden antlers, paler tips
    A.limb((0.85 * sx, -2.7, 7.6), (1.35 * sx, -2.5, 9.0), 0.5, 0.5, 'GD', 'head')
    A.limb((1.3 * sx, -2.52, 8.85), (1.5 * sx, -2.45, 9.75), 0.4, 0.4, 'GD2', 'head')
    A.limb((1.15 * sx, -2.6, 8.3), (2.1 * sx, -2.9, 8.95), 0.4, 0.4, 'GD', 'head')
    A.limb((1.0 * sx, -2.7, 8.0), (1.3 * sx, -3.55, 8.7), 0.4, 0.4, 'GD', 'head')        # brow tine, pointing forward
for x in (0.0, 0.62, -0.62):                                               # crest: three tufts with glowing tips
    top = (x, -3.05, 9.0 - 0.5 * abs(x)); foot = (x * 0.35, -3.2, 7.85)
    A.limb(foot, top, 0.26, 0.26, 'F3', 'head')
    A.limb(add(top, (0, 0, 1), -0.12), add(top, (0, 0, 1), 0.33), 0.44, 0.36, 'BG', 'head')

# the peacock tail: a half circle of seven feathers standing behind the rump, one bone each. The placeholder clips turn the tail bones
# by their number and the review pictures are taken at the end of the Move clip: in this order the right feathers and the left
# feathers both end up a little further back there, so the fan stays even.
O = (0.0, 2.25, 4.7)
A.b(2.0, 2.65, -0.85, 0.85, 4.1, 5.35, 'G3')                               # where the feathers grow from
def ray(ang):                                                              # the side feathers lean further back than the middle one
    a = math.radians(ang); b = math.radians(8 + 12 * abs(ang) / 90)
    return (math.sin(a) * math.cos(b), math.sin(b), math.cos(a) * math.cos(b))
def blade(r, t0, t1, width, thick, key, bone, back=0.0):
    a = add(add(O, r, t0), (0, 1, 0), back); c = add(add(O, r, t1), (0, 1, 0), back)
    if abs(r[2]) < 0.95: A.limb(a, c, thick, width, key, bone)             # limb() takes its width across the horizontal: for a leaning blade that is the thin side
    else: A.limb(a, c, width, thick, key, bone)
for ang, bn in ((-90, 'tail1'), (-30, 'tail2'), (-60, 'tail3'), (0, 'tail4'), (90, 'tail5'), (60, 'tail6'), (30, 'tail7')):
    r = ray(ang)
    A.bone(bn, O, add(O, r, 5.8))
    blade(r, 0.5, 3.0, 1.0, 0.5, 'G1', bn)                                 # stepped feather: emerald, then wider teal ...
    blade(r, 2.8, 4.3, 1.5, 0.6, 'T1', bn)
    blade(r, 4.2, 5.8, 1.6, 0.7, 'GD', bn)                                 # ... then the eye: gold ring, glowing blue centre
    blade(r, 4.6, 5.4, 0.8, 0.84, 'BG', bn)
for ang, bn in ((15, 'tail4'), (-15, 'tail4'), (45, 'tail6'), (-45, 'tail3'), (75, 'tail5'), (-75, 'tail1')):
    blade(ray(ang), 0.6, 3.7, 1.3, 0.4, 'G3', bn, back=0.15)               # darker short feathers fill the fan between them
A.target = (0, 1.25, 5.25)                                                 # preview only: aim the camera further back, or the 3/4 view cuts the fan off at the edge of the picture
globals().update(A.module())
