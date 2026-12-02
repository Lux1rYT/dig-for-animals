# Archaeopteryx: Late Jurassic feathered dinosaur, just landed. Traits: broad half-raised wings of matte black-brown feathers
# with teal-sheen tips and three small clawed fingers sticking out at the wrist; a long bony tail feathered down both sides,
# flat like a feather; a small head with a short toothed snout (no beak) and a dark eye mask with glowing amber eyes;
# cream-brown body with a light throat and feathered thighs, grey-brown legs and clawed feet.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Archaeopteryx', move='flap', rarity='Rare', title='Archaeopteryx',
           note='Late Jurassic, about 150 million years ago; the feathered link between dinosaurs and birds')
A.tones('B', 'c2a074').tones('W', '2e2a2a').tones('T', '2f8f8a')
A.pal(LG='857262', MK='2e2a2a', CL='f2e8d4', TG='fffaf0').glows(GI='ffc23a')   # mask = the wing black, kept smooth; Rare: only the irises glow
A.smooth('MK')
A.body(0.0, 2.8)

# ---- body: a small cream-brown body ----
A.b(-1.0, 1.0, -0.9, 0.9, 2.2, 3.7, 'B1')

# ---- legs: feathered thighs, grey-brown shanks, three clawed toes ----
for sx, s in ((1, 'L'), (-1, 'R')):
    b = 'leg.' + s
    A.bone(b, (0.5 * sx, 0.2, 2.4), (0.5 * sx, 0.2, 0.0))
    A.b(-0.2, 0.6, 0.2 * sx, 0.8 * sx, 1.5, 2.5, 'B3', b)                   # feathered thigh
    A.b(0.05, 0.5, 0.28 * sx, 0.73 * sx, 0.25, 1.55, 'LG', b)               # shank
    A.b(-0.5, 0.55, 0.22 * sx, 0.78 * sx, 0.0, 0.28, 'LG', b)               # foot
    for cx in (0.3, 0.5, 0.7):
        A.b(-0.75, -0.5, (cx - 0.08) * sx, (cx + 0.08) * sx, 0.0, 0.2, 'CL', b)   # toe claws

# ---- wings: half raised and swept back; shingled feathers trailing back, teal-sheen tips, three clawed fingers at the wrist ----
FT = 35                                                                     # the feathers trail back this many degrees


def edge(x, a, c):
    """(z, y) of a wing's leading edge at x, between its points a and c"""
    t = (x - a[0]) / (c[0] - a[0])
    return a[2] + (c[2] - a[2]) * t, a[1] + (c[1] - a[1]) * t


def feather(sx, xc, wx, a, c, L, tip, key, bone, dy):
    """a feather column hanging from the leading edge, trailing back FT degrees; tip = length of the teal end (0 = none)"""
    z, y = edge(xc, a, c)
    d = (math.sin(math.radians(FT)), -math.cos(math.radians(FT)))           # (y, z) down the feather
    top = (y + dy, z - 0.06); ld = L - tip
    A.rb((xc * sx, top[0] + d[0] * ld / 2, top[1] + d[1] * ld / 2), (wx, 0.36, ld + 0.04), key, bone, rot=(FT, 0, 0))
    if tip:
        A.rb((xc * sx, top[0] + d[0] * (ld + tip / 2), top[1] + d[1] * (ld + tip / 2)), (wx - 0.06, 0.32, tip), 'T1', bone, rot=(FT, 0, 0))


