# Jingle Reindeer (Christmas sample, Rare): Traits: 1 big branched reindeer antlers wound with warm fairy lights (glowing
# bulbs on every tine tip and along the beams), one brow tine reaching forward over the face on the left only, like a
# real reindeer's; 2 a red leather harness round the chest and a collar at the neck, hung with gold jingle bells (the
# Rare second material: smooth red leather and gold), a big bell at the chest; 3 a brown reindeer with a shaggy cream
# neck mane, a cream muzzle, rump and tail, dark hooves. Glow (Rare): the fairy lights only, one hue.
# Christmas event animal (Max approved 2026-12-09, through the master chat): on the event list (events.csv), not the
# roster; packed into the kit with event = "Christmas2026".
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('JingleReindeer', move='trot', rarity='Rare', title='Jingle Reindeer',
           note="Pulls nothing at all, but jingles the whole way")
A.tones('F', 'a0704a').tones('C', 'f2e6cf').pal(AN='dcc08f', AN2='bf9a68', HF='3a2a20', HR='c4262f', BE='f2c23c', IR='3a2418').glows(LT='ffe28a')
A.smooth('HR', 'BE', 'AN', 'AN2')
A.body(0.1, 3.8)
A.legs('leg.%', 0.75, -1.3, 3.1, w=0.75, d=0.75, key='F3', paw='HF', paw_h=0.45, toes=2, grow=0.08, fwd=0.1)
A.legs('hind.%', 0.75, 1.5, 3.1, w=0.75, d=0.75, key='F3', paw='HF', paw_h=0.45, toes=2, grow=0.08, fwd=0.1)
A.loaf(-1.8, 2.0, 1.2, 2.8, 4.9, 'F', belly_key='C1')
A.s(1.0, 1.9, 1.2, 1.55, 3.3, 4.5, 'F3', 'hind.%')                         # haunch
A.b(2.25, 2.4, -0.85, 0.85, 3.35, 4.55, 'C1')                              # cream rump patch
# neck with a shaggy cream mane under the throat
A.bone('neck1', (0, -1.5, 4.4), (0, -2.3, 6.3))
A.limb((0, -1.4, 4.1), (0, -2.35, 6.4), 1.2, 1.2, 'F1', 'neck1')
A.limb((0, -1.95, 3.95), (0, -2.85, 6.15), 0.95, 0.55, 'C1', 'neck1')      # mane ...
A.b(-2.75, -1.95, -0.55, 0.55, 3.55, 4.35, 'C1', 'neck1')                  # ... hanging shaggy under the throat
# head
A.bone('head', (0, -2.3, 6.3), (0, -2.3, 7.8), 'neck1')
A.loaf(-4.0, -1.9, 1.3, 5.9, 7.9, 'F', bone='head', front=0, side=0)
A.b(-4.9, -4.0, -0.75, 0.75, 6.0, 6.9, 'C1', 'head')                       # muzzle
A.b(-5.05, -4.9, -0.35, 0.35, 6.5, 6.9, 'NS', 'head')                      # nose
A.eyes(-4.0, 0.35, 6.75, w=0.8, h=0.85, bw=0.12)
A.bone_lr('ear.%', (1.3, -2.6, 7.2), (2.3, -2.6, 7.4), 'head')
A.s(-2.9, -2.4, 1.3, 2.2, 6.95, 7.4, 'F1', 'ear.%')
A.s(-2.96, -2.9, 1.45, 2.05, 7.05, 7.3, 'C1', 'ear.%')
# antlers: a main beam up, back and out, tines forward, fairy-light bulbs on the tips and along the beam
LIGHTS = []
for sx in (1, -1):
    B = [(0.6 * sx, -2.6, 7.6), (1.2 * sx, -2.3, 8.8), (1.8 * sx, -2.2, 9.9), (2.3 * sx, -2.55, 10.9)]
    for i in range(3):
        A.limb(B[i], B[i + 1], 0.48 - 0.06 * i, 0.48 - 0.06 * i, 'AN', 'head', extend=0.2)
    A.limb(B[3], (2.45 * sx, -2.2, 11.5), 0.3, 0.3, 'AN2', 'head', extend=0.1)      # top tine
    A.limb((1.15 * sx, -2.35, 8.7), (1.35 * sx, -3.35, 9.5), 0.32, 0.32, 'AN2', 'head', extend=0.1)   # front tines
    A.limb((1.75 * sx, -2.25, 9.8), (2.35 * sx, -3.1, 10.5), 0.3, 0.3, 'AN2', 'head', extend=0.1)
    LIGHTS += [(2.45 * sx, -2.2, 11.55), (1.37 * sx, -3.42, 9.55), (2.38 * sx, -3.15, 10.55), (0.95 * sx, -2.42, 8.3), (1.55 * sx, -2.24, 9.4), (2.08 * sx, -2.36, 10.45)]
A.limb((0.75, -2.75, 7.9), (0.45, -3.75, 8.35), 0.32, 0.32, 'AN2', 'head', extend=0.1)     # brow tine, left only
LIGHTS.append((0.43, -3.82, 8.38))
for x, y, z in LIGHTS:
    A.b(y - 0.21, y + 0.21, x - 0.21, x + 0.21, z - 0.21, z + 0.21, 'LT', 'head')
# harness: a red band round the chest with gold bells, a collar with a big bell at the chest
A.b(-1.5, -1.12, -1.56, 1.56, 2.72, 4.98, 'HR')
for z in (3.15, 3.95):
    A.s(-1.47, -1.15, 1.54, 1.86, z - 0.17, z + 0.17, 'BE')
A.b(-1.47, -1.15, -0.17, 0.17, 2.4, 2.74, 'BE')
A.b(-2.2, -1.6, -0.78, 0.78, 4.35, 4.95, 'HR', 'neck1')                    # collar
A.b(-2.42, -2.1, -0.24, 0.24, 3.95, 4.42, 'BE', 'neck1')                   # the big bell
A.b(-2.47, -2.4, -0.1, 0.1, 4.0, 4.12, 'DK', 'neck1')                      # its slot
# tail: a short cream tuft
A.bone('tail1', (0, 2.0, 4.4), (0, 2.8, 4.7))
A.b(2.2, 2.8, -0.42, 0.42, 4.05, 4.95, 'C1', 'tail1')
globals().update(A.module())
