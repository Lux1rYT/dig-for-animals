# Geode Snail (imaginary, Crystal Falls): Traits: plain grey rock shell split open on both sides to show a cavity of purple crystals with glowing tips, eye stalks, soft lilac body.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('GeodeSnail', move='crawl', rarity='Rare', title='Geode Snail')
A.tones('F', 'c9b6e8').tones('R', '8d8a94').pal(CV='3a2a5c', RN='f1ecdf', X1='b06cff', X2='d9b8ff', MO='6a4a9a').glows(XG='e9c8ff')
A.smooth('X1', 'X2', 'CV', 'RN')
A.body(0.4, 1.8)
A.b(-2.6, 2.6, -1.0, 1.0, 0.35, 0.85, 'F1')                                 # foot
A.b(-2.3, 2.3, -1.2, 1.2, 0.0, 0.4, 'F3')
A.bone('tail1', (0, 2.6, 0.4), (0, 3.4, 0.3))
A.b(2.6, 3.4, -0.6, 0.6, 0.0, 0.55, 'F3', 'tail1')
A.bone('head', (0, -2.2, 0.9), (0, -2.2, 2.2))
A.b(-3.5, -2.1, -0.9, 0.9, 0.4, 2.1, 'F1', 'head')
A.b(-3.56, -3.5, -0.45, 0.45, 0.95, 1.05, 'MO', 'head')
A.s(-3.55, -3.5, 0.5, 0.82, 1.1, 1.4, 'BL', 'head')
for sx, s in ((1, 'L'), (-1, 'R')):                                        # eye stalks
    b = 'antenna.' + s
    A.bone(b, (0.5 * sx, -2.9, 2.1), (0.5 * sx, -2.9, 3.4), 'head')
    A.b(-3.05, -2.75, 0.35 * sx, 0.65 * sx, 2.0, 3.2, 'F3', b)
    A.b(-3.25, -2.6, 0.18 * sx, 0.82 * sx, 3.2, 3.85, 'WH', b)
    A.b(-3.31, -3.25, 0.32 * sx, 0.62 * sx, 3.35, 3.7, 'EY', b)
A.b(-1.6, 2.2, -1.3, 1.3, 0.8, 4.4, 'R1')                                  # the geode
A.b(-1.2, 1.8, -1.5, 1.5, 1.2, 4.0, 'R1')
A.b(-1.0, 1.6, -0.9, 0.9, 4.4, 4.8, 'R2')
A.b(-1.9, -1.6, -0.9, 0.9, 1.4, 3.6, 'R3'); A.b(2.2, 2.5, -0.9, 0.9, 1.3, 3.5, 'R3')
A.s(-1.0, 1.6, 1.5, 1.54, 1.4, 3.8, 'RN')                                  # pale rind
A.s(-0.75, 1.35, 1.5, 1.6, 1.65, 3.55, 'CV')                               # dark cavity
for (y, z, h, r) in ((-0.4, 2.1, 1.0, 20), (0.3, 2.6, 1.4, -8), (1.0, 2.2, 0.9, -25), (0.4, 1.9, 0.6, 30)):
    A.rbs((1.75, y, z + h * 0.3), (0.5, 0.42, h), 'X1', rot=(r, -38, 0))   # crystals
    A.rbs((1.98, y + r * 0.004, z + h * 0.72), (0.3, 0.26, h * 0.4), 'XG', rot=(r, -38, 0))
globals().update(A.module())
