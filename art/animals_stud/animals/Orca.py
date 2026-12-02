# Orca (showpiece): Traits: a tall back fin leaning back; black with sharp white (an oval patch behind and above each eye, white lower jaw and belly, a white sweep up the rear flank) and a grey saddle behind the fin; big round paddle flippers and a flat fluke; a friendly half-open smile with a pink tongue. Legendary extra: a curl of white foam splashing up from the fluke, spray off the fluke tips and two gleaming drops.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Orca', move='swim', tier='showpiece', rarity='Legendary', title='Orca', note="The ocean's top hunter")
A.tones('K', '22242e').tones('W', 'f6f8ff').tones('G', '8a93a8').pal(MO='ff8fa8', FM='f4fbff', AQ='a6e8f7').glows(GL='c8faff')
A.smooth('FM', 'AQ')
A.body(0.0, 3.4)

# ---- body: black over a white belly, a grey saddle behind the fin, a white sweep rising up the rear flank ----
A.b(-4.9, 2.7, -2.4, 2.4, 2.5, 5.1, 'K1')
A.b(-4.9, 2.7, -2.4, 2.4, 1.6, 2.5, 'W1')
A.b(-4.45, 1.25, -1.9, 1.9, 5.1, 5.5, 'K2')                                # back
A.b(-3.6, 0.2, -1.3, 1.3, 5.5, 5.7, 'K2')                                  # the back rises to the fin
A.b(1.25, 2.75, -2.05, 2.05, 4.85, 5.6, 'G1')                              # grey saddle
A.b(-4.45, 2.25, -1.9, 1.9, 1.2, 1.6, 'W4')                                # underside
A.b(-3.4, 1.2, -1.3, 1.3, 1.0, 1.2, 'W4')
A.s(-4.3, 2.2, 2.4, 2.75, 2.5, 4.6, 'K3')                                  # side steps, black over white
A.s(-4.3, 2.2, 2.4, 2.75, 1.95, 2.5, 'W3')
A.s(0.4, 2.25, 2.72, 2.8, 2.45, 3.2, 'W3')                                 # the white flank sweep
A.s(1.3, 2.25, 2.72, 2.8, 3.15, 3.8, 'W3')

# ---- the tall back fin: stepped, leaning back ----
for y0, y1, z0, z1, hw in ((-2.1, 1.5, 5.3, 6.4, 0.42), (-1.35, 1.75, 6.4, 7.4, 0.36), (-0.6, 1.95, 7.4, 8.35, 0.32),
                           (0.15, 2.0, 8.35, 9.15, 0.3), (0.8, 1.95, 9.15, 9.7, 0.27)):
    A.b(y0, y1, -hw, hw, z0, z1, 'K1')

# ---- head: a rounded cone in three steps; the eyes wrap the corners of the middle step, the white patches those of the back step ----
A.bone('head', (0, -4.7, 3.4), (0, -6.7, 3.4))
A.b(-6.3, -4.55, -2.45, 2.45, 2.5, 5.2, 'K1', 'head')
A.b(-7.4, -6.3, -1.85, 1.85, 2.5, 5.0, 'K1', 'head')
A.b(-8.0, -7.4, -1.1, 1.1, 2.5, 4.55, 'K1', 'head')
A.b(-8.25, -8.0, -0.75, 0.75, 2.8, 4.1, 'K1', 'head')
A.b(-7.15, -4.75, -1.4, 1.4, 5.0, 5.45, 'K2', 'head')                      # forehead
A.b(-5.6, -4.55, -2.25, 2.25, 1.55, 2.5, 'W1', 'head')                     # white throat
A.b(-7.8, -5.3, -1.0, 1.0, 2.3, 2.5, 'DK', 'head')                         # inside of the mouth: roof ...
A.b(-5.65, -5.3, -1.5, 1.5, 1.9, 2.5, 'DK', 'head')                        # ... and back
A.s(-6.4, -4.6, 1.9, 2.62, 3.95, 4.75, 'W1', 'head')                       # white eye patch: an oval behind and above the eye,
A.s(-5.95, -4.55, 1.9, 2.58, 3.8, 5.0, 'W1', 'head')                       # its front shows head-on beside the eye
# eyes: one on each front corner of the middle step, seen from the front and the side. The front half is measured from its
# outer edge (w < 0), so its pupil meets the side half's pupil at the corner and they read as one eye.
A.eyes(-7.4, 1.85, 3.05, w=-0.72, h=0.75, bone='head', style='white', blush=None)
A.eyes_side(1.85, -7.4, 3.05, d=0.72, h=0.75, bone='head', style='white')
A.s(-7.52, -7.328, 1.778, 1.97, 3.11, 3.575, 'EY', 'head')                 # the two pupils join round the corner

