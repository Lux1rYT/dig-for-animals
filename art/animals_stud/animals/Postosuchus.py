# Postosuchus: Traits: 1 a big deep skull (a third of the animal) with dagger teeth, the jaw a little open, fierce amber eyes under dark brow ridges, seen head-on and from the side; 2 two rows of bony plates in bone colour down the neck, back and tail; 3 legs held straight under the body (not sprawling), the hind legs clearly longer than the front ones, so the hips sit high and the back slopes down to the shoulders; wine red with a cream throat and belly, dark nostrils on the snout tip.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Postosuchus', move='trot', rarity='Rare', title='Postosuchus', note='Late Triassic, about 227 to 208 million years ago; a crocodile-line hunter, not a dinosaur')
A.tones('W', '9a3a4a').tones('C', 'f2e2bc').pal(BN='e8d9b0', CL='f4ecd6', TG='fffaf0', MO='4a1622').glows(GL='ff9d1e')   # Rare: only the eyes glow
A.smooth('BN', 'W4')
A.body(0.2, 3.7)
SLOPE = 15                                                                 # the back slopes down from the high hips to the low shoulders


def plates(pairs, z, bone='body', h=0.4):
    """two rows of bony plates: (y, length, inner x, outer x) for each pair"""
    for y, w, x0, x1 in pairs:
        A.s(y, y + w, x0, x1, z - 0.05, z + h - 0.05, 'BN', bone)


# ---- trunk: one stepped block tipped forward, cream belly climbing the flanks, three pairs of plates ----
A.tilt((0, 1.2, 4.0), SLOPE)
A.loaf(-1.8, 1.9, 1.4, 2.7, 5.4, 'W', belly_key='C1', front=0, back=0)
A.b(-1.5, 1.6, -1.76, 1.76, 2.85, 3.6, 'C1')                               # the belly climbs the flanks
plates(((-1.2, 0.55, 0.14, 0.7), (-0.4, 0.6, 0.14, 0.7), (0.5, 0.6, 0.14, 0.7)), 5.4)
A.untilt()

# ---- legs straight under the body: short front legs under the shoulders, long hind legs with big thighs ----
for sx, s in ((1, 'L'), (-1, 'R')):
    f = 'leg.' + s
    A.bone(f, (1.35 * sx, -1.5, 2.7), (1.35 * sx, -1.5, 0.0))
    A.b(-2.0, -1.0, 0.9 * sx, 1.85 * sx, 0.4, 2.9, 'W1', f)                # front leg
    A.b(-2.35, -0.9, 0.8 * sx, 1.95 * sx, 0.0, 0.42, 'W3', f)              # foot
    for cx in (1.0, 1.38, 1.76):
        A.b(-2.7, -2.3, (cx - 0.14) * sx, (cx + 0.14) * sx, 0.0, 0.3, 'CL', f)
    h = 'hind.' + s
    A.bone(h, (1.4 * sx, 1.25, 4.0), (1.4 * sx, 1.25, 0.0))
    A.b(0.6, 1.95, 0.85 * sx, 1.98 * sx, 2.2, 4.6, 'W1', h)                # thigh
    A.b(1.0, 1.85, 0.95 * sx, 1.85 * sx, 0.4, 2.25, 'W3', h)               # shin
    A.b(0.35, 1.97, 0.85 * sx, 1.98 * sx, 0.0, 0.45, 'W3', h)              # foot
    for cx in (1.03, 1.41, 1.79):
        A.b(0.0, 0.4, (cx - 0.14) * sx, (cx + 0.14) * sx, 0.0, 0.3, 'CL', h)

