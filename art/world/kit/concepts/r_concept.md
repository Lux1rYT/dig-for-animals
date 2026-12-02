# Concept R: The Open Ledger

**Pitch.** Two tall boards stand like the open pages of a book, turned toward the path pad: Money left, Playtime
right. Diggers stands behind them and faces the pit, where the digging happens.

## Arrangement (reader first)

Pixels = h x 720 / (1.40 x d); rows need 14 px. Row letters as `lb_preview.mock_board` draws them, title on its own
plate. Cameras: path pad (0, -25, 8.5), pit pad (0, 23, 8.5), walked up 16 studs (character 4 from the face).

| Arrangement | Row letter (worst face) | 14 px from | Worst board, from its pad | Walked up |
|---|---|---|---|---|
| Row of three, all to path | 0.29 (4.4 wide) | 10.5 | 7.8 px | 9.2 px |
| Stack 2 + 1, all to path | 0.38 (8 tall) | 13.8 | 9.7 px | 12.1 px |
| U booth, all to path | 0.41 (6.3 wide) | 15.1 | 9.9 px, 44 deg off | 13.2 px |
| Back to back | 0.45 (6.9 wide) | 16.5 | 9.3 px | 14.4 px |
| **Open book + pit board** | **0.595** | **21.9** | **14.2 px, 35 deg off** | **19.1 px** |

Width is the limit: ten rows need a face about 13 letters wide, and three faces side by side get 4.4 studs each.
Turning two pages 45 degrees spends the slot's depth: each page is 10 studs long (9.3 of face) and reaches 7.70 of
the allowed 7.75. No layout gives all three boards 14 px from one pad. This one gives each board 14 px from a real
pad (pages 14.2 px from the path pad, Diggers 15.6 px from the pit pad) and 19 px once you walk up.

## The boards

Every list face is 9.3 x 12.2: row letter 0.595, 14 px from 21.9 studs. Title plates 9.3 x 1.6 (letters 0.72-0.99).

| Board (working title) | Side | Colour | Emblem on its band |
|---|---|---|---|
| Money "Coin Hoard" | path, left | crimson #C8323C | gold heap, three big plain coins upright, two stacks |
| Playtime "Lantern Keepers" | path, right | teal #1F968E | stout lantern, glass GlowYellow |
| Diggers "Top Diggers" | pit | pink #DC5C93 | two shovels crossed in a dirt heap, a bone |

Red and teal are opposites; pink echoes the dig's pink gems. None is green, purple, amber or orange.

Each board is the stands' sign board grown tall: plank back, frame in its colour, parchment list and title, a band
of seven stripes with mud and a torn fringe, the emblem on the band, a brick sill, a 2 x 2 post with collar and cap
behind, X braces on the back. A post fills the gutter. Dirt and rope fences close the dead corners behind the pages.

## Hub sockets

`BoardMoney`, `BoardPlaytime`, `BoardDiggers`, each with `Size`, `Aim`, `Title`, `TitleSize`, `TitleAim`. `Icon` on
the gutter post (`iconSocket = "Icon"`; model top 20.51, icon edge 23.8). `Attendant` (-6.35, 5.35) beside the pit
board, clear of all 18 boxes. `Light_lantern_1`, `Light_lantern_2`. Turned pages get seven 1.6-stud boxes each.

## From the log

9,924 triangles (Frame 3,576, Roof 1,236, Props 3,432, GlowYellow 24, Outline 1,656). Slot: 7.70 sideways, 7.46
front, 7.45 back, 20.60 high once lifted, nothing on a pad. Gate failures: 0.

## Reused and new

Reused: `brickkit` shells and outline; `props_common` lantern, bone, grass; `props_signs.coin_stack`;
`props_dig.skull`; the palette; the post recipe of `stall_parts`. New: the open-book layout, the striped band, the
coin heap, the chunky shovel, the braces.

## Not the references

- Images 2, 3: no marquee, top block, sloped-corner plaque, studded pillars, pinched waist, stepped or block foot,
  one-colour body or overhanging capitals. Ours: turned pages on brick sills, in wood, colour and parchment.
- Image 1: no flat card, yellow stud border, glossy corner icon, gloss streaks, subtitle, navy screen or pills.
- Titles from the brief's working list.

## Risks and open questions

- Only two boards face the path; Diggers needs a walk round. Max may want all three there, at about 10 px.
- The pit face looks to +Y and bakes darker: check contrast after the bake.
- From the pad the pages are 35 degrees off: text 82% as wide.
- Four studs from a page, your own character hides rows 9-10 and the footer.
- Collision on the turned pages is stair-stepped.
- Emblems get 3 studs above the bands: small from 60 studs.
- Not baked yet.
