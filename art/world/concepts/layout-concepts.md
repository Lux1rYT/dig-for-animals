# Layout concepts for the new map (Phase 2, for CP1)

Written 2026-11-27. Status: first version, waiting for Max to pick a layout.

- Research behind it: `art/research/world-study.md` (principles P1 to P21).
- Measurements: `art/world/concepts/timings.md` (timed walks and what a player can see).
- Greyboxes: `art/world/studio/DigForAnimals_World.rbxl`, under `Workspace.ReferenceWorld.Concepts`. Built by
  `greybox_builder_v004.luau`. Screenshots: `art/world/concepts/screens/`.
- Predicted numbers before the greyboxes: `concept_geometry_v001.py`.

Decision already made (Max, 2026-11-27): the dig stays in real, visible shafts in the cliff. So every concept
keeps real shafts: 7 layers × 64 studs = 448 studs deep, 12 studs square, as in `GameConfig.Map`.

---

## 1. The finding that shapes every concept

**You cannot see depth from the top of a cliff.** The shafts are 448 studs deep, and the brief limits walks to
128 studs. From any spot a player can walk to, the deep layers are far below and seen almost edge-on.

- From rim height, 100 studs from a face, Dino Valley is a band 2.7 degrees tall and Magma Core 2.0 degrees. You
  must look 73 to 78 degrees down to find them. At 200 studs they are 4.4 and 3.4 degrees (computed).
- Worse, **the ground you stand on is in the way.** Measured in the greyboxes: from a plot, a solid hub or a
  deck, the camera sees the first layer of the far wall and almost nothing below it. That holds in all five
  concepts.
- The one thing that works is **a glass floor over the middle of the pit or canyon**. From there a downward look
  shows 91 % of every shaft and all seven layers (measured). The layers show as rings or bands, the shafts as
  lines running down toward the lava, and each rival's diver as a mark on a line.

This is the conflict the research flagged: a cross-section can only be seen from in front, and the brief asks
for both "spawn next to your dig" and "see the deepest layers from spawn".

## 2. Critique of today's map (A. Ant Farm Cliff)

**Strong**
- One shared face holds all six shafts. From in front, all six fit in a 45-degree view: the clearest "row of
  bases" in the genre.
- Spawn on the plot, dig site 10 studs away: first dig in 0.5 s (measured), as fast as the genre's best.
- The cross-section is a place, not a meter. No studied game has that.
- Cheapest to build and already built: the code assumes this layout.

**Weak**
- From the spawn and from the hub, **no shaft and no layer is visible** (measured: 0 of 6). The spawn view is a
  dig rig against empty sky.
- The only place that shows the face is the viewing deck, **32 s from the hub** (518 studs, measured), and even
  there the deck's own floor hides everything below layer 2 or 3.
- No landmark. Nothing tall or unique marks the map.
- The hub sits behind the plots, with its back to the one interesting thing.
- The face is 240 studs wide and 448 tall: a portrait shape on a landscape screen and in a 16:9 thumbnail.
- The burrows, where the collection lives, face away from everyone. In the genre, collections stand in the open
  and act as the real landmarks.

## 3. The five concepts

Shared by all: each plot has a dig site at the rim, a dig rig, a Boulder Smash spot 20 studs behind it, a
border, a nameplate, a shaft entrance and a burrow cutaway beside the shaft. The hub has a gear shop, snack
stand, rebirth shrine, leaderboards, codes board, event sign and a viewing spot. Every greybox part carries a
`Kit` attribute.

Scripting cost matters, so each concept says what it would change. Today the client and server place everything
from one number per plot (`World.plotX`) and a fixed direction.

### A. Ant Farm Cliff (today's map, the baseline)

- **Plan.** One straight face 340 studs wide. Six plots along the top, 40 studs apart. Hub 80 studs behind the
  row. Viewing deck 190 studs out in front, reached round a side ridge.
- **Measured.** Hub to plots 4.6 to 7.6 s. Hub to deck 32.4 s. Shafts seen from spawn or hub: 0 of 6.
- **For:** no code change; all six shafts in one frame from the front.
- **Against:** see the critique. It fails two of the brief's hard rules: shafts readable from the hub, and the
  deepest layers visible from spawn.
- **Cost.** About 2,050 parts today (1,045 cliff dressing, 1,004 world). No scripting.

### B. Twin Canyon

- **Plan.** Two faces across a canyon 140 studs wide and 240 long, three plots a rim, 60 apart. The hub is a
  56 × 56 platform with a glass floor in the middle of the canyon, held by six bridges. Each bridge lands 16
  studs beside a dig site, so it never crosses a shaft. One end of the canyon is closed, the other is open to
  the view. Lava river at the bottom.
