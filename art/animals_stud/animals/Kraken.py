# Kraken (monster, showpiece): Traits: a bulging teal head on a narrow neck with a heavy brow over two big glowing eyes, side fins and pale spots, eight thick tentacles (four raised high and curling outward, four spread on the ground) with pink suckers and glowing tips.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Kraken', move='float', tier='showpiece', rarity='Mythic')
A.tones('T', '2f8f9a').pal(SK='ff9ad0', BN='efe6d2').glows(GL='ffe45a', SG='7ff0e0')
A.body(0.0, 5.0)
A.b(-2.6, 2.6, -2.6, 2.6, 2.6, 5.3, 'T3')                                  # neck: the face sits here
A.b(-3.0, 3.0, -3.0, 3.0, 1.9, 2.7, 'T4')                                  # skirt
A.b(-3.5, 3.5, -3.5, 3.5, 5.2, 9.6, 'T1')                                  # bulging head
A.b(-3.0, 3.0, -3.0, 3.0, 9.6, 11.4, 'T1')
A.b(-2.1, 2.1, -2.1, 2.1, 11.4, 12.6, 'T2')
A.b(-1.1, 1.1, -1.1, 1.1, 12.6, 13.4, 'T2')
A.s(-2.6, 2.6, 3.5, 4.0, 6.0, 8.8, 'T3'); A.b(3.5, 4.0, -2.6, 2.6, 6.0, 8.8, 'T3')
A.b(-4.05, -3.5, -2.7, 2.7, 6.2, 8.9, 'T1')                                # heavy brow
A.s(-0.5, 0.9, 3.0, 4.7, 10.0, 10.8, 'T3'); A.s(-0.2, 0.8, 4.7, 5.5, 10.1, 10.7, 'T4')     # fins
for (x, z) in ((-1.7, 8.2), (1.4, 7.6), (-0.2, 6.9), (2.1, 8.5)):
    A.b(-4.12, -4.05, x - 0.32, x + 0.32, z - 0.32, z + 0.32, 'T2')        # pale spots on the brow
A.eyes_glow(-2.6, 0.45, 3.5, w=1.8, h=1.25, key='GL', brow=None, bone='body')
A.b(-2.9, -2.6, -0.42, 0.42, 2.75, 3.4, 'BN')                              # beak
for i, (deg, up) in enumerate(((32, True), (-32, True), (82, True), (-82, True), (126, False), (-126, False), (164, False), (-164, False))):
    a = math.radians(deg); dx, dy = math.sin(a), -math.cos(a); t = 'tent%d' % (i + 1)
    P = lambda r, z: (r * dx, r * dy, z)
    if up:   # raised high and curling outward
        k = 1.0 if abs(deg) < 40 else 0.8
        path = (P(2.3, 2.3), P(5.8, 1.1), P(7.8, 4.8 * k), P(8.0, 8.6 * k), P(9.6, 10.8 * k)); wd = (1.6, 1.4, 1.1, 0.8)
    else:    # spread on the ground, tip curled up
        path = (P(2.3, 2.3), P(5.9, 1.2), P(8.7, 0.85), P(9.4, 2.9)); wd = (1.5, 1.15, 0.8)
    A.bone(t, path[0], path[-1])
    for j in range(len(path) - 1):
        last = j == len(path) - 2
        A.limb(path[j], path[j + 1], wd[j], wd[j], 'SG' if last else ('T3' if j % 2 else 'T1'), t, extend=0.3)
    for j in ((1, 2) if up else (0, 1)):                                   # pink suckers on the inner side
        for f in (0.3, 0.7):
            m = tuple(path[j][q] + (path[j + 1][q] - path[j][q]) * f for q in range(3))
            off = (-(wd[j] / 2), 0.0) if (up and j >= 1) else (0.0, -(wd[j] / 2))      # toward the body when upright, underneath when lying
            A.rb((m[0] + off[0] * dx, m[1] + off[0] * dy, m[2] + off[1] + (0.0 if off[0] else 0.0)), (0.46, 0.46, 0.46), 'SK', t)
globals().update(A.module())
