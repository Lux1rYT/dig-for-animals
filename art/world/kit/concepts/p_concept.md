# Concept P: The Prize Stall

Angle: stall family. Module `concepts/lb_p.py` (`LbConceptP`), renders in `out_concepts/p/renders/`.

## Pitch

One more stall on the ring: 2 x 2 brick posts with caps, a seven-stripe red and white awning with mud and torn fringe,
a gold prize cup on top. Where other stalls have a counter, this one stands open like half a hexagon: three framed
parchment boards, the middle one under the awning, two swung forward like opened shutters. From afar a stall; up close
the place where the best players are listed.

## Arrangement and why

- A list face needs about 13 letters across: at least 6.3 studs. Three flat faces in a row need 22 studs; the slot
  gives 15.5. Stacked tiers leave no room for awning and emblem under 20.75. Back to back hides a board.
- So the middle board fills the opening between the front posts (face at y -0.13, facing -Y). Each side board turns 60
  degrees forward round its front post (normals ±0.87, -0.50).
- With outline: 15.26 wide (limit 15.5), 14.89 deep, 20.49 high once lifted (limit 20.75).
- Every face looks toward the path. Only the middle board sits under the roof, 1.2 studs in.
- Face feet at 2.97: the last row and footer clear a reader's head from 4 to 5 studs.

## The boards

All three: face 6.72 x 9.0, title plate 6.72 x 1.1 above, row letter 0.438 (pitch 0.733): 14 px at 16.1 studs, so the
player stands about 4 studs away. From the pad camera (25 studs) rows are 9 px, titles 14 px: titles read from the
pad, rows after a walk-up.

- Money: left wing, gold #F2C230 (top cap, trim, drape); three coin stacks rising outward; title letter 0.68
  (20 px at 17.5 studs).
- Diggers: middle, red #C23D33 (the stall's); crossed shovels under its drape, the cup above; title 0.68.
- Playtime: right wing, teal #20A39E; the glowing dive lantern; title 0.52 (20 px at 13.3).

Working titles: Coin Hoard, Top Diggers, Lantern Keepers.

## Hub sockets

- `Board<Key>`, `Board<Key>Size` (6.72, 0, 9.0), `Board<Key>Aim`, `Board<Key>Title`, `...TitleSize` (6.72, 0, 1.1),
  `...TitleAim`, for Money, Diggers, Playtime.
- `Icon` (0, 2.55, 20.33) as `iconSocket`: the "TOP" icon hangs over the cup. No roof sign.
- `Attendant` (0, 2.0, 0): inside, behind the middle board, serving the pit pad through a window.
- `PanelWord` (0, 4.73, 9.73), `PanelWordSize` (8.27, 0, 1.6) on the pit side, under a flat gold cup.
- `Light_lantern_1`. Collision: MiddleBoard, PitCounter, SideWallL/R, five boxes per wing (boxes cannot turn).
- Triangles 10,240 (Counter 1,384, Frame 2,620, Props 2,856, Roof 1,268, GlowYellow 12, Outline 2,100). Gate
  failures 0; slot check passes.

## Reused and new

Reused: the stalls' jittered posts, collars, caps (`stall_parts._post`); their stepped studded awning recipe with mud
and fringe; studded brick courses and bands; the pointed drape; pit counter, back panel, striped hood, PanelWord plate
size; `coin_stack`, `lantern`, `shovel`, `bone`, `grass`, `vine`, `crate_x`.

New: the half-hexagon booth, framed boards with title plates and colour trim, the lathe prize cup, the coin-stack
hoard, a flat cup panel emblem, shutter braces on the wings' backs.

## Not the references

- Images 2 and 3: no free-standing marquee, sloped header plaque, pinched waist, foot, studded pillars, single brick
  colour or outlined capitals. Ours: wood frames on brick walls inside one stall.
- Image 1: no flat card, yellow stud border, glossy corner icon, gloss header, navy screens or pills. Ours: parchment,
  dark text, colour only on caps, trims and cloth.
- They stand boards in a flat row; ours fold round the reader.
- Money gold without "$", playtime teal, no banned titles.

## Risks and open questions

- A low side sun lets a wing shade the middle board's left third. A high game sun shrinks it; check in Studio.
- Rows need a walk-up. Bigger faces need a wider slot.
- The attendant is hidden from the path. Acceptable?
- Red is not the info group's grey; Max picks the stall colour.
- Only 0.12 studs of side margin.
- "Top Diggers" repeats the slot label; maybe "Finders Keepers".
- Playtime needs a new saved field.
