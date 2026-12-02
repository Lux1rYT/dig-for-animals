# Parrot: Traits: 1 a big dark hooked beak on a pale bare face patch, big friendly eyes; 2 three colour blocks: a red body and head, a yellow band across the shoulders of the wings, blue wing tips and tail; 3 long blue tail feathers hanging down behind, perched upright.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

class Rolled(Animal):
    """The kit's Animal plus a roll: boxes made between roll(o, ry) and unroll() are turned ry degrees about the front-to-back
    axis through o (+ = the left side drops: a head cocked to one side). pt() carries a point (a bone) through the roll."""
    _r = None

    def roll(self, o, ry):
        self._r = (tuple(o), ry); return self

    def unroll(self):
        self._r = None; return self

    def pt(self, p):
        if not self._r: return tuple(p)
        o, ry = self._r; c = math.radians(ry); x, z = p[0] - o[0], p[2] - o[2]
        return (o[0] + x * math.cos(c) + z * math.sin(c), p[1], o[2] - x * math.sin(c) + z * math.cos(c))

    def b(self, y0, y1, x0, x1, z0, z1, key, bone='body'):
        if not self._r: return Animal.b(self, y0, y1, x0, x1, z0, z1, key, bone)
        c = self.pt(((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2))
        return self.rb(c, (abs(x1 - x0), abs(y1 - y0), abs(z1 - z0)), key, bone, rot=(0, self._r[1], 0))


A = Rolled('Parrot', move='flap', rarity='Uncommon', title='Parrot', note='')
A.tones('R', 'e8342e').tones('Y', 'ffd23a').tones('U', '2f7fe0').pal(FC='fbf4e6', BK='2b2430', BK2='4a4452', IR='c8862a')
A.smooth('FC')                                                             # the bare face is skin, not feathers: no studs
A.body(0.2, 1.8)


def lerp(p, q, t): return tuple(p[i] + (q[i] - p[i]) * t for i in range(3))
def at(x, p, q): return lerp(p, q, (x - p[0]) / (q[0] - p[0]))          # the point of the arm p -> q at this x


def stroke(p, q, y, w, t, key, bone, sx, ext=0.0):
    """a flat bar from p to q (x, z) in the plane y .. y + t, w wide: one wing feather"""
    (x0, z0), (x1, z1) = p, q
    ry = math.degrees(math.atan2(x0 - x1, z0 - z1))
    A.rb(((x0 + x1) / 2 * sx, y + t / 2, (z0 + z1) / 2), (w, t, math.hypot(x1 - x0, z1 - z0) + ext), key, bone, rot=(0, ry * sx, 0))


# ---- legs: short dark shanks on the leg bones; the dark feet stay planted on the root ----
for sx, s in ((1, 'L'), (-1, 'R')):
    lg = 'leg.' + s
    A.bone(lg, (0.55 * sx, 0.0, 1.1), (0.55 * sx, -0.2, 0.1))
    A.b(-0.35, 0.05, 0.35 * sx, 0.75 * sx, 0.1, 1.0, 'BK2', lg)                          # shank
    A.b(-0.8, 0.3, 0.25 * sx, 0.85 * sx, 0.0, 0.25, 'BK', 'root')                        # foot, two toes forward
    A.b(0.25, 0.6, 0.4 * sx, 0.7 * sx, 0.0, 0.18, 'BK', 'root')                          # and back

# ---- torso: red, upright ----
A.loaf(-0.85, 1.0, 0.95, 0.7, 3.5, 'R', front=0)

# ---- head: big and red, a pale bare face patch, big friendly eyes, a big dark hooked beak; cocked to one side, curious ----
F = -1.75                                                                  # the face plane
A.bone('head', (0, -0.3, 3.4), (0, -0.3, 5.2))
A.roll((0, -0.3, 3.6), 10)
A.b(F, 0.45, -1.6, 1.6, 3.35, 5.6, 'R1', 'head')                           # skull, wider than the body
A.b(F + .4, 0.05, -1.2, 1.2, 5.6, 5.9, 'R2', 'head')
A.b(0.4, 0.7, -1.15, 1.15, 3.65, 5.3, 'R1', 'head')
A.b(F + .3, 0.2, -1.25, 1.25, 3.15, 3.4, 'R4', 'head')                     # underside of the head
A.b(F - .05, F, -1.52, 1.52, 3.42, 5.3, 'FC', 'head')                      # bare face patch over the whole cheeks, front ...
A.s(F - .05, F + 1.1, 1.55, 1.65, 3.45, 5.2, 'FC', 'head')                 # ... and round the corners
A.eyes(F - .05, 0.55, 4.25, w=0.85, h=0.92, iris='IR', blush=None)
A.eyes_side(1.65, F + 0.2, 4.3, d=0.65, h=0.75, style='dot')
A.b(F - .55, F, -0.42, 0.42, 4.6, 4.95, 'BK2', 'head')                     # beak: the ridge ...
A.b(F - .9, F, -0.5, 0.5, 3.85, 4.65, 'BK', 'head')                        # ... the upper beak ...
A.b(F - 1.15, F - .7, -0.36, 0.36, 3.3, 4.35, 'BK', 'head')                # ... and its hook
A.bone('jaw', A.pt((0, F, 3.9)), A.pt((0, F - .7, 3.6)), 'head')
A.b(F - .7, F + .05, -0.44, 0.44, 3.4, 3.9, 'BK2', 'jaw')
A.unroll()

# ---- wings: spread; red arm, a yellow band across the shoulder, blue flight feathers and wing tips ----
S, Wr = (0.95, 0.3, 2.7), (2.5, 0.75, 3.95)
for sx, s in ((1, 'L'), (-1, 'R')):
    wi, wo = 'wing.' + s, 'wingtip.' + s
    A.bone(wi, (S[0] * sx, S[1], S[2]), (Wr[0] * sx, Wr[1], Wr[2]))
    A.bone(wo, (Wr[0] * sx, Wr[1], Wr[2]), (4.0 * sx, 1.2, 3.6), wi)
    A.limb((0.8 * sx, 0.28, 2.58), (2.65 * sx, 0.78, 4.03), 0.75, 0.65, 'R1', wi)
    for i, (x, bot) in enumerate(((1.4, 1.25), (2.15, 1.15))):
        _, y, z = at(x, S, Wr); dy = (0.08 if i % 2 else -0.04) - 0.21
        A.b(y + dy, y + dy + .42, (x - .38) * sx, (x + .38) * sx, z - 1.0, z + .05, 'Y1', wi)       # yellow band
        A.b(y + dy + .04, y + dy + .44, (x - .37) * sx, (x + .37) * sx, bot, z - 1.0, 'U1', wi)     # blue flight feathers
    A.b(0.62, 1.02, 2.3 * sx, 3.1 * sx, 3.05, 4.15, 'Y1', wo)                                  # the band runs on to the wrist
    for i, (b, t) in enumerate((((2.9, 3.85), (4.05, 3.5)), ((2.95, 3.55), (3.9, 2.6)), ((2.85, 3.3), (3.45, 1.8)))):
        stroke(b, t, 0.8 + 0.1 * i + (0.04 if i % 2 else 0), 0.6, 0.36, 'U1' if i % 2 == 0 else 'U3', wo, sx, ext=0.2)

# ---- tail: long blue feathers hanging down behind ----
A.chain('tail', [(0, 1.0, 1.75), (0, 2.05, 1.0), (0, 2.95, 0.4)])
A.limb((0, 0.85, 1.9), (0, 2.2, 0.95), 1.0, 0.36, 'U1', 'tail1')
for sx in (1, -1):
    A.limb((0.38 * sx, 0.9, 1.8), (0.62 * sx, 2.0, 1.0), 0.45, 0.32, 'U3', 'tail1')
    A.limb((0.62 * sx, 1.95, 1.02), (0.75 * sx, 2.6, 0.55), 0.4, 0.3, 'U3', 'tail2', extend=0.2)
A.limb((0, 2.05, 1.0), (0, 2.95, 0.42), 0.62, 0.3, 'U1', 'tail2', extend=0.2)
globals().update(A.module())