- **Measured.** Hub to plots 5.5 to 7.3 s. Next plot on the same rim 3.7 s. From the hub's glass: 91 % of all
  six shafts with a steep look, 24 % with a level look. From your plot: the top of the three shafts opposite.
- **For:** players face three rivals across the canyon; the canyon has a direction, so a landmark at the closed
  end closes every view; a strong view down the canyon for the thumbnail; the open end lets the sun in.
- **Against:**
  - At 140 wide, the dive camera of the two middle plots (46 studs in front of the face) sits inside the hub
    platform. The canyon must be about 160 wide, which puts the far plots at about 7.9 s: no slack left.
  - Walks are unequal (5.5 to 7.3 s), so the middle plots are better plots.
  - In the thumbnail view the two walls are seen side-on, so the shafts are thin lines.
- **Cost.** Face area about 1.8 times today's (two walls and an end wall), so about 1,900 dressing parts at
  today's density. Scripting: three plots are turned 180 degrees, so positions must go through a per-plot
  direction (see "What a turned plot costs").

### C. Hex Well

- **Plan.** A six-sided pit, 96 studs a side (83 from centre to each face). **Each face is one player's whole
  wall**: their shaft in the middle, their burrow beside it. Plots sit behind each face. The hub is a ring 30
  studs in radius with a glass floor, at the centre, held by six bridges in a pinwheel. A lava pool at the
  bottom. Over the hub stands the landmark: a giant mine headframe, "the Great Winch".
- **Measured.** Hub to every plot 6.4 s (all equal). Next plot 6.4 s; opposite plot 12.8 s. From the hub's
  glass: 91 % of all six shafts with a steep look; five of six divers; with a level look, two layers.
- **For:**
  - The view down is the game in one picture: seven rings, lava in the middle, six shaft lines racing toward it.
    Nobody in the genre has it, and it doubles as a live "who is deepest" display.
  - Equal walks, so no plot is better than another. The most slack against the 8-second rule (1.6 s).
  - Room for the dive camera: the hub's edge is 53 studs from each face, the camera 46.
  - A whole 96-stud face per player, against 40 today: room for bigger burrows and for showing off.
  - From above, one frame shows plots, bridges, layers and lava (the thumbnail angle works in the greybox).
- **Against:**
  - A pit is enclosed. With shadows on, the lower layers are dark unless they glow; with shadows off (low-end
    phones) it is evenly lit. The look must work both ways.
  - No built-in direction. All six sides look alike from the hub, so each plot needs strong owner colours, and
    the map needs a landmark on one side.
  - From your own plot you still see only the top layer of the faces opposite.
  - A 448-stud hole in the middle of everything needs rails, or a deliberate "fall in and get thrown back out".
  - Everything is on screen at once from the hub: six burrows of animals. This needs an animal detail rule
    (see budgets).
- **Cost.** Face area about 1.7 times today's (576 studs of wall), about 1,800 dressing parts at today's
  density. Scripting: every plot is turned (same work as B).

### D. Amphitheatre (my own idea, tested and not recommended)

- **Plan.** One curved face, six plots 38 studs apart along an arc of radius 112. The hub stands on a rock
  spire at the arc's centre point, joined to the plots by six bridges. The curve puts every plot the same
  distance from the hub, which a straight row cannot do. Open to the view behind the hub.
- **Measured.** Hub to plots 7.8 s (0.2 s of slack). All six shafts within 97 degrees: one frame. But from the
  hub's centre only 1 % of the shafts is visible (the spire is solid rock). From a 20-stud glass overlook, 16 to
  31 %.
- **For:** the only concept with equal walks and all six shafts in one frame; open, sunny face.
- **Against:** it sits on the 8-second limit; a smaller arc breaks "one frame", a bigger one breaks the walk
  rule. Poor view of the depth. Plots only 38 wide. Every plot is turned, so it costs the same as C for less.

### E. Facing Gallery (the cheapest upgrade of today's map)

- **Plan.** Today's row of six, unchanged. Across a canyon 100 studs wide stands a second wall with a broad
  terrace on top (the gallery), three bridges, and a glass overlook reaching 20 studs out. Leaderboards, codes
  board and event sign move to the gallery; shop, snack stand and shrine stay by the plots. A landmark rises
  behind the gallery.
- **Measured.** Plots and hub as A. Hub to overlook 10.4 s; from plot 3, 7.2 s; from plot 6, 14.1 s. From the
  overlook all six shafts fit in 85 degrees (one frame), but only 7 to 10 % of their length shows.
- **For:** no change to plot code; the spawn view gets a wall of layers and a landmark instead of empty sky; a
  real viewing spot 3 times closer than today's deck.
- **Against:** it still fails "shaft progress readable from the hub" and "deepest layers visible from spawn"
  (0 of 6 from both). The canyon is too narrow to see deep. Twice the wall to dress.
- **Cost.** About 1,000 more dressing parts if the gallery wall is dressed like the face. Scripting: none for
  plots.

