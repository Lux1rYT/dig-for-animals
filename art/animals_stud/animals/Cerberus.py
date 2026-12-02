# Cerberus (monster, showpiece): a three-headed hound. Traits: three heads side by side with glowing eyes and spiked collars, charcoal body, a ridge of flames down the back and a flame tail with glowing tips, big clawed paws.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Cerberus', move='trot', tier='showpiece', rarity='Mythic')
A.tones('K', '3a3d52').tones('F', 'ff7a1e').pal(RD='c8323a', SV='d9dde6', TG='fffaf0', CL='e9e2d4', MO='7a1418', NS='1c1a22').glows(GL='ff5a2a', FG='ffe45a')
A.body(0.4, 6.0)
A.legs('leg.%', 2.1, -2.6, 4.2, w=1.8, d=1.9, key='K1', paw='K3', paw_h=0.7, toes=3, claw='CL', grow=0.15, fwd=0.4)
A.legs('hind.%', 2.1, 3.4, 4.2, w=1.8, d=2.0, key='K1', paw='K3', paw_h=0.7, toes=3, claw='CL', grow=0.15, fwd=0.4)
A.s(-3.6, -1.6, 2.8, 3.4, 3.9, 7.2, 'K3', 'leg.%')                         # shoulders
A.s(2.3, 4.6, 2.8, 3.4, 3.8, 7.0, 'K3', 'hind.%')                          # haunches
A.loaf(-3.6, 4.4, 2.8, 3.6, 8.0, 'K', cap2=0.35, side=0)
def flame(y, z, h, bone='body', w=0.8):
    A.b(y, y + w, -0.32, 0.32, z - 0.05, z + h * 0.7, 'F1', bone)
    A.b(y + w * 0.2, y + w * 0.8, -0.24, 0.24, z + h * 0.7, z + h, 'FG', bone)
for i, y in enumerate((-2.2, -1.0, 0.2, 1.4, 2.6)):
    flame(y, 8.35, 1.9 - 0.2 * abs(i - 2))                                 # flames down the back
def head(cx, ny, nz, hb, jb):
    """one head; (cx, ny, nz) is where its neck leaves the body"""
    A.bone(hb, (cx, ny, nz), (cx, ny, nz + 1.6), 'body')
    y0 = ny - 0.5
    A.b(ny - 1.1, ny + 1.0, cx - 1.2, cx + 1.2, nz - 1.8, nz + 0.9, 'K1', hb)                 # neck
    A.b(ny - 1.0, ny + 0.6, cx - 1.45, cx + 1.45, nz - 0.5, nz + 0.2, 'RD', hb)               # collar and its spikes
    A.b(ny - 0.5, ny + 0.1, cx - 2.0, cx - 1.45, nz - 0.35, nz + 0.05, 'SV', hb)
    A.b(ny - 0.5, ny + 0.1, cx + 1.45, cx + 2.0, nz - 0.35, nz + 0.05, 'SV', hb)
    A.b(ny - 1.55, ny - 1.0, cx - 0.2, cx + 0.2, nz - 0.35, nz + 0.05, 'SV', hb)
    A.b(y0 - 3.4, y0, cx - 1.8, cx + 1.8, nz + 0.2, nz + 3.0, 'K1', hb)                       # skull
    A.b(y0 - 3.1, y0 - 0.3, cx - 1.4, cx + 1.4, nz + 3.0, nz + 3.3, 'K2', hb)
    A.b(y0 - 5.4, y0 - 3.4, cx - 1.1, cx + 1.1, nz + 0.5, nz + 1.9, 'K1', hb)                 # snout
    A.b(y0 - 5.0, y0 - 3.4, cx - 0.7, cx + 0.7, nz + 1.9, nz + 2.15, 'K2', hb)
    A.b(y0 - 5.6, y0 - 5.4, cx - 0.5, cx + 0.5, nz + 1.3, nz + 1.9, 'NS', hb)
    A.b(y0 - 5.3, y0 - 3.5, cx - 0.9, cx + 0.9, nz + 0.38, nz + 0.56, 'MO', hb)               # mouth
    A.bone(jb, (cx, y0 - 3.4, nz + 0.5), (cx, y0 - 5.2, nz + 0.2), hb)
    A.b(y0 - 5.2, y0 - 3.3, cx - 0.95, cx + 0.95, nz + 0.0, nz + 0.4, 'K3', jb)               # jaw
    for sx in (-1, 1):
        for dy in (0.25, 0.95, 1.65):
            A.b(y0 - 5.4 + dy, y0 - 5.1 + dy, cx + sx * 0.95, cx + sx * 1.14, nz + 0.05, nz + 0.6, 'TG', hb)   # teeth
        A.b(y0 - 3.48, y0 - 3.4, cx + sx * 0.5, cx + sx * 1.7, nz + 1.92, nz + 2.8, 'EY', hb)  # eye: socket, glow, brow
        A.b(y0 - 3.53, y0 - 3.48, cx + sx * 0.6, cx + sx * 1.15, nz + 2.0, nz + 2.45, 'GL', hb)
        A.b(y0 - 3.53, y0 - 3.48, cx + sx * 1.15, cx + sx * 1.62, nz + 2.2, nz + 2.72, 'GL', hb)
        A.b(y0 - 3.62, y0 - 3.4, cx + sx * 0.4, cx + sx * 1.2, nz + 2.48, nz + 2.98, 'K3', hb)
        A.b(y0 - 3.62, y0 - 3.4, cx + sx * 1.2, cx + sx * 1.82, nz + 2.76, nz + 3.12, 'K3', hb)
        A.b(y0 - 1.3, y0 - 0.7, cx + sx * 0.8, cx + sx * 1.8, nz + 3.0, nz + 3.9, 'K1', hb)    # ear
        A.b(y0 - 1.3, y0 - 0.7, cx + sx * 1.2, cx + sx * 1.75, nz + 3.9, nz + 4.6, 'K3', hb)
head(0.0, -3.9, 7.6, 'head', 'jaw')
head(3.75, -3.1, 6.7, 'head2', 'jaw2')
head(-3.75, -3.1, 6.7, 'head3', 'jaw3')
A.chain('tail', [(0, 4.4, 6.6), (0, 6.2, 7.6), (0, 7.6, 9.2), (0, 8.4, 11.0)])
A.limb((0, 4.2, 6.5), (0, 6.3, 7.7), 1.3, 1.3, 'K1', 'tail1')
A.limb((0, 6.1, 7.6), (0, 7.7, 9.3), 1.5, 1.5, 'F1', 'tail2')              # the tail is a flame
A.limb((0, 7.5, 9.1), (0, 8.4, 10.8), 1.1, 1.1, 'F2', 'tail3')
A.limb((0, 8.3, 10.6), (0, 8.7, 11.9), 0.6, 0.6, 'FG', 'tail3')
globals().update(A.module())
