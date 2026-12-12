# Coral Mantis (imaginary, underwater, showpiece, Legendary): Traits: 1 two huge orange punch clubs cocked beside the head like a boxer's fists (the left one higher and pulled back), pale striking heels facing forward, dark joint bands; 2 two round eyes on stalks at the front corners of the head, dark balls each with one glowing aqua iris under an angry teal brow, orange antennal paddles; 3 a teal armoured body, the carapace higher than the arched abdomen, a gold edge along every abdomen plate (none on the head, so nothing frames the eyes), ending in a tail fan raised upright behind like a display (the Legendary extra): a pale blue telson and two side blades splayed out, dark blue eye-spots on their backs, and a crown of dark coral spikes with glowing tips along the rim.
# Sample of three, not on the roster: see the vault note "Dig for Animals - Imaginary Animals (sample of three)".
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal, _euler

A = Animal('CoralMantis', move='scuttle', tier='showpiece', rarity='Legendary', title='Coral Mantis',
           note="A reef mantis that punches the bubbles in the giant's tub")
A.tones('C', '179a74').tones('O', 'f2884a').tones('B', '70aef2').pal(G1='f5b52e', SP='2f5fd0', HL='f6e7c8').glows(GL='3df5ff')
A.smooth('G1', 'HL', 'SP')                                                 # metal trim, the heel and the small spots stay smooth
A.body(0.6, 1.7)

# ---- head: the carapace, the highest block; its top cap stays plain for the crown ----
A.bone('head', (0, -1.8, 1.9), (0, -1.8, 3.4))
A.b(-4.3, -1.5, -1.55, 1.55, 1.05, 2.8, 'C1', 'head')                       # carapace, wider than the abdomen so it hides it head-on
A.b(-4.05, -2.05, -1.2, 1.2, 2.8, 3.15, 'C2', 'head')                      # top cap (the crown lands here)
A.s(-4.05, -2.05, 1.55, 1.8, 1.35, 2.5, 'C3', 'head')                      # side steps
A.b(-4.05, -2.05, -1.2, 1.2, 0.8, 1.05, 'C4', 'head')                      # underside
A.b(-1.75, -1.0, -1.05, 1.05, 1.25, 2.1, 'C3', 'head')                     # neck box, inside the first segment
A.b(-4.65, -4.3, -0.4, 0.4, 2.2, 2.7, 'C2', 'head')                       # rostrum plate between the eye stalks
A.b(-4.36, -4.3, -0.5, 0.5, 1.3, 1.45, 'DK', 'head')                       # mouth slot

# ---- round eyes on stalks at the front corners and the antennal paddles: one antenna bone a side ----
for sx, s in ((1, 'L'), (-1, 'R')):
    e = 'antenna.' + s
    # Q2 (b), 2026-12-07: the stalks lean out further so teal shows between the eyes (side by side they read as
    # sunglasses), a teal cap backs each eyeball (from behind they were plain black) and the paddles are flat plates
    # pointing out (as blocks low beside the face they read as cheeks)
    A.bone(e, (0.65 * sx, -4.1, 2.5), (1.15 * sx, -4.8, 4.45), 'head')
    A.limb((0.6 * sx, -4.05, 2.5), (1.15 * sx, -4.75, 4.1), 0.5, 0.5, 'C3', e)          # stalk
    A.b(-5.3, -4.3, 0.65 * sx, 1.7 * sx, 4.0, 4.9, 'EY', e)                          # dark eyeball: two crossed boxes,
    A.b(-5.25, -4.35, 0.75 * sx, 1.6 * sx, 3.9, 5.0, 'EY', e)                        # so the corners are cut round
    A.b(-5.36, -5.2, 0.85 * sx, 1.5 * sx, 4.22, 4.68, 'GL', e)                       # one glowing iris, centred on the front
    A.b(-5.38, -4.7, 0.57 * sx, 1.2 * sx, 4.6, 5.1, 'C3', e)                          # angry brow over the iris's inner corner
    A.b(-4.4, -4.2, 0.8 * sx, 1.55 * sx, 4.1, 4.8, 'C3', e)                           # teal cap on the eyeball's back
    A.rb((1.4 * sx, -4.8, 2.15), (0.45, 1.5, 0.3), 'O1', e, rot=(0, 0, 45 * sx))       # antennal paddle, a flat plate, front end out

# ---- the punch clubs (feature 1): cocked beside the head like a boxer's fists, the left one higher and pulled back ----
# Q2 (b), 2026-12-07: the left club cocked higher and further back (the pose was small), each club two crossed boxes
# with cut corners (one box read as a cube), the wrist band in the club's dark orange (black, it read from behind as a
# floating slab)
for sx, s, up, back in ((1, 'L', 1.6, 1.2), (-1, 'R', 0.3, 0.0)):
    c = 'claw.' + s
    z0, z1 = 1.5 + up, 3.2 + up; y0, y1 = -5.1 + back, -3.6 + back
    A.bone(c, (1.6 * sx, -3.3, 1.5), (2.65 * sx, (y0 + y1) / 2, (z0 + z1) / 2), 'head')
    A.limb((1.45 * sx, -3.2, 1.5), (2.65 * sx, y1 - 0.3, z0 + 0.35), 0.65, 0.65, 'O1', c)   # upper arm, from the head's side to behind the club
    A.b(y0, y1, 2.45 * sx, 3.45 * sx, z0, z1, 'O1', c)                                  # the club: narrow and full height ...
    A.b(y0 + 0.1, y1 - 0.1, 2.3 * sx, 3.6 * sx, z0 + 0.22, z1 - 0.22, 'O1', c)          # ... crossed with a wide, shorter box
    A.b(y0 + 0.25, y1 - 0.25, 2.6 * sx, 3.3 * sx, z1, z1 + 0.25, 'O2', c)               # light top
    A.b(y0 - 0.1, y0, 2.55 * sx, 3.35 * sx, z0 + 0.25, z0 + 1.05, 'HL', c)              # pale striking heel, facing forward
    A.b(y0 - 0.07, y1 + 0.07, 2.38 * sx, 3.52 * sx, z0 - 0.05, z0 + 0.22, 'O4', c)      # dark joint band at the wrist
    A.b(y1 - 0.05, y1 + 0.35, 2.6 * sx, 3.3 * sx, z1 - 1.0, z1 - 0.15, 'O3', c)         # the folded finger behind