### What a turned plot costs (B, C and D)

Today eight or so modules place things from `World.plotX(index)` and a fixed direction: `World`,
`ShaftController`, `BurrowController`, the dive camera in `DiveController`, and on the server `GreyboxMap`,
`VoxelDress`, `WorldDress` and `PlotService`. A turned plot needs one position-and-direction per plot, with
every placement going through it. Once that exists, any angle works, so B, C and D cost the same. My estimate:
about the size of the "training, luck and auto-smash" change, plus a full on-screen re-check. It is the
scripting session's work, and it is the real price of B, C or D.

## 4. The brief's rules, concept by concept

| Rule (brief 4.2) | A | B | C | D | E |
|---|---|---|---|---|---|
| Spawn to first dig under 10 s | yes: 0.5 s | yes: 0.5 s on the plot, 5.5 to 7.3 s from the hub | yes: 0.5 s on the plot, 6.4 s from the hub | yes: 0.5 s | yes: 0.5 s |
| All plots and shaft progress readable from the hub | **no**: 0 of 6 shafts | yes, looking down: 6 of 6 | yes, looking down: 6 of 6 | weak: 6 of 6 but 1 to 31 % | **no** from the hub; partly from the gallery |
| Deepest layers visible from spawn | **no** | only if you spawn on the hub glass | only if you spawn on the hub glass | **no** | **no** |
| Hub to any plot in 8 s | yes: 7.6 s | yes: 7.3 s (about 7.9 s at the width it needs) | yes: 6.4 s | yes: 7.8 s | yes: 7.6 s |
| A clear thumbnail angle | front view only, portrait shape | down the canyon | from above, into the pit | front view | from the gallery |
| One landmark | none | at the canyon's closed end | the Great Winch over the hub | the hub's spire | behind the gallery |
| Room for the hub's seven jobs | yes | yes, tight on the platform | yes, on the ring | tight | yes |
| Works with real shafts | yes | yes at 160 wide | yes | yes | yes |

**No concept passes "deepest layers visible from spawn" with a spawn on the plot.** The honest choice is:

- **Spawn on the hub's glass floor** (B or C): the first frame can hold every layer and the lava, and the first
  dig is a 6.4 s walk away in C (measured). That is inside the brief's 10 s, but slower than the genre's best
  (1 to 2 s).
- **Spawn on the plot**: first dig in 0.5 s, and the depth is not in the first frame.
- **Spawn on the plot, with a camera move** (B or C): on first join the camera starts above the pit looking
  down, then sweeps to the player. The depth is in the first frame and the first dig stays at 0.5 s. This is the
  council's suggestion; it is not built or tested.

## 5. Landmark options (to settle in Phase 3)

- **The Great Winch** (C): a mine headframe about 100 studs tall over the hub, with a big wheel. It echoes the
  small winch on every plot and breaks the skyline from every plot.
- **A layer monument**: the seven layers again as seven tiers in their colours, with a flag per player on the
  tier of their deepest open layer. Depth cannot be seen from above; height can. In the greyboxes it is the
  "mirror mountain" (Magma Core on top). Measured problem: from a plot 160 studs away its top tiers sit 34
  degrees up, above a level camera's view. Putting Magma Core on the bottom tier instead (the real order) would
  bring the deepest layers to eye level. It works with any layout, including E.
- Both are original shapes. Neither comes from a studied game.

## 6. Budgets (mobile first)

Sources are vault notes, through `lihfolk-worldbuilding/references/budgets.md`. "Rule of thumb" means a starting
point to test on a phone, not a Roblox limit.

| Budget | Target | Source |
|---|---|---|
| Instances, whole map | 6,500 or fewer: cliff faces and dressing 4,000, hub and plots 1,500, backdrop 800. That leaves 30 % under 10,000 | Rule of thumb: hub 2k-10k, dressed zone 3k-10k, keep 20-30 % headroom ("Art Budgets - Triangles Draw Calls Memory") |
| Triangles on screen | 300,000 or fewer on a phone | Rule of thumb: 300k-600k ("Art Budgets") |
| Per mesh | 20,000 at most | Roblox docs ("Art Budgets") |
| Textures | 512 px or smaller; minor ones 256 | Roblox docs ("Textures Decals and Texture Memory") |
| Lights on screen | 8 to 12, with 2 or 3 casting shadows | Rule of thumb ("Light Sources and Shadows") |
| Shadows | none below graphics quality 4, so colour must carry the look | Roblox docs ("Rendering Performance") |

Three risks that B and C add, because everything is on screen at once from the hub:

1. **Animals.** Six full burrows hold up to 180 animals (10 rooms × 3 each, `GameConfig.Burrow`). The voxel
   animals are 600 to 2,200 triangles each, so the worst case is about 400,000 triangles before showpieces:
   over the 300,000 target. That needs a rule: beyond about 120 studs, draw an animal as a simple block or only
   its rarity halo.
