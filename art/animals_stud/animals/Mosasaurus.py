# Mosasaurus (showpiece): Traits: 1 a long cone-shaped skull raised in a lunge, jaws gaping (pink mouth, big white cone teeth in both jaws, glowing gold eyes on brow bumps that read head-on) 2 four broad navy paddle flippers with pale trailing edges, spread from a deep pale chest 3 a long deep tail ending in a two-lobed fin whose lower lobe carries the bend DOWN; navy back with a few lighter bands, pale belly up the flanks; Legendary extra: the whole front curved up into a lunge (chest and head rising, jaws wide).
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Mosasaurus', move='swim', tier='showpiece', rarity='Legendary', title='Mosasaurus',
           note='Late Cretaceous, about 83 to 66 million years ago; a giant sea lizard, not a dinosaur')
A.tones('F', '35579a').tones('W', 'e6eef5').tones('B', '5f8fc8')
A.pal(MO='e0527a', TN='f58fa8', TG='fffaf0', DK='1e2440').glows(GL='ffc83a')
A.smooth('TN')
A.body(0.0, 4.8)


def cone(y, x, z, h, w, bone, up=False):
    """big conical tooth pair (mirrored): a base and a narrower tip; z = the root, up = points up"""
    sg = 1 if up else -1
    A.s(y - w / 2, y + w / 2, x - w / 2, x + w / 2, z, z + sg * h * 0.6, 'TG', bone)
    A.s(y - w * 0.27, y + w * 0.27, x - w * 0.27, x + w * 0.27, z + sg * h * 0.6, z + sg * h, 'TG', bone)


def band(y, w, hw, step, z0, top, bone='body'):
    """a lighter band over the back: over the side steps, then over the rim of the back (the cap runs through)"""
    A.b(y, y + w, -(hw + step + 0.07), hw + step + 0.07, z0, top - 0.35, 'B1', bone)
    A.b(y, y + w, -(hw + 0.07), hw + 0.07, top - 0.35, top + 0.07, 'B2', bone)


def paddle(bone, S, roll, yaw, parts, edge='W2'):
    """mirrored flipper from the shoulder S: parts (t0, t1, chord, thickness, key) along the flipper, a pale trailing edge"""
    r, w = math.radians(roll), math.radians(yaw)
    dx = (math.cos(r) * math.cos(w), math.cos(r) * math.sin(w), -math.sin(r)); dy = (-math.sin(w), math.cos(w), 0.0)
    A.bone_lr(bone, S, tuple(S[i] + dx[i] * parts[-1][1] for i in range(3)))
    for t0, t1, ch, th, k in parts:
        c = tuple(S[i] + dx[i] * (t0 + t1) / 2 for i in range(3))
        A.rbs(c, (t1 - t0, ch, th), k, bone, rot=(0, roll, yaw))
        if ch > 1.7:
            A.rbs(tuple(c[i] + dy[i] * (ch / 2 + 0.2) for i in range(3)), (t1 - t0 - 0.2, 0.5, th - 0.1), edge, bone, rot=(0, roll, yaw))


# ---- the lunge: neck, chest and head curve up from the middle of the body ----
A.tilt((0, 0.4, 4.6), -5)
A.b(-4.6, 0.4, -2.6, 2.6, 3.9, 7.2, 'F1')                                  # chest: navy above ...
A.b(-4.6, 0.4, -2.6, 2.6, 2.2, 3.9, 'W1')                                  # ... the pale belly climbing the flanks
A.b(-4.2, 0.0, -2.0, 2.0, 1.7, 2.2, 'W4')                                  # keel of the deep chest
A.b(-4.2, 0.0, -2.1, 2.1, 7.2, 7.55, 'F2')                                 # back cap, two steps: a round back
A.b(-3.6, -0.6, -1.5, 1.5, 7.55, 7.8, 'F2')
A.s(-4.2, 0.0, 2.6, 2.95, 4.3, 6.8, 'F3')                                  # side steps
A.s(-4.2, 0.0, 2.6, 2.85, 2.5, 3.7, 'W3')
band(-2.9, 1.1, 2.6, 0.35, 4.25, 7.2)                                      # a few lighter bands, unevenly spaced
A.b(-5.6, -4.4, -2.2, 2.2, 3.7, 6.9, 'F1')                                 # short thick neck
A.b(-5.6, -4.4, -2.2, 2.2, 2.5, 3.7, 'W1')
A.b(-5.4, -4.4, -1.7, 1.7, 6.9, 7.25, 'F2')
SH = A.tp((2.4, -2.9, 3.7))                                                # shoulder of the front flippers

