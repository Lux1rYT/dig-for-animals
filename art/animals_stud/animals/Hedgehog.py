# Hedgehog: Traits: stepped dark quill dome with rows of pale quills over a cream body, pointed snout, tiny ears.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Hedgehog', move='trot', rarity='Rare')
A.tones('C', 'f6dfc0').tones('Q', '7a5236').pal(QT='f0d6ae')
A.body(0.3, 1.5)
A.legs('leg.%', 0.85, -1.0, 0.9, w=0.7, d=0.7, key='C3', paw='C3', paw_h=0.3, toes=2)
A.legs('hind.%', 0.85, 1.5, 0.9, w=0.7, d=0.7, key='C3', paw='C3', paw_h=0.3, toes=2)
A.loaf(-1.6, 2.0, 1.5, 0.6, 2.6, 'C', front=0, cap=0, side=0)
A.b(-1.3, 2.35, -1.85, 1.85, 1.5, 3.2, 'Q1')                               # quill dome, 3 steps
A.b(-1.0, 2.1, -1.5, 1.5, 3.2, 3.8, 'Q1')
A.b(-0.6, 1.7, -1.05, 1.05, 3.8, 4.2, 'Q1')
A.b(-1.6, -1.3, -1.4, 1.4, 2.65, 3.4, 'Q1')                                # fringe over the forehead
def top(x, y): return 4.2 if (abs(x) < 1.0 and -0.6 < y < 1.7) else 3.8 if (abs(x) < 1.45 and -1.0 < y < 2.1) else 3.2
for j, y in enumerate((-0.85, -0.1, 0.65, 1.4, 2.1)):                      # quills, tilted back
    for x in ((-1.5, -0.5, 0.5, 1.5) if j % 2 == 0 else (-1.0, 0.0, 1.0)):
        A.rb((x, y, top(x, y) + 0.22), (0.4, 0.4, 0.8), 'QT', rot=(-28, 0, 0))
for y in (-0.6, 0.3, 1.2, 2.0):
    A.rbs((2.0, y, 2.5), (0.8, 0.4, 0.4), 'QT', rot=(0, -22, 22))
for x in (-0.9, 0.0, 0.9):
    A.rb((x, 2.5, 2.6), (0.4, 0.8, 0.4), 'QT', rot=(28, 0, 0))
A.bone('head', (0, -1.5, 1.7), (0, -1.5, 3.0))
A.loaf(-3.0, -1.5, 1.35, 0.8, 2.9, 'C', bone='head', front=0, back=0, side=0.2)
A.b(-3.7, -3.0, -0.6, 0.6, 1.0, 1.8, 'C1', 'head')                         # snout
A.b(-4.1, -3.7, -0.38, 0.38, 1.1, 1.6, 'C1', 'head')
A.b(-4.3, -4.1, -0.25, 0.25, 1.2, 1.6, 'NS', 'head')
A.eyes(-3.0, 0.42, 1.85, w=0.7, h=0.8, bw=0.2)
A.ears_round(0.95, -2.45, -2.05, 2.75, w=0.7, h=0.6, key='C3', inner='PK')
globals().update(A.module())
