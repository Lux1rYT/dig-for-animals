# T-Rex (showpiece): Traits: huge head with an overbite and rows of teeth, a gold brow crown, a tall row of back plates with glowing tips from neck to tail, dark stripes, gold claws, tiny arms, glowing eyes.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('TRex', move='stride', tier='showpiece', rarity='Legendary', title='T-Rex')
A.tones('F', '2f9e5c').tones('C', 'f8e39a').tones('G', 'f2b632').pal(SP='1c5a3c', AC='e8502a', CL='ffd45a', TG='fffaf0', MO='6e1c1c', TN='e8607a').glows(GL='ffe45a', GS='ffb02e')
A.smooth('SP')
A.body(0.5, 7.0)
A.loaf(-3.6, 3.6, 2.6, 4.9, 9.6, 'F', belly_key='C1', cap2=0.4, side=0)
A.b(-4.2, -3.6, -1.9, 1.9, 5.2, 7.8, 'C1')                                 # chest
for y in (-2.6, -0.9, 0.8, 2.5):
    A.b(y, y + 0.7, -2.68, 2.68, 7.2, 9.38, 'SP')                          # stripes
def plate(y, z, h, bone='body', w=0.9):                                    # back plate: red base, glowing tip
    A.b(y, y + w, -0.32, 0.32, z - 0.05, z + h * 0.7, 'AC', bone)
    A.b(y + w * 0.22, y + w * 0.78, -0.24, 0.24, z + h * 0.7, z + h, 'GS', bone)
for i, y in enumerate((-2.5, -1.3, -0.1, 1.1, 2.3)):
    plate(y, 10.0, 2.3 - 0.25 * abs(i - 2))
for sx, s in ((1, 'L'), (-1, 'R')):                                        # legs
    b = 'leg.' + s
    A.bone(b, (2.3 * sx, 1.6, 7.4), (2.3 * sx, 1.6, 0.0))
    A.b(0.0, 3.4, 1.3 * sx, 3.6 * sx, 4.4, 8.2, 'F1', b)                   # thigh
    A.b(0.3, 3.1, 1.6 * sx, 3.3 * sx, 8.2, 8.6, 'F2', b)
    for y in (0.7, 2.0):
        A.b(y, y + 0.6, 3.6 * sx, 3.68 * sx, 5.2, 7.9, 'SP', b)
    A.b(1.1, 2.9, 1.6 * sx, 3.3 * sx, 0.9, 4.4, 'F3', b)                   # shin
    A.b(-1.2, 3.1, 1.25 * sx, 3.65 * sx, 0.0, 0.9, 'F3', b)                # foot
    for cx in (1.65, 2.45, 3.25):
        A.b(-2.1, -1.2, (cx - 0.3) * sx, (cx + 0.3) * sx, 0.0, 0.65, 'CL', b)
    a = 'arm.' + s                                                         # tiny arms
    A.bone(a, (2.6 * sx, -3.0, 7.0), (2.8 * sx, -4.4, 6.5))
    A.b(-4.4, -3.1, 2.5 * sx, 3.1 * sx, 6.3, 7.0, 'F3', a)
    for cx in (2.65, 2.95):
        A.b(-4.85, -4.4, (cx - 0.1) * sx, (cx + 0.1) * sx, 6.25, 6.6, 'CL', a)
