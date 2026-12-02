# Flamingo: Traits: 1 a long S-curved neck carrying a bent, black-tipped bill; 2 standing on one long thin leg, the other folded up under the body; 3 a pink body with a deeper pink wing edge, black wing tips, a pale bill and pale tail fluff.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Flamingo', move='waddle', rarity='Common', title='Flamingo', note='')
A.tones('P', 'ff8fb4').tones('D', 'ff5a8a').tones('W', 'fff0f4').pal(NK='ff8fb4', TP='2b2430', LG='ff6f9c', LK='e8457c', BL='ff5a8a')
A.smooth('NK', 'TP', 'LG', 'LK')                                           # neck, legs and bill tip are about a stud thick or less: no studs
A.body(0.1, 4.6)

# ---- the standing leg (left): one long column 0.5 thick, a joint half way, a webbed foot ----
A.bone('leg.L', (0.3, 0.1, 4.0), (0.3, 0.1, 0.0))
A.b(-0.15, 0.35, 0.05, 0.55, 0.2, 4.25, 'LG', 'leg.L')
A.b(-0.25, 0.45, -0.05, 0.65, 1.9, 2.45, 'LK', 'leg.L')
A.b(-0.65, 0.5, -0.35, 0.95, 0.0, 0.22, 'LK', 'leg.L')                     # webbed foot ...
A.b(-1.05, -0.6, -0.15, 0.75, 0.0, 0.2, 'LK', 'leg.L')                     # ... narrowing to the front

# ---- the folded leg (right): drawn up under the body, the joint pointing back, the foot tucked into the belly ----
A.bone('leg.R', (-0.7, 0.2, 4.0), (-0.7, 1.25, 2.9))
A.limb((-0.7, 0.1, 4.3), (-0.7, 1.25, 2.9), 0.5, 0.5, 'LG', 'leg.R')
A.b(0.95, 1.6, -1.05, -0.35, 2.55, 3.2, 'LK', 'leg.R')
A.limb((-0.7, 1.25, 2.85), (-0.7, -0.5, 3.85), 0.5, 0.5, 'LG', 'leg.R')
A.b(-1.0, -0.4, -1.05, -0.35, 3.5, 4.25, 'LK', 'leg.R')

# ---- body: a plump pink oval; folded wings with a deeper pink lower edge and black tips; short tail over pale fluff ----
A.loaf(-1.1, 1.1, 1.25, 3.9, 6.1, 'P', side=0)
A.bone_lr('wing.%', (1.25, -0.5, 5.7), (1.5, 1.4, 4.8))
A.s(-0.9, 1.0, 1.2, 1.55, 4.75, 5.85, 'P3', 'wing.%')                      # folded wing
A.s(-0.6, 1.25, 1.2, 1.62, 4.3, 4.78, 'D1', 'wing.%')                      # its deeper pink edge
A.s(1.05, 1.85, 1.1, 1.56, 4.35, 5.05, 'TP', 'wing.%')                     # black wing tips
A.bone('tail1', (0, 1.1, 5.1), (0, 2.0, 4.9))
A.b(1.35, 1.95, -0.55, 0.55, 4.7, 5.4, 'P3', 'tail1')
A.b(1.05, 1.6, -0.6, 0.6, 4.25, 4.75, 'W1', 'tail1')                       # pale fluff under the tail

# ---- the S-neck (smooth: it is about a stud thick): forward from the chest, up, back again, then forward into the head ----
N1, N2, N3 = (0, -1.75, 6.45), (0, -0.7, 7.5), (0, -0.95, 8.35)
A.chain('neck', [(0, -1.2, 5.4), N1, N3])
A.limb((0, -0.8, 5.3), (0, -1.65, 5.85), 1.0, 1.0, 'NK', 'neck1', extend=0.3)
A.b(-2.2, -1.3, -0.45, 0.45, 5.65, 6.55, 'NK', 'neck1')                    # the forward loop of the S
A.limb(N1, N2, 0.85, 0.85, 'NK', 'neck2', extend=0.4)
A.limb((0, -0.7, 7.45), N3, 0.8, 0.8, 'NK', 'neck2', extend=0.3)

# ---- head: an eye wrapped round each front corner, a pale bill bent down into a black tip ----
F = -1.85
A.bone('head', N3, (0, -0.95, 9.6), 'neck2')
A.loaf(F, -0.15, 1.1, 7.95, 9.35, 'P', bone='head', front=0, side=0, belly=0, back=0.25, inset=0.3)
A.b(F - 0.9, F + .05, -0.42, 0.42, 8.1, 8.75, 'W1', 'head')                # pale bill ...
A.b(F - 1.35, F - 0.8, -0.36, 0.36, 7.45, 8.55, 'TP', 'head')              # ... bent down into a black tip
A.eyes(F, 1.18, 8.35, w=-0.7, h=0.62, iris=None, blush=None)               # front half, measured from the corner (w < 0) ...
A.eyes_side(1.1, F - .08, 8.35, d=0.72, h=0.62, iris=None, style='dot')    # ... and the side half: one eye round the corner
A.s(F - .05, F, 0.55, 1.05, 8.03, 8.28, 'BL', 'head')                      # deep pink blush
globals().update(A.module())
