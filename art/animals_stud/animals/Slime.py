# Slime: a friendly jelly monster. Traits: stepped green blob with a shiny highlight, a wide skirt at its base, big eyes and a small smile.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Slime', move='hop', rarity='Common')
A.tones('G', '5ee07a').pal(HL='d9ffe2')
A.smooth('HL')
A.body(0.0, 1.4)
A.b(-1.8, 1.8, -1.8, 1.8, 0.5, 2.6, 'G1')                                  # blob
A.b(-1.4, 1.4, -1.4, 1.4, 2.6, 3.3, 'G1')
A.b(-0.9, 0.9, -0.9, 0.9, 3.3, 3.7, 'G2')
A.b(-2.15, 2.15, -2.15, 2.15, 0.0, 0.55, 'G3')                             # skirt
A.s(-1.2, 1.2, 1.8, 2.05, 0.9, 2.1, 'G3')
A.b(1.8, 2.05, -1.2, 1.2, 0.9, 2.1, 'G3')
A.b(-1.86, -1.8, 1.0, 1.55, 1.95, 2.4, 'HL')                               # shine
A.b(-1.86, -1.8, 1.25, 1.55, 1.6, 1.82, 'HL')
A.s(-2.3, -2.15, 0.9, 1.5, 0.0, 0.35, 'G1')                                # drips at the front
A.eyes(-1.8, 0.3, 1.1, w=0.8, h=0.9, bone='body', iris=None, bw=0.35)
A.b(-1.86, -1.8, -0.28, 0.28, 0.82, 0.92, 'DK')
globals().update(A.module())
