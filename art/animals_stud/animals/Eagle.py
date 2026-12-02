# Eagle: Traits: 1 broad wings held half spread, each ending in five separate finger feathers; 2 a white head and white tail on a dark brown body, a yellow hooked beak and a fierce brow over pale eyes; 3 yellow feet with dark talons, perched upright.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

class Turned(Animal):
    """The kit's Animal plus a yaw: boxes made between turn(o, rz) and unturn() are turned rz degrees about the vertical
    axis through o (- = the front swings to the animal's right). pt() carries a point (a bone) through the turn."""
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
        c = self.pt(((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2))
        return self.rb(c, (abs(x1 - x0), abs(y1 - y0), abs(z1 - z0)), key, bone, rot=(0, 0, self._t[1]))


A = Turned('Eagle', move='flap', rarity='Rare', title='Eagle', note='')
A.tones('N', '5a3a26').tones('W', 'fbf7ee').pal(BK='ffc23a', BK2='e89a1a', CL='2b2430', WH='fff0b0')
A.body(0.2, 2.4)


def lerp(p, q, t): return tuple(p[i] + (q[i] - p[i]) * t for i in range(3))
def at(x, p, q): return lerp(p, q, (x - p[0]) / (q[0] - p[0]))          # the point of the arm p -> q at this x


def stroke(p, q, y, w, t, key, bone, sx, ext=0.0):
    """a flat bar from p to q (x, z) in the plane y .. y + t, w wide: one finger feather"""
    (x0, z0), (x1, z1) = p, q
    ry = math.degrees(math.atan2(x0 - x1, z0 - z1))
    A.rb(((x0 + x1) / 2 * sx, y + t / 2, (z0 + z1) / 2), (w, t, math.hypot(x1 - x0, z1 - z0) + ext), key, bone, rot=(0, ry * sx, 0))


# ---- legs: brown feathered thighs and yellow shanks on the leg bones; the yellow feet and dark talons stay planted on the
#      root (the shank is sunk deep into the foot, so it stays on it while the legs swing in the clips) ----
for sx, s in ((1, 'L'), (-1, 'R')):
    lg = 'leg.' + s
    A.bone(lg, (0.6 * sx, -0.1, 1.8), (0.6 * sx, -0.5, 0.1))
    A.b(-0.6, 0.45, 0.2 * sx, 1.05 * sx, 0.8, 1.95, 'N3', lg)                            # feathered thigh
    A.b(-0.75, -0.3, 0.4 * sx, 0.82 * sx, 0.1, 0.85, 'BK', lg)                           # shank
    A.b(-1.0, 0.35, 0.18 * sx, 1.08 * sx, 0.0, 0.3, 'BK', 'root')                        # foot
    for cx in (0.31, 0.63, 0.95):
        A.b(-1.3, -0.95, (cx - .125) * sx, (cx + .125) * sx, 0.0, 0.32, 'CL', 'root')    # talons
    A.b(0.3, 0.6, 0.52 * sx, 0.74 * sx, 0.0, 0.22, 'CL', 'root')                         # back talon

# ---- torso: dark brown, a lighter breast, the white of the neck ending in a ragged bib ----
A.loaf(-1.0, 1.1, 1.1, 1.3, 4.1, 'N', front=0)
A.b(-1.3, -0.95, -0.85, 0.85, 1.8, 3.6, 'N2')
A.b(-1.45, -1.2, -0.7, 0.7, 3.15, 3.95, 'W1')
A.b(-1.42, -1.2, -0.6, 0.3, 2.75, 3.2, 'W1')

# ---- neck and head: white, yellow hooked beak, pale eyes under a fierce brow, front and side; the head turned to its right ----
A.bone('neck1', (0, -0.4, 3.7), (0, -0.7, 4.5))
A.b(-1.2, 0.3, -0.8, 0.8, 3.6, 4.6, 'W1', 'neck1')
A.bone('head', (0, -0.7, 4.5), (0, -0.7, 5.6), 'neck1')
A.head_scale(1.2, (0, -0.7, 4.5))                                          # a bigger head and eyes read from far
A.turn((0, -0.7, 4.5), -15)
A.b(-2.0, -0.2, -1.0, 1.0, 4.1, 5.6, 'W1', 'head')                         # skull
A.b(-1.7, -0.5, -0.7, 0.7, 5.6, 5.8, 'W2', 'head')
A.b(-0.25, 0.1, -0.75, 0.75, 4.3, 5.4, 'W1', 'head')
A.s(-1.8, -0.4, 0.95, 1.1, 4.2, 4.8, 'W3', 'head')                         # cheek steps
A.b(-2.9, -1.95, -0.48, 0.48, 4.45, 5.15, 'BK', 'head')                    # hooked beak
A.b(-3.2, -2.85, -0.34, 0.34, 3.95, 5.0, 'BK2', 'head')
A.b(-2.15, -1.95, -0.47, 0.47, 4.98, 5.22, 'BK', 'head')                   # cere
A.bone('jaw', A.pt((0, -1.95, 4.45)), A.pt((0, -2.7, 4.3)), 'head')
A.b(-2.7, -1.9, -0.36, 0.36, 4.2, 4.5, 'BK2', 'jaw')
A.eyes(-2.0, 0.5, 4.95, w=0.5, h=0.5, style='white', brow='DK', blush=None, iris=None)
A.eyes_side(1.0, -1.95, 4.95, d=0.55, h=0.5, style='white', brow='DK')
A.unturn()

# ---- wings: half spread; light brown arms, brown coverts and broad flight feathers, five separate finger feathers ----
S, Wr = (1.1, 0.3, 3.4), (3.4, 1.5, 5.2)                                  # swept back, so the side view sees the wing
for sx, s in ((1, 'L'), (-1, 'R')):
    wi, wo = 'wing.' + s, 'wingtip.' + s
    A.bone(wi, (S[0] * sx, S[1], S[2]), (Wr[0] * sx, Wr[1], Wr[2]))
    A.bone(wo, (Wr[0] * sx, Wr[1], Wr[2]), (6.0 * sx, 2.1, 4.3), wi)
    A.limb((0.9 * sx, 0.25, 3.25), (3.6 * sx, 1.55, 5.3), 0.9, 0.75, 'N2', wi)
    for i, (x, bot) in enumerate(((1.6, 1.95), (2.35, 1.75), (3.1, 1.7))):
        _, y, z = at(x, S, Wr); dy = (0.08 if i % 2 else -0.04) - 0.22
        A.b(y + dy, y + dy + .42, (x - .39) * sx, (x + .39) * sx, z - .75, z + .05, 'N3', wi)          # coverts
        A.b(y + dy + .04, y + dy + .44, (x - .38) * sx, (x + .38) * sx, bot, z - .75, 'N1', wi)        # flight feathers
    A.b(1.28, 1.76, 3.15 * sx, 4.2 * sx, 4.35, 5.4, 'N1', wo)                                    # hand coverts
    for i, (b, t) in enumerate((((3.9, 5.05), (6.05, 4.85)), ((3.95, 4.8), (5.95, 4.05)), ((3.9, 4.6), (5.6, 3.3)),
                                ((3.8, 4.4), (5.1, 2.65)), ((3.6, 4.2), (4.45, 2.15)))):
        stroke(b, t, 1.38 + 0.12 * i + (0.04 if i % 2 else 0), 0.48, 0.36, 'N3', wo, sx, ext=0.2)   # finger feathers

# ---- tail: a white fan hanging down behind ----
A.bone('tail1', (0, 1.0, 2.0), (0, 2.5, 1.0))
A.limb((0, 0.8, 2.15), (0, 2.75, 0.95), 1.3, 0.4, 'W1', 'tail1')
for sx in (1, -1):
    A.limb((0.45 * sx, 0.85, 2.05), (0.8 * sx, 2.6, 0.95), 0.6, 0.36, 'W3', 'tail1')
globals().update(A.module())
