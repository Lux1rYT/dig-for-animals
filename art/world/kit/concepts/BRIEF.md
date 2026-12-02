# Leaderboard set: design brief (v001, 2026-12-01)

**Max's ask:** "create a leaderboard for top money, top playtime and top diggers in blender ... make one that
represents Dig for Animals like the stands u made." He sent three reference images (direction only, see "Do not
copy"): `C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\e1bec85e-c70a-432f-a6f8-1a0cda1b22e5\images\1.png`,
`2.webp`, `3.png`.

Research behind this brief (read them if you need more): `../research/leaderboard_hub_slot_v001.md` (the slot),
`leaderboard_game_stats_v001.md` (the stats), `leaderboard_vault_v001.md` (vault rules),
`leaderboard_refs_originality_v001.md` (what not to copy, the game's motifs), `leaderboard_kit_survey_v001.md` (the
kit's API and traps). The stands and ring you must look like: renders in `../out/game/renders/` (for example
`UpgradeHubStand_iso_front_big.png`, `SellHubStand_iso_front_big.png`, `RebirthLandmark_iso_front_big.png`).

## Where it stands

The round hub's station 7, "Leaderboards" (`Station7_Leaderboards`), one 16 x 16 stall slot on the ring of stalls
round the pit. Kit frame: 1 unit = 1 stud; **front = -Y**, toward the ring path where players walk; **back = +Y**,
toward the pit (the rim walkway; across the pit stands the 96-stud Dig Tower with its biome map); up = +Z; origin =
the slot's middle on the grass.