2. **Layer glow.** Seven layers of glow in one view cannot be seven sets of lights. Use Neon and colour for
   glow, and real lights only at a few focal points.
3. **Glass.** A large see-through floor draws everything under it a second time. Keep it one piece and test it
   on a phone.

## 7. Recommendation

**Pick C, the Hex Well**, with a glass hub floor and the Great Winch.

- It is the only layout where the measurements meet the brief's two hardest rules together: every shaft in line
  of sight from the hub (91 % of their length), and walks that are short and equal (6.4 s).
- Its view down is original, and it turns "who is deepest" into something you can see. With each shaft's dug
  part lit in its owner's colour, one frame straight down shows all six as lines of different lengths
  (`screens/CP1_C_hub_down_lines_v001.jpg`).
- It has slack where B has none (walk time, and room for the dive camera).

What it costs: the turned-plot change in the scripting session, 1.7 times the cliff dressing, and three risks
to test early (a dark pit, animal detail, glass on phones).

**If the scripting change is not wanted now, pick E.** It keeps the code, fixes the empty spawn view and gives a
viewing spot three times closer. It does not make shafts or depth readable from the hub or the spawn.

**Not recommended:** A as it is (fails two hard rules), D (same cost as C for less), B (works, but with no
slack).

### The council's verdict (Standard tier: three blind seats, 2026-11-27)

The seats saw the concepts, measurements and screenshots, but not this recommendation. Scores are out of 110
(player experience ×3, fit with the brief's rules ×3, cost and risk ×2, memorability ×2, strength of
evidence ×1).

| Seat | A | B | C | D | E | Pick |
|---|---|---|---|---|---|---|
| Player Advocate | 50 | 70 | **82** | 47 | 58 | C |
| Systems Engineer | 48 | 68 | **80** | 45 | 60 | C, with B as the fallback |
| Skeptic | 51 | 64 | **72** | 42 | 54 | C, "only conditionally" |
| Median | 50 | 68 | **80** | 45 | 58 | |

All three picked C. What they held against it, and what I did about it:

- **"91 % is line of sight, not legibility; the deep divers are specks"** (Skeptic). True. `timings.md` now says
  so, and I tested lit progress lines (above). Still unproven at phone size and with real lighting.
- **"A phone player will not tilt the camera down"** (Player Advocate). With a level camera the glass shows two
  layers (24 %). The full view needs a deliberate look or a camera move.
- **"Spawn on the plot, not on the glass"** (two seats). They would keep the 0.5 s first dig and show the depth
  with a short camera move on first join. That changed my pick for decision 2 below.
- **"The best view is used for seconds; A works and E is nearly free"** (all three, as the strongest argument
  against). This is the real case for E.
- **Evidence gaps they listed:** no phone, lighting or multiplayer test; D has no screenshots; B and C were
  walked on builder v003; the scripting cost is an estimate. All true, and listed in section 9.
- One correction to a seat: the Systems Engineer said all six shafts are never in one frame in C. The straight
  down look is one frame with all six (measured 6 of 6, 76 % of their length).

What would change their minds: a phone frame rate under about 30 on C's hub; testers who never look down; or
the scripting change turning out much bigger than estimated. Any of these points to E with a layer monument.

## 8. Decisions for Max

1. **Which layout?** C (my pick), E (the cheap upgrade), or another.
2. **Where do players spawn?** On the hub's glass (depth in the first frame, first dig after a 6.4 s walk), or on
   the plot (first dig in 0.5 s, no depth in the first frame). The brief asks for both and the measurements say one
   must give. My first pick was the hub glass. After the council I changed it: **spawn on the plot, and on first
   join start the camera above the pit looking down, then sweep to the player** (about 2 s, skippable). That
   keeps the 0.5 s first dig and still puts the depth in the first frame. It is a small camera script for the
   scripting session, and it is untested.
3. **Falls.** Rails round the pit, or let players fall in and get thrown back out as a toy.
4. **The landmark:** the Great Winch, a layer monument, or both.
5. **Layer height.** Today every layer is 64 studs. At 48 the face would be 336 deep and the deepest layers
   about 30 % bigger from the hub. That is a `GameConfig` number with den spacing to re-check, so it belongs to
   the scripting session. I have not tested it.

## 9. Limits of this work

- Greyboxes are plain boxes with no lighting, no shadows and no animals. Nothing was tested on a phone or with
  more than one player.
- The view numbers come from rays and one camera model (12.5 studs back). Real players zoom and turn.
- B was built 140 wide; the 160-wide version it needs was computed, not walked.
- The turned-plot cost is my estimate from knowing the code, not a measured task.
- Screenshots come from Studio's Edit view with a white block standing in for the avatar.
