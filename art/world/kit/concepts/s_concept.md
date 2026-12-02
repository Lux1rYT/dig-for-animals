# Concept S: The Dig Cup (angle: Landmark)

**Pitch.** A hall of fame you step into. Three parchment boards stand in a U open to the ring path. Behind the middle
board a brick pedestal lifts a giant cup of gold bricks to the height limit. From 60 studs the hub shows a trophy
marked TOP. Up close, the three lists wrap round the player.

## Arrangement and why

Money left, Top Diggers middle, Playtime right. Each board is 7.33 studs wide. Three in a row need 22 studs; the slot
gives 15.5. So the wings turn in 62 degrees, which keeps them inside the footprint with a small margin (7.62 with the
outline, limit 7.75). At 45 degrees the rows would shrink to 0.36. From the pad camera the middle face is head-on, the
wings 48 degrees off. A walker on the curved path sees the far wing head-on. The cup tops out at 20.51 once lifted
(limit 20.75).

## The boards

Faces 6.83 x 9.2, title plates 6.5 x 1.3. Row letter (mock_board) **0.445 studs, 14 px at 16.3 studs**: a player
about 4 studs from a face (shot `read`). From the pad camera, 25 studs away, rows are about 9 px. Titles of 0.50 to
0.75 reach 20 px at 13 to 19 studs.

- **Money:** ruby red #C7303C. Emblem: a coin hoard (gold heap, two stacks, a plain coin on edge). Not green, no "$".
- **Top Diggers:** navy #2C4596, the blue ribbon under the gold cup. Emblem: the cup itself.
- **Playtime:** teal #14968C. Emblem: an hourglass of dirt. Not purple.

Colour shows only on the trim band, the awning stripes and the pennants.

## The look

Studded plinths, light plank backs, wooden frames. A striped awning band runs round the U, mitred at the joints; two
jittered brick posts with caps come up through it, as on the stands. The cup is built like the Go-Again Ring: thick
studded plates, cream bone ribs, a rim open on top. Behind: a mound, a rope fence with pennants, a planted shovel.

## Hub sockets

- `Board<Key>`, `Board<Key>Size` (6.833, 0, 9.2), `Board<Key>Aim`, plus `Title`, `TitleSize` (6.5, 0, 1.3) and
  `TitleAim`, for Money, Diggers, Playtime.
- `SignFace` (0, 0.857, 17.62), `SignBack` (0, 3.377, 17.62), `SignSize` (3.6, 0, 1.5): the cup's plaque, so the icon
  hangs over the cup.
- `PanelWord` (0, 3.903, 7.2), size (4.8, 0, 1.5), toward the pit. No `LabelPlate`: the titles label the path side.
- `Attendant` (5.3, 4.4), behind the right wing, clear of every box.
- 12 boxes: the middle board, four steps per wing, two posts, the pedestal.

## Triangles

**7,238** (log): Frame 1,588, Roof 660, Props 2,274, Cup 840, Outline 1,876. Gate failures 0.

## Reused and new

Reused: `Piece` bricks, plates, tubes, mounds and `stud_map`; `coin_stack`, `shovel`, `bone`; the stands' posts and
caps; the ring's studded plates, ribs, rope and pennants. New: the Dig Cup, the coin hoard, the hourglass of dirt, the
mitred awning band, the studded floor.

## Against the references

- Image 2/3: no block on top, no sloping header plaque, no studded screen pillars, no pinched waist or foot. Three
  wood-framed panels in a U, not one brick screen. Titles sit on small parchment plates, not huge white capitals.
- Image 1: no yellow stud border, no glossy corner icon, no gloss streaks, no navy screens or pills.
- No green money, no purple playtime, no banned title.

## Risks and open questions

- Rows need a walk-up (9 px from the pad); the wings are foreshortened there. From a path diagonal the near wing is
  edge-on.
- The cup is a flat cut-out: a slab from the side, like the ring.
- "TOP" shows twice in the middle. Another diggers title, such as "Finders Keepers"?
- Navy is near the shop blue, teal near the plots' green. Check on the hub.
- The stepped wing boxes reach about 0.6 studs past the plinths. The pit side is plain.
- Not baked: studs, ink and shadow are unchecked. The cup may shade the middle board's top rows.
- The display script must use the `Aim` sockets.
