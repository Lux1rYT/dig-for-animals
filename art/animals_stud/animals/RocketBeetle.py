# Rocket Beetle (imaginary, space): Traits: 1 two thruster nozzles at the back blowing stepped flames, yellow at the nozzle and orange to the tip; 2 wing cases built as a domed red rocket shell with a white band, a nose cone, a small fin and round portholes; 3 two antennae, six navy legs, big friendly eyes.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('RocketBeetle', move='scuttle', rarity='Uncommon', title='Rocket Beetle')
A.tones('R', 'e8423a').tones('K', '2a3348').tones('W', 'f6f4ee').pal(FY='ffe45a', FO='ff8a1e', MO='ff8fa8')   # Uncommon: no glow, bright solid flames
A.smooth('FY', 'FO')
A.body(0.0, 1.6)
A.loaf(-1.4, 1.5, 1.6, 1.0, 3.1, 'R', cap2=0.3, front=0, back=0, belly_key='K1')   # the rocket shell (wing cases)
A.b(0.75, 1.3, -1.67, 1.67, 1.23, 2.87, 'W1')                              # white band round the shell
A.b(0.75, 1.22, -1.97, 1.97, 1.53, 2.57, 'W3')
A.b(0.75, 1.22, -1.22, 1.22, 2.75, 3.17, 'W2')
A.b(-2.0, -1.35, -1.15, 1.15, 1.6, 2.7, 'W1')                              # nose cone: white ring, red cone, white tip
A.b(-2.5, -1.95, -0.75, 0.75, 1.8, 2.5, 'R1')
A.b(-3.0, -2.45, -0.38, 0.38, 1.95, 2.35, 'W1')
A.b(0.3, 1.15, -0.28, 0.28, 3.05, 3.65, 'R1')                              # small fin, swept back
A.b(0.6, 1.35, -0.28, 0.28, 3.65, 4.0, 'R1')
A.b(0.95, 1.5, -0.28, 0.28, 4.0, 4.25, 'W1')
A.s(-0.9, 0.1, 1.88, 1.97, 1.72, 2.38, 'W1'); A.s(-0.73, -0.07, 1.88, 1.97, 1.55, 2.55, 'W1')   # round portholes
A.s(-0.65, -0.15, 1.97, 2.03, 1.8, 2.3, 'K1')
for sx in (1, -1):                                                         # two thrusters; each flame steps down from the nozzle to a point
    A.b(1.45, 1.8, 0.425 * sx, 1.275 * sx, 1.625, 2.475, 'K3')
    A.b(1.75, 2.2, 0.25 * sx, 1.45 * sx, 1.45, 2.65, 'K1')
    A.b(2.15, 2.6, 0.275 * sx, 1.425 * sx, 1.475, 2.625, 'FY')
    A.b(2.6, 3.05, 0.425 * sx, 1.275 * sx, 1.635, 2.465, 'FO')
    A.b(3.05, 3.45, 0.575 * sx, 1.125 * sx, 1.775, 2.325, 'FO')
    A.b(3.45, 3.75, 0.71 * sx, 0.99 * sx, 1.91, 2.19, 'FO')
A.bone('head', (0, -1.6, 1.1), (0, -1.6, 2.3))
A.b(-2.7, -1.2, -1.2, 1.2, 0.3, 1.85, 'K1', 'head')
A.eyes(-2.7, 0.17, 0.65, w=0.85, h=0.8, style='white', blush=None)         # big friendly eyes, low on the face
A.b(-2.75, -2.7, -0.25, 0.25, 0.42, 0.5, 'MO', 'head'); A.s(-2.75, -2.7, 0.25, 0.35, 0.5, 0.58, 'MO', 'head')   # smile
for sx, s in ((1, 'L'), (-1, 'R')):
    a = 'antenna.' + s                                                     # antennae from the top of the head, beside the cone
    A.bone(a, (1.1 * sx, -2.1, 1.8), (1.8 * sx, -2.75, 3.3), 'head')
    A.limb((1.1 * sx, -2.1, 1.75), (1.8 * sx, -2.75, 3.25), 0.4, 0.4, 'K1', a)
    A.b(-3.08, -2.53, 1.58 * sx, 2.13 * sx, 3.08, 3.63, 'FY', a)
    for i, y in enumerate((-0.8, 0.25, 1.2)):                              # six legs
        l = 'leg%d.%s' % (i + 1, s)
        A.bone(l, (1.4 * sx, y, 1.2), (2.5 * sx, y, 0.0))
        A.limb((1.3 * sx, y, 1.1), (2.1 * sx, y, 1.5), 0.45, 0.45, 'K1', l)
        A.limb((2.05 * sx, y, 1.55), (2.45 * sx, y + 0.1, 0.06), 0.4, 0.4, 'K3', l)
globals().update(A.module())
