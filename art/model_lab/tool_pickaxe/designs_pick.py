"""Dig for Animals: Pick01 "Stone Pick", a Common pickaxe. A lab model: it tests the held-tool playbook on a tool
that is not a shovel. Not part of the Long set (mesh names start with Pick01_).

Run (from anywhere, absolute paths):
  blender -b --factory-startup --python-exit-code 1 --python art/model_lab/run_kit.py -- art/shovels_long/build.py
    <this folder> -- <this folder>/out StonePick_Fix designs_pick

Skeleton (the playbook's "New tool looks and families"), turned upside down for a pick: the butt of the handle is at
z = 0 and the head is at the top; the hand closes at z 3.3-4.2 (long_parts.HAND), grip mark at 3.75.
- big mass: the stone head, a two-pointed crescent 3.04 studs across and 1.00 tall, 0.46 thick at the eye and
  0.22 at the points. It is one outline of its own (a flat-topped eye with a lug under it, two horns that droop),
  not a shovel blade.
- medium shapes: the pole (radius 0.20, thicker at the head as on a real pick), the binding plate, the stone butt.
- focal feature: the binding plate where the handle meets the head (the collar, an extruded bevelled outline,
  0.9 studs wide = 2.25 pole diameters) with ONE emblem on it: a chalk diamond 0.40 across, front and back.
- end ornament: the butt cap, a six-sided knapped stone 0.42 tall (the theme again, in outline and colour).
- hues: 1 wood and cord (one hue), 2 stone greys, 3 teal cloth (the grip wrap and two bands: the second hue of a
  tool in natural materials); light accent: the chalk diamond. No glow, nothing floating.
- smallest shape 0.16 studs (Character band 0.15); nothing free-standing under 0.2 thick.
"""
import long_parts as P
import shovel_kit as K
from shovel_kit import curve2

K.OUTLINE = 0.055

PR = 0.20  # pole radius
TOP = 6.76  # the pole's top end: 0.16 of wood stands out of the head
HEAD_T = 0.46  # the head's thickness at the eye
HEAD_C = (0, 6.48)  # round 2: at 6.40 one face triangle along the under edge was a sliver that the gate read as flipped
TIP_X = 1.52


def new(tier, key, name, rarity, outline, luck, price):
    s = P.new(tier, key, name, rarity, outline, luck, price)
    s.id = f"Pick{tier:02d}"
    s.symmetric = False  # a wound grip is never mirror-symmetric
    return s


def ring(s, z, h, col, r=PR + 0.05):
    s.tube([(0, 0, z - h / 2), (0, 0, z + h / 2)], r, col, n=8)


def head_outline():
    """The pick head: a flat-topped eye (the block the pole goes through) with a lug under it, and two horns that
    droop to blunt points. Every edge is seen from HEAD_C, the centre given to s.blade: that limits how steeply
    the horns' under edge may fall (its line must pass under HEAD_C)."""
    top = curve2([(0.62, 6.46), (1.00, 6.22), (1.30, 5.98), (1.52, 5.70)], 2)
    under = curve2([(1.20, 5.70), (0.90, 5.85), (0.62, 5.97), (0.44, 5.97)], 2)
    return P.outline_of([(0, 6.60), (0.30, 6.60)] + top + [(1.47, 5.60)] + under + [(0.38, 5.66), (0, 5.66)])


def binding(w, z0, z1):
    """Collar outline: a plate that is pole-wide at its low end, widest under the head and pointed inside it."""
    h = z1 - z0
    return P.outline_of([(0, z1)] + curve2([(w * 0.30, z1 - h * 0.06), (w * 0.5, z1 - h * 0.36), (w * 0.44, z0 + h * 0.30), (PR + 0.06, z0)], 2) + [(0, z0)])


def t01():
    s = new(1, "StonePick", "Stone Pick", "Common", "#23252D", 1, 0)
    stone, stoned, slate, chalk, wood, cord, teal = "#9DA1A9", "#737780", "#646A77", "#F2EBD0", "#B9783E", "#D9B77A", "#2FA39A"
    # the head: thinner toward the points (0.46 at the eye, 0.22 at the points)
    k = (HEAD_T - 0.22) / 2 / TIP_X ** 2
    head = s.blade(head_outline(), HEAD_T, stone, bevel=0.07, front=P.domed(k), back=P.dished(k), centre=HEAD_C)
    with P.details(s):  # flake scars, darker stone: they say "stone", not "iron" (round chips read as bolts)
        s.decal([(0.73, 6.08), (0.93, 6.00), (0.98, 6.13), (0.70, 6.26)], stoned, head, proud=0.025, bevel=0.0, name="flake")
        s.decal([(-1.08, 6.02), (-1.30, 5.84), (-1.22, 5.78), (-1.04, 5.90)], stoned, head, proud=0.025, bevel=0.0, name="flake 2")
        s.decal([(-0.70, 6.26), (-0.98, 6.13), (-0.93, 6.00), (-0.73, 6.08)], stoned, head, proud=0.025, bevel=0.0, back=True, name="back flake")
        s.decal([(1.04, 5.90), (1.22, 5.78), (1.30, 5.84), (1.08, 6.02)], stoned, head, proud=0.025, bevel=0.0, back=True, name="back flake 2")
    # the collar: a slate binding plate over the joint, thicker than the head, with the emblem (a chalk diamond) on it
    # (round 1: 1.0 wide from z 5.0 made a bulb under the horns, a mushroom in the silhouette: now it sits on the eye)
    plate = s.blade(binding(0.9, 5.2, 6.36), HEAD_T + 0.10, slate, bevel=0.07, centre=(0, 5.8))
    s.seat(plate, head, "binding")
    with P.details(s):
        s.decal(P.ngon((0, 5.9), 0.2, 4), chalk, plate, proud=0.03, bevel=0.0, name="diamond")
        s.decal(P.ngon((0, 5.9), 0.2, 4), chalk, plate, proud=0.03, bevel=0.0, back=True, name="back diamond")
    # the pole: P.shaft is thicker at its low end (a shovel's head); a pick's head is at the top, so the taper is turned
    s.tube([(0, 0, 0.38), (0, 0, TOP)], [PR * 0.94, PR * 1.07], wood, n=P.SIDES)
    ring(s, 5.07, 0.18, teal)  # a teal cloth band under the binding
    ring(s, 4.44, 0.16, cord)
    with P.details(s):
        P.wound(s, 3.15, 4.35, teal, pole=PR, turns=4)  # the cloth grip
    ring(s, 3.06, 0.16, cord)
    ring(s, 0.78, 0.36, teal, r=PR + 0.04)  # the same cloth near the butt: seen under the hand
    # the butt cap: a six-sided knapped stone, 0.42 tall (z 0 to 0.42), starting 0.04 inside the pole's end
    s.tube([(0, 0, 0.0), (0, 0, 0.14), (0, 0, 0.34), (0, 0, 0.42)], [0.12, PR + 0.13, PR + 0.17, PR + 0.05], stone, n=6)
    return s


DESIGNS = [t01]
