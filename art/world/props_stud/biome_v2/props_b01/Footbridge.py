"""Footbridge (biome 1, Blossom Valley), set round b01s, batch C, 2026-12-08, after fix round 1. A little arched Japanese
garden bridge (taiko-bashi) over the Bridge group's Pond.

Facing. The Bridge group places the Footbridge at yaw 180 (ConfigB01 line 581; Biome01 line 730 turns it), so the
pit-side camera sees the module's -Y side. The form is symmetric under that turn (x -> -x, y -> -y) and front to back,
so both long faces carry the same parapet and brass finials: the story faces the pit whichever way the group turns it.
Judged as placed with out/b01s/asplaced_views.py --turn=180.

Today's version (the rows: a flat plank deck with a raised middle plank, two pale paper rails on four dark posts) reads
as a bench or a box with handrails. This one reads as an arched bridge: a pale walkway climbs to the middle between two
solid plum parapets, brass finials mark the four ends, and an arch opening under the deck shows the pond's water (rule
19's exception for this prop). The blind panel voted the design 3-0 over today's (out/b01s/C/judge/TALLY.md; the voted
version is frozen in out/b01s/C/judge/b01sC/); this version carries the panel's fix round 1.

Form, 14 x 6 x 5.5 studs (today's box 14 x 6 x 5, the top 0.5 over), x along the bridge, z in studs:
  deck    the deck's top per whole-stud column of |x| (0..1, 1..2, ... 6..7) is TOP = 4.5, 4.5, 4.0, 3.5, 3.0, 2.0, 1.0:
          a 4-wide crown, then 0.5 steps, then two 1.0 steps to the ends (every step walkable). It lands at 1.0, flush
          with the Pond's end stones (their tops are 1.0, at |x| 7..8). The deck is 1 thick. The walkway (|y| < 2, 4
          wide) is pale stone treads (the top half-row) on a woodDark underside row. Every tread is a whole number of
          studs long, so every top face is studded.
  feet    under |x| 5..7 the deck stands on solid woodDark feet to the ground: the dark ground row, and the springing
          of the arch. They stand where the voted version's feet stood (today's side decks).
  arch    the opening under the deck is |x| < 5. Its ceiling steps 3.5 (the middle 4 studs), 3.0, 2.5, 2.0 out to the
          feet, over the water (top 0.5): the water shows 3.0 high under the crown.
  sides   each side (|y| 2..3) is ONE solid piece from the arch's underside up to the top rail: the side beam (woodDark,
          the deck's 1-stud thickness) and on it the parapet (trimDark), a solid board whose top 1 stud is the 1 x 1
          top rail. The parapet's top climbs in 2-stud runs, 0.5 per run: 4.5 over |x| 4..6, 5.0 over |x| 2..4, 5.5
          over the middle 4 studs. It stands 1.0 above the walkway at the crown and 1.0-2.5 toward the ends.
  story   four brass finials (toriiGold, the giboshi), 1 x 1 x 2 (z 2..4): the parapet's end cell at both ends of both
          sides, 0.5 under the next run's top, so the top outline keeps falling to the ends. The pit-side pair frames
          the near parapet, the pit-side face of the bridge.
Silhouette from the drop camera: one stepped arc per side (far parapet on top, near parapet in front), the pale walkway
between them, a dark band (the side beam) along the arch under the near parapet, the opening, the feet, and brass at
the four ends. No slits or holes above z 1.6 except the arch opening.

Value steps, Oklab L (deck capCalm 0.80), three steps as the panel asked: walkway stone 0.82 (the lit top, the path),
parapets trimDark 0.53 (plum, the StoneLantern's roof top), side beams, underside row and feet woodDark 0.44 (one step
darker and browner). Finials toriiGold 0.71, chroma 0.120 (gold was 0.83, 0.130: one step calmer). Rule 11: 75.6% of
the drop outline is an anchor key (woodDark 40.7, trimDark 35.0); the finials are the rest (24.4).

Why these numbers. The Bridge group puts the Footbridge in the Pond at the same spot, so the pair may overlap only
where today's pair overlapped (check_groups --overlap-pair=Pond:Footbridge): at z 0..0.5 only inside today's side
decks (|x| 3..7, |y| < 3), and nowhere in the new Pond's pads and petals (z 0.5..1 under the middle). So the feet stay
at |x| 5..7. The box's top is 5.5 (the rows' 5 plus the allowed 0.5): to lift the opening's ceiling 1 stud over the
middle (fix 3) the crown deck rose to 4.5, so at the crown the parapet is just the 1-stud top rail on the deck's edge;
nothing can stand above it there. The StoneLantern stands at module (10, -4): its tray (x 8..12) keeps exactly 1.0 to
the bridge's ends (x 7), as required.

Numbers: 364 triangles (budget 900); 4 tone meshes (cap 6): woodDark 110, stone 50, trimDark 172, toriiGold 32; smooth
top share 0%; 1 piece, nothing floats; no new colours. GROUPS OK with a kit folder of this module, the Pond_b01s copy
and the three approved props (out/b01s/C/Footbridge/fix1/groupkit) and --overlap-pair=Pond:Footbridge: Pond-Footbridge
2592 sample points, 0 outside today's overlap; Footbridge-StoneLantern 1.00 (needs 1.00); Footbridge-BlossomTreeS
2.06; Footbridge-SteppingStones 3.00.

Design rounds (4 of 6; out/b01s/C/Footbridge r1-r3, asplaced): wood deck and wood fascia (r1: the rail and the deck
merged into one rose-brown mass); a red fascia, a grey stoneDark walkway or dark rails (r2: the grey walkway kept);
2-stud gold finials, a two-tone rail, a rockLight walkway (r3: the finials kept); the voted version (r4), with an open
stepped rail on posts 1 stud above the deck, the deck 3.5 at the crown and the arch ceiling 2.5.

Fix round 1 (the panel's shared faults; 1 of 2 render rounds, out/b01s/C/Footbridge/fix1/fix_vs_voted.jpg):
  1  values (3/3: rails, sides and deck one plum value, a striped maroon crescent at 1:1, the walkway lost): the
     walkway is stone (0.82, was stoneDark 0.69), the parapets stay trimDark, the side beams and feet are woodDark (the
     beams were roof, the same dark as the posts). At 1:1 the pale path now shows inside the plum arc.
  2  rails (art, craft: stepped rails zigzag into stripes, slits and pinholes between rail and deck; rule 19 forbids
     the open bays): the posts, bays and the open rail are gone; each side is one solid parapet whose top climbs in
     2-stud runs (was 1-stud steps of 0.5), so it reads as one curve, and the top view shows no pinholes.
  3  arch (player, art: the opening was shallow): the underside over the middle 6 studs rose 1.0 (2.5 / 2.5 / 2.0 to
     3.5 / 3.5 / 3.0; the next 2 studs 0.5), by raising the deck (crown 3.5 to 4.5); feet unchanged, every step still
     0.5 or 1.0.
  4  caps (art, optional): gold to toriiGold (calmer brass), kept 1 x 1 x 2 at the four ends.

Faults that remain:
- At the crown the parapet is only the 1-stud top rail above the walkway (the box's top is 5.5), so close up the middle
  of the bridge has a low kerb, not a railing; toward the ends the parapet is 2.5 above the deck and the end blocks
  read heavy.
- Solid plum sides with a dark beam under them: in gstop and gthree the sides read as thick solid walls more than as a
  railing (the panel's choice over open bays, rule 19).
- The end steps of the walkway are 1.0 tall (two per end): stairs, not a smooth ramp.
- The red is the palette's rose-plum (trimDark), not a cherry or vermilion red (the player asked for a brighter red;
  no existing key is both lighter and redder).
- The finials are 1 x 1 x 2 blocks, not onion shapes, and still the most saturated colour on the bridge.
- The side beam is studded but its half-stud steps make some faces smooth; the parapet's 0.5 run steps likewise.
- The arch opening shows the lawn in isolated renders; it is meant to show the pond (see the pair renders in r3/pair).

Axes: voxkit/Blender, X right, Y back, Z up; origin = middle of the footprint on the ground. As placed (yaw 180) the
module's -Y faces the pit.
"""
import numpy as np

