"""Shared anatomy of the stud shovels: the pieces every design uses, so the set stays one family.

A shovel, bottom to top: blade (tip at z = 0), socket, collar, a long square shaft, a grip. The handle (shaft plus
grip) is always the longer half: that is what Max asked for on 2026-12-02 ("too short so they dont look like shovels").

From the game's camera (behind the player) the body hides most of the blade and the TOP of the shovel is what shows,
so every design also puts something of its own on the grip (blind review, 2026-12-02).
"""
import math
from contextlib import contextmanager

T = 0.375                     # blade thickness
Y0, Y1 = -T / 2, T / 2        # the blade's front and back faces
PROUD = 0.0625                # how far an inlay stands off the face it sits on
SH = 0.625                    # shaft width: chunky, so it still reads on a phone
CANT = -9                     # degrees the blade leans forward from the shaft, like a real shovel's lift


@contextmanager
def blade(S, top_z, cant=CANT):
    """Everything made inside leans forward about the blade's top edge."""
    with S.tilt((0, 0, top_z), (cant, 0, 0)):
        yield


def shaft(S, key, z0, z1, w=SH, name='Handle'):
    S.slab(key, -w / 2, w / 2, -w / 2, w / 2, z0, z1, name=name)


def band(S, key, z0, h=0.25, w=SH + 0.125, name='Wrap'):
    """One wrap band round the shaft."""
    S.slab(key, -w / 2, w / 2, -w / 2, w / 2, z0, z0 + h, name=name)
    return z0 + h


def bands(S, key, z0, n=2, h=0.25, gap=0.125, w=SH + 0.125, name='Wrap', keys=None):
    """Stacked wrap bands round the shaft. `keys` cycles colours. Returns the top z."""
    z = z0
    for i in range(n):
        band(S, keys[i % len(keys)] if keys else key, z, h, w, name)
        z += h + gap
    return z - gap


def socket(S, key, z0, z1, w=SH + 0.25, d=SH + 0.125, name='Socket'):
    S.slab(key, -w / 2, w / 2, -d / 2, d / 2, z0, z1, name=name)


def t_grip(S, key, z0, w=1.75, h=0.5, d=0.75, caps=None, cap_w=0.25, name='Grip'):
    """A crossbar. `caps` adds a block of another colour on each end. Returns the top z."""
    S.slab(key, -w / 2, w / 2, -d / 2, d / 2, z0, z0 + h, name=name)
    if caps:
        e = 0.0625
        S.slab(caps, w / 2 - cap_w + e, w / 2 + e, -d / 2 - e, d / 2 + e, z0 - e, z0 + h + e, name=name + 'Cap', sym=True)
    return z0 + h


def d_grip(S, key, z0, top=None, w=1.875, name='Grip'):
    """A shovel's D handle the way it is really built: a ferrule on the shaft, two struts that fork out, and a bar
    across the top (`top` = another colour). The opening is a wide V, not a square hole. Returns the top z."""
    S.slab(key, -0.4375, 0.4375, -0.375, 0.375, z0, z0 + 0.25, name=name + 'Ferrule')
    bar(S, key, (0.125, z0 + 0.125), (0.6875, z0 + 0.875), 0.3125, -0.25, 0.25, name=name + 'Strut', sym=True)
    S.slab(top or key, -w / 2, w / 2, -0.3125, 0.3125, z0 + 0.75, z0 + 1.125, name=name + 'Top')
    return z0 + 1.125


def plate(S, key, x0, x1, z0, z1, studs=True, name='Blade', y0=Y0, y1=Y1, **kw):
    """A flat piece of blade. Studs go on its front and back when both sides are whole studs. studs='back' keeps
    the front smooth for a face or a mark (the back is what the player's own camera sees)."""
    whole = abs((x1 - x0) - round(x1 - x0)) < 1e-6 and abs((z1 - z0) - round(z1 - z0)) < 1e-6
    faces = ''
    if studs and whole:
        faces = ('+y',) if studs == 'back' else 'y'
    S.slab(key, x0, x1, y0, y1, z0, z1, studs=faces, name=name, **kw)


def point(S, key, half_w, z_top, h, name='Point', y0=Y0, y1=Y1, **kw):
    """A V point under a plate: two wedges that meet on the centre line."""
    S.tri(key, (0, z_top), (0, -h), (-half_w, 0), y0, y1, name=name, sym=True, **kw)


def inlay(S, key, x0, x1, z0, z1, front=True, back=False, name='Inlay', proud=PROUD, **kw):
    """A thin mark that stands a little off the blade's face (never level with it: that would flicker)."""
    if front:
        S.slab(key, x0, x1, Y0 - proud, Y0 + proud, z0, z1, name=name, **kw)
    if back:
        S.slab(key, x0, x1, Y1 - proud, Y1 + proud, z0, z1, name=name, **kw)


def bar(S, key, a, b, w, y0=Y0, y1=Y1, name='Bar', **kw):
    """A block from point a to point b, both (x, z) seen from the front: w wide, y0 to y1 deep. Its length is
    rounded up to the 1/8 grid, so two bars that share an end point always meet."""
    dx, dz = b[0] - a[0], b[1] - a[1]
    L = max(0.125, math.ceil(math.hypot(dx, dz) / 0.125 - 1e-6) * 0.125)
    ang = math.degrees(math.atan2(dx, dz))                      # lean from straight up toward +X
    S.box(key, (w, abs(y1 - y0), L), ((a[0] + b[0]) / 2, (y0 + y1) / 2, (a[1] + b[1]) / 2), rot_deg=(0, ang, 0), name=name, **kw)


def spike(S, key, base, direction, half_w, length, y0=Y0, y1=Y1, name='Spike', **kw):
    """A pointed tooth, claw or horn seen from the front: two wedges back to back. `base` is the middle of its wide
    end and `direction` where it points, both (x, z)."""
    n = math.hypot(*direction)
    d = (direction[0] / n, direction[1] / n)
    side = (-d[1], d[0])
    for sgn in (1, -1):
        S.tri(key, base, (d[0] * length, d[1] * length), (side[0] * half_w * sgn, side[1] * half_w * sgn), y0, y1, name=name, **kw)


def tooth(S, key, corner, a, b, y0=Y0, y1=Y1, name='Tooth', **kw):
    """One wedge: right angle at `corner`, legs a and b, all (x, z)."""
    S.tri(key, corner, a, b, y0, y1, name=name, **kw)


def edge(S, key, half_w, h, name='SharpEdge', **kw):
    """Light strips along both sides of a V point (half_w wide, h tall): the sharpened edge."""
    bar(S, key, (0, 0), (half_w, h), 0.125, Y0 - PROUD, Y1 + PROUD, name=name, sym=True, **kw)