# ---- head: a long cone skull, raised further ----
A.bone('head', A.tp((0, -4.8, 5.2)), A.tp((0, -4.8, 7.0)))
A.tilt((0, -4.8, 5.2), -15)
A.b(-8.6, -4.2, -2.3, 2.3, 4.2, 7.2, 'F1', 'head')                         # cranium
A.b(-8.2, -4.6, -1.8, 1.8, 7.2, 7.55, 'F2', 'head')
A.s(-8.2, -4.8, 2.3, 2.6, 4.4, 6.6, 'F3', 'head')                          # cheeks
A.b(-11.6, -8.6, -1.6, 1.6, 4.2, 6.6, 'F1', 'head')                        # snout
A.b(-11.3, -8.6, -1.15, 1.15, 6.6, 6.9, 'F2', 'head')
A.b(-12.8, -11.6, -1.15, 1.15, 4.3, 6.2, 'F1', 'head')                     # rostrum
A.b(-13.1, -12.8, -0.8, 0.8, 4.5, 5.9, 'F2', 'head')                       # blunt bony prow
A.s(-10.4, -9.4, 0.3, 0.62, 6.9, 6.96, 'DK', 'head')                       # long nostrils, set back
A.s(-8.8, -7.0, 1.2, 2.5, 6.9, 7.95, 'F1', 'head')                         # brow bumps
A.s(-8.6, -7.2, 1.35, 2.35, 7.95, 8.2, 'F2', 'head')
A.eyes_glow(-8.8, 1.3, 7.1, w=1.05, h=0.72, key='GL', brow=None)           # eyes on the bumps' fronts (head-on) ...
A.eyes_glow(-8.6, 0, 7.1, w=1.15, h=0.72, key='GL', side=2.5, brow=None)   # ... and their sides
A.b(-12.6, -4.9, -1.4, 1.4, 4.05, 4.25, 'MO', 'head')                      # pink palate
cone(-12.35, 0.72, 4.25, 0.85, 0.42, 'head')                               # upper teeth
cone(-11.3, 1.05, 4.25, 0.95, 0.46, 'head')
for y, x in ((-10.2, 1.25), (-9.1, 1.3), (-8.0, 1.55), (-6.9, 1.6)):
    cone(y, x, 4.25, 0.95, 0.48, 'head')

# ---- lower jaw: on the jaw bone, gaping ----
A.bone('jaw', A.tp((0, -5.2, 4.2)), A.tp((0, -12.4, 3.6)), 'head')
A.tilt((0, -5.2, 4.2), 28)
A.b(-8.8, -5.0, -1.95, 1.95, 2.9, 4.1, 'F1', 'jaw')                        # jaw, wide at the back ...
A.b(-12.7, -8.8, -1.4, 1.4, 3.05, 4.05, 'F1', 'jaw')                       # ... narrow at the chin
A.b(-8.8, -5.4, -1.5, 1.5, 2.5, 2.95, 'W1', 'jaw')                         # pale chin and throat
A.b(-12.3, -8.8, -1.0, 1.0, 2.65, 3.1, 'W1', 'jaw')
A.b(-12.4, -5.4, -1.15, 1.15, 4.05, 4.2, 'MO', 'jaw')                      # floor of the mouth
A.b(-10.2, -6.0, -0.55, 0.55, 4.2, 4.42, 'TN', 'jaw')                      # tongue
cone(-12.1, 0.82, 4.05, 0.8, 0.42, 'jaw', up=True)                         # lower teeth
for y, x in ((-11.0, 1.12), (-9.9, 1.12), (-8.4, 1.55), (-7.3, 1.6)):
    cone(y, x, 4.05, 0.9, 0.46, 'jaw', up=True)