INDEX = 1
NAME = 'Footbridge'
BOUNDS = ((-8, 8), (-4, 4), (0, 6))
SETUP = dict(collide=[], shadow=True, budget=900, meshes=6)
COLOURS = {}

TREAD = 'stone'            # the walkway's top half-row (|y| < 2): pale stone treads, the lit path (value step 1)
PARAPET = 'trimDark'       # the solid parapet on each side, board and top rail in one (value step 2, plum)
BEAM = 'woodDark'          # the side beams, the underside row and the feet (value step 3, one step darker)
CAP = 'toriiGold'          # the end finials: brass, one step calmer than gold (fix 4)

# deck top per whole-stud column of |x| (0..1, 1..2, ... 6..7): steep at the ends, a 4-wide crown; it lands at 1.0 on
# the pond's end stones (their tops are 1.0). Every step is 0.5 or 1.0 (walkable).
TOP = [4.5, 4.5, 4.0, 3.5, 3.0, 2.0, 1.0]
# the parapet's top per column (the 1 x 1 top rail's top): 2-stud runs from the crown down, 0.5 per run; the end
# column (|x| 6..7) is the finial instead
RAIL_TOP = [5.5, 5.5, 5.0, 5.0, 4.5, 4.5]
HALF_X = 7.0
SLAB = 1.0                 # deck thickness: top half TREAD, bottom half BEAM (the underside row)
FOOT_X = 5.0               # beyond |x| 5 the deck stands on solid feet to the ground (the arch springs from here)
RAIL_Y = (2.0, 3.0)        # the parapets' band in |y|; the walkway is |y| < 2
END_X = 6.0                # |x| beyond this: the end column, parapet to FINIAL[0], then the finial
FINIAL = (2.0, 4.0)        # z of the 1 x 1 x 2 finial at each end of each parapet (0.5 under the next run's top)


def build(g):
    X, Y, Z = g.X, g.Y, g.Z
    ax, ay = np.abs(X), np.abs(Y)
    col = np.clip(np.floor(ax).astype(int), 0, len(TOP) - 1)
    top = np.array(TOP)[col]
    rail_top = np.array(RAIL_TOP + [FINIAL[0]])[col]
    inx = ax < HALF_X
    side = (ay > RAIL_Y[0]) & (ay < RAIL_Y[1])
    under = top - SLAB
    # feet: solid to the ground beyond FOOT_X (full width)
    g.paint(inx & (ay < RAIL_Y[1]) & (ax > FOOT_X) & (Z < under), BEAM)
    # the walkway: pale treads on a dark underside row
    walk = inx & (ay < RAIL_Y[0])
    g.paint(walk & (Z > top - SLAB / 2) & (Z < top), TREAD)
    g.paint(walk & (Z > under) & (Z < top - SLAB / 2), BEAM)
    # each side: the dark side beam (the deck's thickness), then one solid parapet up to the top rail's top
    g.paint(inx & side & (Z > under) & (Z < top), BEAM)
    g.paint(inx & side & (Z > top) & (Z < rail_top), PARAPET)
    # the finials: the parapet's end cell, brass, 2 tall
    g.paint(inx & side & (ax > END_X) & (Z > FINIAL[0]) & (Z < FINIAL[1]), CAP)
