# Origami Chick (imaginary, Blossom Valley): Traits: a chick folded from pink paper: sharp folds, white paper underside, a folded crest and fan tail, tiny orange beak.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('OrigamiChick', move='waddle', rarity='Common', title='Origami Chick')
A.tones('P', 'ff9fc0').tones('W', 'fff8f0').pal(OR='ff9a2e', CR='e86a98')
A.body(0.1, 1.8)
A.loaf(-1.4, 1.5, 1.5, 0.6, 3.1, 'P', belly_key='W1')
A.b(-1.76, -1.7, -0.05, 0.05, 1.25, 2.75, 'CR'); A.b(1.8, 1.86, -0.05, 0.05, 1.25, 2.75, 'CR')   # fold creases
A.legs('leg.%', 0.6, 0.0, 0.7, w=0.3, d=0.3, key='OR', paw='OR', paw_h=0.15, toes=0, grow=0.2, fwd=0.45)
A.bone('head', (0, -1.0, 3.0), (0, -1.0, 4.5))
A.loaf(-2.5, -0.2, 1.45, 2.8, 5.2, 'P', bone='head', front=0, side=0)
A.b(-3.0, -2.5, -0.4, 0.4, 3.55, 4.1, 'OR', 'head')                        # beak
A.b(-3.25, -3.0, -0.2, 0.2, 3.65, 4.0, 'OR', 'head')
A.eyes(-2.5, 0.5, 3.95, w=0.55, h=0.6, style='dot', bw=0.3)
A.rb((0, -1.2, 5.6), (0.3, 1.3, 1.0), 'P2', 'head', rot=(25, 0, 0))        # folded crest
A.rb((0, -0.7, 5.5), (0.3, 0.9, 0.7), 'W1', 'head', rot=(-20, 0, 0))
A.bone_lr('wing.%', (1.5, -0.6, 2.6), (1.9, 1.6, 1.8))
A.s(-1.0, 1.2, 1.8, 2.05, 1.2, 2.6, 'P3', 'wing.%')                        # folded triangle wings
A.s(-0.2, 1.7, 2.05, 2.25, 1.5, 2.3, 'P3', 'wing.%')
A.s(0.9, 2.1, 1.85, 2.1, 1.7, 2.1, 'W1', 'wing.%')
A.bone('tail1', (0, 1.5, 2.2), (0, 2.6, 3.6))
A.limb((0, 1.2, 2.1), (0, 2.6, 3.7), 1.5, 0.22, 'P2', 'tail1')             # paper fan tail
A.limb((0, 1.3, 1.9), (0, 2.9, 2.9), 1.1, 0.22, 'W1', 'tail1')
globals().update(A.module())
