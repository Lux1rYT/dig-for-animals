# World brief, CP1: what was measured (v7)

Dates: 2026-11-27 (v1 to v3), 2026-11-29 (v4 and v5) and 2026-11-30 (v6 and v7). Place: `art/world/studio/DigForAnimals_World.rbxl` (a local file, never the published game).
Everything stands under `Workspace.World._Test`. The generators are in `art/world/gen/`. v1 to v6 of this record are in `versions/`. v2 added what was measured after the first council review; v3 what was measured after the second (marked **v3**): hub v3 and v4, the tower map from every plot, the first dig, a two-player mock, the lead silhouettes and the colours on rendered pixels. **v4 adds section 4, a square pit measured beside the round one** after Max's reference image 12. It also walks the round hub again on computed shortest routes, which corrects three earlier results: with 8 plots the nearest sell stand is 7.03 s away, not 8.37 s, so three sell stands are enough; radius 80 meets the 20-second target (18.62 s, not 20.53 s); and radius 64 meets it even with stalls that serve the ring path only (17.00 s, not 20.07 s). **v5 applies an independent claim check of v4** (three verifiers, 63 findings, `research/claim_check_cp1_v4_v001.json`). It found two bugs and a wrong stall table in the route script, a view test that weighted the two pit shapes differently, an overlap check that could not see decor, and two faults of the round hub that no check looked for. The fixes were run in Studio again; what changed is marked **v5**, and section 6 lists it. No target result changes; one comparison does (what a digger sees, section 4). **v6 applies a second re-check, of v5** (three verifiers, 30 findings, `research/claim_check_cp1_v5_v001.json`). Two of them mattered. v5's own correction of the view comparison rested on sample rows 8 studs apart, and one row made most of its "5 points less": measured again on a fine grid, the two pit shapes show a digger the same share of a band within about 2 points in a level view (with the camera tilted up, the square shows up to 4 points less at the bottom). And the check of masts against stairways could not see a stairway; it can now, and still finds none. The three captures that had timed out were taken. What changed is marked **v6**. A final check of the v6 text (two verifiers, `research/claim_check_cp1_v6_v001.json`) found no wrong number and 14 points of wording; they are applied here. **v7: Max chose the round pit, radius 64, on 2026-11-30.** The stairway under the Dig Tower, which waited on that choice, is fixed, and the fixed hub was built and measured (section 4, "The round hub after the decision"). The same day Max took the other four decisions (biome height 128, an own dig floor each, the panel's three biome swaps, lead landmarks of about 100 studs); nothing was measured for those, and they are recorded in `WORLD_DESIGN.md` v8.

Labels used here:
- **Measured**: run in Studio today.
- **Computed**: arithmetic from `WorldConfig` (`art/world/world_numbers.py`, `research/square_pit_numbers.py`), not a measurement.
- **Not tested**: said plainly where it applies.

Nothing here was tested on a real phone, with real art, or with more than one player. "Phone size" means Studio's device simulator at an iPhone 7's screen (667 x 375), not a phone.

## 1. Pit size: radius 48, 64 and 80

Three greybox hubs, identical except for `PIT_RADIUS`: rim walkway 16, station band 28, ring path 24, plots 64 x 48, 6 plots, 12 stalls, Dig Tower stand-in 96 studs tall at north.

### Walk times (Measured)

A script moved the real character at WalkSpeed 16 from waypoint to waypoint; time runs from the first step until it is within 2.5 studs of the end. Long routes go round the rim walkway, the shortest ring. Studio's `character_navigation` tool was run once as a check: plot gate to rim at radius 64 took 4.22 s over 65.8 studs, against 4.18 s over 66.5 studs for the script.

| Route (from plot 1) | Target | R 48 | R 64 | R 80 |
|---|---|---|---|---|
| Plot gate to pit rim | 5 s or less | 4.18 s | 4.18 s | 4.18 s |
| Plot spawn to pit rim | – | 3.35 s | 3.27 s | 3.35 s |
| To the stall 15° away | – | 2.70 s | 2.53 s | 2.73 s |
| To the stall 45° away (the worst case for "nearest sell stand" with 3 sell stands) | 8 s or less | 5.17 s | 5.90 s | 6.63 s |
| To the stall 105° away | – | 13.32 s | 15.17 s | 16.95 s |
| To the farthest stall (165° away), clockwise, stall served from the path side only | 20 s or less | 17.25 s | **20.07 s** | **22.95 s** |
| The same, the other way round (under the Dig Tower) | 20 s or less | 17.22 s | **20.08 s** | not run |
| To the farthest stall, served from the pit side too | 20 s or less | 14.45 s | 17.33 s | 20.53 s |

With stalls that serve only the ring path, radius 64 misses the farthest-station target by 0.07 s and radius 80 by 3 s. A second prompt on the pit side of every stall brings radius 64 to 17.33 s. Radius 80 still misses.

**v4:** these routes were planned by hand along the middle of the rim walkway, and a player would not walk them. On computed shortest routes (section 4, "Walk times") the farthest stall takes 15.90 s at radius 64 and 18.62 s at radius 80 with stalls that serve both sides, and 17.00 s and 19.63 s with stalls that serve the ring path only. So both conclusions of the paragraph above are withdrawn: radius 64 does not need the pit-side counter to meet the target (it saves 1.1 s), and radius 80 does not miss it. **v5:** radius 48 was walked on its shortest routes too, on the stall layout the generator really builds there: 13.53 s to the farthest stall and 7.13 s to the nearest sell stand (section 4).

### Hub v2, after the council (new, Measured)

The council found the stalls indistinguishable and the plots hard to find. The greybox hub (`SurfaceBlockout.luau` v2, built at radius 64 as `SizeTests.R64_identity` and `R64_8plots_identity`) now has:
- **Stalls by group:** five groups (sell, shops, upgrades, info, event), each with its own colour and roof shape (striped awning, gable, stepped roof, board, tent), a sign of three or four words, and a floating icon word above it.
- **Both-side service:** a counter and a prompt marker on the path side and on the pit side of every stall.
- **Plots:** a 24-stud flag (six fences tall), a gate arch and a 3-stud stripe in the plot's colour from the gate to the rim.
- **Dig Tower:** the biome map is a box with the same ten-colour strip on all four faces.
- **Pit rim:** the top 8 studs of the pit wall show the first biome's colour.

| Check | Result |
|---|---|
| Farthest stall from plot 1, pit side, clockwise | 17.33 s (target 20) |
| The same, the other way round under the Dig Tower | 17.35 s |
| 8 plots: farthest stall clockwise (169° away) | 17.67 s (v2 layout; see v4b below) |
| 8 plots: farthest the other way (158° away) | 16.73 s (v2 layout; see v4b below) |
| Parts in the dig cylinder / unanchored | 0 / 0 (both hubs) |
| Parts | 1,024 (6 plots), 1,090 (8 plots) |

Three things were changed after looking (phone-size screenshots of hub v2):
- With icons visible up to 260 studs, all twelve showed at once from a gate and covered the tower. At 110 studs, four showed on the v2 capture: the stalls next to you (the v4 gate capture shows five).
- Icons 64 pixels tall filled about a sixth of the small phone's height; they are now 40.
- One sign lost its second line behind its roof's ridge; signs now sit above the roof.

### Is the Dig Tower's sign visible from every plot? (new, Measured)

v1 said the biome map was readable from every gate. That was checked from one plot only. Rays from all six plot spawns to the single-faced v1 sign:

| From | Line of sight | Distance | Angular height | How face-on |
|---|---|---|---|---|
| Plots 1 and 6 (next to the tower) | 66% | 91 studs | 36° | 0% (edge-on) |
| Plots 2 and 5 | 87% | 149 studs | 23° | 44% |
| Plots 3 and 4 (across the pit) | 100% | 190 studs | 18° | 90% |

The two plots next to the tower saw the sign edge-on, so v1's claim was wrong for them. The biome map now has four faces.

### First dig (v3, Measured in play mode)

The same walker script, from plot 1's spawn at radius 64 (hub v4), to the dig floor 8 studs below the rim:

| Route | Time | Moved |
|---|---|---|
| Spawn to the dig floor, stepping over the 1-stud lip and dropping in | 4.32 s | 74.8 studs |
| Spawn to the dig floor by the nearest stairway (15° round the rim) | 5.18 s | 84.6 studs |
| Back up the stairway from the dig floor to the spawn | 5.18 s | 84.2 studs |
| Studio's `character_navigation`, spawn to the same floor point (its own route) | 4.62 s | 86.2 studs |

The brief has no target for this; it is under the 5-second gate-to-rim target plus one second. One run per route, from one plot, at radius 64, with no other players; a stairway only reaches the first 8 studs, and getting back up from deeper floors is for the scripting session.

### Hub v3 and v4, after the second council (v3, Measured)

- **v3:** a mast on the rim at the end of each plot path, flying that plot's colour, and bunting lines across the pit between opposite masts (the pit could not be seen from a gate); the Dig Tower got chunkier legs, ties, a bigger head and wheel.
- **v4, found on the v3 captures:** the tower's legs hid the first letters of every row of the biome map, and a tie at 54 studs hid the whole Ember Core row (`WCP1_hub_v3_tower_before.jpg`). The map is now a plus-shaped stack whose four faces stand 0.5 studs in front of the legs, and the ties sit at 12, 22 and 93 studs, clear of the map (30 to 90). All the tower's sizes moved into `WorldConfig.Surface`.
- **v4:** the masts stood on the path's centre line, exactly where a player walks up to the pit (`WCP1_hub_v4_rim_mast_on_path_before.jpg`); with 8 plots two of them landed inside the stair band. They now stand 1 stud outside the stair band and 8 studs to the side of each path.
- **v4b, found by the claim check:** with 8 plots the two stalls beside the tower stood inside its outer legs. The earlier audits ran on plots, stalls and the tower separately, so they could not see it. Now, when the tower's two flanking stalls would come within 1 stud of it, its sector gets no stalls and the twelve spread over the other sectors (`Layout.luau` v4, `towerClearance`). With 6 plots the flanking stalls' platforms clear the tower by 1.5 studs (their roof edges by 0.3 studs, no overlap) and the layout is unchanged; the clearance test uses the platform.
- **v4b:** the masts all stood on the same side of their paths, so plot 3's mast and flag stood in its own view of the biome map (1 of 11 rows clear from its spawn). Each mast now stands on the side of its path away from the tower. The v4 gate and rim captures (plot 4) were taken before this move; plot 4's mast did not move.
- **v4b:** every small part size (gate trims, signs, pads, roofs, counters, masts, pennants and so on) moved from `SurfaceBlockout.luau` into `WorldConfig.HubParts`. The rebuilt 6-plot hub matched the old one part for part: 1,138 parts, 0 differences in size, place or turn.

| Check (hub v4) | 6 plots | 8 plots |
|---|---|---|
| Parts / instances | 1,138 / 1,384 | 1,232 / 1,488 |
| Parts in the dig cylinder / unanchored | 0 / 0 | 0 / 0 |
| `auditWorld` on the whole hub (v4b) | 0 issues | 0 issues |
| Overlaps between any two of: the tower, each stall, each plot, the masts (v4b) | none | none (two stall-leg overlaps before the layout fix) |
| Plots identical (v4b) | yes, within 0.004 studs | yes, within 0.006 studs |
| Masts within 0.5 studs of a stair or the lip | none | none |
| `budgetReport(root, "mobile")` warnings | none | none |

### The biome map from every plot (v3, Measured)

Rays from each plot's spawn, at head height (4.5 studs) and from a camera 12 studs back and 4 up, to 15 points on every face of every row of the four-sided v4 map. A row counts as clear when at least 90% of one face is in sight and that face is no more than 60° off-axis. Raw outputs: `research/hub_v4_measurements_v001.txt`.

**Run 1, only collidable parts in the rays** (as first reported). The rays could not see the stall signs and roofs, masts, bunting or ties, because those parts are not queryable:

| From | Rows clear (of 11) | Smallest row on the phone (top row) | Distance to the bottom row |
|---|---|---|---|
| 6 plots: plots 1 and 6, next to the tower | 11 from the camera; 10 from the head (the header at 61°) | 15 points | 63 to 71 studs |
| 6 plots: plots 2 and 5 | 11 | 9 points | 137 to 146 studs |
| 6 plots: plots 3 and 4, across the pit | 11 | 7 points | 185 to 196 studs |
| 8 plots: plots 1 and 8, next to the tower | 4 to 5 (the top rows 61° to 70° off-axis, looking up steeply) | 15 points | 57 to 66 studs |
| 8 plots: the other six | 11 | 7 to 11 points | 108 to 199 studs |

Row heights are in points on the simulated phone (iPhone 7 landscape: the simulator's viewport is 666 x 374 points, 70° field of view), computed from distance without the foreshortening of looking up, so from the plots beside the tower the real height on screen is smaller. The phone captures are saved at 1000 x 562, so rows look about 1.5 times taller in those images.

**Run 2, every hub part in the rays** (v4b, with the masts moved): stall signs and roofs hide some rows from some spawns.

| From | Rows clear from the head | From the camera | Main blocker |
|---|---|---|---|
| 6 plots: plot 2 | 5 | 9 | the Gear stall's sign |
| 6 plots: plot 5 | 7 | 10 | a Sell stall's sign |
| 6 plots: plots 3 and 4 | 10 | 10 | bunting |
| 6 plots: plots 1 and 6 | 10 | 11 | none (the header is 61° off-axis) |
| 8 plots: plot 6 | 2 | 5 | the Event stall's sign |
| 8 plots: plot 7 | 7 | 11 | the spare stall's sign |
| 8 plots: plots 2 to 5 | 9 to 10 | 10 to 11 | signs, bunting, the Upgrade stall's roof |
| 8 plots: plots 1 and 8 | 4 | 5 (4 in the v4 runs: row 6 is 60.0° off-axis from that camera, on the limit, and v4's eye stands 0.15 studs lower; section 4) | none (top rows 61° to 70° off-axis) |

Before the masts moved, plot 3's own mast and flag hid 10 of its 11 rows (1 clear from the head). So from most spawns most of the map is in view, but from two spawns per hub a stall's sign hides the lower rows from head height.

**Run 3, from each plot's rim point** (radius 76, every part in the rays): the stall signs are out of the way, but the bunting across the pit hides two or three rows from the far plots with 6 plots and up to four with 8 (6 plots: plots 3 and 4, 8 of 11 rows clear from the head, 9 from the camera; 8 plots: 7 to 8 of 11 from the head and 9 to 10 from the camera, plots 3 to 6), and from the rims nearest the tower the map is too steep to read (6 plots: 3 of 11 rows within 60° from the head, 6 from the camera; 8 plots: 0 and 2). The levers: lower the stall signs (they sit above the roofs since v2, where they read best), lower or thin the bunting, build the tower taller with the map higher, or accept it. Whether the names can be read is another matter: on the phone-size captures the names cannot be read at 7 points a row (a gate, 201 studs away, `WCP1_hub_v4_gate_phone.jpg`) and can at 9.6 points (the rim, 150 studs, `WCP1_hub_v4_rim_phone.jpg`). So the colours read from everywhere they are in view and the names from the rim. A taller map (`towerSignHeight`) is the lever if Max wants names from the gates.

### What you see (Measured, screenshots)

- From a plot gate the pit itself is not visible; only its lip is. With hub v2 a player at the gate sees: the plot-colour stripe leading to the rim, two coloured stalls with signs, the four nearest icons, the tower with the biome map, and the first biome's colour inside the pit across the way.
- From the rim the pit reads as an arena at 48, a plaza at 64 and a field at 80. At 80 the far stalls' signs are too small to read.
- On the phone-size view the biome map's colours read from the gate; its names do not.

### Size-dependent numbers (Computed)

| | R 48 | R 64 | R 80 |
|---|---|---|---|
| Dig blocks per 4-stud layer (the circle's area divided by 16, an estimate; counted cell by cell at radius 64: 748 whole cells and 108 cut by the wall, section 4) | 452 | 804 | 1,257 |
| Length of one of the 24 wall sides | 12.64 | 16.85 | 21.06 |
| Checker squares per wall side (4.213 studs wide) | 3 (odd) | 4 (even) | 5 (odd) |
| Time to cross the pit floor | 6 s | 8 s | 10 s |
| Far backdrop, seen from the near wall | 192 studs | 224 studs | 256 studs |
| Hub diameter to the boundary | 488 | 520 | 552 |

### Eight plots (Measured)

v1/v2 layout: at radius 64 with 8 plots and 12 stalls (2, 1, 2, 1 round the ring; two always flank the tower): 0 parts in the dig cylinder; smallest gap between a stall and a plot path 4.5 studs at a stall's side midpoint; smallest gap between neighbouring plots' front corners 45 studs (80.6 with 6 plots). That layout put two stalls inside the tower's legs, which the group-by-group checks missed. **v4b layout:** no stalls flank the tower; sectors 1 to 7 hold 2, 1, 2, 2, 1, 2, 2 stalls; the closest stall corner is 2.9 studs from a plot path (Computed; 8.5 with 6 plots). It is tight for a group of players and was not tested with more than one.

## 2. Band height: 128, 192 and 256

Three stacks of three dummy biomes at pit radius 64, gallery 96 deep, three terraces that step back as they rise. Stand-ins: 4 landmarks on the upper terrace, 4 flow strips, 24 props on the lower terrace. The test floor is the dig floor.

### Line of sight from the dig floor (Measured)

Rays from the eye (6.5 studs above the floor) to a grid of points on every cliff, the backdrop and the stand-ins of the middle biome. "Level view" counts points within 35° of level (a level camera's 70° field). "Raised" allows up to 70° above level.

**New:** the council's Skeptic pointed out that v1 used 64-stud landmarks at every height, so they were relatively smaller in taller bands, and one eye position. The test was repeated with landmarks that fill all the space above the upper terrace, from the pit centre and from 8 studs off the wall:

| Height | Floor at | Landmarks seen (centre / near wall) | Whole band seen | In a level view (centre / near wall) |
|---|---|---|---|---|
| 128 | top | 33% / 63% | 14% | 14% / 21% |
| 128 | middle | 100% / 100% | 43% | 43% / 44% |
| 128 | bottom | 100% / 100% | 58% | **57% / 44%** |
| 192 | top | 22% / 42% | 9% | 9% / 16% |
| 192 | middle | 100% / 100% | 40% | 40% / 42% |
| 192 | bottom | 100% / 94% | 59% | **31% / 32%** |
| 256 | top | 16% / 30% | 7% | 7% / 13% |
| 256 | middle | 100% / 100% | 41% | 37% / 40% |
| 256 | bottom | 100% / 95% | 60% | **24% / 25%** |

What this shows:

1. **The dig floor hides everything below eye level.** A digger sees only the part of a biome above them.
2. **Cliffs appear late.** The pit-edge cliffs are seen only in the bottom third. In the top 40% of every band the player sees the backdrop, tall landmarks, the ceiling and anything that hangs.
3. **Height matters at the bottom and the top of a band, and least in the middle.** At the bottom, a level camera holds 57% (centre) or 44% (near the wall) of a 128 biome, against 31-32% at 192 and 24-25% at 256. At the top, 14% against 9% and 7%. In the middle the three heights read the same in this first table; on the fine grid 128 and 192 are within 2 to 3 points of each other and 256 is 6 to 8 points lower. (**v6:** by wall area on a fine grid the bottom reads 53% or 41% against 21 to 25% and 14 to 16%, the top 25% against 16% and 12%, and the middle 57, 55 and 51%; table below.) So 128 is a measured preference, not a proof. That phone players rarely tilt the camera up is a vault rule of thumb, not something measured here.

**v6: the same three stacks on a fine grid, by wall area.** The table above is counted in samples on the test's default grid (rows 8 studs apart, three columns a part) and its shares are cut to whole percents. Measured again with rows 0.5 studs apart and columns 1 stud (200,000 to 410,000 samples a band), each sample weighted by the wall area it stands for; share of the band in a level view, from the pit centre / 8 studs from the wall:

| Height | Floor at the top | Middle | Bottom |
|---|---|---|---|
| 128 | 25.2 / 32.8% | 56.7 / 57.6% | **52.8 / 41.0%** |
| 192 | 16.4 / 24.5% | 54.8 / 54.4% | **21.2 / 24.7%** |
| 256 | 12.0 / 19.1% | 50.6 / 49.4% | **14.4 / 15.8%** |

The preference for 128 stands, and at the bottom it is clearer than the first table showed: there a level camera holds half of a 128 biome, a fifth of a 192 one and a seventh of a 256 one. With the camera free to tilt up, the three heights show the same at the bottom (55 to 57% from the centre).

### A second terrace profile (Measured)

Low terraces at 8% and 24% of the height, one tall back wall, and a high balcony at 78% for the landmarks:

| Height | Floor at | Seen | Level view | Landmarks seen | Backdrop seen |
|---|---|---|---|---|---|
| 128 | top | 18% | 18% | 66% (was 33%) | 83% (was 41%) |
| 128 | bottom | 62% | 60% | 100% | 20% |
| 192 | top | 10% | 10% | 60% (was 25%) | 50% (was 29%) |
| 192 | bottom | 66% | 40% | 100% | 16% |

Screenshots of this profile: `WCP1_phone_firstsight_top_v001.jpg` and `WCP1_phone_balcony_bottom_v001.jpg` (**new**).

### First sight (new, Measured)

The council asked to prove what a player sees on entering a biome. Band height 128, the second profile, plus stand-ins for things hanging from the ceiling (12 pieces, 12 to 28 studs long), slabs floating 30 to 44 studs under the ceiling, and one lead landmark from the middle terrace to 4 studs under the ceiling:

| Floor at | Hanging | Floating slabs | Lead landmark | Other landmarks | Backdrop | Whole band | Level view |
|---|---|---|---|---|---|---|---|
| top | 88% | 0% | 18% | 66% | 80% | 22% (was 14%) | 22% |
| middle | 100% | 100% | 63% | 100% | 59% | 43% | 43% |
| bottom | 88% | 100% | 100% | 100% | 19% | 64% | 56% |

Things that hang near the ceiling are the first thing a player sees; slabs floating 30 or more studs below it are not seen at all from the top. (**v6:** on the fine grid, by wall area, at the top / middle / bottom: hanging 93 / 95 / 85%, floating slabs 0 / 100 / 100%, lead landmark 18 / 68 / 99%, other landmarks 70 / 95 / 97%, backdrop 70 / 58 / 19%, whole band 23 / 47 / 61%, level view 23 / 47 / 57%. The finding is the same.) The biome bible now requires hanging and floating elements within 20 studs of the ceiling, and a lead landmark that reaches it. In the phone-size screenshot at the top of a band, the upper half of the screen is still the biome above and the trim band.

### Two players on their own floors (v3, static mock, Measured)

Gameplay scripts are out of scope, so this is a static scene (`_Test.TwoPlayerMock`, 128-stud bands, built by `gen/TestScenes.luau`): player A on its own floor low in biome 1, player B 40 studs higher, seen from behind A's head.
- B's floor drawn **solid**: it becomes a brown ceiling and hides everything above it, sky, galleries, hanging pieces and B (`WCP1_twoplayer_solid.jpg`).
- Drawn at **85% transparency** with no edge: the view stays open but B seems to float (`WCP1_twoplayer_faint085.jpg`).
- Drawn as **glass**, 70% transparent with a lighter edge ring: the view stays open, and the edge ring gives B something to stand on (`WCP1_twoplayer_glass.jpg`).
- B never sees A: B's own floor is solid and hides everything below.

What this shows: a solid floor for other players is ruled out; glass is plausible. It is one static frame with one other player, who is a few pixels tall from 40 studs below. It does not test many stacked floors, their cost on a phone (each glass disc is drawn over the view), or what a player sees while another digs. The glass values are in `WorldConfig.OtherFloor` (TEST) and `BiomeBlockout.otherFloor` builds one.

### Partly dug test (new, Measured)

The brief's test, run early because the council said the whole design rests on an open floor. The pit was filled with a plug from the player's floor (middle of a 128 band) up to the dig start, leaving a hole down the middle:

| Floor | Biome seen | Of the biome above |
|---|---|---|
| The whole pit floor open (radius 64) | 43% | 14% |
| A hole 40 studs wide | **0%** | 0% |
| A hole 12 studs wide | **0%** | 0% |

Screenshots: `WCP1_partly_dug_hole12_up_v001.jpg` (looking up a 12-stud shaft: dirt and a dot of sky) and `WCP1_partly_dug_hole40_raised_v001.jpg`. **The galleries only work if the floor a player stands on spans the whole pit.** What that means for the dig mechanic is in `WORLD_DESIGN.md`, section 9.

### Other numbers (Computed)

| | H 128 | H 192 | H 256 |
|---|---|---|---|
| World depth with 10 biomes | 1,296 | 1,936 | 2,576 |
| Dig layers per biome | 32 | 48 | 64 |
| Free fall from the rim to the bottom | 3.6 s, 713 studs/s | 4.4 s, 872 studs/s | 5.1 s, 1,005 studs/s |
| A lift you can stand on (30 studs/s, vault rule of thumb) | 43 s | 65 s | 86 s |
| Dig blocks per biome at radius 64 (the circle's area divided by 16, times the layers: an estimate. Counted cell by cell a layer has 748 whole cells and 108 cut ones; a square pit of side 112 has 784 whole cells a layer, 25,088 a biome at height 128) | 25,736 | 38,604 | 51,472 |

## 3. Surface pattern (style swatch)

One sample scene (checkered ground and path, a cliff with a cap and an uneven lip, a tree, a cloud, a fence, a glowing lantern) built once per option. Our own tile was drawn by `art/world/textures/make_tile.py`: 2 x 2 checker squares, each with an inset rounded-square outline. It is previewed in Studio through an EditableImage, so nothing has been uploaded.

| Option | How | Sample scene | Result |
|---|---|---|---|
| Texture overlay | One `Texture` per visible face showing a transparent overlay; the part's colour shows through | 29 parts + 13 textures | Works and matches the target look (Measured, screenshot) |
| Custom material | One `MaterialVariant` whose colour map is the tile on light grey; the part's colour tints it | 29 parts, nothing added | **Our tile could not be previewed**: a custom material does not draw an EditableImage. With one of the project's own uploaded images as a stand-in it draws, tiles and takes the part's colour (Measured, screenshot) |
| Parts only | Every checker square is its own part | 281 parts | A plain two-tone checker with no outline, at about 10 times the parts (Measured, screenshot) |

### Cost on one greybox biome (Measured in Studio's edit view, same camera)

| | Draw calls | Triangles | Instances added | Memory change |
|---|---|---|---|---|
| Plain parts (492 parts) | 39 | 2,429 | – | – |
| Custom material on the shell | 41 | 2,429 | 0 | +0.1 MB |
| Texture overlay on the shell | 43 | 2,769 | 480 | +0.2 MB instances, +0.4 MB parts graphics, +0.5 MB texture |

Both image options are cheap in Studio. The overlay adds a second see-through layer over every patterned wall; on phones, see-through layers cost fill rate (vault: "Mesh Optimization for Mobile"). Not measured on a phone. Both start their pattern at each part's own corner; the overlay can stretch and shift the tile per face, the material cannot.

### Tile strength on dark walls (new, Measured)

The council found the checker too faint on mid and dark colours. A second, stronger tile (`tile_overlay_strong_v001.png`: darker squares, heavier lines) was drawn and tried on dark teal, navy, dark brown and purple walls: it reads clearly on all four (`WCP1_swatch_dark_biomes_close_v001.jpg`), down to a wall luminance of 0.040. Glowing edge lines, a glowing stepped crack and glowing specks were tried as extra motifs; the specks need to be at least 1.2 studs to read.

### All ten palettes on real walls (new, Measured)

`Swatch.paletteWalls` builds one wall per biome from the generated `BiomePalette` module: the backdrop bands behind, the wall with its tile, a cap with an uneven lip, a dig floor of base and alternate blocks with one ore block, an accent block, a glow piece and the wall motif. Screenshots: `WCP1_palette_walls_left_v001.jpg`, `WCP1_palette_walls_right_v001.jpg`. Under the hub's lighting:
- the checker reads on every wall, the strong tile included;
- every floor stands apart from its wall;
- **Neon parts shift colour:** pale glows (pale cyan, warm white) render as plain white, and orange renders as yellow. Six glows were changed to stronger colours after the first look (the draft screenshots are kept as `..._draft_v001.jpg`). Glow Circuit's amber windows still render yellow on Neon; they need a deeper orange than the accent's hex when they are Neon parts.

### Colours on rendered pixels (v3, Measured)

The full record is `research/render_check_v001.md`. Sampled from Studio captures, for the per-biome rules (checker, floor, ore, cap) the colour model held for the five dark biomes but not for the five bright ones. Before the changes there were 11 rendered failures on those rules: the soft tile's checker at 0.049 to 0.058 on all five bright walls (rule 0.06), three bright floors at 0.05 to 0.07 from their walls (rule 0.10), two ores at 0.18 and 0.19 (rule 0.20; Jelly Sea, and Nebula Nest in the wide view) and Nebula Nest's cap at +0.023 (rule +0.05). Neon turned eight of the ten glows into plain yellow, cyan or magenta, six of them more than 15° off their intended hue.

After the changes (soft tile 15%; three darker, earthier floors; Neon part colours from a measured chart; one wall and one cap), the rules measured on rendered pixels passed, with small margins: worst checker step 0.068 (rule 0.06), worst floor 0.12 (0.10), worst ore 0.29 (0.20), worst cap +0.066 (+0.05, wide view only), worst glow 14° off its intended hue (target 15°). One lighting preset, one wall orientation, one capture per view, desktop Studio.

The relational rules (accents against neighbours, near-duplicate walls) were then run on the same rendered colours (`research/render/render_rules.py`): six fail although they pass in the model. Blossom Valley's and Ember Core's accents are 0.08 apart (rule 0.10). Crystal Falls' accent is 0.09 from Blossom Valley's wall (0.10). Jelly Sea's and Star Side's accents are 0.18 apart (0.20). Nebula Nest's accent is 0.13 from Star Side's cap (0.15) and 0.19 from its own wall (0.20). Star Side's and Void Isles' walls have a hue gap of 24° (25). Three of the six involve biomes the panel would swap, so they are left for the next palette pass.

### Lead silhouettes (v3, Measured)

The ten lead landmarks as black block silhouettes drawn from their bible sizes, inside one 128-stud biome's open height (`gen/LeadSilhouettes.luau` v2, `WCP1_lead_silhouettes.jpg`, captured again after the crucible's fall moved up, `WCP1_lead_silhouettes_pre_fallfix.jpg` before that; v1 drew the tree and the tallest sunflower about 6 studs short, `WCP1_lead_silhouettes_v1.jpg`). An orthographic ray grid (1 stud) gives each silhouette's mask; overlap is intersection over union. For the scaled column each mask is first fitted into a box of 32 x 32 cells:

| Most alike pairs | Real size, both on the floor line | Scaled to the same box |
|---|---|---|
| Layer Cake Tower / Star Egg Clutch | 0.58 | 0.61 |
| Great Blossom Tree / Great Crucible | – | 0.55 |
| Layer Cake Tower / Launch Rocket | 0.42 | 0.53 |
| Layer Cake Tower / Kelp Cathedral | 0.43 | 0.45 |
| Launch Rocket / Star Egg Clutch | 0.31 | 0.45 |
| Kelp Cathedral / Star Egg Clutch | 0.38 | 0.40 |
| Great Blossom Tree / Launch Rocket | 0.36 | 0.34 |
| Great Blossom Tree / Glimmer Crown | 0.34 | – |
| Great Blossom Tree / Layer Cake Tower | 0.31 | – |
| Great Crucible / Launch Rocket | – | 0.33 |

Every other pair is outside both top-eight lists (a dash means outside that list). v2 also lands the crucible's lava fall on the crust at +12, as the bible now says, which put the tree and the crucible among the four most alike pairs when scaled: second at this box size (32 x 32 cells, 0.55), third or fourth at other box sizes (0.48 to 0.52, recomputed by the second re-check; the closest pair, cake and egg clutch, stays first at every size). The cake and the egg clutch are both wide at the base and narrow at the top; if Max wants them further apart, the egg clutch is the one to change (for example one big egg tipped on its side). The first drawing of the rocket read as a skyscraper (stepped nose, fins inside the base); it now has a pointed nose and flared fins, and the bible entry says so.

### The ring joint (Measured)

- With square 4-stud tiles, a wall side of 16.85 studs ends in a sliver of a fifth square at every joint.
- With the tile 4.213 studs wide, exactly 4 squares fit each side and the checker runs on across the joint with no gap, no overlap and no flicker (ring 64). **New:** the same at ring 160 (10 squares per side), `WCP1_joint_ring160_v001.jpg`. It works on any ring whose distance from the centre is a multiple of 16; where that gives an odd number of squares (48, 80, 112, 144) every other side must be shifted by one square, which only the overlay can do.
- The overlay was also applied to the flat triangle pieces of a cap (the joint close-ups show their tops): it draws on them the same way.
- Floors and caps are one box and two flat triangles per side, so neighbours share an edge exactly. Cliff faces are one box per side; they overlap only behind the face.

### Low graphics quality (Measured in Studio only)

At Studio's edit quality level 1 the whole biome, up to 224 studs away, and the hub, up to about 400 studs away, were still drawn. Shadows and glow were gone, as expected. A real phone was not tested.

## 4. A square pit (v4, reference image 12)

Max's picture of 2026-11-29 (`art/refs/world/12_world-cutaway-concept_2026-11-29.webp`) shows a **square** pit on a square block of ten strata. The brief asks for a round pit of 24 sides. So a square pit was built and measured beside the round one: the same hub bands (rim 16, stalls 28, ring path 24, plots from 72 studs behind the pit wall), the same stalls, plots and Dig Tower, the same tests. Generators: `Layout.luau` v5 and `SurfaceBlockout.luau` v5 (`PIT_SHAPE = "square"`, sizes in `WorldConfig.Square`), `BiomeBlockout.luau` v3, `View.luau` v2, and `HubTests.luau`, which holds the hub checks as one module so both shapes run the same code. Raw outputs: `research/square_pit_measurements_v001.txt`. **v5:** `View.luau` v3, `HubTests.luau` v2, `Layout.luau` v5b and `research/square_pit_numbers.py` v2; their raw outputs, and the corrections to the v001 file, are in `research/square_pit_measurements_v002.txt`. **v6:** `View.luau` v4 and `HubTests.luau` v2b; raw outputs, and the corrections to the v002 file, in `research/square_pit_measurements_v003.txt`.

### The square layout

- **Pit:** side 112 (28 dig cells) or 128 (32). Side 112 has 97% of the round pit's dig area.
- **Plots:** two per side, their gates 48 studs left and right of the side's middle. With 6 plots the Dig Tower's side has none; 8 plots add its two.
- **Stalls:** the same 12 slots for 6 and 8 plots: two per side, 24 studs left and right of the middle, and one in each corner, turned 45°. The two beside the tower clear its legs by 3 studs (2 at the roof edge).
- **Stairways:** five, 16 studs long: one in the middle of the east, south and west sides and two on the north side, either side of the tower.
- **Masts:** one per plot, at the rim end of its path. No bunting (see "Bunting" below).

### Automatic checks (Measured)

| Check | Square 112, 6 plots | Square 112, 8 plots | Square 128, 6 plots | Round 64, 6 / 8 plots |
|---|---|---|---|---|
| Parts / instances | 623 / 869 | 693 / 949 | 623 / 869 | 1,138 / 1,384 and 1,232 / 1,488 (72 and 96 of them bunting) |
| Parts in the dig volume (the whole square prism, corners included) | 0 | 0 | 0 | 0 / 0 (the cylinder) |
| Unanchored | 0 | 0 | 0 | 0 / 0 |
| `auditWorld` on the whole hub | 0 issues | 0 issues | 0 issues | 0 / 0 |
| Overlaps between any two of: the tower, each stall, each plot, the masts (**v5:** decor included) | none | none | none | none / none |
| Masts within 0.5 studs of a stairway or the lip (**v6:** the check now reaches down to the steps; in brackets the nearest step to a mast, in plan) | none (28.9 studs) | none (15.4) | none (31.4) | none / none (2.0 and 0.75) |
| Plots identical | yes, within 0.002 studs | yes, within 0.001 | yes, within 0.002 | yes |
| `budgetReport(root, "mobile")` warnings | none | none | none | none |
| **v5:** collidable stall parts in a plot path | 0 | 0 | 0 | 0 / 0 |
| **v5:** foot points of the Dig Tower's legs with no ground under them (five per leg) | 0 of 20 | 0 of 20 | 0 of 20 | **3 of 20 / 3 of 20** (the v4-layout hubs; 0 of 20 since v7, below) |
| **v5:** layout faults (`Layout.faults`) | 0 | 0 | 0 | **1 / 1**: a stairway under a tower leg (the v4-layout hubs; 0 since v7, below) |

**v5 and v6: what the checks had not looked at.** Four things, three found by the claim check of v4 and the fourth by the re-check of v5.
- **Decor was invisible to the overlap check.** A spatial query skips parts whose `CanQuery` is off, and the kit switches it off on all decor: roofs, signs, counter tops, the tower's head and ties, masts, flags and bunting. So v4's "none" meant only "no part overlaps a collidable part of another group". `HubTests.overlaps` now makes the hub answer queries for the test and confirms each candidate pair with an exact box test. A decor part put inside a stall's sign on purpose was found (1 hit, 0 after it was removed), and all seven test hubs give 0 with decor included. `auditWorld`'s own overlap pass has the same limit and was not changed.
- **A stairway under the Dig Tower (round hubs; fixed in v7, see "The round hub after the decision").** Until v5 the round hub's six stairways were spread evenly from side 3, and the one on side 23 (345°) lay under the tower's west inner leg. The numbers that follow are those hubs'. At radius 64 the leg's foot hangs over the stairway's two lowest steps, with 7 and 8 studs of air under it, and 3 of its 5 foot points have no ground; at radius 80 it is over the lowest step and 2 points have none; at radius 48 it is over the four lowest steps (5 to 8 studs of air) and all 5 have none. Nothing looked for it: the stairway test covered masts only and `auditWorld` takes the tower as one model. It has been there since v1 (**v6,** Measured: the v1 hubs still stand in the place, and the footing check finds the same stairway under the leg on each: 3 of 20 foot points at radius 64 with 6 and with 8 plots, 5 at radius 48, 1 at radius 80), and it shows on `WCP1_hub_v4_rim.jpg`, where the stair cut ends at the tower's left leg. The square hub's two north stairways clear the legs by 11 studs. Two fixes are possible on the round hub: start the stairways one side earlier, which puts one at the rim end of every plot path with 6 plots and would leave each mast 0.4 studs from a stairway, so the masts would have to move too (Computed in the re-check of v5); or leave that stairway out (five, still inside the brief's 4 to 6; plot 6 is then about 50 studs along the rim from the nearest instead of 17). I left it as it was, reported, because the choice went with decision 1. Max chose the round pit on 2026-11-30, and I took a third cure that keeps six stairways and keeps one 17 studs from every plot path: the three western stairways became the mirror images of the eastern ones.
- **Stalls in plot paths (radius 48 only, not fixed).** At radius 48 the two stalls beside the tower would stand inside its footprint, so the generator leaves the tower's sector without stalls, as it does with 8 plots. Three stalls then share some sectors, and four of them stand in plot paths (Measured on `R48_identity`: 8 collidable parts in four paths, a platform and a post each; 5 layout faults then, 4 since v7: the fifth was the stairway), 1.72 studs deep (Computed). With 8 plots at radius 48 ten stalls would touch paths by 0.19 studs (Computed). Radius 64 and 80 and the square hubs have none. It is left as it is because 48 is not the size chosen (Max chose radius 64 on 2026-11-30) and the cure is a new rule for spreading stalls, which would also move the 8-plot layouts; `Layout.faults` reports it whenever such a hub is built, and `WorldConfig` now says so beside `PIT_RADIUS`.
- **Masts against stairways (v6).** The mast check asked for parts inside a box that kept the mast's own height, from the rim upward, and every stair step lies below the rim. So it could find the lip and never a stairway; its "none" was true and not shown. The box now reaches 40 studs down and an exact box test decides. A mast-sized part stood over a stairway on purpose was found (0 after it was removed), and all seven hubs still give none. The nearest step to a mast, in plan: 0.67 studs at radius 48, 0.75 at radius 64 with 8 plots, 2.0 with 6, 4.0 at radius 80, 15 studs or more on the square hubs.

Up to v6 the generators built the round hub and the round bands as before (since v7 the round hub differs by the stairway rows of the next section): the 6-plot hub against its saved rows, 1,138 parts, 0 differences; the dummy bands, 955 parts, 0 differences. The 8-plot hub's first comparison, against the hub loaded from the saved place file, showed 48 differing rows; the six rows printed were corner wedges whose angle read "-0.00" on one side and "0.00" on the other, and I did not keep the rest. The snapshot now writes a zero without a sign, and a second rebuild the same day matched the first exactly (0 differences).

### The round hub after the decision (v7, Measured)

Max chose the round pit, radius 64. The round hub's stairways are now mirrored about the tower's axis: the sides of `WorldConfig.Surface.stairSides`, east of the axis, and their mirror images west of it (`Layout.luau` v6). A western stairway goes down the other way (`SurfaceBlockout.luau` v6), so each one starts at its end nearer the tower. The sides depend on the plot count:
- **6 plots:** sides 3, 7 and 11 and 21, 17 and 13, at 45°, 105°, 165°, 315°, 255° and 195°. Every plot path ends on the middle of a solid side, with a stairway's top 7.5° along the rim on the side away from the tower (the stairway's middle 15°, about 17 studs).
- **8 plots:** sides 3, 6 and 9 and 21, 18 and 15, at 45°, 90°, 135°, 315°, 270° and 225°. With 8 plots the paths run to the corners of the 24-sided rim, so the stairways take sides that touch no path's corner; every path ends 15° from the end of a stairway.

Until v5 six stairways stood on sides 3, 7, 11, 15, 19 and 23 for both plot counts, the last under the tower's west leg. New test hubs, built with the biome map's rows: `SizeTests.R64_6plots_v6` and `R64_8plots_v7`. The old hubs stay as the record of the earlier measurements. Raw outputs: `research/round_hub_v6_stairs_v001.txt`.

| Check | Round 64, 6 plots, v7 | Round 64, 8 plots, v7 |
|---|---|---|
| Parts / instances | 1,138 / 1,384 (as before) | 1,232 / 1,488 (as before) |
| Rows that differ from the v4-layout hub, part by part | 78: three stairways of 8 steps, and the rim top, rim wall and lip pieces of the six sides involved | 120: five stairways, and the pieces of eight sides |
| Dig volume / unanchored / `auditWorld` / overlaps with decor | 0 / 0 / 0 / none | 0 / 0 / 0 / none |
| Foot points of the tower's legs without ground | **0 of 20** (were 3) | **0 of 20** (were 3) |
| Layout faults | **0** (was 1) | **0** (was 1 by the checks of v5; 5 counting the four paths below) |
| Plot path stripes over a stairway (new check) | 0 (0 on the v4-layout hub) | **0** (4 on the v4-layout hub) |
| Masts within 0.5 studs of a stairway or the lip (nearest step in plan) | none (2.0 studs) | none (11.3; 0.75 on the v4-layout hub) |
| Stall parts in a plot path | 0 | 0 |
| Plots identical / budget warnings | yes, within 0.001 studs / none | yes, within 0.003 / none |
| Biome map, rows of 11 clear from the spawns, head | 10 5 10 10 7 10 (as on the v4 hub) | 4 9 10 9 9 2 7 4 (as on the v4 hub) |
| The same from the camera | 11 9 10 10 10 11 | 4 11 10 10 10 5 11 4 |
| From the rims, head / camera | 3 10 8 8 10 3 / 6 11 9 9 11 6 | 0 10 8 7 7 8 10 0 / 2 10 10 9 9 10 10 2 |

**Plot paths on stairways (8 plots), found by the check of this change.** My first v7 build gave the 8-plot hub the 6-plot stairway sides (`R64_8plots_v6`, still standing). There four plot paths end on a stairway: the paths of plots 4 and 5 at a stairway's top step, those of plots 3 and 6 at its bottom steps, 8 studs down, with a strip of each path's stripe in the air over the steps. It was not new: the v4-layout 8-plot hub has the same for plots 3, 4, 7 and 8, and no check compared plot paths with stairways, so every earlier "no fault" was silent about it. `Layout.faults` now tests each path's line against the stairways, and `HubTests.pathsOnStairs` tests the built stripes against the steps: 4 on `R64_8plots_identity` and on `R64_8plots_v6`, 0 on `R64_8plots_v7` and on every 6-plot and square hub. (The v1 hubs have no stripes, so the built check reads 0 there by absence.)

The square generator is untouched: a fresh build of the side-112 hub equals the one that stands, 623 rows, 0 differences. A stairway list with a western side, a side past the half or side 0 is refused, and so is a plot count without a list.

Walks in play mode. **6 plots:** from the spawn pad to the dig floor by the nearest stairway, 5.08 s from plot 1, by the east stairway on side 3, and 5.08 s from plot 6, by the mirrored west stairway on side 21; back up to the spawn pad 5.13 s and 5.12 s (v3 measured 5.18 s each way on another route to the same kind of stairway). The farthest stall on the shortest route: 15.90 s, as on the v4 hub. **8 plots:** from plot 1's spawn pad by the stairway on side 3, 5.68 s down and 5.73 s back up (its top is 15° from the path, where the 6-plot one is 7.5°); the farthest stall 16.20 s, as on the v4 hub. The nearest sell stand and the path-side-only routes were not walked again: they do not touch the stair band, and nothing outside the stair sides changed. The stairway routes are in `research/round_hub_v6_stair_routes_v001.json`. Captures: `WCP1_round64_v6_plan.jpg` (6 plots from above: three stairways either side of the tower's axis), `WCP1_round64_v6_rim.jpg` (the tower's legs on solid rim, a stairway either side) and `WCP1_round64_v7_8plots_plan.jpg` (8 plots from above).

**Bunting.** The round greybox still carries its bunting across the pit, as brief 6.2 asks and as it was measured: it hides two or three rows of the biome map from the far rims with 6 plots and up to four with 8. Under the default proposed to Max (no bunting over the pit until it has a place that hides no row) it comes off in the real build, which bends brief 6.2; the rows with the bunting taken off are in "The biome map from every plot" below.

### Dig cells, shell pieces and the tile (Computed, `research/square_pit_numbers.py`)

| | Round, 24 sides, radius 64 | Square, side 112 | Square, side 128 |
|---|---|---|---|
| Dig area | 12,942 square studs | 12,544 (97%) | 16,384 (127%) |
| 4-stud dig cells on a layer | 748 whole, and 108 cut by the wall (13% of the 856 cells; a cut cell keeps 9 of its 16 square studs on average). **v5:** v4 said 132 of 880, but 24 of those only touch the wall from outside | 784 whole, none cut | 1,024 whole, none cut |
| Rim length | 404 studs | 448 (111%) | 512 (127%) |
| Wall to wall / corner to corner | 128 / 129 | 112 / 158 | 128 / 181 |
| A wall ring | 24 boxes | 4 boxes | 4 boxes |
| A floor, cap or trim ring | 24 boxes and 48 wedges | 4 boxes and 8 wedges | 4 boxes and 8 wedges |
| The tile | 4.213 studs wide; fits a ring at any multiple of 16 studs, and closes round the ring by itself only on 64, 96, 128 and 160, where the count per side is even (section 3) | 4 studs wide on any wall that stands on the 4-stud grid; 28 squares on a pit wall | the same; 32 squares |

Built (Measured): the square hub has 623 parts against the round hub's 1,066 without its bunting; three dummy bands have 325 parts against 1,333 (the round test stack holds 1,349: the other 16 are a scale dummy that stands in it). Per band the shell is 64 parts against 384, and the tile overlay adds 80 Texture instances against 480. These counts compare shells, not finished biomes: props, landmarks and effects are the same for both shapes. Of the 2,900 instances estimated for a dressed round biome (`WORLD_DESIGN.md` section 8, a Guess), about 860 are shell and tile; on a square pit that part would be about 145, so a dressed square biome would be about 2,200 (Guess). A corner close-up with our tile on the square band (`WCP1_square_corner_tile.jpg`): whole squares on both walls, and the checker carries on round the corner.

### Walk times (Measured in play mode)

Routes are now the shortest ones. `research/square_pit_numbers.py` finds the shortest path round the pit (out to the end of the stair band), the stalls, the tower's legs and the plots, with the walker's centre kept 2 studs from the stalls and the tower's legs and 1 stud from the plot fences and the stair band; the play-mode walker then follows those waypoints (`research/square_pit_routes_v001.json`; **v5:** the corrected script's routes are in `square_pit_routes_v002.json`, and every route walked in v4 is still the script's shortest one except the round hub's nearest sell stand with 6 plots, which was walked again). The round hub was walked again in the same way, so the two shapes are compared like for like. Targets from the brief: farthest station 20 s, nearest sell stand 8 s.

| | Round 64, 6 plots | Round 64, 8 plots | Square 112, 6 plots | Square 112, 8 plots | Square 128, 6 plots |
|---|---|---|---|---|---|
| Farthest stall, from the worst plot | 15.90 s | 16.20 s | **17.57 s** | **17.53 s** | 19.20 s |
| Nearest sell stand, from the worst plot (three sell stands) | 5.90 s (**v5:** by the path side, the shortest way; v4 walked the pit side, 1.5 studs longer, in 6.02 s) | 7.03 s | **4.73 s** | **6.57 s** | 4.72 s |
| The same two, computed for those routes | 16.08 / 6.08 s (**v5;** v4's script said 6.18) | 16.37 / 7.20 s | 17.79 / 4.91 s | 17.79 / 6.69 s | 19.45 / 4.91 s |
| Farthest stall if stalls serve the ring path only (Computed) | 17.17 s (walked: 17.00 s) | 17.49 s | 18.76 s | 18.76 s | 20.11 s |

**v5: the other round sizes, walked the same way** (`SizeTests.R48_identity` and `R80_identity`, 6 plots; walked, with the computed time in brackets):

| | Round 48, 6 plots | Round 80, 6 plots |
|---|---|---|
| Farthest stall, from the worst plot | 13.53 s (13.74) | 18.62 s (18.80) |
| Nearest sell stand, from the worst plot | 7.13 s (7.32) | 6.63 s (6.83) |
| Farthest stall if stalls serve the ring path only | 14.82 s (15.10) | 19.63 s (19.80) |
| With 8 plots, Computed only: farthest / nearest sell / ring path only | 13.67 / 6.45 / 14.94 s | 19.13 / **8.02** / **20.14** s |

With 6 plots every round size meets both targets. At radius 48 the sell stand is farther than at 64 because the emptied tower sector shifts the stalls, so the three sell slots are no longer evenly placed (the best three slots would give 5.35 s, Computed). At radius 80 with 8 plots the nearest sell stand sits on the 8-second line and one-sided stalls would miss the 20-second one, both Computed; that hub was not built. The walks have come out 0.1 to 0.3 s under the computed times throughout: a walk ends within 2.5 studs of its goal (0.16 s), and the walked lengths are 2.3 to 4.7 studs shorter than the planned ones; the rest is not accounted for.

Every hub meets both targets with stalls that serve both sides. The square pit costs 1.3 to 1.7 s on the farthest walk at side 112, because its rim is 11% longer, and 3.3 s at side 128, which leaves 0.8 s to spare; with one-sided stalls side 128 would miss by 0.1 s (Computed). Its sell stands are nearer. Plot gate to pit rim is the same 69 studs in every hub (Computed: 4.31 s; walked at radius 64 in v1: 4.18 s; not walked again). Computed only, for sizes that were not built, with 8 plots: side 96 gives 16.19 s and 6.09 s; side 120 gives 18.61 s and 7.01 s. **v5:** side 96 does not fit as configured. Its plot paths, 48 studs from the middle of a 96-stud side, would end on the pit's corners, and the masts of two neighbouring sides would run into each other (centres 1.4 studs apart, each mast 1.2 thick); `Layout` now refuses it. Its times assume that layout.

**Three corrections to v1 to v3.** The earlier walks followed routes I planned by hand: in to the rim, round the middle of the walkway, and out to the stall. They were real walks, but of longer routes than a player would take (**v5:** with one exception: v3's walk to the nearest sell stand with 6 plots, 5.90 s, already was the straight line).
- v3 gave the round hub's nearest sell stand with 8 plots as 8.37 s, a miss of the 8-second target, and asked for a fourth sell stand. The shortest route cuts across the ring path and the stall band: **7.03 s. Three sell stands are enough.**
- v1 said radius 80 misses the 20-second target even with stalls that serve both sides (20.53 s). On the shortest route, on a hub rebuilt at radius 80 with today's generators (`SizeTests.R80_identity`): **18.62 s.**
- v1 said radius 64 misses the target by 0.07 s with stalls that serve the ring path only (20.07 s). On the shortest route to the path side: **17.00 s** (radius 80: 19.63 s). The pit-side counter saves 1.1 s; it is not needed to meet the target.

**v5: radius 48.** v4 said the shortest route at radius 48 (Computed: 13.43 s) could not be walked because the walker stuck between two stalls that stand closer together there. That was wrong, and the cause was mine: the route script took the round hub's stall angles from a fixed table, and at radius 48 the generator builds another layout (the tower's sector gets no stalls). The planned route ran into a stall the script did not know about. The script now places the stalls by `Layout.luau`'s own rules, and on the real layout the routes were walked without trouble (table above). The 13.43 s is withdrawn.

**First dig on the square hub** (side 112, plot 1): 4.07 s and 62.8 studs from the spawn pad over the lip to standing on the dig floor. The round hub's walk took 4.32 s over 74.8 studs, because it ended 12 studs further into the pit; read both as about 4 s. By the nearest stairway: 5.90 s down and 5.93 s back up to the spawn pad, about 95 studs each way (round hub: 5.18 s, about 84 studs). The nearest stairway is in the middle of the side, 48 studs along the rim from the plot's path.

### The biome map from every plot (Measured)

The test of section 1 (15 points on each sign face; a row is clear when at least 90% of one face is seen within 60° of straight on; every part of the hub is in the rays), now `HubTests.mapSight`. On the round hubs it gives the v3 numbers again, with one exception: the follow camera at the spawns of plots 1 and 8 with 8 plots sees 4 rows where v3 measured 5. Row 6 of the map is 60.0° off-axis from there, on the limit, and this test puts the eye 4.5 studs above the ground where v3 put it 4.5 above the spawn pad's centre, 0.15 studs higher (**v5,** Measured: with the eye raised by 0.15 studs the count is 5 again). Rows of 11 clear, plot by plot:

| Hub | Spawn, head | Spawn, camera | Rim, head | Rim, camera |
|---|---|---|---|---|
| Round 64, 6 plots (bunting across the pit) | 10 5 10 10 7 10 | 11 9 10 10 10 11 | 3 10 8 8 10 3 | 6 11 9 9 11 6 |
| Round 64, 6 plots, bunting taken off | 10 5 11 11 7 10 | 11 9 11 11 10 11 | 3 11 11 11 11 3 | 6 11 11 11 11 6 |
| **Square 112, 6 plots** | 11 8 11 11 8 11 | 11 11 11 11 11 11 | 11 11 11 11 11 11 | 11 11 11 11 11 11 |
| Round 64, 8 plots (bunting across the pit) | 4 9 10 9 9 2 7 4 | 4 11 10 10 10 5 11 4 | 0 10 8 7 7 8 10 0 | 2 10 10 9 9 10 10 2 |
| Round 64, 8 plots, bunting taken off | 4 9 11 11 11 2 7 4 | 4 11 11 11 11 5 11 4 | 0 11 11 11 11 11 11 0 | 2 10 11 11 11 11 10 2 |
| **Square 112, 8 plots** | 2 11 8 11 11 8 11 2 | 7 10 11 11 11 11 10 7 | 6 11 11 11 11 11 11 6 | 9 11 11 11 11 11 11 9 |
| Square 128, 6 plots | 11 7 11 11 7 11 | 11 11 11 11 11 11 | 11 11 11 11 11 11 | 11 11 11 11 11 11 |

What is left on the square hub:
- From head height, the southern plot of the east and of the west side looks over one stall towards the tower (8 of 11 rows; the follow camera sees all 11). Those two slots hold board stalls, the lowest kind; with the event tent there the count was 4.
- With 8 plots, the two plots on the tower's side stand close under it and see its top rows too steeply (2 of 11 from the head and 7 from the camera at the spawn). The round hub has the same weakness at its two plots beside the tower.

**On equal terms.** The first comparison credited the shape with a bunting choice (the v4 council said so), so the round hub was measured again with its bunting taken off: the rows marked so. What is left is the layout. With 6 plots, the round hub's two plots beside the tower still see 3 of 11 rows from their rims (6 from the camera), because they stand close under it; the square hub has no plot on the tower's side, and every rim is clear. That is a property of the layout more than of the shape: a round hub could also keep its plots away from the tower, at the cost of uneven spacing (not tested). With 8 plots both shapes have two plots near the tower that see it steeply: the square's see more from the rim (6 and 9 of 11 against 0 and 2) and from the camera at the spawn (7 against 4), and fewer from head height at the spawn (2 against 4). Stall signs or roofs hide rows from two spawns on each hub (round, the signs: 5 and 7 of 11 from head height; square, the roofs: 8 and 8, after two low stalls were put on those slots, which the round hub could copy).

### Bunting on the square hub (Measured)

The same 6-plot hub was built five times with only the bunting changed (all five builds in this table, the one without bunting included, still had two spare masts on the tower's side; their flags cost the camera one row from the spawns of plots 1 and 6, which is why "none" reads 10 here and 11 in the table above). Rows of 11 clear, plots 1 to 6:

| Bunting | Spawn, head | Spawn, camera | Rim, head | Rim, camera |
|---|---|---|---|---|
| none | 11 8 11 11 8 11 | 10 11 11 11 11 10 | 11 11 11 11 11 11 | 11 11 11 11 11 11 |
| a ring round the pit at 22 studs | 10 8 9 9 8 10 | 10 10 9 9 10 10 | 11 11 11 11 11 11 | 8 9 11 11 9 8 |
| a ring at 13 | 11 8 10 10 8 11 | 10 11 11 11 11 10 | 7 11 11 11 11 7 | 11 9 5 5 9 11 |
| a ring at 10.5 | 11 8 11 11 8 11 | 10 11 11 11 11 10 | 7 10 11 11 10 7 | 11 11 10 10 11 11 |
| across the pit at 22, as on the round hub | 10 8 9 9 8 10 | 10 11 10 10 11 10 | 8 10 7 7 10 8 | 9 11 4 4 11 9 |

Any line between a viewer and the tower costs rows somewhere: across the pit it hides up to 7 of 11 from the south rim. The low ring scored best of the four, but on the capture it hangs its pennants at camera height in front of anyone standing at the rim (`WCP1_square112_rim_ring_bunting.jpg`). So the square hub has plot masts only, and bunting waits for Phase 2, where it can go wherever it crosses no view of the map (`WorldConfig.Square.bunting`).

### What a digger sees (Measured)

Three dummy bands of 128 studs, band 2 measured from the test floor, as in section 2. `View.luau` v2 gives a wide part more sample columns (one per 14 studs), so the square's long walls are sampled as densely as the round pit's widest sides, those of its backdrop ring (1,292 samples against 1,392); the round numbers did not change.

**v5 and v6: both shapes on one scale.** v4's table set numbers side by side that were weighted differently. The round pit's inner rings have narrower sides, so their three sample columns stand closer together, and a share counted in samples gives the backdrop 31% of the round band's weight and 41% of the square's. `View.luau` v3 also weights every sample by the wall area it stands for (the backdrop is then 49% and 50% of the two bands). v5 measured both bands that way on the default grid, whose rows are 8 studs apart, and read a 5-point gap at the bottom centre. The re-check of v5 showed that one sample row made most of that gap: the backdrop's row at -180 lies 0.6 studs above the shadow line of the upper terrace's edge in the round band and 0.8 studs below it in the square band, and the 56 of its 72 samples that are in sight from there carry 6% of the round band's wall area (the whole row 8%; Computed in the re-check). So `View.luau` v4 takes the grid as an argument, and both bands were measured again on a fine grid: rows 0.5 studs apart and columns 1 stud, 200,000 to 230,000 samples a band (a grid twice as coarse agrees within 1 point). Share of the band's wall area in a level view:

| Floor | Place | Round 64, fine grid (**v6**) | Square 112, fine grid (**v6**) | Round, default grid (v5) | Square, default grid (v5) |
|---|---|---|---|---|---|
| Top of the band | pit centre | 25.2% | 26.3% | 22.4% | 23.1% |
| | 8 studs from a wall | 32.8% | 34.6% | 32.6% | 33.8% |
| | 8 studs from a corner | – | 41.0% | – | 40.6% |
| Middle | pit centre | 56.7% | 56.3% | 57.5% | 57.6% |
| | 8 studs from a wall | 57.6% | 58.2% | 58.5% | 59.5% |
| | 8 studs from a corner | – | 59.8% | – | 59.8% |
| Bottom | pit centre | 52.8% | 50.7% | 55.3% | 50.1% |
| | 8 studs from a wall | 41.0% | 41.4% | 39.7% | 40.4% |
| | 8 studs from a corner | – | 33.5% | – | 31.0% |

On the fine grid, in a level view, the two pits show the same share of a band within about 2 points everywhere measured: the square 1 to 2 points more at the top, the same in the middle, 2 points less from the middle of the bottom (4 less if the camera may tilt up: 51.2% against 55.1%), and the same beside a wall (3 less with the camera tilted up). A bottom corner is the weakest place in a square pit: 33.5%, against 41% beside a wall. From the bottom centre 50% of the backdrop is in sight in the round band and 47% in the square one (v5 said 54 and 40, from the coarse rows). So v4's "more of the band at the top and in the middle" and v5's "5 points less at the bottom" are both withdrawn: the first was wholly an artefact of the weighting, and 3 of the second's 5 points an artefact of the rows. What is left is small and goes both ways: the square shows 1 to 2 points more at the top, 2 less from the bottom centre in a level view, and 3 to 4 less at the bottom with the camera tilted up.

Three notes on the view tables. First, read a whole-band share taken by wall area on the default grid to about 4 points: one row or column landing just beside a terrace's shadow line moves it that much (4.1 at most in these runs). The share of one element moved by up to 14, and the sample-counted shares of v1 to v4 are another count altogether, up to 14 points from the wall-area share of the same view (the middle of a 128 band: 43% counted in samples, 57% by wall area). The band-height comparison of section 2 has differences of 26 and 33 points at the bottom centre (5 to 19 elsewhere at the top and bottom), and was measured again on the fine grid there. Second, the tables of v1 to v4 are counted in samples and cut each share to a whole percent instead of rounding it (the format dropped the decimals), so a printed 14% stands for 14.0 to 14.9; v4's sample-counted columns for this comparison are in `versions/CP1_TESTS_v005.md`. Third, a first run with three sample columns per part, whatever its width, gave 63% at the bottom centre; that number is withdrawn. Captures: `WCP1_square_band_H128_bottom.jpg` (from the pit centre at the bottom of the band) and `WCP1_square_band_H128_middle_corner.jpg` (facing a corner from the middle: the corner landmark stands in the middle of the view).

### First sight on the square pit (Measured)

The first-sight test of section 2 again (band height 128, the second terrace profile, things hanging from the ceiling, slabs floating 30 to 44 studs under it, one lead landmark), on a square stack (`BandTests.SQ112_H128_firstSight`), from the pit centre. The round stack of 2026-11-27, measured again by the same code, gave its old numbers.

| Floor at | Hanging | Floating slabs | Lead landmark | Other landmarks | Backdrop | Whole band | Level view |
|---|---|---|---|---|---|---|---|
| top, square (round) | 100% (88%) | 0% (0%) | 18% (18%) | 100% (66%) | 68% (80%) | 25% (22%) | 25% (22%) |
| middle | 88% (100%) | 95% (100%) | 69% (63%) | 100% (100%) | 52% (59%) | 44% (43%) | 44% (43%) |
| bottom | 77% (88%) | 95% (100%) | 100% (100%) | 77% (100%) | 17% (19%) | 61% (64%) | 57% (56%) |

The finding holds on a square pit: what hangs near the ceiling is seen on entering a band, and slabs 30 or more studs under it are not. **v5 and v6:** the table's two right-hand columns are counted in samples on the default grid and cannot be compared between the shapes. On the fine grid, by wall area, the whole band reads 22.8 / 47.3 / 61.1% on the round stack and 24.0 / 47.6 / 58.4% on the square one (top / middle / bottom), and in a level view 22.8 / 47.3 / 57.3% against 24.0 / 47.6 / 56.7%: the same within about 1 point, and 3 points less at the bottom with the camera tilted up. On entering a band 93% of the hanging pieces are in sight on the round stack and 97% on the square one; other landmarks 70% and 86%.

### Two players on a square pit (static mock, Measured)

The mock of section 2 on a square stack (`_Test.TwoPlayerMock_Square`): player A on its own floor at -120, player B on a floor 40 studs higher. The result is the same as on the round pit. Drawn solid, B's floor is a ceiling that hides the whole pit above (`WCP1_square_twoplayer_solid.jpg`); as glass with a lighter edge the pit stays open and B reads as standing on something (`WCP1_square_twoplayer_glass.jpg`). One static frame, as before: it rules out solid floors and does not prove glass.

### A square biome in its own colours (a look test)

The grey band says little about a biome, and the council asked what a digger really sees. `TestScenes.paletteBand` builds biome 1, Blossom Valley, as one square band in the bible's colours with the tile: a landmark stand-in on the middle of each wall, a glowing column in every corner of the two upper cliffs, and the first-sight stand-ins (`BandTests.SQ112_palette_BlossomValley`: 137 parts, nothing in the dig volume). A dig floor in the biome's floor colour and a scale dummy were added by hand for the captures; they are not in the generator. The columns never stand in the pit's own corners, which are dig volume. From a bottom corner, the weakest place by the numbers above, the far corner and its column sit in the middle of the view: `WCP1_square_palette_corner.jpg`, and `WCP1_square_palette_corner_phone.jpg` at phone size. These are stand-ins: no landmark has been designed for a corner yet.

### The world from outside (a look test)

`TestScenes.strata` puts the square hub on a block of ten strata in the bible's colours, each with the tile (drawn large, 32-stud squares, so it reads from far away), a cap line, a name plate on every side and a few accent and glow blocks: `WCP1_strata_look_full.jpg` and `WCP1_strata_look_top.jpg`, from the angle of reference image 12. Each stratum is one solid block as wide as the hub, so this shows the outside only; the real biome galleries are narrower and face the pit. Two differences from the picture come from the brief's own sizes. Our block is 552 studs wide and 1,296 deep at the 128-stud biome height recommended here (1,936 at the brief's 192), a tower where the picture shows a cube. And in the picture the hub fills the top, where ours leaves wide grass round it: the plots' two expansion steps and the boundary make the top five times as wide as the pit. The Atmosphere was thinned for the captures and set back.

`WCP1_compare_reference12_and_build.jpg` puts the picture, our block and a tighter one side by side. The tighter one (`_Test.StrataLook_TightTop`, `WCP1_strata_look_tight_top.jpg`) has no expansion steps behind the plots and a park edge of 8 studs instead of 28: its top is 416 studs wide (456 with the expansion steps alone removed) and the pit 27% of it, against 20%, and the hub fills the top much as in the picture. The caption inside the side-by-side picture says only "without expansion steps"; the park edge is cut too. The brief asks for the expansion steps, so this is a question for Max, not a change. One more difference: in the picture the pit's walls seem to close in as they go down; ours are straight, because the dig volume is a prism of whole cells.

### Where the square hub bends the brief

- **The pit is a square, not a 24-sided ring** (brief sections 4 and 5). That is the question this section answers.
- **Stalls:** the brief asks for 12 identical slots, two between each pair of plot paths. The square hub has 12 identical slots, two between the two plot paths of each side and one in each corner, turned 45°. With 6 plots the tower's side has no plot paths, so four slots stand in a row there.
- **No bunting across the pit** (brief 6.2 asks for a few lines), for the measured reason above. No diving boards either, as on the round hub.
- **Timing:** the brief asks for the walk targets to be measured with `character_navigation`. They were timed by the play-mode walker script, as since v1, where the tool agreed with the script within 0.04 s on one route. The tool was not run on the square hub, and gate to rim was not walked again on it.
- **Stairways:** five, inside the brief's 4 to 6, but the nearest one is 48 studs along the rim from a plot's path (16 on the tower's side, where two stairways flank the tower); on the round hub with 6 plots a stairway stands about 17 studs from every plot's path. First dig by the stairway: 5.90 s against 5.18 s.
- **Swapping stations (v5):** the brief wants any station to fit any slot. Slots 4 and 9 should keep low stalls: with the event tent on slot 9, plot 5 saw 4 of the map's 11 rows from head height; with a board stall it sees 8.
- **Sell stands (v5):** the brief spreads them evenly. They stand on slots 3, 6 and 10, the best three by walk time for 6 and 8 plots together, at bearings 74°, 164° and 286°: gaps of 90°, 121° and 149°.
- **Captures:** v5 listed two gaps here (no gate or rim view at side 128; the only high overview was of the dropped ring-bunting build). Both were closed in **v6**: `WCP1_square128_gate.jpg`, `WCP1_square128_rim.jpg` and `WCP1_square112_overview.jpg`.

### Not tested on the square pit

- The partly dug test, the scaled-landmark test and the low-quality capture were not repeated; they stand as measured on round bands. A plug with a 12- or 40-stud hole should hide the walls whatever the pit's shape (Guess).
- Nobody has played in a square pit: whether its corners feel awkward to dig in is not known.
- One square hub of each kind was walked, once, with one player.
- Side 120 is computed only. Side 96 does not fit as configured (see "Walk times").

## 5. Automatic checks (Measured)

| Check | Result |
|---|---|
| Parts inside the dig cylinder: 3 hubs, the 8-plot hub, both v2 hubs | 0 in all |
| Parts inside the dig cylinder: 3 band stacks, the first-sight stack | 0 in all |
| Unanchored parts | 0 in every test |
| **New:** all plots identical (parts, sizes and places relative to each plot's pivot; colour and label aside) | Yes: 6 plots within 0.004 studs, 8 plots within 0.006 |
| **New:** the worldbuilding toolkit's `auditWorld` (floating, buried, overlapping, pivots) on plots, stalls and the Dig Tower | 0 issues, after setting each model's pivot to its bottom centre (the first run flagged 18 pivots left at the world origin) |
| **New:** the toolkit's `budgetReport(root, "mobile")` on hub v2 | 1,269 instances, 0 lights, 0 unanchored, no warnings (the first run flagged the rim lip's 36 small triangle pieces as colliding decor; they are now marked as deliberate collision) |
| Colour chain (`palette_check.py` v3: soft tile 0.15, glow rules on the measured Neon render) | 0 problems |
| **v3:** colours on rendered pixels, all ten biomes, close and wide views (`research/render/`) | The rules measured on pixels (step, floor, ore, cap, glow hue, glows alike, magenta): 0 failures after the changes; before them 11 on step, floor, ore and cap, and on the Neon glows eight collapsed, six of them over the 15° target, one pair alike. Margins 0.008 to 0.09. The relational rules on rendered colours: 6 failures (they pass in the model). One lighting preset, one wall orientation, desktop Studio, caps in the wide view only |
| **v3:** hub v4b (6 and 8 plots): dig cylinder, unanchored, whole-hub `auditWorld`, overlaps between groups, masts against stairs, plots identical, `budgetReport` | 0 / 0 / 0 issues / none / none / yes / no warnings |
| **v3:** walk times with both-side stalls (play mode), on hand-planned routes | 6 plots: farthest 17.35 s, nearest sell 5.90 s. 8 plots (v4b layout): farthest 17.65 s, nearest sell 8.37 s against 8 |
| **v4:** the same on the shortest routes, round and square hubs (play mode) | Round 64: 15.90 s and 5.90 s (6 plots; the sell stand walked again in **v5** by the path side, v4's pit-side walk took 6.02 s), 16.20 s and 7.03 s (8 plots). Round 80: 18.62 s and (**v5**) 6.63 s. Round 48 (**v5**): 13.53 s and 7.13 s. Square 112: 17.57 s and 4.73 s (6), 17.53 s and 6.57 s (8). Square 128: 19.20 s and 4.72 s. Every hub meets both targets with three sell stands |
| **v4:** the three square hubs: dig volume, unanchored, whole-hub `auditWorld`, overlaps between groups, masts against stairways, plots identical, `budgetReport` | 0 / 0 / 0 issues / none / none / yes / no warnings |
| **v5:** all seven test hubs through the reworked checks: overlaps with decor included, stall parts in plot paths, the tower's footing, `Layout.faults` | Overlaps: none on any hub. Square 112 (6 and 8 plots) and 128: 0 / 0 of 20 / 0. Round 64 (6 and 8 plots): 0 / **3 of 20** / **1** (the stairway on side 23 under a tower leg). Round 80: 0 / **2 of 20** / **1**. Round 48: **8** stall parts in four plot paths / **5 of 20** / **5** |
| **v6:** masts against stairways with a check that can see the steps, all seven hubs; the tower's footing on the four v1 hubs | Masts: none within 0.5 studs on any hub (nearest step in plan 0.67 to 31.4 studs). v1 hubs: the same stairway under the tower leg on each (**3**, **3**, **5** and **1** of 20 foot points at radius 64 with 6 and 8 plots, 48 and 80) |
| **v7:** the round hub with mirrored stairways, 6 and 8 plots: every check and the map rows; five walks on the 6-plot hub and three on the 8-plot hub | Tower foot points without ground 0 of 20, layout faults 0, masts clear, no plot path over a stairway, map rows as on the v4 hubs. 6 plots: stairways 5.08 s down and 5.12 to 5.13 s up on both sides, farthest stall 15.90 s. 8 plots: stairway 5.68 s down and 5.73 s up, farthest stall 16.20 s |
| **v6:** the view comparison and the band heights on a fine grid, by wall area | Round 64 against square 112: within about 2 points at every place measured in a level view; with the camera tilted up the square shows 3 to 4 points less at the bottom. Heights at the bottom centre: 52.8% (128), 21.2% (192), 14.4% (256) |
| Fixed camera shots | `art/world/shots.json` (new) |

## 6. Things that went wrong, and what was done

- A scale dummy stood on the first timed route and blocked it for 30 s. Dummies are removed on the client before timing.
- The first screenshot of each new area was dark and had no sign text. The camera is parked at each view for a second first.
- Two captures sent at once: one timed out. Captures go one at a time.
- With 8 plots the first station spread put a stall under the Dig Tower. Fixed in `Layout.luau`.
- **New:** after one play test, Studio's edit viewport stopped drawing (0 frames a second) and screenshots timed out. Starting and stopping a play test again brought it back.
- **New:** the world place's Studio window had been closed between sessions; it was reopened from its file.
- **New:** the first biome-idea panel stalled when its curator hit its output limit while rewriting 40 ideas in full. It was rerun so the curator returns names only.

### v3

- The world place's Studio window was minimized by something outside this session, and a minimized window draws nothing, so captures came back blank or timed out. Restoring it without taking focus fixed it; this time a play start and stop did not (earlier in the session it had).
- The first rendered check used the colour model's response from a 13° grazing view, which matches nothing a player sees; the close view (16 back, 9 up) replaced it.
- Crystal Chandelier, Square Pops, Broken Stair and Mood Jelly were still too close to existing things in the second name check; renamed (see the bible's name note).
- The claim check found three things the tests had missed: with 8 plots two stalls stood inside the tower's legs (the audits ran group by group); the map rays ignored decor such as signs, roofs, masts and bunting; and the masts stood on the side of their paths that put plot 3's own mast in its view of the map. All three are fixed or measured above.

### v4

- The first square hub was built at a spot where the two-player mock already stood. The two grounds flickered through each other and the pit looked like a rounded square. It was rebuilt at a free spot; the bounds of every test scene are now listed before a new one is placed.
- The view test sampled each part on three columns whatever its width, too few for a 112-stud wall. `View.luau` v2 samples by width.
- My first stairway route for the first-dig walk ran straight through a stall, and the walker stuck on it. The route was redrawn round the stall.
- A batch of four long walks ran past the tool's time limit and its result was lost; walks now go two at a time. The shortest route at radius 48 failed (above).
- Two test hubs built 56,000 and 60,000 studs from the origin: at 56,000 the plots matched only within 0.012 studs, over the 0.01 tolerance, because positions that far out are stored in steps of 0.004. Tests that compare positions belong nearer the origin.
- The square hub's bunting was first chosen by the map-row count alone. The capture showed its pennants at camera height at the rim.
- The phone simulator's device list no longer gives a `Resolution`; the device is now chosen by name. After the simulator ran, Studio turned a camera of type Fixed by about 55° after my script ended, and one capture was framed wrong; captures now use type Scriptable.
- A name plate's text was not drawn from 2,400 studs away: a SurfaceGui is not drawn beyond its `MaxDistance` (1,000 studs by default), and scaled text stops growing at 100 pixels.
- The independent re-check of the v3 fixes (two verifiers) found 31 of 32 items closed and a few slips, fixed here: a pair missing from the silhouette table, "two or three rows" that is up to four with 8 plots, and the box size of the scaled silhouette overlaps, which had not been stated.

### v5 (what the claim check of v4 found: three verifiers, 63 findings)

- The route script compared the two sides of a stall unequally: the pit side won when it was up to 1.5 studs longer. One printed number was wrong (the round hub's nearest sell stand with 6 plots: 6.18 s, really 6.08 s), and the route walked for it was not the shortest. Walked again: 5.90 s.
- The script took the round hub's stall angles from a fixed table. At radius 48 the generator builds another layout, so that route ran into a stall, and I blamed the stalls' spacing. The script now uses the generator's rules, and radius 48 was walked.
- The cell count took 24 cells that only touch the round wall from outside as cut: 132 of 880, really 108 of 856.
- The view test's whole-band shares were weighted differently in the two shapes, and I read the difference as the square pit showing more. On one scale it shows the same, and less at the bottom centre (v6: 2 points less on a fine grid, not the 5 that v5's coarse rows gave).
- The overlap check could not see decor, and I reported "none" without that limit.
- Nothing compared stalls with plot paths or the tower's legs with the stairways. A stairway has been under a tower leg on every round hub since v1; it is on a v3 capture, and I did not see it.
- The view tables cut percentages to whole numbers instead of rounding them (a `%d` format on a fraction).
- The square band's prop count hung on a rounding error (a 128-stud wall measured 127.99999999999999 studs); the rule is now written so that it does not. `Config.Square.side` was read by nothing; `Config.square()` now takes its side from it. A square config with the wrong side count, a side that is not whole cells, or plot paths past the corners is refused.
- Smaller slips in the text: "three most alike" for a pair that is fourth at some box sizes; "within 3%" for 3.08%; "2 studs from each" obstacle where plots and the stair band have 1; "every size" for walks that covered two sizes; a part count that included a scale dummy; a dig floor credited to a generator that does not build it.
- After the last play test of v5 Studio's screenshot tool timed out four times, although the window was in front and scripts ran. Three captures were not taken: a high overview of the square hub without bunting, and gate and rim views at side 128.

### v6 (what the re-check of v5 found: three verifiers, 30 findings)

- My correction of the view comparison was itself too exact. On rows 8 studs apart one row of samples, a little above a shadow line in one band and a little below it in the other, made most of the "5 points less" I reported for the square pit, and I printed it to one decimal without saying how coarse the grid was. On a fine grid the gap is 2 points in a level view (4 with the camera tilted up), and in a level view the two shapes are within about 2 points everywhere.
- The check of masts against stairways could not see a stairway: its box stopped at the rim and the steps lie below it. It was the same kind of blind spot as the overlap check's, and I had not looked for it when I fixed that one. The first claim check had confirmed this check as working.
- `View.from` still printed with the format that cuts decimals, although v5 listed that as a fault. The overlap check told pairs apart by name, so two posts of one stall would have counted once.
- Leftovers of v4's findings in places I had not searched: the owner's note still gave 6.02 s as the shortest walk and "416 wide" without the park edge; decision 1's table still said the tile fits "four fixed rings"; the estimate of 25,736 blocks a biome had no label in two places.
- Labels and wording: 1.72 studs marked Measured when only the 8 parts were (the depth is Computed); "1.4 studs apart" for masts whose centres are 1.4 apart and which would overlap; "two lowest steps" said of all three radii; "since v1" stated without a measurement (now measured on the v1 hubs); a cause given for the walks being quicker than computed that explains only part of it.
- Radius 48's stalls in plot paths were reported without a reason for leaving them, and the config still offered 48 without a word. Both are now said.
- The screenshot tool worked again the next day; the three missing captures were taken.

**The final check of v6** (two verifiers, 1,700 claims checked, 14 findings, no wrong number) asked for more care in the wording, and it is applied above. "The same within about 2 points" holds for a level camera only; tilted up, the square shows 3 to 4 points less at the bottom. The old sample-counted shares are another count, not a rougher reading of the new ones. The default grid is good to about 4 points for a whole band and worse for one element. "The same in the middle" for the three heights was true of the first table only. And the mast check counted mast-and-step pairs; it now counts masts (run again: the planted mast counts once, every hub gives none).

### v7

- My first comparison of the new hub with the old one built the new one without the biome map's ten rows, and showed 33 and 111 differing rows where 0 and 78 were right. The fresh builds were made again with the rows.
- The check of the stairway change (two verifiers, 19 findings) found that with 8 plots four plot paths ended on a stairway. I had given the 8-plot hub the 6-plot stairway sides without looking at where its paths end, and no check compared paths with stairways; the old layout had the same fault for other plots, unseen since v2. The 8-plot hub now has its own sides, two checks look for it, and it was built and walked again.
- The same check corrected my wording: "17 studs from every plot path" is true of 6 plots; a taller biome map does not help the two plots beside the tower (it is steeper from there); the world's outside was only ever built on the square hub, so its widths were the square's; and the list for the dig mechanic lacked the rule for cells the round wall cuts.

## 7. Screenshots

All in `art/world/screens/cp1/` (115 files); the main ones:

| File | Shows |
|---|---|
| `WCP1_square112_gate.jpg`, `WCP1_square112_rim.jpg` | **v4:** the square hub (side 112, 6 plots) from plot 4's spawn and from the rim in front of its path |
| `WCP1_square112_gate_phone.jpg`, `WCP1_square112_rim_phone.jpg` | **v4:** the same at phone size; all 11 map rows read from the rim |
| `WCP1_square112_plan.jpg`, `WCP1_square112_thumbnail.jpg` | **v4:** the square hub from straight above (north up) and from the thumbnail angle |
| `WCP1_round64_v6_plan.jpg`, `WCP1_round64_v6_rim.jpg` | **v7:** the round hub after Max chose the round pit, radius 64, with the stairways I mirrored about the tower's axis (6 plots): from straight above, and from the rim in front of plot 4's path |
| `WCP1_round64_v7_8plots_plan.jpg` | **v7:** the same with 8 plots and their own stairway sides, from straight above |
| `WCP1_square112_overview.jpg` | **v6:** the square hub as it stands (side 112, 6 plots, no bunting) from high in the south-east |
| `WCP1_square128_gate.jpg`, `WCP1_square128_rim.jpg` | **v6:** the square hub at side 128 from plot 4's spawn and from the rim in front of its path |
| `WCP1_square112_gate_ring_bunting.jpg`, `WCP1_square112_rim_ring_bunting.jpg`, `WCP1_square112_overview_ring_bunting.jpg`, `WCP1_square112_plan_across_bunting.jpg` | **v4:** the bunting variants that were dropped: the low ring (a pennant in front of the tower at the rim) and the first build with bunting across the pit and four stairways |
| `WCP1_square_band_H128_bottom.jpg`, `WCP1_square_band_H128_middle_corner.jpg` | **v4:** a square band of 128 studs from the dig floor |
| `WCP1_square_corner_tile.jpg` | **v4:** our tile at a corner of the square pit |
| `WCP1_strata_look_full.jpg`, `WCP1_strata_look_top.jpg` | **v4:** the world from outside as a layered block, at the angle of reference image 12 |
| `WCP1_strata_look_tight_top.jpg`, `WCP1_compare_reference12_and_build.jpg` | **v4:** the same with a tighter top (no expansion steps and a park edge of 8 studs instead of 28); Max's picture, our block and the tighter one side by side |
| `WCP1_round64_thumbnail.jpg`, `WCP1_compare_round_square_thumbnail.jpg`, `WCP1_compare_round_square_rim.jpg` | **v4:** the round hub from the thumbnail angle; round and square side by side from that angle and at the rim |
| `WCP1_square_palette_corner.jpg`, `WCP1_square_palette_corner_phone.jpg` | **v4:** a square band in Blossom Valley's colours from a bottom corner |
| `WCP1_square_twoplayer_glass.jpg`, `WCP1_square_twoplayer_solid.jpg` | **v4:** the two-player mock on a square pit |
| `WCP1_hub_v4_gate.jpg`, `WCP1_hub_v4_rim.jpg` | **v3:** hub v4 from a plot gate and from the rim (desktop) |
| `WCP1_hub_v4_rim_mast_on_path_before.jpg` | **v3:** the v4 rim view captured before the masts moved off the path line (saved later) |
| `WCP1_hub_v4_gate_phone.jpg`, `WCP1_hub_v4_rim_phone.jpg` | **v3:** the same at phone size; map names unreadable from the gate, readable from the rim |
| `WCP1_hub_v3_tower_before.jpg` | **v3:** the v3 tower map with letters hidden by the legs and the Ember Core row hidden by a tie |
| `WCP1_twoplayer_solid.jpg`, `WCP1_twoplayer_faint085.jpg`, `WCP1_twoplayer_glass.jpg` | **v3:** the two-player mock |
| `WCP1_lead_silhouettes.jpg`, `WCP1_lead_silhouettes_pre_fallfix.jpg`, `WCP1_lead_silhouettes_v1.jpg` | **v3:** the ten lead silhouettes (v2 with the crucible's fall on the crust; the same before that fix; v1 had two drawn short) |
| `WCP1_palette_walls_left_v3.jpg`, `WCP1_palette_walls_right_v3.jpg` | **v3:** the palettes before the rendered check |
| `WCP1_palette_walls_left_v4.jpg`, `WCP1_palette_walls_right_v4.jpg` | **v3:** the palettes after it |
| `WCP1_palette_near_<biome>_v001.jpg` / `_v002.jpg` / `_v003.jpg` | **v3:** close views of each biome before, after the first fix, and (Blossom Valley, Wafer Cliffs, Jelly Sea, Star Side, Nebula Nest) after the quick review's fixes |
| `WCP1_neon_calibration.jpg` | **v3:** the Neon chart: every glow and ore at four scales |
| `WCP1_plan_R64_6plots_top_v001.jpg`, `WCP1_plan_R64_8plots_top_v001.jpg` | The v1 hub from straight above, north up |
| `WCP1_size_R64_overview_v001.jpg` | The v1 greybox hub from the south-east |
| `WCP1_size_R48_gate`, `R64_gate`, `R80_gate` | The player's view at a plot gate (v1) |
| `WCP1_size_R48_rim`, `R64_rim`, `R80_rim` | The player's view at the rim (v1) |
| `WCP1_identity_gate_v001.jpg`, `WCP1_identity_rim_v001.jpg` | **New:** hub v2 from a gate and from the rim |
| `WCP1_phone_identity_gate_v001.jpg` | **New:** hub v2 from a gate at phone size |
| `WCP1_band_H128_middle`, `H192_middle`, `H256_middle` | Level camera at the middle of a band |
| `WCP1_band_H128_bottom`, `H192_bottom`, `H256_bottom` | Level camera at the bottom of a band |
| `WCP1_band_H256_bottom_raised_v001.jpg` | The same with the camera tilted up 35° |
| `WCP1_band_H192_top_v001.jpg` | Level camera just after entering a band |
| `WCP1_firstsight_H128_top_v001.jpg`, `WCP1_phone_firstsight_top_v001.jpg` | **New:** the first-sight stand-ins at the top of a band |
| `WCP1_phone_balcony_bottom_v001.jpg` | **New:** the balcony profile from the bottom of a band, phone size |
| `WCP1_partly_dug_hole12_up_v001.jpg`, `WCP1_partly_dug_hole40_raised_v001.jpg` | **New:** the partly dug test |
| `WCP1_swatch_texture_overlay_v001.jpg`, `WCP1_swatch_parts_only_v001.jpg`, `WCP1_swatch_material_probe_standin_v001.jpg` | The three pattern options |
| `WCP1_swatch_dark_biomes_v001.jpg`, `WCP1_swatch_dark_biomes_close_v001.jpg` | **New:** the strong tile and the glow motifs on dark walls |
| `WCP1_palette_walls_left_v001.jpg`, `WCP1_palette_walls_right_v001.jpg` | **New:** all ten palettes on real walls |
| `WCP1_joint_fitted_v001.jpg`, `WCP1_joint_unfitted_v001.jpg`, `WCP1_joint_ring160_v001.jpg` | Ring joints, 14 studs away |
| `WCP1_phone_R64_gate_v001.jpg`, `WCP1_phone_band_H128_bottom_v001.jpg` | v1 views at phone size |
| `WCP1_quality1_R64_gate_v001.jpg`, `WCP1_quality1_band_H128_bottom_v001.jpg` | Studio's lowest graphics quality |
