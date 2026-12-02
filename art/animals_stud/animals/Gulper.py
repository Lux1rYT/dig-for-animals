# Gulper (monster, showpiece): a deep-sea giant that is mostly mouth. Traits: a round whale-like head-body, the lower jaw hanging wide open (a cream scoop with a green lip, a ring of chunky white teeth on both jaws, a pink tongue and a dark gullet), tiny bead eyes on bumps high on the sides, a cream belly with darker throat grooves, pale barnacles on the back, small fins and a three-part tail with a tall fluke.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Gulper', move='swim', tier='showpiece', rarity='Mythic', title='Gulper',
           note='Deep-sea giant that is mostly mouth. The lower jaw is on the jaw bone and built open by 32 degrees; it hangs in the air like the Shark.')
A.tones('F', '6fcdb0').tones('C', 'f7eed6').tones('T', 'f6b3b0').pal(MO='5a1a36', DK='24101f', TG='fffaf0', GV='d9c298', BN='f3ecdc', BD='b7ab98')
A.smooth('GV', 'BN', 'BD')
A.body(0.0, 8.2)
HW, ZP = 4.6, 9.0                                                          # half width, palate
YF, YW, YB = -7.8, -3.6, 2.6                                               # upper lip, back of the mouth, back of the body

# ---- head-body: a stepped dome that peaks over the mouth, green on top, cream below ----
A.b(YW, YB, -HW, HW, 5.4, 7.2, 'C1')                                       # cream belly
A.b(YW, YB, -HW, HW, 7.2, ZP, 'F1')                                        # flank
A.b(YF, YB, -HW, HW, ZP, 10.4, 'F1')                                       # forehead and back in one slab
A.b(YF + 0.4, YB - 0.5, -4.1, 4.1, 10.4, 11.2, 'F1')                       # the dome steps in, sloping away to the tail
A.b(YF + 1.0, YB - 1.6, -3.4, 3.4, 11.2, 11.8, 'F2')
A.b(YF + 2.0, YB - 3.0, -2.4, 2.4, 11.8, 12.2, 'F2')
A.b(YW + 0.5, YB - 0.5, -4.0, 4.0, 5.0, 5.4, 'C3')                         # belly steps
A.b(YW + 1.3, YB - 1.3, -3.0, 3.0, 4.7, 5.0, 'C4')
A.s(YW + 0.6, YB - 0.7, HW, HW + 0.35, 7.6, 10.1, 'F3')                    # side steps, two deep: a round flank
A.s(YW + 1.3, YB - 1.4, HW + 0.35, HW + 0.6, 8.2, 9.5, 'F3')
for y1, z in ((1.2, 6.6), (-1.4, 6.05)):
    A.s(YW + 0.2, y1, HW, HW + 0.07, z, z + 0.22, 'GV')                    # throat grooves run on along the belly
A.b(YB - 0.1, YB + 1.3, -3.8, 3.8, 7.2, 10.2, 'F1'); A.b(YB - 0.1, YB + 1.3, -3.8, 3.8, 6.0, 7.2, 'C1')    # rump step toward the tail
A.b(YB, YB + 1.2, -3.0, 3.0, 10.2, 10.5, 'F2')

# ---- upper lip, eye bumps, the roof and back of the mouth ----
A.b(YF - 0.3, YF, -HW + 0.5, HW - 0.5, ZP, ZP + 0.8, 'F3')                 # upper lip
A.s(YF + 0.2, YW + 0.6, HW, HW + 0.35, ZP, ZP + 0.8, 'F3')
A.s(-6.9, -5.4, 4.05, HW + 1.0, 9.9, 11.15, 'F2')                          # eye bumps, high on the sides
A.eyes(-6.9, HW + 0.13, 10.05, w=0.95, h=0.95, bone='body', style='dot', blush=None)
A.eyes_side(HW + 1.0, -6.9, 10.05, d=0.95, h=0.95, bone='body', style='dot')
A.b(YF + 0.6, YW - 0.1, -4.0, 4.0, ZP - 0.12, ZP, 'MO')                    # palate
A.b(YW - 0.1, YW, -4.4, 4.4, 5.4, ZP, 'MO')                                # back of the mouth
A.b(YW - 0.16, YW - 0.1, -2.6, 2.6, 5.45, 7.9, 'DK')                       # the gullet
A.b(YW - 0.16, YW - 0.1, -1.8, 1.8, 7.9, 8.4, 'DK')
for x in (-3.5, -2.1, -0.7, 0.7, 2.1, 3.5):
    A.b(YF - 0.25, YF + 0.3, x - 0.4, x + 0.4, ZP - 0.85, ZP + 0.05, 'TG') # upper teeth
for y in (-6.9, -5.6, -4.4):
    A.s(y - 0.38, y + 0.38, HW - 0.3, HW + 0.27, ZP - 0.85, ZP + 0.05, 'TG')

# ---- the lower jaw: a scoop on the jaw bone, hanging open ----
A.bone('jaw', (0, -1.2, 7.0), (0, -7.6, 3.0))
A.tilt((0, -1.2, 7.0), 32)
A.b(-9.2, -2.2, -4.3, 4.3, 5.7, 7.0, 'C1', 'jaw')                          # cream chin
A.b(-8.9, -2.6, -3.6, 3.6, 5.1, 5.7, 'C3', 'jaw')                          # pouch, two steps
A.b(-7.9, -3.6, -2.2, 2.2, 4.75, 5.1, 'C4', 'jaw')
A.b(-9.2, -8.3, -4.3, 4.3, 7.0, 7.9, 'F1', 'jaw')                          # lower lip
A.s(-8.3, -2.2, 3.5, 4.3, 7.0, 7.9, 'F1', 'jaw')
A.b(-8.3, -2.2, -3.5, 3.5, 7.0, 7.12, 'MO', 'jaw')                         # floor of the mouth
A.b(-7.3, -3.0, -2.2, 2.2, 7.12, 7.4, 'T1', 'jaw')                         # tongue
A.b(-7.9, -7.3, -1.5, 1.5, 7.12, 7.38, 'T1', 'jaw')
A.b(-6.6, -3.2, -1.5, 1.5, 7.4, 7.6, 'T2', 'jaw')
A.b(-6.4, -3.6, -0.12, 0.12, 7.6, 7.65, 'T4', 'jaw')
for x in (-2.8, -1.4, 0.0, 1.4, 2.8):
    A.b(-9.05, -8.5, x - 0.4, x + 0.4, 7.85, 8.7, 'TG', 'jaw')             # lower teeth