# ---- short thick neck: cream throat, one pair of plates ----
HP = (0, -2.75, 3.6)
A.bone('neck1', (0, -1.6, 3.3), HP)
A.limb((0, -1.35, 3.25), HP, 1.7, 1.8, 'W1', 'neck1')
A.limb((0, -1.51, 2.61), (0, -3.03, 2.99), 1.8, 0.6, 'C1', 'neck1')        # throat
for sx in (1, -1):
    A.limb((0.42 * sx, -1.935, 4.48), (0.42 * sx, -2.385, 4.59), 0.56, 0.4, 'BN', 'neck1')

# ---- big deep skull, stepping down to the snout tip: eyes on bumps under dark brow ridges, dagger teeth of uneven
#      length, the jaw a little open ----
A.bone('head', HP, (0, -2.75, 5.0), 'neck1')
A.tilt(HP, -6)
A.b(-4.2, -2.55, -1.0, 1.0, 3.05, 4.8, 'W1', 'head')                       # skull
A.b(-5.45, -4.2, -0.78, 0.78, 3.1, 4.45, 'W1', 'head')                     # snout
A.b(-6.35, -5.45, -0.6, 0.6, 3.1, 4.2, 'W1', 'head')                       # snout front
A.b(-5.35, -4.3, -0.46, 0.46, 4.45, 4.58, 'W2', 'head')
A.s(-4.3, -3.25, 0.42, 1.24, 4.4, 5.15, 'W1', 'head')                      # eye bumps
A.s(-4.42, -3.4, 0.34, 1.34, 5.15, 5.32, 'W4', 'head')                     # brow ridges
A.eyes_glow(-4.2, 0, 4.65, w=0.8, h=0.4, key='GL', side=1.24, brow=None)
A.eyes_glow(-4.3, 0.5, 4.65, w=0.62, h=0.4, key='GL', brow=None)
for y, x, L in ((-6.2, 0.46, 0.7), (-5.8, 0.46, 0.45), (-5.38, 0.64, 0.62), (-4.98, 0.64, 0.42), (-4.58, 0.64, 0.5)):
    A.s(y, y + 0.26, x, x + 0.2, 3.15 - L, 3.15, 'TG', 'head')             # dagger teeth
A.s(-6.4, -6.22, 0.1, 0.42, 2.45, 3.15, 'TG', 'head')                      # front fangs
A.b(-6.12, -4.2, -0.5, 0.5, 3.03, 3.1, 'MO', 'head')                       # palate
A.s(-6.41, -6.35, 0.14, 0.42, 3.82, 4.08, 'DK', 'head')                    # nostrils
A.bone('jaw', A.tp((0, -3.7, 3.05)), A.tp((0, -6.15, 2.85)), 'head')
A.tilt((0, -3.7, 3.05), 14)
A.b(-6.16, -3.1, -0.56, 0.56, 2.47, 3.05, 'W3', 'jaw')                     # deep lower jaw
A.untilt(); A.untilt()

# ---- tail held off the ground: cream underside, the plate rows run on ----
A.chain('tail', [(0, 1.8, 4.3), (0, 3.0, 4.1), (0, 4.0, 3.85), (0, 4.75, 3.65), (0, 5.15, 3.55)])
A.b(1.55, 3.05, -0.95, 0.95, 3.2, 5.0, 'W1', 'tail1')
A.b(2.15, 2.9, -0.6, 0.6, 2.98, 3.2, 'C1', 'tail1')
A.b(3.0, 4.05, -0.7, 0.7, 3.3, 4.55, 'W1', 'tail2')
A.b(4.0, 4.8, -0.48, 0.48, 3.35, 4.2, 'W1', 'tail3')
A.b(4.75, 5.15, -0.3, 0.3, 3.42, 3.9, 'W3', 'tail4')
plates(((2.0, 0.5, 0.12, 0.6), (2.62, 0.4, 0.12, 0.6)), 5.0, 'tail1')
plates(((3.2, 0.45, 0.1, 0.52),), 4.55, 'tail2')
plates(((4.15, 0.4, 0.06, 0.46),), 4.2, 'tail3', h=0.34)
globals().update(A.module())
