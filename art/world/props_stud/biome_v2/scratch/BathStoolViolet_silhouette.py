"""BathStoolViolet, silhouette variant (biome 5, Sudsy Springs): the giant's round bath stool in the biome's violet.

Design angle: the outline first. From the drop camera (37.6 degrees down from the pit side) a d8 seat hides most of
whatever stands under it, so the rows' d6 leg (and a d6 waist on a d8 foot) leaves almost no notch: it reads as a
pillar or a chess rook. What opens the outline is a narrow waist and a foot narrower than the seat. So: four chunky
round masses, a wide lit seat, a dark collar right under it, a d5 waist and a d7 foot, which reads as a stool
(cap, neck, flared foot) from the drop view, the stop view and at 100-165 studs.

Rounds (rule 7, checked top-down): the seat is a d8 on the stud seams [4,4,3,2]; the collar, waist and foot are
centred on a stud (odd diameters: d7 [3.5,3.5,2.5,1.5], d5 [2.5,2.5,1.5]), so every step is still one whole stud
and every exposed top is whole studs (the foot's ring, the seat's dish floor and lip). The only half-stud step is
the seat's overhang onto the collar, a bottom face (the bullnose underside).

Masses (studs, z up):
  foot    d7, z 0-1, popShade: the ground row and the flare (1 stud out from the waist all round)
  waist   d5, z 1-5, pop: the signature, pinched between the collar and the foot
  collar  d7, z 5-6, popShade: the seat's bullnose underside and the junction collar (rule 16), its shadow line
  seat    d8, z 6-8: a popShade row under a popLit row, so the edge reads as a bullnose (light on the top edge,
          shadow under it) and the lit cap parts from the waist at 100-165 studs; a d6 dish 0.5 deep
Colours: pop tones only, three meshes (popLit, pop, popShade). No hole, slot or lid (rule 19): every horizontal
slice is round, the narrowest a d5.
"""
import numpy as np

NAME = 'BathStoolViolet'
BOUNDS = ((-4, 4), (-4, 4), (0, 8))
SETUP = dict(collide=[], shadow=True, budget=900, meshes=4)
COLOURS = {
    'popLit': (180, 118, 236, 'plastic'),    # lit pop: hue +4 deg (warm), Oklab L 0.679, 0.116 from biome 10's accent
    'popShade': (100, 46, 178, 'plastic'),   # pop shadow: hue -7 deg (blue-violet), L 0.452; undersides, ground row
}

# round profiles: (end of the band measured from the axis, half-width inside it)
D8 = ((2, 4), (3, 3), (4, 2))                  # on the stud seams
D6 = ((2, 3), (3, 2))
O7 = ((1.5, 3.5), (2.5, 2.5), (3.5, 1.5))      # centred on a stud
O5 = ((1.5, 2.5), (2.5, 1.5))


def halfwidth(t, prof):
    out = np.zeros_like(t)
    for end, h in reversed(prof):
        out = np.where(t < end, h, out)
    return out


def disc(g, prof, z0, z1):
    return (np.abs(g.X) < halfwidth(np.abs(g.Y), prof)) & (g.Z > z0) & (g.Z < z1)


def build(g):
    g.paint(disc(g, O7, 0, 1), 'popShade')     # foot
    g.paint(disc(g, O5, 1, 5), 'pop')          # waist
    g.paint(disc(g, O7, 5, 6), 'popShade')     # collar
    g.paint(disc(g, D8, 6, 7), 'popShade')     # seat: a shade row under the lit row (the bullnose by value)
    g.paint(disc(g, D8, 7, 8), 'popLit')
    g.clear(disc(g, D6, 7.5, 8))               # dish