# ---- the lower jaw, a little open: white chin, pink tongue ----
A.bone('jaw', (0, -5.3, 2.5), (0, -7.8, 2.0), 'head')
A.tilt((0, -5.3, 2.5), 16)
A.b(-6.7, -5.15, -1.6, 1.6, 1.65, 2.5, 'W1', 'jaw')
A.b(-7.85, -6.6, -1.05, 1.05, 1.8, 2.5, 'W1', 'jaw')
A.b(-7.6, -5.3, -0.95, 0.95, 2.44, 2.52, 'DK', 'jaw')
A.b(-7.4, -5.5, -0.7, 0.7, 2.5, 2.75, 'MO', 'jaw')
A.untilt()

# ---- big round paddle flippers ----
A.bone_lr('fin.%', (2.3, -3.3, 2.4), (4.4, -2.9, 1.6))
A.rbs((3.25, -3.2, 2.0), (2.1, 1.5, 0.55), 'K1', 'fin.%', rot=(0, 28, 12))
A.rbs((3.5, -3.14, 1.88), (1.4, 2.1, 0.5), 'K1', 'fin.%', rot=(0, 28, 12))

# ---- tail to a flat fluke ----
A.chain('tail', [(0, 2.5, 3.4), (0, 4.5, 3.45), (0, 6.0, 3.5), (0, 8.1, 3.5)])
A.b(2.4, 4.6, -1.95, 1.95, 2.2, 4.75, 'K1', 'tail1')
A.b(2.6, 4.4, -1.45, 1.45, 1.85, 2.2, 'W4', 'tail1')
A.b(2.6, 4.2, -1.45, 1.45, 4.75, 5.05, 'K2', 'tail1')
A.s(2.6, 4.2, 1.95, 2.2, 2.6, 4.3, 'K3', 'tail1')
A.b(4.4, 6.1, -1.25, 1.25, 2.75, 4.3, 'K1', 'tail2')
A.b(4.6, 5.9, -0.85, 0.85, 4.3, 4.55, 'K2', 'tail2')
A.b(4.6, 5.9, -0.85, 0.85, 2.5, 2.75, 'W4', 'tail2')
A.s(4.6, 5.8, 1.25, 1.45, 3.0, 4.05, 'K3', 'tail2')
A.b(5.9, 6.9, -0.8, 0.8, 3.15, 3.95, 'K1', 'tail3')
A.b(6.4, 7.5, -2.6, 2.6, 3.25, 3.85, 'K1', 'tail3')                       # fluke, flat, 0.6 thick
A.s(6.9, 8.1, 1.1, 3.8, 3.27, 3.83, 'K1', 'tail3')                        # lobes swept back

# ---- Legendary: foam splashing up from the fluke: a curl that rises behind it and breaks forward, spray off both tips, gleaming drops ----
def foam(x, y, z, s, k='FM'):
    A.b(y - s / 2, y + s / 2, x - s / 2, x + s / 2, z - s / 2, z + s / 2, k, 'tail3')
for x, y, z, s, k in ((0.0, 7.55, 3.85, 1.1, 'AQ'), (0.55, 7.45, 4.12, 0.6, 'FM'), (-0.55, 7.65, 4.2, 0.65, 'FM'), (0.1, 8.05, 4.75, 1.0, 'FM'),
                      (-0.05, 8.15, 5.6, 0.9, 'AQ'), (0.05, 7.85, 6.35, 0.85, 'FM'), (0.0, 7.2, 6.8, 0.75, 'FM'), (0.15, 6.55, 6.75, 0.6, 'FM'),
                      (-0.5, 8.45, 5.1, 0.4, 'FM')):
    foam(x, y, z, s, k)
for sx in (1, -1):
    foam(3.35 * sx, 8.0, 4.05, 0.55); foam(3.6 * sx, 8.3, 4.5, 0.4, 'AQ')
    foam(1.75 * sx, 8.05, 3.95, 0.45)                                      # foam along the trailing edge
foam(-0.35, 7.6, 7.25, 0.35); foam(0.4, 8.3, 6.75, 0.35)
foam(0.1, 6.15, 6.38, 0.4, 'GL'); foam(0.35, 7.02, 7.3, 0.35, 'GL')
globals().update(A.module())
