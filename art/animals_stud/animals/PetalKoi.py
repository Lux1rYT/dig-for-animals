# Petal Koi (imaginary, Blossom Valley): Traits: white koi with pink and red blossom patches, a blossom on its head, flowing pink tail fins, whisker barbels.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('PetalKoi', move='swim', rarity='Uncommon', title='Petal Koi')
A.tones('W', 'fff6ee').tones('P', 'ff8fb4').pal(R1='f2503a', YL='ffd84a', BP='ffc2d6', IR='3a2a2a')
A.body(0.0, 2.9)
A.loaf(-2.3, 2.0, 1.2, 1.6, 4.2, 'W', back=0)
A.b(-2.85, -2.6, -0.55, 0.55, 2.25, 2.75, 'P1')                            # lips
A.s(-2.95, -2.6, 0.55, 0.68, 1.85, 2.3, 'P1')                              # barbels
A.eyes_side(1.5, -1.8, 2.7, d=0.8, h=0.8, bone='body')
A.s(-0.9, 0.3, 1.5, 1.56, 2.5, 3.6, 'P1')                                  # blossom patches (on the side steps)
A.s(0.9, 1.5, 1.5, 1.56, 2.3, 3.0, 'R1')
A.b(-1.0, 0.5, -0.7, 0.7, 4.2, 4.26, 'P1')
A.b(0.9, 1.5, -0.6, 0.6, 4.2, 4.26, 'R1')
A.b(-0.6, 1.3, -0.12, 0.12, 4.26, 5.0, 'P2')                               # dorsal fin
A.b(-0.2, 1.0, -0.1, 0.1, 5.0, 5.35, 'P2')
A.b(-1.95, -0.95, -0.2, 0.2, 4.2, 4.42, 'BP')                              # blossom on the head
A.b(-1.65, -1.25, -0.52, 0.52, 4.2, 4.42, 'BP')
A.b(-1.57, -1.33, -0.12, 0.12, 4.42, 4.55, 'YL')
A.bone_lr('fin.%', (1.2, -1.0, 2.2), (2.4, -0.6, 2.0))
A.s(-1.3, -0.4, 1.2, 2.3, 1.95, 2.2, 'P2', 'fin.%')
A.s(-1.1, -0.5, 2.3, 2.8, 1.98, 2.17, 'P1', 'fin.%')
A.chain('tail', [(0, 2.0, 2.9), (0, 3.2, 2.9), (0, 5.1, 2.9)])
A.b(2.0, 3.2, -0.7, 0.7, 2.2, 3.6, 'W1', 'tail1')
A.b(3.2, 4.2, -0.15, 0.15, 1.6, 4.2, 'P1', 'tail2')                        # tail fin, two lobes
A.b(4.2, 5.1, -0.14, 0.14, 3.2, 4.8, 'P2', 'tail2')
A.b(4.2, 5.1, -0.14, 0.14, 1.0, 2.6, 'P2', 'tail2')
globals().update(A.module())
