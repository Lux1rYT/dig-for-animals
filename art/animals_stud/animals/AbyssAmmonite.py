# Abyss Ammonite (imaginary, underwater, Rare): Traits: 1 a big coiled periwinkle shell, one and three-quarter turns in
# the side plane, its tube widening toward the opening, light ribs at every turn of the tube, pearl knobs along the
# keel and a pearl lip round the opening (the Rare second material), a dark recess and a glowing cyan core at the
# middle of the coil; 2 a raspberry hood pushing forward out of the opening at the bottom, two cyan slit eyes under
# brows on its front, its top left plain; 3 six raspberry tentacles hanging in a fan under the hood with pale tips
# curled forward. It floats 1 stud up (the float clip bobs 0.5 studs down and swings the tentacles). Glow (Rare): the
# eyes and the core.
# On the roster since 2026-12-07 (Void Isles, Rare, 1 in 150; Max let the animals chat pick): see the vault note
# "Dig for Animals - Imaginary Animals (sample of three)".
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('AbyssAmmonite', move='float', rarity='Rare', title='Abyss Ammonite',
           note="An ammonite that outlived its seas by drifting into the sea of stars")
A.tones('S', '7f8ff5').tones('H', 'a83460').pal(PL='f4eeff', TP='ffc2d4', IR='2a1a3a').glows(GL='5cf2ff')
A.smooth('PL')                                                             # pearl: smooth against the studded shell
L = 1.0                                                                    # it floats: everything 1 stud up
CY, CZ = 1.6, 5.0 + L                                                      # the middle of the coil
A.body(1.2, 1.8 + L)

# ---- the shell: a tube coiling from the opening (bottom, facing forward) back, up, over the top, down the front and in.
#      Angle -90 = down, 0 = back, 90 = up, 180 = front; 30 degrees a segment ----
N = 21
def at(i):
    t = i / N; a = math.radians(-90 + 30 * i)
    r, w, d = 3.2 - 2.4 * t, 3.6 - 2.4 * t, 2.2 - 1.2 * t
    return (0, CY + r * math.cos(a), CZ + r * math.sin(a)), (0, math.cos(a), math.sin(a)), w, d
def along(p, u, s): return tuple(p[k] + u[k] * s for k in range(3))
def unit(a, c):
    v = [c[k] - a[k] for k in range(3)]; L = math.sqrt(sum(x * x for x in v)); return tuple(x / L for x in v)
for i in range(N):
    (p, _, w, d), (q, _, w2, d2) = at(i), at(i + 1)
    A.limb(p, q, w, d, 'S1', 'body', extend=0.25)
for i in range(1, N):                                                      # a light rib at every joint
    p, rad, w, d = at(i); u = unit(at(i - 1)[0], at(i + 1)[0])
    A.limb(along(p, u, -0.13), along(p, u, 0.13), w + 0.14, d + 0.14, 'S2', 'body')
for i in (2, 4, 8, 10):                                                    # pearl knobs on the keel (not on the top)
    p, rad, w, d = at(i)
    A.limb(along(p, rad, d / 2 - 0.05), along(p, rad, d / 2 + 0.45), 0.7, 0.55, 'PL', 'body')
p0, _, w0, d0 = at(0); u0 = unit(p0, at(1)[0])
A.limb(along(p0, u0, -0.16), along(p0, u0, 0.2), w0 + 0.16, d0 + 0.16, 'PL', 'body')   # pearl lip round the opening
A.b(CY - 1.9, CY + 1.9, -0.5, 0.5, CZ - 1.3, CZ + 1.3, 'S4')                # dark recess between the turns
A.b(CY - 1.3, CY + 1.3, -0.5, 0.5, CZ - 1.9, CZ + 1.9, 'S4')
A.b(CY - 0.45, CY + 0.45, -0.7, 0.7, CZ - 0.45, CZ + 0.45, 'GL')            # glowing core, both sides

# ---- the hood: out of the opening and forward, slit eyes on its front, the top plain ----
A.bone('head', (0, 0.8, 1.9 + L), (0, 0.8, 3.1 + L))
A.b(-1.1, 1.6, -1.15, 1.15, 1.05 + L, 2.75 + L, 'H1', 'head')                      # neck, inside the pearl lip
A.loaf(-3.6, -1.0, 1.5, 0.9 + L, 3.2 + L, 'H', bone='head', front=0, back=0, side=0.2, cap=0.25, belly=0.2)
A.eyes_glow(-3.6, 0.35, 2.0 + L, w=0.8, h=0.55, brow='H3')

# ---- six tentacles hanging in a fan under the hood, pale tips curled forward ----
for i in range(6):
    a = math.radians(-75 + 30 * i); dx, dy = math.sin(a), -math.cos(a); t = 'tent%d' % (i + 1)
    pt = lambda r, z: (r * dx, -2.3 + r * dy, z + L)
    A.bone(t, pt(0.7, 1.1), pt(2.45, 0.95), 'head')
    A.limb(pt(0.7, 1.15), pt(1.5, 0.5), 0.7, 0.7, 'H1', t, extend=0.2)
    A.limb(pt(1.45, 0.5), pt(2.2, 0.38), 0.58, 0.58, 'H3', t, extend=0.15)
    A.limb(pt(2.15, 0.38), pt(2.45, 0.95), 0.48, 0.48, 'TP', t, extend=0.1)
globals().update(A.module())
