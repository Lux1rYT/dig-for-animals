# Garnet Centipede (imaginary, ground, Epic): Traits: 1 the front third reared up high like a cobra: two thick neck
# plates with orange belly plates facing forward, a big flat head with glowing mint slit eyes under red brows, tapering
# ivory fangs framing the chin and long banded antennae rising from the head's top corners and reaching forward; 2 wide, flat
# cherry-red armour plates over a dark-red underbody, each edged at the back with a raised gold band (the Epic layer);
# 3 seven pairs of orange legs coming out from under the plate edges (head-on only a low fringe of lower legs shows,
# not wings), pale claw tips flat on the ground, and two long tail legs ending in faceted garnet
# gems (two crossed diamonds, not spikes). Colours: the red and orange families and gold as the one accent (the garnet
# is the red family's dark tone, its facet the light tone).
# On the roster since 2026-12-07 (Crystal Falls, Epic, 1 in 1,500; Max let the animals chat pick): see the vault note
# "Dig for Animals - Imaginary Animals (sample of three)".
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('GarnetCentipede', move='scuttle', rarity='Epic', title='Garnet Centipede',
           note="A cave centipede that guards the garnets behind the falls")
A.tones('C', 'd8343f').tones('O', 'f28a2a')
A.pal(G1='f5c242', GM=A.palette['C4'], GF=A.palette['C2']).glows(GL='4cf0b8')   # gem keys: the C4 / C2 colours, smooth
A.smooth('G1', 'GM', 'GF')                                                 # the gold bands and the gems stay smooth
A.body(2.0, 1.15)


def unit(a, c):
    d = [c[k] - a[k] for k in range(3)]; L = sum(v * v for v in d) ** 0.5; return [v / L for v in d]


def along(p, u, t):
    return tuple(p[k] + u[k] * t for k in range(3))


# ---- the trunk on the ground: seven plates over a dark-red underbody, shingled (each tilted back edge up, overlapping
#      the next) like armour, a raised gold band on the back edge of each ----
HW = (1.45, 1.55, 1.6, 1.6, 1.55, 1.5, 1.4)                                 # wide flat plates (Arthropleura) hide the upper legs
A.b(-1.85, 6.6, -0.8, 0.8, 0.55, 1.3, 'C4')                                 # underbody, showing in the gaps between the plates
TILT = (8, 0, 0)                                                            # back edge up
for i, hw in enumerate(HW):
    yc = -1.45 + 1.15 * i
    A.rb((0, yc, 1.15), (2 * hw, 1.2, 0.7), 'C1', 'body', rot=TILT)          # armour plate
    A.rb((0, yc + 0.485, 1.218), (2 * hw + 0.12, 0.3, 0.84), 'G1', 'body', rot=TILT)   # gold band round its back edge

# ---- seven pairs of legs fanning from forward to back, coming out from under the plate edges at the knee and going
#      almost straight down, no wider than the plates plus half a stud: head-on (where the camera's pitch lifts the far
#      legs) they make a narrow fringe, not wings ----
for i in range(7):
    yc = -1.45 + 1.15 * i; t = i / 6; f = -0.3 + 0.6 * t
    for sx, s in ((1, 'L'), (-1, 'R')):
        l = 'leg%d.%s' % (i + 1, s)
        root, knee, foot = (1.0 * sx, yc, 0.95), (1.85 * sx, yc + f, 1.0), (2.05 * sx, yc + 2 * f, 0.28)  # knee just past the plate edge
        A.bone(l, root, (2.05 * sx, yc + 2 * f, 0.0))
        A.limb(root, knee, 0.4, 0.4, 'O1', l, extend=0.4)                   # upper leg, mostly under the plate
        A.limb(knee, foot, 0.34, 0.34, 'O1', l, extend=0.1)                 # lower leg, down to the ground
        A.b(yc + 2 * f - 0.2, yc + 2 * f + 0.2, 1.83 * sx, 2.23 * sx, 0.0, 0.3, 'CL', l)                # pale claw tip

