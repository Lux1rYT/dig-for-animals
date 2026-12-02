# Concept Q: The Shaft Head

**Pitch.** The timber head of a dig shaft stands on a cut block of hub ground. Its three shored faces hold the
three boards. On its deck stands a winch headframe: a yellow sheave behind two crossed shovels. A coin hoard spills
from a clod over Money, a big lantern stands over Playtime. A spoil mound, a rope fence and raking shores lie on the
pit side.

Module `concepts/lb_q.py` (`LbConceptQ`). Renders in `out_concepts/q/renders/`.

## Arrangement and why

A convex three-faced head. Diggers faces the ring path (-Y). Money and Playtime turn 74 degrees off -Y and look
along the path, at players walking in from either side. The camera always stays outside.

- 0.456-stud rows need 7.0-stud faces: 25.7 studs of face line with posts.
- A straight row leaves 3.2-stud faces: rows 0.21, 14 px only within 7.5 studs.
- A U-bay puts the back board 29 studs from the pad camera (8 px) and traps the camera between walls.
- Stacked tiers need over 21 studs.
- 74 degrees is the most the slot allows: the back collars reach 7.59 of 7.75.

## The boards

Each: list face 7.0 x 9.4 (1.6 to 11.0 up), title plate 7.0 x 1.4, a colour band between, a five-stripe brick flap
above. Rows 0.456 studs (pitch 0.766): 14 px from 16.8 studs.

- **Diggers** (front): hazard yellow #F0B429 with dark #3B2F25 stripes, the pit rim's colours. Emblem: the sheave
  and crossed shovels. Mock title 0.73 (14 px from 27.0).
- **Money** (left): ruby red #C9373C with white. Emblem: gold hoard in a clod, plain coins, no paw. Title 0.81 (29.7).
- **Playtime** (right): teal #1E9C95 with white. Emblem: the dive lantern, Neon glass. Title 0.54 (19.8).

Front rows: pad camera 20.9 studs, 11 px; a player 4 studs off, 16 px. Side boards from their read shots: 14 px.

## Hub sockets

- `BoardDiggers` (0, -4.21, 6.3), `BoardMoney` (-5.67, 0.06, 6.3), `BoardPlaytime` (5.67, 0.06, 6.3); each with
  `Size` (7.0, 0, 9.4), `Aim`, and `Title`, `TitleSize` (7.0, 0, 1.4), `TitleAim` at 12.1 up.
- `Attendant` (6.3, -6.4, 0), clear of every box.
- `Icon` (0, 0, 20.55) instead of SignFace/SignBack.
- `PanelWord` (0, 4.70, 9.6), size (8.0, 0, 1.6), pit side. No LabelPlate: it would repeat "Top Diggers".
- `Light_lantern_1`. Boxes: `Head`, four wedges, `Mound`.

## From the log (run 4)

9,614 triangles: Base 1,784, Frame 2,648, Roof 1,072, Props 1,972, GlowLantern 12, Outline 2,126. Gate failures 0.
Slot: 7.59 sideways, 7.42 front, 7.35 back, 20.54 high once lifted. Nothing on a pad.

## Reused and new

Reused: `brickkit.Piece`, `stall_parts._post` (the stands' jittered posts, collars, caps) and `_blob`, the kit
shovel, lantern, bone, grass, coin stack and skull, the palette, `lb_preview`. New: the three-faced plan, a stepped
strata plinth (clay, soil, topsoil, turf), the sheave headframe, the hoard, the hazard flaps, a cribbing back wall
with raking shores, a depth-ruler staff.

## Against the references

- Images 2 and 3: no free-standing marquee, no sloped header plaque, no pinched waist, no foot, no one-colour
  brick body, no outlined giant capitals. Three faces share one timber head in wood browns.
- Image 1: no flat card, no even yellow stud border, no glossy corner icon or streaks, no subtitle, no navy pills.
  Faces are parchment; colour sits on the flap, band and pennants.
- Money is red and gold, never green or "$". Playtime is teal. No banned titles.

## Risks and open questions

1. Side boards are unreadable from the front pad; players read them from the sides.
2. Rows are 11 px from the pad camera; players must walk up.
3. Diggers yellow may read as Sell amber from far, despite the dark stripes.
4. The hazard flap breaks "colour and white" on purpose.
5. The hub kind needs `iconSocket = "Icon"`.
6. Not baked: studs, shading and ink unseen; no GLB, so check_glb is unrun.
7. Boxes sit inside the angled faces, leaving slivers up to 0.6 stud.
8. The attendant can hide Playtime's front end from far right.
9. From the path it reads boxy; the mound shows only from the pit.
10. "LANTERN KEEPERS" fits only 0.54-stud letters.