for y in (-7.7, -6.4, -5.1, -3.9):
    A.s(y - 0.38, y + 0.38, 3.62, 4.17, 7.85, 8.7, 'TG', 'jaw')
for x, top, back in ((-2.6, 6.4, -5.6), (-1.3, 6.7, -4.6), (0.0, 7.0, -3.8), (1.3, 6.7, -4.6), (2.6, 6.4, -5.6)):
    A.b(-9.27, -9.2, x - 0.2, x + 0.2, 5.7, top, 'GV', 'jaw')              # throat grooves: up the chin,
    A.b(-8.97, -8.9, x - 0.2, x + 0.2, 5.1, 5.7, 'GV', 'jaw')              # down the front of the pouch
    if abs(x) > 2: A.b(-8.85, back, x - 0.2, x + 0.2, 5.03, 5.1, 'GV', 'jaw')    # and back along the underside
    else: A.b(-7.85, back, x - 0.2, x + 0.2, 4.68, 4.75, 'GV', 'jaw')
A.s(-8.7, -3.3, 4.3, 4.37, 6.4, 6.6, 'GV', 'jaw')
A.s(-7.4, -3.3, 4.3, 4.37, 5.95, 6.15, 'GV', 'jaw')
A.untilt()

# ---- fins, dorsal fin, barnacles ----
A.bone_lr('fin.%', (HW, 0.0, 5.9), (HW + 1.9, 0.4, 5.2))
A.rbs((5.1, 0.0, 5.8), (1.4, 2.6, 0.5), 'F3', 'fin.%', rot=(0, 22, 0))     # small fins that droop outward, darker tips
A.rbs((6.07, 0.3, 5.41), (0.7, 1.8, 0.44), 'F4', 'fin.%', rot=(0, 22, 0))
A.b(-0.1, 2.05, -0.4, 0.4, 11.15, 12.6, 'F3')                              # small dorsal fin on the back slope
A.b(0.85, 2.05, -0.32, 0.32, 12.6, 13.1, 'F4')
def barnacle(x, y, s, z, bone='body'):                                     # a pale bump with a dark hole
    h = 0.45 * s
    A.b(y - s / 2, y + s / 2, x - s / 2, x + s / 2, z - 0.05, z + h, 'BN', bone)
    if s > 0.7:
        A.b(y - s * 0.31, y + s * 0.31, x - s * 0.31, x + s * 0.31, z + h, z + h + 0.2, 'BN', bone); h += 0.2
    A.b(y - s * 0.17, y + s * 0.17, x - s * 0.17, x + s * 0.17, z + h, z + h + 0.06, 'BD', bone)
for x, y, s, z in ((-1.2, -4.2, 1.0, 12.2), (1.3, -2.0, 0.6, 12.2), (2.9, -3.4, 0.8, 11.8), (-2.2, 0.3, 0.8, 11.8), (1.6, -7.05, 0.6, 11.2), (2.4, 1.5, 0.6, 11.2)):
    barnacle(x, y, s, z)

# ---- tail: three parts tapering into a tall fluke ----
A.chain('tail', [(0, 3.9, 8.4), (0, 6.8, 8.3), (0, 9.4, 8.25), (0, 13.5, 8.25)])
A.b(3.4, 6.8, -2.9, 2.9, 7.2, 9.8, 'F1', 'tail1'); A.b(3.4, 6.8, -2.9, 2.9, 6.5, 7.2, 'C1', 'tail1')
A.b(4.0, 6.6, -2.1, 2.1, 9.8, 10.1, 'F2', 'tail1')
A.s(4.1, 6.3, 2.9, 3.15, 7.6, 9.4, 'F3', 'tail1')
barnacle(-0.9, 5.2, 0.6, 10.1, 'tail1')
A.b(6.3, 9.4, -2.0, 2.0, 7.45, 9.4, 'F1', 'tail2'); A.b(6.3, 9.4, -2.0, 2.0, 7.0, 7.45, 'C1', 'tail2')
A.b(6.9, 9.2, -1.3, 1.3, 9.4, 9.65, 'F2', 'tail2')
A.s(7.0, 8.9, 2.0, 2.2, 7.8, 9.05, 'F3', 'tail2')
A.b(9.0, 11.2, -1.2, 1.2, 7.5, 9.0, 'F3', 'tail3')
A.b(10.6, 12.0, -0.5, 0.5, 6.9, 9.6, 'F3', 'tail3')                        # fluke: a thick stem, two broad lobes, darker tips
A.b(11.3, 13.0, -0.42, 0.42, 9.4, 11.0, 'F3', 'tail3'); A.b(12.0, 13.5, -0.34, 0.34, 10.8, 12.3, 'F4', 'tail3')
A.b(11.3, 13.0, -0.42, 0.42, 5.5, 7.1, 'F3', 'tail3'); A.b(12.0, 13.5, -0.34, 0.34, 4.2, 5.7, 'F4', 'tail3')
globals().update(A.module())
