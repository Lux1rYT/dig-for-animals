# Albino Crocodile (showpiece): Traits: ivory body with a gold armoured back, a tall crest of gold fins with glowing pink tips down the back and tail, glowing pink gems in gold settings on its flanks, head raised with the jaw gaping (pink mouth, two rows of teeth), a lotus crown, glowing pink eyes on raised bumps.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('AlbinoCrocodile', move='crawl', tier='showpiece', rarity='Legendary', title='Albino Crocodile')
A.tones('W', 'f6f1e6').tones('P', 'f9cbd6').tones('G', 'eebb4a').pal(CL='ffe9a8', TG='ffffff', MO='e0527a', MO2='ff8fb0', LP='58c47c', LP2='3fa866', PT1='ff7fb2', PT2='ffc4dc', YL='ffd84a').glows(GL='ff4d92')
A.smooth('PT1', 'PT2', 'YL', 'MO2')
A.body(1.0, 2.2)
A.loaf(-5.0, 5.0, 3.0, 0.7, 4.3, 'W', cap2=0.3, belly_key='P1', cap_key='G1')         # gold armoured back
def fin(y, z, h, bone='body', w=0.85, glow=True):                          # gold fin, glowing pink tip
    A.b(y, y + w, -0.3, 0.3, z - 0.05, z + h * 0.72, 'G3', bone)
    A.b(y + w * 0.2, y + w * 0.8, -0.22, 0.22, z + h * 0.72, z + h, 'GL' if glow else 'G2', bone)
for i in range(8):
    fin(-4.0 + i * 1.08, 4.6, 2.7 - 0.22 * abs(i - 3.5))                   # the crest
for i in range(9):
    y = -4.4 + i * 1.05
    A.s(y, y + 0.6, 2.2, 2.75, 4.3, 4.72, 'W2')                            # pale scute row along the gold back
for y in (-3.4, -0.4, 2.6):                                                # gems in gold settings on the flanks
    A.s(y, y + 0.9, 3.3, 3.42, 1.75, 2.75, 'G1')
    A.s(y + 0.2, y + 0.7, 3.42, 3.5, 1.98, 2.52, 'GL')
for nm, y, k in (('leg.%', -3.4, 1.0), ('hind.%', 3.5, 1.15)):             # sprawled legs
    A.bone_lr(nm, (2.9, y, 1.7), (4.8, y, 0.0))
    A.s(y - 0.75 * k, y + 0.75 * k, 2.8, 4.7, 1.0, 2.3, 'W1', nm)
    A.s(y - 1.2 * k, y + 0.9 * k, 4.0, 5.3, 0.0, 1.25, 'W3', nm)
    for cx in (4.22, 4.65, 5.08):
        A.s(y - 1.2 * k - 0.55, y - 1.2 * k, cx - 0.15, cx + 0.15, 0.0, 0.5, 'CL', nm)
A.bone('head', (0, -5.0, 2.2), (0, -5.0, 4.0))
A.tilt((0, -5.0, 2.2), -15)                                                # the head is raised
A.b(-9.0, -4.6, -2.6, 2.6, 0.9, 3.9, 'W1', 'head')                         # skull
A.b(-8.6, -5.0, -2.1, 2.1, 3.9, 4.2, 'G1', 'head')
A.b(-12.0, -9.0, -1.8, 1.8, 1.7, 3.2, 'W1', 'head')                        # snout
A.b(-11.6, -9.0, -1.3, 1.3, 3.2, 3.45, 'G1', 'head')
A.b(-14.2, -12.0, -1.4, 1.4, 1.7, 3.0, 'W1', 'head')
A.b(-14.2, -13.2, -1.0, 1.0, 3.0, 3.4, 'W2', 'head')                       # nose bump
A.s(-14.0, -13.6, 0.3, 0.7, 3.4, 3.46, 'DK', 'head')
A.s(-11.9, -9.1, 1.8, 1.88, 1.72, 2.0, 'G1', 'head')                       # gold lip line
A.s(-14.1, -12.1, 1.4, 1.48, 1.72, 2.0, 'G1', 'head')
A.s(-8.5, -6.8, 1.1, 2.5, 3.9, 5.2, 'W1', 'head')                          # eye bumps
A.s(-8.62, -6.68, 0.98, 2.62, 5.2, 5.5, 'G1', 'head')
A.eyes_glow(-8.3, 0, 4.15, w=1.2, h=0.75, key='GL', side=2.5, brow=None)   # eyes on the side of the bumps ...
A.eyes_glow(-8.5, 1.25, 4.15, w=1.05, h=0.75, key='GL', brow=None)         # ... and on their fronts, so the face reads head-on
A.b(-7.0, -5.3, -1.0, 1.0, 4.2, 4.34, 'LP', 'head')                        # lily pad + lotus crown
A.b(-6.7, -5.6, -1.3, 1.3, 4.2, 4.32, 'LP2', 'head')
def lotus(cx, cy, z0, r, bone='body'):
    A.b(cy - r, cy + r, cx - r * 0.3, cx + r * 0.3, z0, z0 + r * 0.55, 'PT1', bone)
    A.b(cy - r * 0.3, cy + r * 0.3, cx - r, cx + r, z0, z0 + r * 0.55, 'PT1', bone)
    A.b(cy - r * 0.62, cy + r * 0.62, cx - r * 0.62, cx + r * 0.62, z0 + r * 0.1, z0 + r * 0.9, 'PT2', bone)
    A.b(cy - r * 0.25, cy + r * 0.25, cx - r * 0.25, cx + r * 0.25, z0 + r * 0.9, z0 + r * 1.2, 'YL', bone)
