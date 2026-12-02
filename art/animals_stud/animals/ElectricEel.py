# Electric Eel (real animal: a knifefish from South America, not a true eel): Traits: 1 a long body of six links that tapers to the tail and hangs just above the ground; 2 a dark olive back over an orange-yellow throat and belly; 3 one long fin under the whole body (none on the back) and zigzag lightning bolts in solid yellow along both flanks, only their tips glowing. A blunt head with a small jaw, big friendly eyes, no teeth.
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('ElectricEel', move='slither', rarity='Rare', title='Electric Eel', note='Not a true eel: a knifefish')
A.tones('F', '3f5a4a').tones('B', 'ff9a2e').pal(YL='ffe45a', IR='ffb02e').glows(GL='fff3a0')   # Rare: only the tips of the bolts glow
A.smooth('YL')
A.body(-2.7, 2.15)

# ---- the body: six links, each an olive back on an orange belly (a little wider, so the side view sees it) with its piece of the long fin.
# The body hangs a stud and more above the ground; only the lowest point of the fin comes down to it (a slitherer may not float) ----
#         bone     y0     y1    hw    zb    zm    zt   fin: y0, y1, bottom       light strip on the back: y0, y1, height
LINKS = (('body', -3.6, -1.6, 1.20, 1.30, 1.80, 2.90, (-3.0, -1.7, 0.90), (-3.25, -2.25, 0.25)),
         ('seg1', -2.3, 0.0, 1.10, 1.35, 1.82, 2.85, (-2.2, 0.1, 0.45), (-1.65, -0.65, 0.22)),
         ('seg2', -0.7, 1.55, 1.00, 1.40, 1.85, 2.77, (-0.6, 1.65, 0.05), (-0.05, 0.9, 0.20)),
         ('seg3', 0.85, 3.05, 0.88, 1.45, 1.87, 2.67, (0.95, 3.15, 0.30), (1.5, 2.4, 0.18)),
         ('seg4', 2.35, 4.45, 0.74, 1.53, 1.91, 2.55, (2.45, 4.55, 0.75), None),
         ('seg5', 3.75, 5.5, 0.56, 1.63, 1.95, 2.43, (3.85, 5.75, 1.15), None))
A.chain('seg', [(0, -1.95, 2.15), (0, -0.35, 2.15), (0, 1.2, 2.15), (0, 2.7, 2.15), (0, 4.1, 2.15), (0, 6.1, 2.15)])
for bone, y0, y1, hw, zb, zm, zt, fin, cap in LINKS:
    A.b(y0, y1, -hw, hw, zm, zt, 'F1', bone)
    A.b(y0, y1, -hw - 0.08, hw + 0.08, zb, zm, 'B1', bone)
    A.b(fin[0], fin[1], -0.25, 0.25, fin[2], zb + 0.05, 'F3', bone)        # the long fin: one keel from the throat to the tail, deepest in the middle
    if cap: A.b(cap[0], cap[1], -hw + 0.35, hw - 0.35, zt, zt + cap[2], 'F2', bone)
A.b(5.4, 6.1, -0.32, 0.32, 1.75, 2.3, 'F3', 'seg5')                        # tail tip
A.bone_lr('fin.%', (1.2, -2.9, 1.7), (1.9, -2.6, 1.65))
A.s(-3.3, -2.45, 1.2, 1.85, 1.47, 1.85, 'B3', 'fin.%')                     # small breast fins

# ---- the head: blunt; orange lips and a small orange jaw that hangs a little open (a grin, no teeth) ----
A.bone('head', (0, -3.5, 2.15), (0, -3.5, 3.45))
A.b(-6.1, -3.5, -1.5, 1.5, 2.25, 3.1, 'F1', 'head')                        # skull
A.b(-5.1, -3.8, -1.1, 1.1, 3.1, 3.38, 'F2', 'head')
A.b(-6.1, -3.5, -1.55, 1.55, 1.97, 2.25, 'B1', 'head')                     # upper lip: the orange of the throat climbs to under the eyes
A.b(-6.0, -3.6, -1.35, 1.35, 1.85, 2.0, 'MO', 'head')                      # palate
A.s(-6.22, -5.2, 0.5, 1.62, 2.2, 3.2, 'WH', 'head')                        # an eye bump on each front corner: the white of the eye, so the dark eyes read on the dark skin
A.eyes(-6.22, 0.6, 2.28, w=0.9, h=0.84, blush=None)                        # big friendly eyes, head-on ...
A.eyes_side(1.62, -6.1, 2.32, d=0.62, h=0.76, style='dot')                # ... and a bead on the outer side of each bump, for the side view
A.bone('jaw', (0, -3.7, 1.85), (0, -5.95, 1.6), 'head')
A.tilt((0, -3.7, 1.85), 7)
A.b(-5.95, -3.6, -1.4, 1.4, 1.42, 1.85, 'B1', 'jaw')                       # lower jaw and throat ...
A.b(-5.6, -3.75, -1.05, 1.05, 1.18, 1.44, 'B4', 'jaw')                     # ... with a narrower chin under it
A.b(-5.7, -4.6, -0.6, 0.6, 1.83, 1.95, 'BL', 'jaw')                        # tongue (the blush pink: a face mark, so no studs and mutations keep it)
A.untilt()


# ---- lightning bolts on both flanks: solid yellow bars, the last point of each bolt glows ----
def stroke(x, p, q, th, bone, key='YL', out=0.14):
    """one bar of a bolt, from p to q (y, z), lying on the flank face at x on both sides"""
    L = math.hypot(q[0] - p[0], q[1] - p[1]); a = math.degrees(math.atan2(q[1] - p[1], q[0] - p[0]))
    A.rbs((x + out / 2 - 0.02, (p[0] + q[0]) / 2, (p[1] + q[1]) / 2), (out, L + 0.12, th), key, bone, rot=(a, 0, 0))


def bolt(p0, p1, p2, p3, th, b1, x1, b2, x2):
    """long bar down, short jog up (both on link b1), long bar down (on link b2), then the glowing point"""
    stroke(x1, p0, p1, th, b1); stroke(x1, p1, p2, th * 0.95, b1); stroke(x2, p2, p3, th, b2)
    d = math.hypot(p3[0] - p2[0], p3[1] - p2[1]); u = ((p3[0] - p2[0]) / d, (p3[1] - p2[1]) / d)
    stroke(x2, p3, (p3[0] + 0.3 * u[0], p3[1] + 0.3 * u[1]), th * 0.62, b2, key='GL', out=0.18)


bolt((-3.2, 2.63), (-1.92, 2.13), (-1.6, 2.55), (-0.55, 2.05), 0.42, 'body', 1.2, 'seg1', 1.1)
bolt((0.2, 2.51), (1.22, 2.09), (1.55, 2.45), (2.5, 2.05), 0.38, 'seg2', 1.0, 'seg3', 0.88)
bolt((3.2, 2.37), (4.05, 2.09), (4.45, 2.29), (5.1, 2.09), 0.28, 'seg4', 0.74, 'seg5', 0.56)
globals().update(A.module())
