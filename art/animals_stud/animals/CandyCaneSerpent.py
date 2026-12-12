# Candy Cane Serpent (Christmas sample, Legendary): Traits: 1 a red-and-white striped snake whose front rises in a
# candy cane: a coil on the ground, a tall straight shaft, then the hook curving forward over into the head; 2 the
# Legendary outline extra and action pose: reared up to strike, jaws open on white fangs, a holly ruff (six dark
# green leaves lying flat round the neck under the head, three red berries in front); 3 mint-glowing slit eyes under red brows, a forked
# tongue. Glow (Legendary): the eyes only. The top of the head stays plain.
# Christmas event animal (Max approved 2026-12-09, through the master chat): on the event list (events.csv), not the
# roster; packed into the kit with event = "Christmas2026".
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('CandyCaneSerpent', move='slither', rarity='Legendary', title='Candy Cane Serpent',
           note="Hangs on the tallest Christmas tree and pretends to be a sweet")
A.tones('W', 'f4f1ec').tones('R', 'd8232f').pal(HL='2f8a3c', HB='c8102e', MO='5a0f1a', FN='ffffff', TG='d8232f').glows(GL='7dffc4')
A.smooth('HL', 'HB', 'FN')
A.body(0.0, 0.42)

# ---- the path: tail tip on the ground, a coil, the shaft rising, the hook forward to the head ----
GROUND = [(0.9, 4.6, 0.33), (1.6, 3.4, 0.37), (1.4, 2.0, 0.41), (0.2, 1.0, 0.46), (-1.2, 0.6, 0.5), (-1.6, -0.6, 0.54), (-0.8, -1.3, 0.83)]   # resting on the ground (z = half the width)
CANE = [(-0.8, -1.3, 0.83), (-0.25, -1.2, 2.2), (0.0, -1.0, 3.7), (0.0, -0.95, 5.2), (0.0, -1.15, 6.4), (0.0, -1.7, 7.3), (0.0, -2.6, 7.55), (0.0, -3.0, 7.3)]
A.chain('tail', [GROUND[3], GROUND[2], GROUND[1], GROUND[0]])               # tail1..3: from the coil to the tip
A.bone('seg1', CANE[0], CANE[3])                                            # the shaft ...
A.bone('seg2', CANE[3], CANE[6], 'seg1')                                    # ... and the hook
A.bone('head', CANE[6], (0, -4.8, 7.2), 'seg2')

def width(t):                                                               # 0 at the tail tip, 1 at the neck
    return 0.55 + 0.7 * min(1, t * 1.6) - 0.25 * max(0, t - 0.75) * 4

PATH = GROUND + CANE[1:]
BONE = ['tail3', 'tail2', 'tail1', 'body', 'body', 'body', 'seg1', 'seg1', 'seg1', 'seg2', 'seg2', 'seg2', 'seg2']
n = len(PATH) - 1
for i in range(n):                                                          # stripes: red and white, segment by segment
    w = width((i + 0.5) / n)
    A.limb(PATH[i], PATH[i + 1], w, w, 'R1' if i % 2 else 'W1', BONE[i], extend=0.3)
for i in range(1, n):                                                       # a thin red ring at every white segment's ends
    if i % 2 == 1:
        a, c = PATH[i - 1], PATH[i]
        p = tuple(c[k] - (c[k] - a[k]) * 0.08 for k in range(3))
        w = width(i / n) + 0.08
        A.limb(p, c, w, w, 'R2', BONE[i - 1])

# ---- head: forward at the end of the hook, open jaw with fangs, mint slit eyes, a forked tongue ----
A.b(-4.85, -2.85, -0.95, 0.95, 6.75, 7.85, 'W1', 'head')                    # skull
A.b(-4.6, -3.0, -0.7, 0.7, 7.85, 8.05, 'W2', 'head')                        # flat top (stays plain)
A.b(-4.0, -3.6, -0.97, 0.97, 6.8, 7.8, 'R1', 'head')                        # a red stripe round the skull
A.b(-4.9, -4.85, -0.6, 0.6, 6.85, 7.05, 'MO', 'head')                       # upper lip line
A.eyes_glow(-4.85, 0.22, 7.3, w=0.58, h=0.38, key='GL', brow='R1')
A.bone('jaw', (0, -3.0, 6.75), (0, -4.6, 6.2), 'head')
A.limb((0, -3.0, 6.55), (0, -4.6, 6.0), 1.6, 0.4, 'W3', 'jaw', extend=0.2)  # lower jaw, dropped open
A.limb((0, -3.1, 6.75), (0, -4.4, 6.35), 1.3, 0.3, 'MO', 'jaw')             # mouth inside
A.s(-4.75, -4.55, 0.42, 0.62, 6.35, 6.8, 'FN', 'head')                      # fangs
A.limb((0, -4.2, 6.45), (0, -5.3, 6.15), 0.3, 0.14, 'TG', 'jaw')            # tongue ...
A.limbs((0.08, -5.25, 6.17), (0.3, -5.7, 6.1), 0.16, 0.14, 'TG', 'jaw')     # ... forked

# ---- holly collar round the neck below the head: three leaves and a cluster of berries (the outline extra) ----
NECK = (0.0, -1.15, 6.25)                                                   # on the shaft, just under the head
for ang in range(0, 360, 60):                                               # six holly leaves lying flat: a ruff
    a = math.radians(ang)
    c = (math.sin(a) * 1.05, NECK[1] - math.cos(a) * 1.05, NECK[2])
    A.rb(c, (0.75, 1.5, 0.28), 'HL', 'seg1', rot=(0, 0, ang))
for dx, dy in ((-0.28, 0.0), (0.28, 0.0), (0.0, -0.3)):                     # three red berries on the front leaves
    A.b(NECK[1] - 1.25 + dy, NECK[1] - 0.85 + dy, dx - 0.2, dx + 0.2, NECK[2] + 0.1, NECK[2] + 0.5, 'HB', 'seg1')
globals().update(A.module())