lotus(0, -6.15, 4.34, 1.0, 'head')
A.b(-13.9, -9.0, -1.2, 1.2, 1.55, 1.72, 'MO', 'head')                      # pink palate
for y in (-11.7, -10.9, -10.1, -9.4):
    A.s(y, y + 0.36, 1.32, 1.8, 1.15, 1.7, 'TG', 'head')                   # upper teeth
for y in (-13.8, -13.1, -12.4):
    A.s(y, y + 0.36, 1.02, 1.4, 1.15, 1.7, 'TG', 'head')
for x in (-0.8, -0.27, 0.27, 0.8):
    A.b(-14.2, -13.95, x - 0.17, x + 0.17, 1.1, 1.7, 'TG', 'head')
A.bone('jaw', A.tp((0, -9.0, 1.6)), A.tp((0, -13.8, 1.3)), 'head')
A.tilt((0, -9.0, 1.6), 26)                                                 # the jaw gapes
A.b(-12.0, -9.0, -1.3, 1.3, 0.9, 1.6, 'W3', 'jaw')
A.b(-13.8, -12.0, -1.0, 1.0, 0.9, 1.6, 'W3', 'jaw')
A.b(-13.4, -9.2, -0.8, 0.8, 0.65, 0.9, 'P1', 'jaw')
A.b(-13.5, -9.2, -0.85, 0.85, 1.6, 1.72, 'MO', 'jaw')                      # mouth floor
A.b(-12.6, -9.8, -0.5, 0.5, 1.72, 1.92, 'MO2', 'jaw')                      # tongue
for y in (-11.6, -10.7, -9.8):
    A.s(y, y + 0.36, 0.95, 1.28, 1.6, 2.1, 'TG', 'jaw')                    # lower teeth
for y in (-13.6, -12.8):
    A.s(y, y + 0.36, 0.68, 0.98, 1.6, 2.05, 'TG', 'jaw')
A.untilt(); A.untilt()
A.chain('tail', [(0, 5.0, 2.2), (0, 8.0, 2.0), (0, 11.0, 1.8), (0, 13.6, 1.6), (0, 15.8, 1.4), (0, 17.7, 1.2)])
for i, (y0, y1, hw, zt) in enumerate(((5.0, 8.0, 2.2, 3.6), (8.0, 11.0, 1.6, 3.0), (11.0, 13.6, 1.1, 2.5), (13.6, 15.8, 0.7, 2.0), (15.8, 17.7, 0.4, 1.6))):
    bn = 'tail%d' % (i + 1)
    A.b(y0, y1, -hw, hw, 0.8, zt, 'W1' if i < 4 else 'W3', bn)
    if i < 3: A.b(y0 + 0.15, y1 - 0.15, -hw + 0.35, hw - 0.35, zt, zt + 0.22, 'G1', bn)     # gold back runs on
    n = 3 if i < 2 else 2
    for j in range(n):                                                     # the crest runs on down the tail
        yy = y0 + (y1 - y0) * (j + 0.25) / n
        fin(yy, zt + (0.22 if i < 3 else 0), 1.7 - 0.26 * i, bn, 0.7 - 0.06 * i, glow=(j % 2 == 0))
globals().update(A.module())
