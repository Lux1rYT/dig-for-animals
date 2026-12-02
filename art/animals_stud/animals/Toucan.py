# Toucan: Traits: 1 a huge smooth bill as long as the body in three bands (orange base, yellow middle, dark hooked tip), held a little open; 2 a black body with a pale yellow bib over throat and chest; 3 a blue ring round each eye, wrapped round the head's front corners, small blue-grey feet; perched upright, the head turned to its left.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

class Turned(Animal):
    """The kit's Animal plus a yaw: boxes made between turn(o, rz) and unturn() are turned rz degrees about the vertical
    axis through o (+ = the front swings to the animal's left). pt() carries a point (a bone) through the turn.
    A tilt set inside a turn pitches the box in the turned frame (the open lower mandible)."""
    _t = None

    def turn(self, o, rz):
        self._t = (tuple(o), rz); return self

    def unturn(self):
        self._t = None; return self

    def pt(self, p):
        if not self._t: return tuple(p)
        o, rz = self._t; c = math.radians(rz); x, y = p[0] - o[0], p[1] - o[1]
        return (o[0] + x * math.cos(c) - y * math.sin(c), o[1] + x * math.sin(c) + y * math.cos(c), p[2])

    def b(self, y0, y1, x0, x1, z0, z1, key, bone='body'):
        if not self._t: return Animal.b(self, y0, y1, x0, x1, z0, z1, key, bone)
        c = self.pt(self.tp(((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)))
        return self.rb(c, (abs(x1 - x0), abs(y1 - y0), abs(z1 - z0)), key, bone, rot=(sum(t[1] for t in self._tilt), 0, self._t[1]))


A = Turned('Toucan', move='waddle', rarity='Uncommon', title='Toucan', note='')
A.tones('K', '22242e').tones('B', 'fff3c8').pal(OR='ff9a2e', OR2='e07a1a', YL='ffd23a', YL2='e6b21e', TP='2b2430', RG='5fa8e0', FT='7b93b6')
A.smooth('OR', 'OR2', 'YL', 'YL2', 'TP', 'RG', 'FT')                      # the bill is glossy horn, the eye ring bare skin: no studs
A.body(0.1, 1.8)
F = -1.5                                                                   # the face plane (before the head turn)

# ---- small feet, two toes forward ----
A.legs('leg.%', 0.65, -0.15, 0.85, w=0.5, d=0.5, key='FT', paw='FT', paw_h=0.25, toes=2, fwd=0.5, grow=0.13)

# ---- torso: black and upright, the folded wings are its side steps; pale yellow bib; a pale rump band over the tail ----
A.loaf(-0.8, 1.0, 1.2, 0.5, 3.0, 'K', front=0, cap=0, side=0)
A.b(-1.1, -0.75, -0.9, 0.9, 1.05, 3.2, 'B1')                              # bib on the chest ...
A.b(-1.3, -1.05, -0.6, 0.6, 1.6, 3.2, 'B1')                               # ... puffed out under the throat
A.b(0.95, 1.35, -0.8, 0.8, 1.5, 1.95, 'B1')                                # rump band
A.bone_lr('wing.%', (1.2, -0.1, 2.7), (1.7, 0.5, 1.0))
A.s(-0.7, 0.85, 1.15, 1.6, 1.25, 2.8, 'K3', 'wing.%')                      # folded wings
A.s(0.0, 1.25, 1.15, 1.5, 0.75, 1.5, 'K3', 'wing.%')
A.bone('tail1', (0, 1.0, 1.3), (0, 1.7, 0.6))
A.limb((0, 0.9, 1.45), (0, 1.7, 0.62), 1.4, 0.5, 'K3', 'tail1')            # square tail, down and back

# ---- head: black crown, pale throat, a blue ring and an eye wrapped round each front corner; turned 18 degrees to its left,
#      so the bill shows its bands from the front and peeks past the head from behind ----
A.bone('head', (0, -0.4, 2.9), (0, -0.4, 4.4))
A.turn((0, -0.4, 2.9), 18)
A.loaf(F, 0.7, 1.7, 2.9, 5.3, 'K', bone='head', front=0, side=0, belly=0, inset=0.5)
A.b(F + .8, 0.4, -0.8, 0.8, 2.45, 3.1, 'K1', 'head')                        # neck box, hidden in the torso: no gap when the head moves
A.b(F - .05, F + .95, -1.75, 1.75, 2.85, 3.7, 'B1', 'head')                # throat and cheeks: the bib climbs onto the head
A.s(F - .05, F + 1.0, 0.72, 1.75, 3.7, 4.9, 'RG', 'head')                  # blue eye rings, front and side in one box
A.eyes(F - .05, 1.83, 3.9, w=-0.88, h=0.8, iris=None, blush=None)          # front half, measured from the corner (w < 0) ...
A.eyes_side(1.75, F - .13, 3.9, d=0.83, h=0.8, iris=None, style='dot')     # ... and the side half: one eye round the corner
A.s(F - .1, F - .05, 1.0, 1.5, 3.22, 3.5, 'BL', 'head')                   # blush

# ---- the bill: three stepped bands 0.9, 0.8 and 0.6 thick, the tip hooks down; the lower mandible hangs a little open ----
A.b(F - 1.2, F + .05, -0.45, 0.45, 3.4, 4.7, 'OR', 'head')
A.b(F - 2.25, F - 1.2, -0.4, 0.4, 3.4, 4.45, 'YL', 'head')
A.b(F - 2.9, F - 2.25, -0.3, 0.3, 3.15, 4.05, 'TP', 'head')
A.bone('jaw', A.pt((0, F, 3.4)), A.pt((0, F - 1.8, 3.2)), 'head')
A.tilt((0, F, 3.4), 9)
A.b(F - 1.2, F + .05, -0.38, 0.38, 3.0, 3.4, 'OR2', 'jaw')
A.b(F - 2.1, F - 1.2, -0.32, 0.32, 3.05, 3.4, 'YL2', 'jaw')
A.untilt()
A.unturn()
globals().update(A.module())
