# Honey Badger: Traits: stocky black body, broad white mantle from crown to tail, big head with fierce white eyes, honey dripping down its side and honey-dipped front paws.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('HoneyBadger', move='trot', rarity='Epic', title='Honey Badger')
A.tones('K', '2e2c33').tones('W', 'f1ede2').pal(K5='5a5560', CL='f6efe0', HY='ffb52e', HY2='ffd76a')
A.smooth('HY', 'HY2')
A.body(0.0, 2.3)
A.legs('leg.%', 1.05, -1.6, 1.7, w=1.0, d=1.0, key='K1', paw='HY', paw_h=0.45, toes=3, claw='CL')
A.legs('hind.%', 1.05, 1.7, 1.7, w=1.0, d=1.0, key='K1', paw='K2', paw_h=0.45, toes=3, claw='CL')
A.loaf(-2.3, 2.4, 1.65, 1.2, 3.7, 'K', side=0, cap_key='W1')
A.b(-2.35, 2.45, -1.77, 1.77, 2.8, 3.5, 'W1')                              # mantle
for y, d in ((-1.7, 0.7), (-0.9, 1.3), (0.0, 0.8), (0.8, 1.6), (1.6, 0.9)):
    A.s(y, y + 0.45, 1.77, 1.86, 2.85 - d, 2.9, 'HY')                      # honey drips
A.b(-1.5, 1.7, -1.05, 1.05, 3.7, 3.98, 'HY'); A.b(-0.8, 1.1, -0.65, 0.65, 3.98, 4.2, 'HY2')   # honey poured over its back
A.bone('head', (0, -2.2, 3.0), (0, -2.2, 4.4))
A.loaf(-4.6, -2.2, 1.8, 1.4, 4.2, 'K', bone='head', front=0, back=0, side=0, cap_key='W1')
A.b(-4.52, -2.25, -1.87, 1.87, 3.5, 3.95, 'W1', 'head')                    # white crown band
A.b(-5.4, -4.6, -0.95, 0.95, 1.7, 2.7, 'K5', 'head')                       # muzzle
A.b(-5.55, -5.4, -0.38, 0.38, 2.3, 2.7, 'NS', 'head')
A.bone('jaw', (0, -4.6, 1.75), (0, -5.4, 1.65), 'head')
A.b(-5.3, -4.55, -0.8, 0.8, 1.42, 1.7, 'K3', 'jaw')
A.eyes(-4.6, 0.5, 2.55, w=1.0, h=0.85, style='white', blush=None)
A.s(-3.5, -2.9, 1.8, 2.1, 2.9, 3.5, 'K1', 'head')                          # ears
A.chain('tail', [(0, 2.4, 2.9), (0, 4.0, 3.2)])
A.b(2.4, 3.9, -0.65, 0.65, 2.2, 3.4, 'K1', 'tail1')
A.b(2.5, 3.8, -0.55, 0.55, 3.4, 3.7, 'W1', 'tail1')
A.b(3.9, 4.25, -0.5, 0.5, 2.5, 3.5, 'HY', 'tail1')                          # tail tip dipped in honey
A.b(-5.95, -5.4, -0.7, 0.7, 1.72, 2.25, 'HY2', 'head')                     # a chunk of honeycomb in its mouth
A.s(-6.0, -5.95, 0.12, 0.5, 1.82, 2.12, 'HY', 'head')
globals().update(A.module())