# ---- the reared front: two thick neck plates rising like a cobra, a gold band round the lower edge of each (over the
#      belly plate), orange belly plates on the front faces ----
N0, N1, N2 = (0, -1.95, 1.1), (0, -2.7, 2.95), (0, -3.0, 4.6)                # raised high: the head above the leg fringe
A.bone('neck1', N0, N1); A.bone('neck2', N1, N2, 'neck1')
for (a, c, w, d, bn) in ((N0, N1, 2.3, 1.45, 'neck1'), (N1, N2, 2.1, 1.3, 'neck2')):
    u = unit(a, c); back = (0, abs(u[2]), abs(u[1]))                        # the plate's back face direction (up and back)
    A.limb(a, c, w, d, 'C1', bn, extend=0.3)
    m = along(a, u, 0.28)
    A.limb(along(m, u, -0.15), along(m, u, 0.15), w + 0.12, d + 0.2, 'G1', bn)            # gold band
    o = -(d / 2)                                                            # belly plate on the front face
    A.limb(tuple(a[k] + back[k] * o for k in range(3)), tuple(c[k] + back[k] * o for k in range(3)), 1.5, 0.12, 'O1', bn, extend=0.1)
    # (Q2 (b), 2026-12-07: the main orange, not the light one, which was as light as the gold, so gold read as two big areas)

# ---- head: big, flat, held level facing forward; the top cap between the antennae stays plain for the crown ----
A.bone('head', N2, (0, -3.0, 5.85), 'neck2')
A.b(-4.2, -2.35, -1.45, 1.45, 4.35, 5.6, 'C1', 'head')                       # head plate, big and flat
A.b(-3.95, -2.6, -0.85, 0.85, 5.6, 5.8, 'C2', 'head')                       # top cap (the crown lands here)
A.b(-4.05, -2.5, -1.15, 1.15, 4.2, 4.35, 'C4', 'head')                      # underside
A.eyes_glow(-4.2, 0.35, 4.8, w=0.82, h=0.46, key='GL', brow='C3')           # glowing slit eyes under red brows

# ---- fangs (claw bones): tapering ivory tusks from the outer chin, pointing down, forward and in ----
for sx, s in ((1, 'L'), (-1, 'R')):
    c = 'claw.' + s
    p0, d = (0.8 * sx, -4.0, 4.3), (-0.3 * sx, -0.7, -0.65)                 # forward enough to show in profile
    A.bone(c, p0, (0.41 * sx, -4.91, 3.46), 'head')
    A.spike(p0, d, 1.3, 0.5, 'CL', 'CL', c)

# ---- antennae: from the head's top corners, long, banded light-dark-light orange, reaching forward and up ----
for sx, s in ((1, 'L'), (-1, 'R')):
    a = 'antenna.' + s
    # Q2 (b), 2026-12-07: level and reaching out more than forward (rising, they stood up like rabbit ears from behind,
    # where the camera looks down and anything reaching forward shows as up, and like an oni's horns head-on; reaching
    # far forward, the near one crossed the eyes in a low 3/4 view in Studio); they stay above the eyes
    P = [(1.05 * sx, -4.0, 5.5), (1.6 * sx, -4.6, 5.55), (1.8 * sx, -4.8, 5.57), (2.6 * sx, -5.45, 5.65)]
    A.bone(a, P[0], P[3], 'head')
    A.limb(P[0], P[1], 0.42, 0.42, 'O1', a, extend=0.1)
    A.limb(P[1], P[2], 0.5, 0.5, 'O4', a, extend=0.12)                      # dark band
    A.limb(P[2], P[3], 0.36, 0.36, 'O1', a, extend=0.1)

# ---- tail: a last small plate, then two long tail legs held up behind, each ending in a faceted garnet; they stay in
#      line with the body so head-on (the camera's pitch lifts them to head height) they hide behind the head ----
A.bone('tail1', (0, 6.0, 1.1), (0, 7.0, 1.1))
A.rb((0, 6.45, 1.12), (1.68, 0.9, 0.62), 'C1', 'tail1', rot=TILT)
A.rb((0, 6.787, 1.167), (1.8, 0.28, 0.76), 'G1', 'tail1', rot=TILT)
A.bone('tail2', (0, 6.75, 1.1), (0, 8.2, 1.5), 'tail1')
A.limbs((0.5, 6.6, 1.05), (1.0, 7.75, 1.55), 0.4, 0.4, 'O1', 'tail2', extend=0.2)        # tail legs
G = (1.12, 7.95, 1.62)
U = unit((0.5, 6.6, 1.05), (1.0, 7.75, 1.55))                              # a gold collar where each tail leg meets its garnet
C = along(G, U, -0.5)                                                      # (Q2 (b): the gems read as mace heads, as dark as the plates)
A.limbs(along(C, U, -0.12), along(C, U, 0.12), 0.62, 0.62, 'G1', 'tail2')
A.rbs(G, (0.8, 0.66, 0.8), 'GM', 'tail2', rot=(0, 45, 0))                 # garnet: a dark diamond seen from behind,
A.rbs(G, (0.66, 0.8, 0.8), 'GF', 'tail2', rot=(45, 0, 0))               # crossed with a light one seen from the side
globals().update(A.module())