# ---- the abdomen: plates widening toward the tail, each with a gold edge along its upper side edges (none across the top) ----
def segment(y0, y1, hw, z0, z1, bone):
    A.b(y0, y1, -hw, hw, z0 + 0.25, z1 - 0.25, 'C1', bone)
    A.b(y0 + 0.15, y1 - 0.45, -hw + 0.25, hw - 0.25, z1 - 0.25, z1, 'C2', bone)
    A.b(y0 + 0.15, y1 - 0.45, -hw + 0.25, hw - 0.25, z0, z0 + 0.25, 'C4', bone)
    A.s(y0 + 0.15, y1 - 0.45, hw, hw + 0.2, z0 + 0.45, z1 - 0.45, 'C3', bone)
    A.s(y0 + 0.1, y1 - 0.1, hw - 0.05, hw + 0.25, z1 - 0.5, z1 - 0.2, 'G1', bone)


for k, (hw, z1) in enumerate(((1.1, 2.6), (1.15, 2.7), (1.2, 2.7), (1.25, 2.6))):     # a gentle arch, narrower than the head
    y0 = -1.5 + 1.15 * k
    segment(y0, y0 + 1.15, hw, 0.9, z1, 'body')

# ---- walking legs: orange, a dark knee band, a pale tip ----
for sx, s in ((1, 'L'), (-1, 'R')):
    for i, y in enumerate((-0.95, 0.2, 1.35)):
        l = 'leg%d.%s' % (i + 1, s)
        k = (2.15 * sx, y - 0.1, 1.45)                                                       # the knee
        A.bone(l, (1.0 * sx, y, 1.15), (2.65 * sx, y - 0.2, 0.0))
        A.limb((0.9 * sx, y, 1.25), k, 0.5, 0.5, 'O1', l)
        A.limb(k, (2.6 * sx, y - 0.2, 0.3), 0.5, 0.5, 'O3', l)
        A.limb(k, (2.2 * sx, y - 0.11, 1.17), 0.58, 0.58, 'DK', l, extend=0.1)              # dark knee band round the joint
        A.b(y - 0.47, y + 0.03, 2.43 * sx, 2.93 * sx, 0.0, 0.42, 'CL', l)                   # pale tip, flat on the ground

# ---- tail: the last plate, then the fan raised upright behind like a display (the Legendary extra) ----
A.bone('tail1', (0, 3.1, 1.75), (0, 4.3, 1.75))
segment(3.1, 4.3, 1.2, 0.95, 2.45, 'tail1')
A.bone('tail2', (0, 4.35, 1.7), (0, 5.25, 4.1), 'tail1')


def fan(base, size, key, rot, up=0.0, back=0.0, both=False):
    """a fan plate placed by the middle of its bottom end (base), moved up along its length and back through its
    thickness (+ = behind); both = the mirrored pair, base and rot given for the left one. Returns the top end."""
    ax = _euler(rot)
    c = tuple(base[k] + ax[2][k] * (up + size[2] / 2) + ax[1][k] * back for k in range(3))
    (A.rbs if both else A.rb)(c, size, key, 'tail2', rot=rot)
    return tuple(base[k] + ax[2][k] * (up + size[2]) for k in range(3)), ax[2]


TROT = (-30, 0, 0)                                                         # telson 30 degrees off upright, facing back (Q2 (b):
UROT = (-30, 35, -20)                                                      # 10 more, so head-on it is not a crest over the crown);
                                                                           # side blades splayed out wide
BT, BU = (0, 4.42, 1.7), (0.75, 4.45, 1.75)
top, tz = fan(BT, (1.4, 0.9, 2.5), 'B1', TROT)                             # telson, thick enough to show from the side
fan(BT, (0.5, 0.4, 1.6), 'SP', TROT, up=0.45, back=0.3)                    # dark keel stripe on its back face only
utop, uz = fan(BU, (1.1, 0.6, 2.2), 'B1', UROT, both=True)                 # side blades
fan(BU, (0.6, 0.4, 0.62), 'SP', UROT, up=1.0, back=0.15, both=True)        # eye-spots on their backs (none face front)
sink = lambda p, d, t=0.15: tuple(p[k] - d[k] * t for k in range(3))
A.spike(sink(top, tz), (0, 0.35, 1), 0.75, 0.5, 'O4', 'GL', 'tail2')       # the crown of dark coral spikes, glowing tips
A.spikes(sink((0.4, top[1], top[2]), tz), (0.5, 0.3, 1), 0.6, 0.4, 'O4', 'GL', 'tail2')
A.spikes(sink(utop, uz), uz, 0.65, 0.42, 'O4', 'GL', 'tail2')
globals().update(A.module())