A.bone('neck1', (0, -3.2, 8.6), (0, -5.2, 10.6))
A.limb((0, -2.8, 8.2), (0, -5.4, 10.8), 3.6, 3.2, 'F1', 'neck1')
A.limb((0, -3.6, 7.5), (0, -5.9, 9.8), 2.4, 1.2, 'C1', 'neck1')            # throat
A.rb((0, -3.9, 11.5), (0.64, 0.95, 1.9), 'AC', 'neck1', rot=(-38, 0, 0))   # neck plate
A.rb((0, -3.5, 12.25), (0.48, 0.6, 0.6), 'GS', 'neck1', rot=(-38, 0, 0))
A.bone('head', (0, -5.2, 10.6), (0, -5.2, 12.4), 'neck1')
A.head_scale(1.22, (0, -5.2, 10.6))
A.b(-9.6, -4.6, -2.4, 2.4, 9.6, 12.4, 'F1', 'head')                        # skull
A.b(-9.2, -5.0, -1.9, 1.9, 12.4, 12.8, 'F2', 'head')
A.s(-9.0, -5.2, 2.4, 2.7, 9.9, 11.0, 'F3', 'head')                         # cheek
A.b(-12.6, -9.6, -1.9, 1.9, 9.8, 11.8, 'F1', 'head')                       # snout
A.b(-12.2, -9.6, -1.4, 1.4, 11.8, 12.1, 'F2', 'head')
A.b(-13.0, -12.6, -1.5, 1.5, 9.9, 11.4, 'F1', 'head')
A.s(-12.9, -12.35, 0.45, 1.05, 11.4, 11.75, 'F3', 'head')                  # nostril bumps
A.s(-12.96, -12.9, 0.6, 0.9, 11.45, 11.65, 'DK', 'head')
A.s(-9.5, -6.6, 1.45, 2.66, 12.4, 13.0, 'G1', 'head')                      # gold brow crown
A.s(-9.3, -8.7, 1.7, 2.45, 13.0, 13.7, 'G1', 'head')
A.s(-8.1, -7.5, 1.7, 2.45, 13.0, 14.1, 'G1', 'head')
A.s(-7.0, -6.6, 1.75, 2.4, 13.0, 13.55, 'G3', 'head')
A.b(-8.0, -6.9, -0.5, 0.5, 12.8, 13.4, 'G1', 'head')
A.b(-7.75, -7.15, -0.3, 0.3, 13.4, 13.85, 'GS', 'head')                    # the jewel of the crown
A.eyes_glow(-9.0, 0, 11.35, w=1.4, h=0.85, key='GL', side=2.4, brow=None)
A.b(-12.3, -5.6, -1.5, 1.5, 9.45, 9.85, 'MO', 'head')                      # mouth
for y in (-12.4, -11.6, -10.8, -10.0):
    A.s(y, y + 0.42, 1.62, 1.9, 9.1, 9.8, 'TG', 'head')                    # upper teeth
for y in (-9.2, -8.4):
    A.s(y, y + 0.42, 1.62, 2.02, 9.0, 9.6, 'TG', 'head')
for x in (-0.9, -0.3, 0.3, 0.9):
    A.b(-13.0, -12.72, x - 0.2, x + 0.2, 9.25, 9.9, 'TG', 'head')
A.bone('jaw', (0, -5.4, 9.6), (0, -12.0, 9.0), 'head')
A.tilt((0, -5.4, 9.6), 16)                                                 # the jaw hangs open
A.b(-12.2, -5.2, -1.6, 1.6, 8.6, 9.5, 'F3', 'jaw')
A.b(-11.8, -5.6, -1.3, 1.3, 8.3, 8.6, 'C1', 'jaw')
A.b(-11.9, -6.0, -1.2, 1.2, 9.5, 9.62, 'MO', 'jaw')
A.b(-11.4, -8.0, -0.6, 0.6, 9.62, 9.85, 'TN', 'jaw')                        # tongue
for y in (-11.9, -11.0, -10.1, -9.2):
    A.s(y, y + 0.4, 1.15, 1.55, 9.5, 10.05, 'TG', 'jaw')                    # lower teeth
A.s(-12.2, -11.95, 0.3, 0.7, 9.5, 10.1, 'TG', 'jaw')
A.untilt()
A.chain('tail', [(0, 3.6, 7.4), (0, 7.0, 7.3), (0, 10.0, 7.2), (0, 12.6, 7.1), (0, 14.8, 7.0)])
A.b(3.6, 7.0, -2.0, 2.0, 5.6, 9.0, 'F1', 'tail1')
A.b(3.8, 6.8, -1.4, 1.4, 9.0, 9.3, 'F2', 'tail1')
A.b(3.8, 6.8, -1.4, 1.4, 5.3, 5.6, 'C1', 'tail1')
A.b(7.0, 10.0, -1.5, 1.5, 6.0, 8.6, 'F1', 'tail2')
A.b(7.2, 9.8, -1.0, 1.0, 5.75, 6.0, 'C1', 'tail2')
A.b(10.0, 12.6, -1.0, 1.0, 6.3, 8.1, 'F1', 'tail3')
A.b(12.6, 14.8, -0.55, 0.55, 6.6, 7.7, 'F3', 'tail4')
for y in (4.4, 5.8): A.b(y, y + 0.6, -2.07, 2.07, 7.4, 9.07, 'SP', 'tail1')
for y in (7.6, 8.9): A.b(y, y + 0.5, -1.57, 1.57, 7.4, 8.67, 'SP', 'tail2')
for y in (10.6, 11.7): A.b(y, y + 0.45, -1.07, 1.07, 7.3, 8.17, 'SP', 'tail3')
for y, h in ((3.9, 1.7), (5.1, 1.5), (6.2, 1.3)): plate(y, 9.3, h, 'tail1', 0.8)
for y, h in ((7.5, 1.2), (8.6, 1.05), (9.5, 0.9)): plate(y, 8.6, h, 'tail2', 0.7)
for y, h in ((10.5, 0.8), (11.5, 0.65)): plate(y, 8.1, h, 'tail3', 0.6)
plate(13.0, 7.7, 0.55, 'tail4', 0.5)
globals().update(A.module())
