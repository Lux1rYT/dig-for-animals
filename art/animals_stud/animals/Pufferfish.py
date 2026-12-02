# Pufferfish: Traits: a round stepped ball as wide as it is long, sixteen single-box orange spikes in two sizes, yellow above and cream below along one level line, big front eyes and pouting pink lips, tiny fins and a tiny tail fin.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Pufferfish', move='swim', rarity='Uncommon', title='Pufferfish', note='Puffs up when it is scared')
A.tones('Y', 'f2c84a').tones('C', 'fff6e0').pal(SP='d98a3a', MO='ff8fa8', IR='3f7fa8')
A.smooth('SP')
A.body(0.0, 3.0)
A.bone('head', (0, 0.3, 3.0), (0, -1.5, 3.0))                             # it is all face: the ball is the head
ZL = 2.55                                                                  # the level line: yellow above, cream below

# ---- the ball: a core crossed by a side slab and a front-to-back slab (rounded corners seen from above), split at the level line ----
A.b(-1.75, 1.75, -1.75, 1.75, ZL, 4.45, 'Y1', 'head'); A.b(-1.75, 1.75, -1.75, 1.75, 1.5, ZL, 'C1', 'head')
A.b(-1.15, 1.15, -2.2, 2.2, ZL, 3.95, 'Y3', 'head'); A.b(-1.15, 1.15, -2.2, 2.2, 2.0, ZL, 'C3', 'head')       # side steps
A.b(-2.2, 2.2, -1.55, 1.55, ZL, 4.15, 'Y1', 'head'); A.b(-2.2, 2.2, -1.55, 1.55, 1.85, ZL, 'C1', 'head')      # face and back
A.b(-1.25, 1.25, -1.25, 1.25, 4.45, 5.0, 'Y2', 'head')                     # top, two steps
A.b(-0.6, 0.6, -0.6, 0.6, 5.0, 5.2, 'Y2', 'head')
A.b(-1.2, 1.2, -1.2, 1.2, 0.95, 1.5, 'C4', 'head')                         # underside

# ---- face: big eyes, blush, a pouting mouth ----
A.eyes(-2.2, 0.4, 2.85, w=1.05, h=1.15, bone='head', blush=None)
A.s(-2.25, -2.18, 1.05, 1.5, 2.57, 2.84, 'BL', 'head')
A.b(-2.55, -2.15, -0.52, 0.52, 2.34, 2.62, 'MO', 'head')                  # pouting lips: the lower one pushed further out
A.b(-2.65, -2.15, -0.45, 0.45, 1.94, 2.24, 'MO', 'head')
A.b(-2.48, -2.18, -0.33, 0.33, 2.2, 2.38, 'DK', 'head')                    # the mouth between them

# ---- spikes: one box each, sunk into the ball; 8 big, 8 small ----
def spike1(p, d, big):
    L = math.sqrt(sum(c * c for c in d)); d = [c / L for c in d]
    out, w = (0.6, 0.5) if big else (0.42, 0.4)
    A.limb(tuple(p[i] - d[i] * 0.35 for i in range(3)), tuple(p[i] + d[i] * out for i in range(3)), w, w, 'SP', 'head')
spike1((0, 0.3, 5.2), (0, 0.3, 1), True)                                   # top
spike1((0, 1.55, 4.45), (0, 0.75, 0.7), True)                              # top, toward the tail
for sx in (1, -1):
    spike1((1.5 * sx, 0.0, 4.45), (0.75 * sx, 0.05, 0.65), True)           # shoulders
    spike1((2.2 * sx, 0.55, 3.45), (1.0 * sx, 0.2, 0.15), True)            # flanks
    spike1((1.6 * sx, 0.2, 1.5), (0.7 * sx, 0.1, -0.7), True)              # lower flanks
    spike1((1.45 * sx, -1.45, 4.45), (0.55 * sx, -0.45, 0.7), False)       # over the eyes, toward the sides
    spike1((2.2 * sx, -0.9, 2.3), (1.0 * sx, -0.35, -0.3), False)          # cheeks
    spike1((1.25 * sx, 2.2, 3.6), (0.5 * sx, 0.8, 0.25), False)            # back
    spike1((0.9 * sx, 1.1, 0.95), (0.35 * sx, 0.45, -0.8), False)          # under the belly

# ---- tiny fins and tail fin ----
A.bone_lr('fin.%', (2.15, -0.55, 2.8), (2.8, -0.2, 2.8), 'head')
A.rbs((2.4, -0.5, 2.8), (0.5, 0.42, 0.6), 'Y3', 'fin.%', rot=(0, 0, 35))
A.rbs((2.69, -0.29, 2.8), (0.32, 0.45, 0.9), 'Y3', 'fin.%', rot=(0, 0, 35))
A.chain('tail', [(0, 2.2, 3.0), (0, 3.2, 3.0)], parent='head')
A.b(2.05, 2.65, -0.35, 0.35, 2.65, 3.35, 'Y1', 'tail1')
A.b(2.6, 3.15, -0.25, 0.25, 2.2, 3.8, 'Y3', 'tail1')
globals().update(A.module())