IA, IC = (0.65, -0.25, 3.28), (2.72, 0.35, 4.3)                            # inner leading edge (shoulder to wrist)
OA, OC = (2.5, 0.3, 4.22), (4.75, 1.05, 4.97)                               # outer leading edge (wrist to tip)
for sx, s in ((1, 'L'), (-1, 'R')):
    wi, wo = 'wing.' + s, 'wingtip.' + s
    A.bone(wi, (0.8 * sx, -0.2, 3.35), (2.6 * sx, 0.32, 4.25))
    A.bone(wo, (2.6 * sx, 0.32, 4.25), (4.7 * sx, 1.03, 4.95), wi)
    A.limb((IA[0] * sx, IA[1], IA[2]), (IC[0] * sx, IC[1], IC[2]), 0.55, 0.45, 'W2', wi)
    A.limb((OA[0] * sx, OA[1], OA[2]), (OC[0] * sx, OC[1], OC[2]), 0.48, 0.4, 'W2', wo)
    feather(sx, 1.21, 0.84, IA, IC, 1.25, 0, 'W1', wi, -0.02)
    feather(sx, 2.05, 0.84, IA, IC, 1.45, 0, 'W3', wi, 0.06)
    for i, (xc, L) in enumerate(((2.95, 1.75), (3.75, 1.65), (4.5, 1.3))):            # primaries with teal-sheen tips
        feather(sx, xc, 0.8, OA, OC, L, 0.38, 'W3' if i % 2 == 0 else 'W1', wo, -0.02 if i % 2 == 0 else 0.06)
    for xc in (2.64, 2.95, 3.26):                                                    # three clawed fingers at the wrist
        z, y = edge(xc, OA, OC)
        A.b(y - 0.72, y - 0.1, (xc - 0.1) * sx, (xc + 0.1) * sx, z - 0.1, z + 0.12, 'LG', wo)
        A.b(y - 0.86, y - 0.66, (xc - 0.08) * sx, (xc + 0.08) * sx, z - 0.36, z + 0.06, 'CL', wo)

# ---- neck and head: light throat, short toothed snout, dark eye mask, amber eyes that read from the front and the side ----
A.bone('neck1', (0, -0.85, 3.4), (0, -1.35, 4.5))
A.limb((0, -0.7, 3.2), (0, -1.45, 4.6), 0.8, 0.8, 'B2', 'neck1')           # S-neck with a light throat
A.bone('head', (0, -1.35, 4.5), (0, -1.35, 5.25), 'neck1')
A.b(-2.2, -1.2, -0.62, 0.62, 4.25, 5.2, 'B1', 'head')                       # skull
A.b(-2.26, -1.5, -0.68, 0.68, 4.51, 5.01, 'MK', 'head')                     # dark eye mask
A.b(-2.95, -2.2, -0.36, 0.36, 4.25, 4.53, 'B1', 'head')                     # short snout
A.eyes(-2.26, 0.08, 4.55, w=0.48, h=0.42, iris='GI', blush=None)
A.eyes_side(0.68, -2.2, 4.55, d=0.48, h=0.42, iris='GI', shine=False)
for y in (-2.9, -2.64, -2.38):
    A.s(y, y + 0.14, 0.22, 0.35, 4.09, 4.25, 'TG', 'head')                  # a row of tiny teeth
A.bone('jaw', (0, -1.7, 4.25), (0, -2.85, 4.05), 'head')
A.tilt((0, -1.7, 4.25), 14)
A.b(-2.85, -1.7, -0.33, 0.33, 4.01, 4.23, 'B3', 'jaw')                      # lower jaw, a little open
A.untilt()

# ---- tail: long and bony from the hips, feathered down both sides, flat like a feather, teal at the tip. It arches up
# off the hips (clear of the near wing in the 3/4 view) and dips toward the tip (the flap clip lifts it, and it must stay
# behind the head in the front view) ----
TP = [(0, 0.9, 3.15), (0, 2.0, 3.25), (0, 3.05, 3.0), (0, 4.1, 2.35)]
A.chain('tail', TP)
for i, (bn, w) in enumerate((('tail1', 1.0), ('tail2', 1.12), ('tail3', 1.2))):
    a, c = TP[i], TP[i + 1]
    A.limb(a, c, w, 0.28, 'W1' if i != 1 else 'W3', bn, extend=0.06)                              # feather vanes
    A.limb((0, a[1], a[2] + 0.2), (0, c[1], c[2] + 0.2), 0.36, 0.12, 'B2', bn, extend=0.06)        # the bony tail between them
A.limb((0, 3.8, 2.54), (0, 4.18, 2.3), 1.26, 0.34, 'T1', 'tail3')             # teal-sheen end cap over the last feathers
globals().update(A.module())
