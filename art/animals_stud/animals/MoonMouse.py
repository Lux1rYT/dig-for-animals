# Moon Mouse (imaginary, Cheddar Moon): sits up. Traits: a space helmet (a white collar ring and a thin white frame arching over the head, the face left open, a small antenna on top), big round pink-lined ears, a wedge of moon cheese with crater holes hugged to one side, a long thin tail curling round.
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('MoonMouse', move='hop', rarity='Common', title='Moon Mouse', note='Fits Cheddar Moon')
A.tones('F', 'b8b4d0').tones('H', 'f6f4ee').pal(PK='ffb3c4', NS='ff8fa8', CY='ffd84a', CH='e0a82e', MZ='f2f0fa', IR='5a46c8')
A.smooth('H1', 'H2', 'H3', 'H4', 'PK', 'CY', 'CH', 'MZ')
A.body(0.0, 1.0)
# ---- round body sitting up, smaller than the head ----
A.b(-0.8, 0.85, -1.15, 1.15, 0.0, 1.95, 'F1')
A.s(-0.45, 0.6, 1.15, 1.4, 0.25, 1.45, 'F3')                                # haunches
A.b(0.85, 1.05, -0.75, 0.75, 0.3, 1.6, 'F1')
A.bone_lr('hind.%', (0.6, -0.3, 0.35), (0.6, -1.3, 0.0))
A.s(-1.4, -0.1, 0.25, 0.95, 0.0, 0.26, 'PK', 'hind.%')                     # flat pink feet
# ---- big head ----
A.bone('head', (0, -0.25, 2.0), (0, -0.25, 3.5))
A.b(-1.4, 0.9, -1.45, 1.45, 1.95, 3.85, 'F1', 'head')
A.b(-0.95, 0.45, -1.0, 1.0, 3.85, 4.05, 'F2', 'head')
A.s(-1.25, -0.35, 1.45, 1.6, 2.1, 2.85, 'F3', 'head')                      # cheeks
A.b(-1.65, -1.4, -0.5, 0.5, 2.15, 2.65, 'MZ', 'head')                      # muzzle
A.b(-1.75, -1.65, -0.17, 0.17, 2.4, 2.65, 'NS', 'head')
A.eyes(-1.4, 0.3, 2.75, w=0.75, h=0.9, bw=0.28)
for sx, s in ((1, 'L'), (-1, 'R')):                                        # big round ears, turned out so they show from the side too
    cx, cy, z0, th = 1.0 * sx, -0.55, 3.55, 30.0 * sx
    co, si = math.cos(math.radians(th)), math.sin(math.radians(th))
    A.bone('ear.' + s, (cx, cy, z0), (cx, cy, z0 + 1.4), 'head')
    def part(u0, u1, v0, v1, key, t=0.45, off=0.0):
        u = (u0 + u1) / 2
        A.rb((cx + u * co - off * si, cy + u * si + off * co, z0 + (v0 + v1) / 2), (u1 - u0, t, v1 - v0), key, 'ear.' + s, rot=(0, 0, th))
    part(-0.75, 0.75, 0.0, 1.05, 'F1')
    part(-0.55, 0.55, 1.05, 1.45, 'F1')
    part(-0.32, 0.32, 1.45, 1.6, 'F1')
    part(-0.48, 0.48, 0.45, 1.3, 'PK', t=0.05, off=-0.25)                 # pink lining
# ---- space helmet: collar ring, a frame arching over the head behind the ears, a short antenna ----
A.b(-1.35, 1.1, -1.66, 1.66, 1.8, 2.2, 'H1', 'head')
A.b(-1.55, 1.3, -1.35, 1.35, 1.85, 2.15, 'H1', 'head')
A.s(0.35, 0.75, 1.5, 1.8, 2.15, 3.85, 'H1', 'head')
A.s(0.35, 0.75, 1.2, 1.7, 3.75, 4.3, 'H1', 'head')
A.b(0.35, 0.75, -1.3, 1.3, 4.2, 4.5, 'H1', 'head')
A.bone('antenna.L', (0, 0.55, 4.45), (0, 0.55, 5.0), 'head')
A.b(0.35, 0.75, -0.2, 0.2, 4.45, 4.72, 'H1', 'antenna.L')
A.b(0.3, 0.8, -0.25, 0.25, 4.68, 5.0, 'CY', 'antenna.L')
# ---- paws hugging a wedge of moon cheese on the right side ----
A.bone_lr('arm.%', (1.1, -0.45, 1.7), (1.1, -1.4, 1.3))
A.b(-1.55, -0.4, -1.6, -1.2, 1.05, 1.5, 'F1', 'arm.R')
A.b(-1.8, -1.55, -1.6, -1.2, 1.05, 1.45, 'PK', 'arm.R')
A.b(-1.25, -0.8, -0.25, 1.1, 0.85, 1.25, 'F1', 'arm.L')
A.b(-1.4, -1.0, -0.45, -0.15, 0.8, 1.3, 'PK', 'arm.L')
A.b(-1.75, -1.05, -1.4, -0.1, 0.5, 0.9, 'CY', 'arm.R')                     # the wedge, in three steps
A.b(-1.75, -1.05, -1.4, -0.5, 0.9, 1.27, 'CY', 'arm.R')
A.b(-1.75, -1.05, -1.4, -0.9, 1.27, 1.65, 'CY', 'arm.R')
for (x0, x1, z0, z1) in ((-1.2, -0.92, 0.56, 0.84), (-0.63, -0.35, 0.58, 0.84), (-1.17, -0.93, 1.36, 1.62)):
    A.b(-1.79, -1.75, x0, x1, z0, z1, 'CH', 'arm.R')                       # crater holes
# ---- long thin tail curling round ----
A.chain('tail', [(0, 0.95, 0.45), (-0.5, 1.9, 0.3), (-1.4, 1.85, 0.3), (-1.65, 1.2, 0.75)])
A.limb((0, 0.85, 0.5), (-0.5, 1.9, 0.3), 0.4, 0.4, 'PK', 'tail1')
A.limb((-0.5, 1.9, 0.3), (-1.4, 1.85, 0.3), 0.4, 0.4, 'PK', 'tail2', extend=0.2)
A.limb((-1.4, 1.85, 0.3), (-1.65, 1.2, 0.75), 0.4, 0.4, 'PK', 'tail3', extend=0.2)
globals().update(A.module())
