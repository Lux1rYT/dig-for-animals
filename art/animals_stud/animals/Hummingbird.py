# Hummingbird: Traits: 1 a dark needle bill, longer than one and a half heads; 2 a ruby throat patch on an emerald body with a pale belly, big eyes wrapped round the head's front corners; 3 stiff wings swept up and back, three feather slabs each, and a fan tail; hovering.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Hummingbird', move='flap', rarity='Common', title='Hummingbird', note='', scale=1.25)   # a small animal, built bigger (guide rule 19)
A.tones('T', '2fb86a').tones('W', 'f2f6ee').pal(RB='e0307f', BK='2b2430')   # ruby: the guide's e83a8a taken a shade deeper, it sat only
#                                                                           15 grey points from the emerald (rule 15 asks for 20); now 24
A.smooth('RB', 'BK')                                                       # the shiny throat, the bill and the feet: no studs
A.body(0.0, 3.0)
F = -1.2                                                                   # the face plane

# ---- body: hovering head-up; an emerald chest and a smaller rump stepping down and back, a pale belly band on each ----
A.b(-0.95, 0.25, -0.8, 0.8, 2.5, 3.5, 'T1')                                # chest
A.b(-0.1, 0.75, -0.65, 0.65, 2.1, 3.1, 'T1')                               # rump
A.b(-1.02, -0.2, -0.87, 0.87, 2.43, 2.98, 'W1')                            # pale belly, a band wider than the chest ...
A.b(-0.25, 0.5, -0.72, 0.72, 2.03, 2.45, 'W1')                             # ... and under the rump
A.b(-1.02, -0.85, -0.62, 0.62, 3.0, 3.45, 'RB')                            # the ruby patch runs down onto the chest
A.s(-0.74, -0.42, 0.22, 0.54, 2.13, 2.48, 'BK')                            # tiny feet, tucked up

# ---- head: big, emerald, a ruby throat band round the front, an eye wrapped round each front corner, the needle bill ----
A.bone('head', (0, -0.6, 3.45), (0, -0.6, 4.9))
A.loaf(F, -0.1, 0.9, 3.4, 5.0, 'T', bone='head', front=0, side=0, belly=0, back=0.25, cap=0.25, inset=0.3)
A.b(-0.85, -0.2, -0.6, 0.6, 3.0, 3.6, 'T1', 'head')                        # neck box, hidden in the chest: no gap when the head moves
A.b(F - .05, F + .6, -0.95, 0.95, 3.35, 3.85, 'RB', 'head')                # ruby throat, front and cheeks in one box
A.eyes(F, 0.98, 3.85, w=-0.62, h=0.72, iris=None, blush=None)              # front half, measured from the corner (w < 0) ...
A.eyes_side(0.9, F - .08, 3.85, d=0.7, h=0.72, iris=None, style='dot')     # ... and the side half: one eye round the corner
A.b(F - .45, F + .05, -0.22, 0.22, 3.9, 4.3, 'BK', 'head')                 # bill: a short base ...
A.b(F - 2.0, F - .4, -0.15, 0.15, 3.95, 4.25, 'BK', 'head')                # ... and the needle, 0.3 thick

# ---- wings: stiff blades swept up and back; three feather slabs fan from the shoulder, long and dark at the leading edge,
#      shorter toward the body, each a little under the one before (and starting a little deeper: no shared end plane) ----
S, T = (0.6, 0.1, 3.15), (2.3, 0.9, 4.75)
L = math.dist(S, T); u = tuple((T[i] - S[i]) / L for i in range(3))        # along the wing
h = math.hypot(u[0], u[1]); c = (-u[1] / h, u[0] / h, 0.0)                 # level, toward the trailing edge
n = (u[1] * c[2] - u[2] * c[1], u[2] * c[0] - u[0] * c[2], u[0] * c[1] - u[1] * c[0])   # out of the wing's top


def at(back, down, along): return tuple(S[i] + c[i] * back - n[i] * down + u[i] * along for i in range(3))


A.bone_lr('wing.%', (0.7, 0.15, 3.2), T)
A.limbs(S, T, 0.5, 0.34, 'T4', 'wing.%')
A.limbs(at(0.4, 0.07, -0.05), at(0.4, 0.07, 1.75), 0.45, 0.34, 'T3', 'wing.%')
A.limbs(at(0.75, 0.14, -0.1), at(0.75, 0.14, 1.05), 0.4, 0.34, 'T1', 'wing.%')

# ---- fan tail: three feathers spreading down and back ----
A.bone('tail1', (0, 0.6, 2.5), (0, 1.1, 1.85))
A.limb((0, 0.5, 2.65), (0, 1.1, 1.9), 0.7, 0.4, 'T3', 'tail1')
A.limbs((0.3, 0.5, 2.65), (0.85, 1.0, 2.0), 0.5, 0.36, 'T4', 'tail1')
globals().update(A.module())
