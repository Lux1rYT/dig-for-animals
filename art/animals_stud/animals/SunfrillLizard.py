# Sunfrill Lizard (imaginary, ground, Uncommon): Traits: 1 a huge sunburst frill spread round the neck like a rising
# sun: golden panels held open by red spines that stick out past the edge, open below the throat; 2 running upright on
# long hind legs (a frilled lizard's sprint), small arms held in front, a long tail for balance; 3 the head with its
# jaws open in a hiss (pink inside), eye bulges with pale slits under brows on their fronts, showing head-on. The
# Uncommon marking set: the red spines and dark rings round the tail. No glow (Uncommon).
# On the roster since 2026-12-07 (Upside Outback, Uncommon, 1 in 12; Max let the animals chat pick): see the vault note
# "Dig for Animals - Imaginary Animals (sample of three)".
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('SunfrillLizard', move='stride', rarity='Uncommon', title='Sunfrill Lizard',
           note="Opens its frill like a sunrise at anything that comes near, then runs away on two legs")
A.tones('L', 'a68a45').tones('F', 'f0c43a').pal(R='e0402a', EYW='fff0a0', IR='2a2010')
A.body(0.6, 2.5)

# ---- the body: leaning forward, a pale belly ----
A.limb((0, 1.0, 2.2), (0, -1.0, 4.0), 1.5, 1.4, 'L1', 'body', extend=0.5)
A.limb((0, 0.67, 1.83), (0, -1.33, 3.63), 1.15, 0.5, 'L4', 'body')

# ---- head: neck, jaws open in a hiss, eye bulges with slits on their fronts; the top stays plain ----
A.bone('head', (0, -1.5, 4.3), (0, -3.2, 4.6))
A.limb((0, -0.9, 3.9), (0, -1.7, 4.4), 1.0, 1.0, 'L1', 'head', extend=0.3)  # neck
A.b(-3.3, -1.7, -0.75, 0.75, 4.0, 5.0, 'L1', 'head')
A.b(-3.1, -1.9, -0.55, 0.55, 5.0, 5.2, 'L2', 'head')                       # light top
A.b(-4.2, -3.25, -0.6, 0.6, 4.55, 5.0, 'L1', 'head')                       # upper jaw ...
A.b(-4.0, -3.25, -0.55, 0.55, 3.75, 4.12, 'L3', 'head')                    # ... lower jaw, dropped open ...
A.b(-3.55, -3.25, -0.5, 0.5, 4.1, 4.57, 'PK', 'head')                      # ... pink inside
A.b(-4.25, -4.2, -0.3, 0.3, 4.62, 4.75, 'DK', 'head')                      # nostril line
A.s(-3.25, -2.55, 0.7, 1.15, 4.4, 5.1, 'L1', 'head')                      # eye bulges ...
A.eyes_glow(-3.25, 0.74, 4.55, w=0.36, h=0.3, key='EYW', brow='L3')       # ... a pale slit on each front

# ---- the frill: golden panels in a fan round the neck (open below the throat), red spines past the edge ----
FY, FZ = -1.4, 4.5
for k in range(-3, 4):                                                     # seven panels, 36 degrees apart
    a = math.radians(36 * k); c = (math.sin(a) * 1.35, FY, FZ + math.cos(a) * 1.35)
    A.rb(c, (1.3, 0.5, 2.0), 'F1', 'head', rot=(0, 36 * k, 0))
for k in range(-3, 3):                                                     # a spine between each two panels
    a = math.radians(36 * k + 18); c = (math.sin(a) * 1.45, FY - 0.06, FZ + math.cos(a) * 1.45)
    A.rb(c, (0.24, 0.62, 2.3), 'R', 'head', rot=(0, 36 * k + 18, 0))
for k in (-3.5, 3.5):                                                      # and one on each lower edge
    a = math.radians(36 * k); c = (math.sin(a) * 1.45, FY - 0.06, FZ + math.cos(a) * 1.45)
    A.rb(c, (0.24, 0.62, 2.3), 'R', 'head', rot=(0, 36 * k, 0))

# ---- small arms held in front ----
A.bone_lr('arm.%', (0.7, -0.9, 3.5), (1.0, -1.6, 2.8))
A.limbs((0.65, -0.85, 3.55), (1.0, -1.6, 2.85), 0.5, 0.5, 'L3', 'arm.%', extend=0.2)
A.s(-1.85, -1.4, 0.8, 1.22, 2.55, 2.9, 'L3', 'arm.%')

# ---- long hind legs for running, clawed feet ----
A.bone_lr('leg.%', (0.85, 0.7, 2.3), (1.0, 0.1, 0.0))
A.limbs((0.85, 0.75, 2.35), (1.05, 1.25, 1.15), 0.75, 0.85, 'L1', 'leg.%', extend=0.3)
A.limbs((1.05, 1.25, 1.15), (1.05, 0.5, 0.35), 0.55, 0.55, 'L3', 'leg.%', extend=0.2)
A.s(-0.35, 0.85, 0.75, 1.35, 0.0, 0.35, 'L3', 'leg.%')                     # foot
for x in (0.82, 1.05, 1.28):
    A.s(-0.6, -0.3, x - 0.08, x + 0.08, 0.0, 0.25, 'DK', 'leg.%')           # claws

# ---- the tail for balance, dark rings ----
T = [(0, 1.0, 2.1), (0, 2.5, 1.45), (0, 4.0, 0.85), (0, 5.5, 0.5)]
A.chain('tail', T)
for i, w in enumerate((0.85, 0.65, 0.5)):
    A.limb(T[i], T[i + 1], w, w, 'L1', 'tail%d' % (i + 1), extend=0.25)
for i, s in ((1, 0.35), (1, 0.75), (2, 0.4), (2, 0.8)):                     # rings: along segment i at share s
    a, c = T[i], T[i + 1]; p = tuple(a[k] + (c[k] - a[k]) * s for k in range(3)); d = [c[k] - a[k] for k in range(3)]
    L = math.sqrt(sum(v * v for v in d)); d = [v / L for v in d]; w = (0.65, 0.5)[i - 1] + 0.12
    A.limb(tuple(p[k] - 0.13 * d[k] for k in range(3)), tuple(p[k] + 0.13 * d[k] for k in range(3)), w, w, 'L3', 'tail%d' % (i + 1))
globals().update(A.module())
