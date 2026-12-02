# Ghost: a friendly ghost. Traits: white sheet with a wavy hem that floats off the ground, two small raised arms, big violet eyes, a round mouth with its tongue out, a wisp behind.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Ghost', move='float', rarity='Uncommon')
A.tones('W', 'f4f6ff').pal(TN='ff8fb0', IR='6a5cf0')
A.body(0.0, 3.4)
A.b(-1.5, 1.5, -1.6, 1.6, 1.6, 4.6, 'W1')                                  # sheet
A.b(-1.2, 1.2, -1.3, 1.3, 4.6, 5.3, 'W2')
A.b(-0.7, 0.7, -0.8, 0.8, 5.3, 5.7, 'W2')
A.s(-1.1, 1.1, 1.6, 1.85, 2.2, 4.2, 'W3')
for i, x in enumerate((-1.2, -0.4, 0.4, 1.2)):                             # wavy hem
    A.b(-1.5, 1.5, x - 0.4, x + 0.4, 0.8 if i % 2 == 0 else 1.15, 1.65, 'W1')
A.bone_lr('arm.%', (1.6, -0.2, 3.3), (2.8, -0.4, 3.6))
A.s(-0.6, 0.3, 1.6, 2.45, 3.0, 3.6, 'W1', 'arm.%')
A.s(-0.7, 0.2, 2.45, 2.9, 3.2, 3.75, 'W3', 'arm.%')
A.eyes(-1.5, 0.3, 3.35, w=0.75, h=0.95, bone='body', iris='IR', bw=0.3)
A.b(-1.56, -1.5, -0.3, 0.3, 2.5, 3.05, 'EY')                               # round mouth
A.b(-1.6, -1.56, -0.2, 0.2, 2.5, 2.72, 'TN')
A.bone('tail1', (0, 1.5, 2.3), (0, 2.8, 2.6))
A.b(1.5, 2.2, -0.6, 0.6, 1.8, 2.8, 'W3', 'tail1')
A.b(2.2, 2.8, -0.35, 0.35, 2.2, 2.9, 'W3', 'tail1')
globals().update(A.module())
