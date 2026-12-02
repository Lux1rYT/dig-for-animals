# Anglerfish: Traits: 1 a lure on a stalk arcing forward over the face, ending in a glowing yellow bulb, 2 a huge underbite mouth with long pale needle teeth (the paler lower jaw juts out, its fangs stand in front of the upper lip), 3 a round dark plum body that is mostly head, a paler belly, pale bright eyes on bumps at the top corners, small fins.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Anglerfish', move='swim', rarity='Epic', title='Anglerfish', note='Lives in the deep, dark sea')
A.tones('F', '5a3a6a').tones('B', '7a5a8a').pal(WH='d9f5ff', MO='4a1c3e', TG='fffaf0').glows(GL='ffe45a')
A.body(0.0, 3.1)

# ---- head-body: one round stepped block over the mouth, a paler belly that climbs the flanks ----
A.b(-2.0, 1.6, -1.65, 1.65, 2.8, 4.8, 'F1')                                # skull and body in one
A.s(-1.75, 1.3, 1.65, 2.05, 2.95, 4.6, 'F3')                               # side steps, two deep: a round head
A.s(-1.2, 0.9, 2.05, 2.3, 3.3, 4.2, 'F3')
A.b(-1.6, 1.2, -1.35, 1.35, 4.8, 5.2, 'F2')                                # rounded top, two steps
A.b(-1.1, 0.6, -0.8, 0.8, 5.2, 5.45, 'F2')
A.b(1.6, 2.05, -1.35, 1.35, 2.95, 4.5, 'F1')                               # rear step toward the tail
A.b(0.3, 1.75, -1.7, 1.7, 2.0, 3.2, 'B1')                                  # pale belly behind the jaw
A.s(-2.2, -1.1, 1.15, 2.35, 3.6, 4.9, 'F1')                               # eye bumps on the top corners
A.eyes(-2.2, 1.25, 3.75, w=1.1, h=1.0, bone='body', style='white', blush=None)
A.eyes_side(2.35, -2.2, 3.75, d=0.95, h=1.0, bone='body', style='white')

# ---- the mouth: dark roof and throat, upper needle teeth ----
A.b(-1.98, 0.35, -1.6, 1.6, 2.72, 2.82, 'MO')                              # roof of the mouth
A.b(0.25, 0.4, -1.55, 1.55, 1.9, 2.8, 'DK')                                # throat
for x in (-0.9, 0.0, 0.9):
    A.b(-1.95, -1.65, x - 0.15, x + 0.15, 2.0, 2.76, 'TG')                 # upper teeth
A.s(-1.2, -0.9, 1.15, 1.45, 2.2, 2.76, 'TG')

# ---- the lower jaw: pale, juts out past the upper lip, hangs open, long needle fangs ----
A.bone('jaw', (0, 0.4, 2.6), (0, -2.7, 1.8))
A.tilt((0, 0.4, 2.6), 18)
A.b(-2.9, 0.5, -1.75, 1.75, 1.55, 2.4, 'B1', 'jaw')                        # jaw, rounded under like a U
A.s(-2.6, 0.2, 1.75, 2.0, 1.75, 2.4, 'B3', 'jaw')                          # side steps
A.b(-2.75, 0.3, -1.4, 1.4, 1.2, 1.55, 'B1', 'jaw')
A.b(-2.4, 0.0, -0.95, 0.95, 0.95, 1.2, 'B4', 'jaw')                        # underside step
A.b(-2.9, -2.45, -1.75, 1.75, 2.4, 2.85, 'B1', 'jaw')                      # lip
A.s(-2.45, -0.1, 1.45, 1.75, 2.4, 2.7, 'B1', 'jaw')
A.b(-2.45, 0.3, -1.45, 1.45, 2.35, 2.42, 'MO', 'jaw')                      # floor of the mouth
for x, top in ((-1.3, 3.9), (-0.45, 4.15), (0.45, 3.8), (1.3, 4.0)):  
    A.b(-2.85, -2.53, x - 0.15, x + 0.15, 2.8, top, 'TG', 'jaw')           # needle fangs
for y, top in ((-2.1, 3.5), (-1.3, 3.15)):
    A.s(y - 0.15, y + 0.15, 1.47, 1.75, 2.65, top, 'TG', 'jaw')
A.untilt()

# ---- the lure: a stalk on antenna.L arcing forward over the face, a glowing bulb ----
P = [(0, -0.8, 5.3), (0, -1.05, 6.4), (0, -1.75, 7.2), (0, -2.7, 7.3), (0, -3.2, 6.7)]
A.bone('antenna.L', P[0], (0, -3.2, 6.0))
for a, c in zip(P, P[1:]):
    A.limb(a, c, 0.4, 0.4, 'F2', 'antenna.L', extend=0.2)
A.b(-3.4, -3.0, -0.27, 0.27, 6.45, 6.7, 'F3', 'antenna.L')                 # collar
A.b(-3.62, -2.78, -0.42, 0.42, 5.65, 6.5, 'GL', 'antenna.L')               # bulb
A.b(-3.45, -2.95, -0.25, 0.25, 5.35, 5.7, 'GL', 'antenna.L')

# ---- small fins and a short tail ----
A.bone_lr('fin.%', (1.7, 0.8, 2.8), (2.6, 1.3, 2.45))
A.rbs((2.05, 1.0, 2.75), (0.8, 0.75, 0.42), 'F3', 'fin.%', rot=(0, 20, 35))
A.rbs((2.37, 1.3, 2.6), (0.45, 0.55, 0.38), 'F4', 'fin.%', rot=(0, 20, 35))
A.chain('tail', [(0, 1.9, 3.5), (0, 2.8, 3.5), (0, 3.7, 3.5)])
A.b(1.9, 2.9, -0.95, 0.95, 2.85, 4.15, 'F1', 'tail1')
A.b(1.95, 2.75, -0.2, 0.2, 4.1, 4.75, 'F3', 'tail1')                       # small back fin
A.b(2.0, 2.7, -0.18, 0.18, 2.4, 2.9, 'F3', 'tail1')
A.b(2.75, 3.25, -0.22, 0.22, 2.6, 4.4, 'F3', 'tail2')                      # tail fin, darker edge
A.b(3.2, 3.65, -0.2, 0.2, 2.35, 4.65, 'F4', 'tail2')
globals().update(A.module())