Hard limits (the kit's gate `pipeline.slot_check` and `check_glb.py` fail otherwise):
- Footprint: every vertex, outline counted, within **x and y of +-7.75** (16 x 16 less a 0.25 margin).
- Height: top **at most 20.75** after the lift (StandSetup lifts a model so its lowest vertex clears the grass by
  0.02; the outline dips about 0.07 below the origin, so the top in Blender stays under about 20.66).
- The two prompt pads lie outside the footprint (front pad middle (0, -13), back pad (0, +11), 8 x 5): fine.
- The biome-map sight lines never cross this slot (computed), so the height limit is the kit's 21, nothing lower.
- The hub hangs a floating "TOP" icon (5.44 x 3.4 studs, middle **25.5** up, lower edge 23.8) on an invisible anchor
  midway between the sockets `SignFace` and `SignBack`, or at a socket you name as the icon socket. Keep the model
  under 21 so the icon floats clear.

What the hub needs from a modelled stand (HubTests.stands):
- Socket `Attendant` on the ground: a 2 x 2 marker where a 2 x 5 x 2 attendant body stands clear of every collision
  box (or name a fixed spot `npcAt` = (x, y)). The station keeps its NPC even if a leaderboard needs none.
- `SignFace`, `SignBack` and `SignSize` = (width, 0, height): a board the hub writes the station's short word on
  ("TOP"), on both faces, front and back; or an icon socket instead (then no sign is needed).
- Optional: `PanelWord`/`PanelWordSize` (a plate facing the pit) and `LabelPlate`/`LabelPlateSize` (a plate facing
  the path): the hub writes the station's 3-8 word label there.
- Collision: `p.boxes.append({"name": ..., "centre": (x, y, z), "size": (w, d, h)})`, axis-aligned, for what players
  must not walk through.

## The three boards

One per stat: **Money**, **Playtime**, **Diggers** (key names). Each board's list is a plain **parchment face**
(`col("parchment")`, "#EFE3C4", 0.06 thick, `hull=False`) that Studio covers with a SurfaceGui. **No text is modelled.**
Sockets per board, Roblox studs, kit frame:
- `Board<Key>` = the face's middle, on its front surface; `Board<Key>Size` = (width, 0, height);
- `Board<Key>Aim` = a point 1 stud in front of the face along its outward normal (faces may be turned: sockets
  carry no rotation, so the display script needs this point).
- Optional title plate: `Board<Key>Title`, `Board<Key>TitleSize`, `Board<Key>TitleAim`.

What each board must hold (drawn later by a SurfaceGui fed only by the server): a title (one or two words), **10
rows** (place, name, value), one footer line (the viewer's own place). Titles are GUI text, not modelled; working
titles (Max decides): money "Coin Hoard" / "Deep Pockets"; playtime "Lantern Keepers" / "Longest Shifts"; diggers
"Top Diggers" / "Finders Keepers".

Readability (vault, *Modelling to the Roblox Camera and Player Scale*; phone first, 720 px high): a letter `h` studs
high seen from `d` studs is about `h * 720 / (1.40 * d)` pixels. Body text needs **14 px or more**, so
`h >= 0.0272 * d`: 0.41 studs at 15, 0.54 at 20, 0.82 at 30. A row is about 1.45 letters high; a row needs about 22
characters (place, a name up to 16, a value) at about 0.6 letters each, so a list face is at least about 13 letters
wide. Titles: 20 px from 60 studs needs 2.3-stud letters. Where players read from: the third-person camera sits
about 12 studs behind and 8.5 above the character; a character on the front pad stands 13 studs in front of the
slot's middle; a player who walks up can stand 3-6 studs from a face.

## The look (hard)

The kit's look, as on the stands and the ring: 2 x 2 brick posts with a little jitter, caps and collars; wood and
brick browns (`PALETTE` post, beam, plank, plinth ...); painted studs on brick faces (whole-number brick sizes inside
`p.at(scale(U))`, U = 2/3); the dark outline; striped stepped awnings (7 stripes of colour and white, torn fringe,
mud splats) where a roof fits; parchment plates; an emblem standing on top, as the stands' anvil and paw coin; a
dug-in plinth or mound and a rope fence, as on the ring. Chunky, readable silhouettes. Mobile first.

Colours: **money is not green** (the plots' colour) and has no "$" or banknotes: the currency is Coins (gold
coins). **Playtime is not purple** (the power group's colour). In use on the hub: sell amber `#E1A014`, power purple
`#965AE1`, shop blue (62, 140, 235), event orange (255, 130, 45), this station's greybox info grey (196, 206, 220),
plots green. Pick three board colours that read apart from each other and, where you can, from those.

Motifs (see `leaderboard_refs_originality_v001.md` section 2): money: coins, a hoard (`props_signs.coin_stack`; the
gold coin with a paw print is the Sell stand's emblem, do not reuse it as is); playtime: the lantern that times every
dive (`props_common.lantern`), an hourglass of dirt (new); diggers: shovels (`props_common.shovel`), a shovel in a dirt
mound, bones, the Dig Tower's winch wheel, a depth ruler. The stands' stripes, posts, parchment and mud tie it to
the hub.

## Do not copy (hard rule: everything original)

- Image 2/3's free-standing "marquee" board: a small block on top, a wide header plaque with inward-sloping lower
  corners, a tall screen frame with studded side pillars, a pinched waist, a splayed stepped foot or a block foot,
  all in one brick colour with modelled studs; huge white outlined title capitals overhanging the plaque.
- Image 1's flat card with an even, thick yellow stud border; a glossy icon top-left in a coloured header strip
  with diagonal gloss streaks and a subtitle; navy screens with separate gradient pills.
- Titles: MOST ANIMALS, TOP MONEY, LUCKIEST CATCH, SHINY HUNTERS, RAREST CATCH, MOST MONEY SPENT, MOST MONEY, TOTAL
  PULL UPS, HOURS PLAYED; nothing like "Most ...", "... Catch", "Time Played".

## Budget

Whole model at most about **15,000 triangles** exported, outline included (the stands are 15.6k to 17k, the ring
4.4k); less is better. Few mesh classes (each class becomes one MeshPart in Roblox). One flat Neon colour per glow
class (`Glow<Name>`, set `p.glow[cls] = "#hex"`). No underscores in NAME or class names; class names starting with
Glow, Clear, Gem, Mark, Outline or Float are special.

## Arrangement: open

Three boards must fit the slot. Weigh the options with numbers (face sizes, letter heights, from where each board
reads): a straight row of three; a U or booth (side boards turned inward); back to back (path and pit faces);
stacked tiers; a three-sided kiosk; anything better. Faces turned toward +Y (the pit) bake darker in the kit's
painted light; overhangs darken faces under them.

## Building a block-out

A concept module `concepts/lb_<id>.py` follows `build_landmark.py`'s protocol: `NAME` (CamelCase, no underscores),
`build(p)`, optional `BUDGET = {"total": n}`. Build with the kit (`brickkit.Piece`: `brick`, `box`, `tube`, `plate`,
`mound`, `ring`, `p.at(...)`; props from `props_*.py`; see `leaderboard_kit_survey_v001.md`). Call
`lb_preview.mock_board(...)` / `mock_title(...)` (`concepts/lb_preview.py`) for each face so the renders show ten
mock rows at their real size. Optional in the module: `EYE_TARGET = (x, y, z)` and `EYE_SHOTS = {name: (x, y, z)}`
for extra perspective shots (for example a "read" shot where a player stands to read).

Run (absolute out folder, one per concept):

    "C:\Program Files\Blender Foundation\Blender 5.2\blender.exe" -b --factory-startup --python concepts/run_concept.py -- "D:\roblox obs\dig-for-animals\art\world\kit\out_concepts\<id>" lb_<id> --no-bake

(from the folder `D:\roblox obs\dig-for-animals\art\world\kit`). About 10 seconds. It prints the slot check and gate
failures and writes `renders/<NAME>_*.png`: the kit's orthographic views and `_eye_pad`, `_eye_close`,
`_eye_path45`, `_eye_far`, `_eye_pit` (the game's camera, 70 degrees, 1280 x 720, on grass). Look at them.