A.untilt(); A.untilt(); A.untilt()

# ---- rear of the body, level: a step narrower and lower ----
A.b(0.0, 4.0, -2.35, 2.35, 3.9, 6.8, 'F1')
A.b(0.0, 4.0, -2.35, 2.35, 2.6, 3.9, 'W1')
A.b(0.6, 3.6, -1.7, 1.7, 2.25, 2.6, 'W4')
A.b(0.4, 3.6, -1.9, 1.9, 6.8, 7.15, 'F2')
A.s(0.6, 3.6, 2.35, 2.65, 4.2, 6.4, 'F3')
band(1.5, 0.8, 2.35, 0.3, 4.15, 6.8)

# ---- four broad paddle flippers, swept back, a pale trailing edge; the front pair bigger ----
paddle('fin.%', SH, 12, 38, ((0, 1.3, 1.6, 0.75, 'F1'), (1.0, 2.8, 2.4, 0.55, 'F1'), (2.6, 3.4, 1.5, 0.5, 'F3')))
paddle('hind.%', (2.2, 2.4, 3.6), 14, 42, ((0, 1.1, 1.3, 0.65, 'F1'), (0.8, 2.3, 1.9, 0.5, 'F1'), (2.1, 2.8, 1.2, 0.45, 'F3')))

# ---- tail: a deep stock, then the end that bends down into a two-lobed fin ----
A.chain('tail', [(0, 3.8, 4.9), (0, 8.4, 4.7), (0, 12.6, 3.6)])
A.b(3.8, 6.4, -1.8, 1.8, 3.5, 6.5, 'F1', 'tail1')
A.b(3.8, 6.4, -1.8, 1.8, 2.9, 3.5, 'W1', 'tail1')
A.b(4.1, 6.1, -1.3, 1.3, 6.5, 6.8, 'F2', 'tail1')
A.s(4.1, 6.1, 1.8, 2.05, 3.9, 6.1, 'F3', 'tail1')
A.b(6.4, 8.6, -1.4, 1.4, 3.7, 6.2, 'F1', 'tail1')
A.b(6.4, 8.6, -1.4, 1.4, 3.2, 3.7, 'W1', 'tail1')
A.b(6.6, 8.4, -0.95, 0.95, 6.2, 6.45, 'F2', 'tail1')
band(5.3, 0.7, 1.8, 0.25, 3.85, 6.5, 'tail1')
A.b(8.4, 10.4, -1.05, 1.05, 3.8, 5.9, 'F1', 'tail2')
A.b(8.4, 10.4, -1.05, 1.05, 3.4, 3.8, 'W1', 'tail2')
A.b(8.7, 10.1, -0.7, 0.7, 5.9, 6.15, 'F2', 'tail2')
A.b(9.2, 9.7, -1.12, 1.12, 4.2, 5.97, 'B1', 'tail2')
A.b(10.2, 11.3, -0.85, 0.85, 3.0, 5.3, 'F1', 'tail2')                      # the tail bends down ...
A.b(10.9, 12.4, -0.65, 0.65, 1.8, 3.5, 'F1', 'tail2')                      # ... into the long lower lobe, swept back
A.b(12.2, 14.0, -0.52, 0.52, 0.6, 2.0, 'B1', 'tail2')
A.b(10.8, 12.0, -0.6, 0.6, 5.0, 6.6, 'F1', 'tail2')                        # fleshy upper lobe, a little shorter
A.b(11.8, 13.4, -0.48, 0.48, 6.4, 7.5, 'B1', 'tail2')
globals().update(A.module())
