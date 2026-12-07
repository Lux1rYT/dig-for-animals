# Biome 6, Ember Core: build spec v002

- **Date:** 2026-12-05. Replaces v001 (`b06_ember_core_spec_v001.md`, kept as it was).
- **Answers:** the critique `b06_ember_core_spec_critique_v001.md` (table in section 26), brief v3 in
  `research/phase3/impl/CP3B_BRIEF.md` (the tilted stop camera, `landSide` 5, `intoStuds` 20, the seven lessons), and
  Max's floor-edge rule of 2026-12-05 (section 1.5).
- **Designed for:** the game's stop pose with both trials on (tilt 15, side 5, `intoStuds` 20), the council's capture
  stops +100, +93, +60 and +17, and two fallbacks: side 0 and `intoStuds` 10 (sections 1.3 and 12.4).
- **Files at the build:** `gen/Biome06.luau` and `gen/ConfigB06.luau` (all numbers in the config; the 200,000-character
  module limit), snippets `research/phase3/impl/b06_*.luau` for anything outside those two files.
- **Numbers:** everything marked "calculated" comes from the scripts in the session scratch folder `b06v2\` (`cam.py`,
  `arcs.py`, `pieces.py`, `final.py`, `fall.py`, `colours.py`). They copy `DropShots.stopPose` and `fallPose` and the
  b04 critic's light model. Nothing in this spec is measured in Studio yet.
- Status line for the code: `-- Status: reviewed, not run (2026-12-05): CP3b.`

---

## 0. Decisions on one screen

1. **The cross-section sits on the level lines**, as biome 5's does: floor I at +0.4 (the cinder floor), floor II at
   +42.667 (the lava ring), floor III at +85.333 (the spire field). Three walls: the black wall on ring 96 (level
   III), the foundry wall on ring 128 (level II), the backdrop on ring 160 with the Ember Line (level I). The game's dirt
   always runs into a wall: FloorEdges gives "B06: L1 clear; L2 clear; L3 clear" in both scans (calculated, 1.5).
2. **The lead is the Great Crucible at 180, in three sections, one per level.** High (level I): a level iron crucible
   30 across, rim +108 to +112 with eight merlons to +116, hung under the ceiling. Middle (level II): two spouts pour
   two lava falls at 165 and 195 into the lava ring, and the crucible's lit belly hangs over the frame. Low (level III):
   the Lavafall Dam on the black wall at 180, three glowing sluices pouring down to the floor.
3. **With the side trial the lead shows beside the animal.** The animal hides about 194-213 degrees; the 180 column
   is at screen x 0.29 to 0.43, left of it, at every level. If Max undoes the side trial (patch 172-188), the twin
   pours and the dam's towers stand either side of the animal (12.4).
4. **Level I's focal point is in the +100 band, and something stays in +110 to +117.** The crucible's rim, merlons and
   hot belly fill +101 to +116 at 180. If `intoStuds` goes back to 10, the rim and merlons, the cage lantern and the
   spire tips are still in the 10-stud slot.
5. **Each level has its own light and value.** III: white-hot light on the darkest wall. II: orange light on a lifted
   ash-rock wall. I: ember red under grey smoke, dark spires against the bright Ember Line. Eleven PointLights,
   shadows off, plus the landing's.
6. **The cut rule everywhere** (3.2): every dressing part CanQuery off; inside the dirt's reach at stop heights every
   slice is 6 or more across, a ball, wall-mounted, or listed CutOK. Fine detail lives in three bands no stop ever
   cuts: +32.667 to +43.667, +75.333 to +86.333, +110 to +120. Hung pieces end at +101 or higher and are chunky below
   +110.5.
7. **Heroes:** the Lavafall Dam (now the lead's low section), the Obsidian Crown (218, on the lava ring, levels II and
   III, right of the animal), the Ember Bridge (147-161, over the lava ring at +76, level II, left). Level I's flanks:
   the Spare Ladle (228, hung) and a cage lantern (152, hung).
8. **Palette:** own accent and glow only. Wall #5E4648 (the bible's v003 wall), cap #7A5446, accent #FF4A1F (Neon
   renders #FF3300, measured), glow #FF5A0A (Neon renders #FF6D00, measured). One extra Neon colour: cream
   (255, 236, 210), near-white, which the CP1 fit renders white (calculated). Big lava areas are plain colour.
9. **Shape language:** angular and stepped. The only round things are hot: ember balls and lava bubbles.
10. **Builder:** biome 5's BiomeBuild features cover the shell (`terraces`, `cliffColors`, `capTop`, `capLip`,
    `capLipColor`, `backdrop.bands`, `Biome.light`, `Biome.groups`, `onWall`, `alcove`). No new BiomeBuild feature is
    needed (22.3).
11. **Retired from v001:** the compass pieces (Lantern Spire, Twin Stacks, Ember Stone) and the compass rule (brief
    v3), the crucible's 12-degree tilt, the hoist rigs at 160 and 200, the ChainBay hooks.
12. **Budget** about 2,000 parts and 2,500 instances (calculated, 20), 11 lights, 30 emitters, streaming Atomic only
    for the lead and the two heroes.

---

## 1. The band, the levels and the views (calculated)

### 1.1 Numbers

| | band | world y | depth under the rim |
|---|---|---|---|
| band top | +128 | -656 | 648 |
| ceiling (the crust's bottom) | +120 | -664 | 656 |
| line I/II | +85.333 | -698.667 | 690.667 |
| line II/III | +42.667 | -741.333 | 733.333 |
| band bottom (bottom cap's top with `BuiltBiomes = 6`) | 0 | -784 | 776 |

### 1.2 Stops and the dirt

With `intoStuds` 20 (Max's trial) a stop without a head start falls in **level I +100 to +92, level II +65.3 to +52.3,
level III +22.7 to +9.7**. A head start goes down to 1 over the level's bottom line: +86.333, +43.667, +1. With
`intoStuds` 10 (the fallback) the shallowest stops are +110, +75.333 and +32.667.

This spec designs and checks the **wide ranges**, which hold both: level I +86.333 to +110, level II +43.667 to
+75.333, level III +1 to +32.667. No stop ever falls in +32.667 to +43.667, +75.333 to +86.333 or +110 to +120.

The game's ground (GroundFill): 120 level rays at h + 0.6 from ring 63, stopping at the first part that answers queries
and is 6 or more across. Every dressing part here has CanQuery off, so the dirt reaches the shell:
- level III: **ring 96** (the black wall);
- level II: **ring 128** (the foundry wall);
- level I: **ring 160** (the backdrop).

### 1.3 The stop camera and the HUD

The game's pose (`DropShots.stopPose`, tilt 15, side 5): for a 4-stud animal the camera is 1.99 over the dirt, 12.4
north of the animal, then 5 studs east, looking at the animal's middle. Its yaw is 21.9 degrees west of south.

| animal, side | camera (x, over dirt, z) | arc seen at ring 112 | HUD's right fifth from | animal hides | animal's top |
|---|---|---|---|---|---|
| 4, side 5 | (5, 2.0, -15.6) | 145-260 | 244 | **194-213** | 10.1 degrees, row 0.37 |
| 10, side 5 | (5, 1.5, -26.9) | 130-255 | 238 | 181-208 | 15.8 degrees, row 0.30 |
| 4, side 0 (fallback) | (0, 2.0, -15.6) | 123-237 | 222 | 171-189 | 10.7 degrees, row 0.37 |
| 10, side 0 | (0, 1.5, -26.9) | 118-242 | 225 | 167-193 | 15.5 degrees, row 0.30 |

All calculated for a 16:9 frame. The phone (844 x 390) sees wider: at ring 112 the arc is 139-266 with side 5. Its
luck card (x 0.69 to 0.93, rows 0.02 to 0.28) starts at about 237 degrees and covers only what is 17 or more degrees
above the horizon. Its title (x 0.35 to 0.65, rows 0.01 to 0.14) covers the top middle above about 27 degrees. The
desktop's top 12% (above 28 degrees) and right fifth are HUD.

So the plan: **left of the animal 145-194** (the lead at 171-189 and the Ember Bridge), **right of it 213-244** (the
Crown, the Spare Ladle), nothing that matters beyond 244, nothing on the right above 17 degrees beyond 237.

**The slot per stop** (4-stud animal, side 5; rows from the top; calculated):

| stop | ceiling's front edge (ring 64) | top of the reach wall | dirt's far edge | the band's share of the frame |
|---|---|---|---|---|
| +110 (fallback) | 0.430 | 0.468 | 0.509 | 8% |
| **+100** | 0.341 | 0.428 | 0.509 | **17%** |
| **+93** | 0.279 | 0.400 | 0.509 | **23%** |
| +86.3 | 0.219 | 0.373 | 0.509 | 29% |
| +65.3 / **+60** / +43.7 | above the frame | 0.41 / 0.39 / 0.31 | 0.511 | 48 / **51** / 51% |
| +22.7 / **+17** / +1 | above the frame | 0.39 / 0.35 / 0.25 | 0.513 | 51% |

With a 10-stud animal everything moves down by about 0.10 (the camera is lower against the animal) and the band's share
is 15% at +100, 20% at +93, 44% at +60, 61% at +17.

### 1.4 The fall and the pass

The fall camera is 10 over the shovel, on the axis inside the crust, easing to 14 north by camera +94, looking at 4
under the shovel and 4.2 south: 37.6 degrees down at full offset. Field of view 70. The frame's top edge is 2.6
degrees under the horizon, so the camera never sees anything higher than about 5 studs under itself at the south wall.

Time in the band (the b05 rule, 3.0 s x the share crossed, at least 1.2 s; calculated): level I stops 1.2 s; level II
1.5 s (+65.3) to 2.0 s (+43.7); level III 2.5 s (+22.7) to 3.0 s (+1). A pass takes 0.5 to 0.8 s. What reads is in
section 11.

### 1.5 The floor edge (Max, 2026-12-05): how Ember Core meets FloorEdges

The rule: at every stop the dirt runs into a wall with no low curb. A curb appears where a terrace top is 0.3 to 8
studs above the dirt. `gen/FloorEdges.luau` scans every stud of each level's stop range with GroundFill's rays, in the
normal set and the wide set (`intoStuds` 10). The gate: **"B06: L1 clear; L2 clear; L3 clear"** in both.

How Ember Core meets it (calculated, to be confirmed by the scan):
1. **Every floor is on a level line.** Floor I +0.4, floor II +42.667, floor III +85.333, exactly as biome 5 (whose
   deck is also +0.4, to keep clear of the bottom cap; its top is 0.6 under the lowest stop, +1). Each floor is under
   the dirt of its own level (lowest stops +1, +43.667, +86.333) and at least 10 above the highest stop of the level
   below (+32.667, +75.333). No floor is ever 0.3 to 8 above the dirt.
2. **Every dressing part has CanQuery off** (the hard rule), so GroundFill and the scan pass through the dam, the crown,
   the lava panels, the spires and the kit. The only parts the rays can meet are the shell's (cliffs, caps, trim,
   backdrop) and the landing's.
3. **The lava ring's panels** sit on floor II from +42.667 to +43.067, under the deepest level II stop (+43.667) and
   CanQuery off.
4. **The landing** (BiomeBuild's, deck +102 to +104 at north) is the same piece biome 5 has, and biome 5 scans clear.
   If the wide scan flags it at +101.4 to +103.4 in Ember Core, that is a shared fix (open question 4).

---

## 2. The cross-section on the level lines

### 2.1 The profile

| piece | ring | from | to | what it is |
|---|---|---|---|---|
| floor I, the cinder floor | 64-96 | cap -3.6 | **+0.4** | calm cap top, vents, slag heaps, pools at the dam's foot |
| wall III, the black wall | 96 | +0.4 | +38.667, cap to **+42.667** | palette wall #5E4648 with our tile, stepped cracks, the dam |
| floor II, the lava ring | 96-128 | | **+42.667** | lava panels 97.5 to 127 over the calm cap, 0.4 proud |
| wall II, the foundry wall | 128 | +42.667 | +81.333, cap to **+85.333** | lifted ash rock (132, 112, 108), valve and vent bays |
| floor III, the spire field | 128-160 | | **+85.333** | dark spires to +112 to +118 |
| wall I, the backdrop | 160 | +85.333 | +120 | four bands, the Ember Line at +106 to +114 |
| ceiling | | | +120 | palette wall colour, tiled; fissures, plates, stalactites |
| trim (under the crust) | 64 | +120 | +128 | ash, wall, back3 stripes; hidden in every drop |

`terraces = { { floor = 0.4, inner = 64, outer = 96 }, { floor = 128 / 3, inner = 96, outer = 128 }, { floor = 256 / 3,
inner = 128, outer = 160 } }`. BiomeBuild builds each terrace's cliff on its inner ring, so terrace 2's cliff is the
black wall and terrace 3's is the foundry wall (`cliffColors = { [3] = "ashRock" }`).

### 2.2 The cap at ring 64 (noted, not fixed here)

Biome 5's deck cap is 4 thick under its +0.4 floor, so it reaches 3.6 studs into Ember Core's band (+124.4 to +128.4)
and its pit face shares a plane with Ember Core's trim at ring 64. Ember Core's floor I cap does the same to Upside
Outback (biome 7). Both are inside the client's crust in every drop, so only Studio shows them. Open question 1.

### 2.3 How the bible's cross-section should change (text for the world session)

Replace Ember Core's cross-section with: "Floor I (+0, the cinder floor) from the pit edge to ring 96. The black wall on
ring 96 up to the lava ring (+42.667). The lava ring from ring 96 to 128. The foundry wall on ring 128 up to the spire
field (+85.333). The spire field from ring 128 to 160, its spires reaching to 2 to 8 studs under the ceiling. The
backdrop on ring 160: smoke-red bands with a bright Ember Line from +106 to +114. The Great Crucible hangs at 180 with
its rim about 8 under the ceiling; its two spouts pour two falls into the lava ring; under it the Lavafall Dam lets
the lava ring down the black wall through three sluices."

---

## 3. Shape language, the cut rule and the contrast with both neighbours

### 3.1 Against both neighbours

- **Above, Sudsy Springs:** pale mint, round, soft, violet accent, white foam. Ember Core is its opposite: dark, angular,
  stepped, hot orange. The crust between them is the game's; Sudsy's warm drain hint leads into it.
- **Below, Upside Outback:** sunny sandstone, hanging land, clouds, daylight. The bible keeps chains, bowls and pouring
  from its ceiling because Ember Core's crucible hangs just above.
- **Ember Core's own rules:** every shape is a box or a stepped stack of boxes (octagons are two squares, one turned 45
  degrees). Nothing round except hot things: ember balls and lava bubbles. Rock is dark; lava and light carry the
  colour (the bible's "no red-on-red").

### 3.2 The cut rule (the game's dirt at a stop)

The dirt at a stop hides everything below it out to the reach wall and cuts every piece standing there. The cut shows
as the piece's slice on the dirt. The rule (prop research rule 19, brief v3 lesson 5, biome 5's 3.2):

1. **Every dressing part has CanQuery off.** The dirt then reaches the shell and FloorEdges stays clear.
2. **Inside the reach at stop heights** (III: ring under 96, +1 to +32.667; II: ring under 128, +43.667 to +75.333;
   I: ring under 160, +86.333 to +110), every part's horizontal slice is 6 or more across (the smaller of its two
   horizontal sizes), or the part is a Ball, or it is wall-mounted (its far side within 3 of the cliff that bounds that
   level), or it has `CutOK`.
3. **Three bands are never cut:** +32.667 to +43.667, +75.333 to +86.333 and +110 to +120. Thin detail (gates, wheels,
   parapets, rails, tips, cages) goes there. They are also "just above the dirt" for the stops of the level below,
   which is lesson 4.
4. **Standing pieces** are 6 or more across from their floor up to the top stop of the level that cuts them: floor I
   pieces to +32.667, floor II pieces to +75.333, floor III pieces to +110. Above that they may thin to a tip.
5. **Hung pieces** (the Floating folder) end at `hangFloor` +101 or higher (1 over the highest stop with `intoStuds`
   20). Between +101 and +110.5 only bodies 6 or more across, or balls. Chains, cages and thin rods only above +110.5,
   so the fallback stop +110 cuts nothing thin.
6. **CutOK** only for face strips (0.4 proud or less) on a body 6 or more across that the dirt cuts at the same height:
   the falls' cream cores, the dam's sluice sheets, the crown's sheen facets, the cracks on spires. They read as a line
   on the body, not a leg. The generator's `strip()` sets the attribute; nothing else may.
7. `B6.cutRisks(root, cfg)` (22.2) lists every breach. Acceptance: 0.

### 3.3 Rules for the builder

1. Sizes and positions on the 2-stud grid, measured from the floor a piece stands on (the floors at +42.667 and
   +85.333 are off the world grid by a third; that is fine). Exceptions are listed where they occur.
2. Every feature is 1 stud or more; rivets are 1 x 1 x 1.
3. Transparency 0 or 1 only. Materials SmoothPlastic and Neon; Slate only where our tile is not used.
4. Every colour in `B06.colors` with a comment, or the palette. No near-black part colour (luminance under 0.07)
   except the palette wall. The cream Neon is the only colour off the palette's Neon chart.
5. Anchored, CanCollide, CanTouch, CanQuery and CastShadow off on all dressing.
6. Nothing inside radius 64 below the surface. Nothing in the notch at north.

---

## 4. The places and the angle plan

Angles from the axis, 0 north, clockwise. Seen arc with side 5: 145-244; the animal hides 194-213.

| angle | ring | level | piece | why there |
|---|---|---|---|---|
| 152 | 124 | I | cage lantern (hung, +111 to +117) | lit point at the left of the level I band, x 0.07-0.11 |
| 147-161 | 112 | II | **Ember Bridge** (deck +76 to +80) | level II's left hero, x 0.04-0.20, in front of the foundry wall |
| 150 | 96 | III | BasaltOrgan group | the black wall's left, beside the dam |
| 158 | 95 | III | crack lamp (light 10) | lights the black wall left of the dam |
| 165 | 102 | I-III | **east fall** (from the pour head, +104, into the lava) | the lead's left mass; side-0 twin |
| 169-191 | 89-96 | III | **Lavafall Dam** (the lead, low) | under the crucible; three sluices |
| 180 | 98 | I-II | **Great Crucible** (the lead, high and middle) | lead.angle 180 (brief); left of the animal |
| 195 | 102 | I-III | **west fall** | behind the 4-stud animal low down, above it from about 10 degrees; side-0 twin |
| 194-213 | | | the animal | nothing here is a focal point only |
| 218 | 114 | II-III | **Obsidian Crown** | right hero, x 0.57-0.63; clear of the card and the right fifth |
| 222 | 96 | III | VentBay, crack lamp (light 11) | the black wall's right |
| 228 | 118 | I | **Spare Ladle** (hung, +102 to +110) | level I's right, x 0.64-0.69 |
| 236 | 128 | II | ValveBay | the foundry wall's right, under the card's edge only above 17 degrees |
| 140-250 | 132-156 | I | spires, densest | dark tips in the level I band |
| all round | | | seam fields, spills, groups, alcoves | the fall view and Studio |

The north half is seen only at the edges of the fall frame and from the elevator. It gets seam fields, groups,
alcoves and spires at a lower density (8).

---

## 5. Colours

### 5.1 Palette (BiomePalette[6], unchanged)

| key | colour | Oklab L (flat) | use |
|---|---|---|---|
| cliff | (94, 70, 72) #5E4648 | 0.421 | the black wall, spires, ceiling, bridge piers |
| cap | (122, 84, 70) #7A5446 | 0.483 | calm cap tops (`capTop = "cap"`) |
| accent | (255, 74, 31), Neon part (255, 74, 31) renders #FF3300 (measured) | 0.646 rendered | ore: crack blocks, ember balls at level I |
| glow | (255, 90, 10), Neon renders #FF6D00 (measured) | 0.705 rendered | falls, cracks, spills, mouths |
| second | (70, 52, 53) | 0.346 | the dig squares only (not on parts) |
| back1-5 | #3A1512, #6E2414, #A8401A, #D9641E, #F29A3A | 0.25 to 0.76 | backdrop: back3, back4, back5 only (back1 and back2 are near-black) |

### 5.2 The model and its bias

Values below use the b04 critic's model under this spec's preset (section 18): a vertical face is lit by Ambient
(234, 224, 218), a top by Ambient + 0.3 x ColorShift_Top, a bottom by Ambient + 0.3 x ColorShift_Bottom; linear light,
exposure 0, before the grade. The model reads the wall at 0.386, as the critic measured from Crystal Falls' bias.
**Expect the screen about 0.03 lower.** The grade (Contrast 0.05) moves the darks less than 0.01.

### 5.3 Secondary colours (`B06.colors`, each with a comment in the config)

Re-based against the #5E4648 wall (critique 2): every colour steps at least 0.08 in L from what it stands against, or
is a light or a Neon.

| key | colour | lit vertical L | stands against | step |
|---|---|---|---|---|
| ashRock (wall II) | (132, 112, 108) | 0.515 | the black wall below it | +0.13 |
| ash (cap lips, plates, smoke caps) | (206, 192, 182) | 0.747 | black wall 0.386, ash rock 0.515 | +0.36, +0.23 |
| iron (crucible body, gates, pour heads) | (120, 106, 106) | 0.492 (bottom 0.520) | back4 0.591, ceiling 0.410 (bottom) | -0.10, +0.11 |
| ironLight (rim band, merlons, rivets) | (156, 138, 132) | 0.593 | back3 0.473, ceiling | +0.12 |
| hot (belly band, splash steps) | (232, 120, 52) | 0.639 | iron 0.492 | +0.15 |
| lava (plain lava panels) | (238, 110, 40) | 0.660 (top) | cap, cliff | +0.2 |
| damStone | (156, 118, 100) | 0.549 | black wall 0.386 | +0.16 |
| obsidian (crown) | (90, 80, 98) | 0.409 | ash rock 0.515 behind it | -0.11 |
| sheen (crown facets) | (176, 168, 182) | 0.678 | obsidian | +0.27 |
| bridgeStone (deck, parapets) | (176, 150, 134) | 0.634 | ash rock 0.515 | +0.12 |
| slag (column tops, heaps) | (132, 104, 96) | 0.497 | black wall 0.386 | +0.11 |
| emberRock (cooled drapes) | (150, 84, 62) | 0.478 | black wall, ash rock | +0.09, -0.04 (on wall II the drape carries a crack) |
| smoke (particles only) | (120, 108, 112) | | | |
| plateText | (255, 188, 120) | | | the name plates (under the crust) |

v001's ceiling, trimDark, trimMid, capShade, rock, rockLight, crucibleIron, ironDark, recess, copper, farSpire and
smoke1-5 are dropped: they sat within 0.025 of the wall (critique 2) or belonged to retired pieces.

### 5.4 The value ladder per level (calculated, expect about 0.03 lower)

| level | the wall it shows | the brightest plain colour | the Neon | the light (13) |
|---|---|---|---|---|
| III | black wall 0.386 (darkest) | damStone 0.549, lava 0.66 | cream cores (white) in three sluices and two falls, glow cracks | brightest: 1.5 to 1.8, yellow-white |
| II | ash rock 0.515 (+0.13) | bridgeStone 0.634, hot belly 0.639 | the falls' glow, vent slots | middle: 1.3 to 1.4, orange |
| I | backdrop bands 0.473 / 0.591 / 0.701 behind spires at 0.386 | the Ember Line 0.701 | red ember balls, lantern | lowest: 0.9 to 1.2, ember red |

So the walls step up in value from III to II, and level I turns the ladder over: a bright far band behind the darkest
silhouettes. Each level's frame has its own look even in a grey phone thumbnail.

### 5.5 Neon (only these glow)

| Neon | part colour | renders | status | where |
|---|---|---|---|---|
| glowNeon | palette glowPart (255, 90, 10) | #FF6D00 | measured (CP1) | falls' bodies, cracks, spills, mouths, vent slots |
| oreNeon | palette orePart (255, 74, 31) | #FF3300 | measured (CP1) | crack blocks (the ore), ember balls on stalactites and spires |
| cream | (255, 236, 210) | white | calculated (fit: every channel over 133 clips to 255) | the falls' 2-wide cores, sluice cores, molten top, lantern bulb, small hot spots |

- Cream answers critique 14 and lesson 6: near-white Neon, so no hue shift to pink, and the clip makes it insensitive
  to small changes. Its Oklab chroma is 0 rendered (pink needs C 0.08 or more at hue 330-25).
- v001's lavaHot, lavaDim, crackNeon and windowNeon are dropped. The lava ring and the pools are plain `lava` with
  glowNeon veins (no big Neon area to bloom).
- `GlowExempt` on the lead's, the dam's and the crown's Neon (critique 18).
- First capture: one cream swatch beside a glowNeon swatch, to measure the render.

---

## 6. The lead: the Great Crucible in three sections

`lead.angle` 180. A Model `GreatCrucible` (Atomic) with three sets, `Section` attribute "high", "mid", "low".

### 6.1 High: the crucible (level I's focal point)

Centre (0, z 98), ring 98. Level (v001's 12-degree tilt is dropped: two spouts pour both ways, and a level rim keeps
the merlon crown even in the band).

| part | heights | size | colour |
|---|---|---|---|
| foot | +94 to +96 | octagon 12 | iron |
| lower belly | +96 to +100 | octagon 22 | iron |
| belly | +100 to +108 | octagon 28 | iron |
| hot band round the belly | +103 to +105 | 0.4 proud | hot (CutOK strips) |
| belly cracks, 8 | +101 to +107 | 1.2 wide, stepped, 0.4 proud | glowNeon (CutOK strips) |
| rim band | +108 to +112 | octagon 30 | ironLight, 16 rivets 1 x 1 x 1 at +110.5 to +111.5 |
| molten top | +111.2 to +111.6 | octagon 24, sunk 0.4 | cream Neon |
| merlons, 8 | +112 to +116 | 4 wide, 2 deep, one per side | ironLight |
| lugs, 4 (E, W, N, S) | +110 to +114 | 4 x 4 x 4 | iron |
| chains, 4 | +114 to +120 | links 2 long, 1.2 thick, 3 per chain | iron |
| ceiling plates, 4 | +119 to +120 | 6 x 1 x 6 | iron |

- Chain length (critique 9): the generator computes it from the lug's top to the plate and asserts the last link meets
  the plate within 0.1. No eyes. Lugs sit on the rim band, never below it.
- The cut: the bowl is 12 to 30 across at every height, so the dirt at +94 to +110 cuts it cleanly (the slice is an
  iron octagon). Nothing thin below +110.5.
- **What it does in the frame** (side 5, 4-stud, desktop, calculated): at +100 the rim and merlons are at x 0.29-0.43,
  rows 0.39-0.45, the belly from the dirt to row 0.45; at +93 the whole crucible from its foot, rows 0.33-0.51; at
  +86.3 rows 0.28-0.46. The merlons stand against back3 and the ceiling; the body against back4 and back5.

### 6.2 Middle: spouts, pour heads and the twin falls (levels II and I)

- **Spouts:** two troughs from the rim's east and west faces (x 15) out to x 29, 6 wide (z 97 to 103), +108 to +112,
  iron, a glowNeon strip in the trough (seen from above only).
- **Pour heads:** at x 23 to 29, z 97 to 103, +104 to +113, iron. On the north face a mouth: glowNeon 4 x 5 with a
  cream core 2 x 3 at +107 to +110. A chain from each head's top to the ceiling (+113 to +120). A light in each head
  (lights 1 and 2).
- **Falls:** at x 23 to 29, z 97 to 103 (ring 103.3 at the middle), from +104 down to the lava at +42.667. Body glowNeon
  6 wide, 6 deep (6 across through every cut); a cream core 2 wide on the north face (CutOK); four crust bands round
  it (cliff, 6.4 x 1 x 6.4, at +56, +68, +80, +92) so the fall reads as flowing, not a bar.
- **Splash at each foot:** six blocks 6 across round the foot (lava and hot, +42.667 to +45), four ember balls, one
  ember emitter.
- **Clearances (calculated):** the falls' front (z 97) is 4 behind the dam towers' back (z 92.9) and 5 behind the black
  wall's cap edge (ring 95). Nothing overlaps (critique 8).
- **Seen:** the east fall at x 0.24 from the dirt up at every level II and III stop (rows 0.22-0.52 at +60). The west
  fall at x 0.45, behind the 4-stud animal low down and above it from row 0.37 (it is the twin outside the patch,
  lesson 1). At +60 the crucible's belly fills rows 0.13-0.27 at x 0.29-0.42: **level II's focal point**, lit from
  below by light 6.

### 6.3 Low: the Lavafall Dam (level III's focal point; the bible's hero)

The dam holds the lava ring back on the black wall under the crucible. Three blocks on three flat sides: the middle on
the side at 180 (24 wide), the wings on the sides at 165 and 195 (10 wide each, against the corner; `onWall` with
`along`). Total 40 wide (x -20 to +20). damStone. "Proud" is measured from ring 95, the front of the black wall's cap
overhang, so the dam never overlaps the shell; it is wall-mounted below +38.667 and 6 across above.

| part | heights | proud of the wall |
|---|---|---|
| footing | +0.4 to +16 | 8 |
| body and crest | +16 to +46 | 6 (the crest is 3.3 over floor II: it holds the lava) |
| towers, 2 (critique 16: low) | +46 to +54 | 8 x 6, at x 16 to 24 |
| gates, 3 (x -17, 0, +17) | +33 to +42 | iron frames 8 wide, in the never-cut band |
| mouths | +34 to +40 | glowNeon 4 x 4, cream core 2 x 3 |
| valve wheels, 2 (critique 20) | +36 to +42 | on the wing gates, 6 across, ironLight spokes |
| sluice sheets, 3 | +0.4 to +33 | glowNeon 6 wide on each step's face, cream core 2 (CutOK) |
| splash pools on floor I | +0.4 to +1 | three stepped pools, lava and glowNeon (fall view only) |

- **Seen** (side 5, 4-stud): at +22.7 the sluices at x 0.31-0.41, rows 0.38-0.49; at +17 rows 0.34-0.49 (+20 to +40);
  at +1 the whole dam, rows 0.17-0.52. The towers at rows 0.22-0.35 frame the falls rising behind them.
- **The light:** light 9 at (0, +28, z 84) in front of the middle sluice lights the dam and the black wall round it.

---

## 7. The heroes

### 7.1 Obsidian Crown (218, ring 114; levels II and III, right of the animal)

A ring of black glass spikes round a lava pool in the lava ring.

- **Island:** stepped obsidian octagon 28 across, +42.667 to +46.
- **Pool:** plain lava octagon 16 across, +46 to +46.4, a glowNeon vein ring, a 2 x 2 cream hot spot. Light 7 at +48.
- **Spikes (critique 3):** seven, 51.4 degrees apart, on a radius of 10, leaning out 10 degrees. Each a stepped stack:
  base 6 x 6 from +46 to +76 (6 across through all of level II's stops), tip 4 x 4 to +78 to +80, point 2 x 2 to +80
  to +82 (heights vary by seed within those). The bases do not touch (3 apart at the base).
- **Colour:** obsidian (90, 80, 98), 0.11 darker than the ash-rock wall behind it. On each spike's face to the pit a
  sheen facet 2 wide (sheen, 0.2 proud, CutOK), so a phone reads glass, not rock.
- **Seen:** at +60 x 0.58-0.64, the tips over the dirt at rows 0.40-0.50; at +17 the whole crown above the black
  wall's lip, rows 0.13-0.34. On the phone (x 0.56-0.60) it is clear of the title and the card at every stop; at 220 it
  would touch the title's end, so 218 is the limit.

### 7.2 Ember Bridge (147-161, ring 112; level II, left)

A broken stone bridge over the lava ring, in front of the foundry wall.

- **Piers:** two, at 147 and 161: cliff colour (dark against ash rock), 10 x 10 from +42.667 to +50, 8 x 8 to +76.
- **Deck:** bridgeStone, 8 wide, 4 thick, +76 to +80, along the chord between the piers (27.3) with 4 over each end.
  The middle 6 broken out with stepped jagged ends.
- **Parapets:** bridgeStone, 1 wide, 2 tall (+80 to +82), in the never-cut band.
- **Broken ends:** three ember balls (oreNeon) hanging under each end, +72 to +75 (balls).
- **Light 8** under the deck at +72: the underside and the piers glow (bottoms take ColorShift_Bottom too).
- **Seen:** at +60 x 0.04-0.20, rows 0.34-0.47; at +43.7 the whole bridge to the lava, rows 0.20-0.50. At level III it
  is at the frame's top (the top band from +17 up).
- The bridge no longer sags (critique 19): stone, level, on piers. No chains from the ceiling (they would cross level
  I's cut range thin).

### 7.3 Level I's flanks (hung, the Floating folder)

- **Spare Ladle** (228, ring 118): a smaller crucible, octagon 10, +102 to +110, rim band ironLight +108 to +110, a
  pour lip toward 210 with one ember ball, two lugs at +110.5 to +112 and chains from them up to the ceiling. Light 4 inside at
  +108. Seen at +100 x 0.64-0.69, rows 0.45-0.50; at +60 rows 0.21-0.27.
- **Cage lantern** (152, ring 124): +111 to +117, a stepped iron cap and floor, eight bars (1 x 1), a cream bulb 2 x 2 x
  2, a chain to the ceiling. Light 5. Seen at +100 x 0.07-0.11, rows 0.39-0.43, and whole at the +110 fallback.

---

## 8. The walls in three sections, alcoves and animal spots

### 8.1 Wall III, the black wall (ring 96, level III)

- **Shell:** palette wall #5E4648 with our tile (`strongTile`), cap +38.667 to +42.667, ash lip 2 wide.
- **Stepped cracks:** glowNeon, 1.2 wide, 0.4 proud, in steps of 2 to 4, rising from the floor to the lip.
- **Seam fields (critique 4)** on every side that has no group, dam or alcove (about 14 of 24 sides): one stepped crack, one
  cooled drape (emberRock, 4 to 6 wide, 10 to 16 tall, 1 proud, stepped bottom edge), two ember studs (balls 1.5).
  Seeded, 2 to 6 off the side's middle.
- **Spills over the lip (critique 4):** six short lava spills from the cap lip down the face, glowNeon 3 wide with a
  cream core 1 wide, 8 to 20 long: 63.6, 136.6, 156.6, 228.6, 266.6, 318.6.
- **Groups:** BasaltOrgan at 150 and 255 (columns 4, 6 and 8 wide, 16 to 36 tall, slag tops, odd count: one tall,
  two middle, four small; critique 19 widths on the grid), VentBay at 222 (a 10 x 8 iron grille with four glowNeon
  slots at +24 to +32 and light 11 behind it), CrackLamp at 158 (a crack block on the wall with light 10).
- **Detail band** for level III's stops (+9.7 to +22.7): crack heads, column tops and the vent grille sit at +20 to +42;
  the gates and wheels of the dam in the never-cut band.

### 8.2 Wall II, the foundry wall (ring 128, level II)

- **Shell:** ash rock (132, 112, 108) with our tile (`cliffColors[3]`), cap +81.333 to +85.333, ash lip.
- **Iron straps:** two rows of riveted iron straps round the seen arc (140 to 250) at +58 and +78, 1.2 tall, 0.6 proud.
- **ValveBay (critique 20: replaces ChainBay; no hooks):** at 140 and 236. Two vertical pipes 4 wide from +44 to +82,
  a valve wheel 8 across at +76 to +84 (never-cut band), a gauge (a 4 x 4 iron plate with a 1-wide needle), a
  riveted plate.
- **VentBay:** at 172 and 250, grilles 8 x 8 at +62 to +70 with glowNeon slots (wall-mounted).
- **Seam fields** on every other side (as 8.1, the drape in emberRock with its crack in glowNeon).
- **Wall group at 345** (critique 4): a ValveBay, for the fall view's north edge and Studio.
- **Detail band** for level II's stops (+52.3 to +65.3): the vent grilles, straps and valve wheels at +58 to +84.

### 8.3 Wall I, the backdrop and the spire field (ring 160 and 128-160, level I)

- **Bands** (top first, `backdrop.bands`): back3 6 (+114 to +120, tiled), **back5 8 (+106 to +114, the Ember Line)**,
  back4 8 (+98 to +106), back3 the rest (+85.333 to +98, tiled).
- **Spires** on floor III: 26 in all, 14 in 140-250 (rings 132 to 156, seeded, at least 6 apart). Cliff colour. Each a
  stepped stack 10 x 10, 8 x 8, 6 x 6 from +85.333 to +110 (6 across through the whole cut range), then a tip 4 x 4
  and a point 2 x 2 ending at +112 to +118. A third of them carry an oreNeon ember ball (1.5) on the point.
- **Smoke stacks:** four (150, 190, 232, 300) on floor III, 6 x 6 to +104 with an ash cap, a smoke emitter each.
- **What it does:** the spires' points stand against the Ember Line in every level I frame (rows 0.43-0.48 at +100,
  0.39-0.45 at +93). Dark jagged tips on the brightest band: the core's read.

### 8.4 Alcoves (8) and animal spots (11)

Alcoves (`Biome.alcove`), each with a crack block (the ore look) on a slag plinth: wall III at 70, 120, 290 and 330;
wall II at 60, 115, 260 and 300. They fill bare sides in the fall view's edges.

| spot | where | floor | why there |
|---|---|---|---|
| CinderEast | 140, ring 80 | +0.4 | on cinder between vents |
| CinderWest | 225, ring 80 | +0.4 | right of the dam, clear of spills (228.6 is on the wall above) |
| CinderNorth | 300, ring 80 | +0.4 | |
| CrownRim | 218, ring 128 side of the island | +46 | on the island's rim, off the pool |
| LavaIsle | 250, ring 112 | +46 | a basalt island |
| BridgeDeck | 150, ring 112 | +80 | on the deck, off the broken gap (critique 12) |
| SpireEast | 165, ring 144 | +85.333 | between spires |
| SpireWest | 240, ring 144 | +85.333 | |
| SpireNorth | 20, ring 144 | +85.333 | |
| AlcoveIII | 120, wall III alcove | its floor | |
| AlcoveII | 260, wall II alcove | its floor | |

None is on a fall, spill, sluice or pool. All face the pit.

---

## 9. Flow

1. **The crucible's twin falls** (165 and 195): +104 to the lava ring, the lead's spine through all three levels.
2. **The lava ring:** 24 plain lava panels (`Kit.ringSolid`, as v001) from ring 97.5 to 127 at +42.667 to +43.067, with
   glowNeon veins (2 wide, stepped, 0.2 proud), 30 crust plates (cliff colour, 4 to 8 across, 0.4 proud), small cream
   hot spots (2 x 2) near the falls' feet, lava bubbles (balls 1.5 to 3).
3. **The dam's three sluices** down the black wall to three pools on floor I.
4. **Six spills** over the black wall's lip (8.1).
5. The flow reads in one sentence: "The crucible pours into the lava ring, and the dam lets it down the black wall."

---

## 10. The ceiling, floating and hanging

- **Ceiling:** palette wall colour with our tile (`ceilingTile`), so it is the darkest plane and the crucible's iron
  steps 0.11 over it from below (5.3).
- **Fissures (critique 17):** six stepped glowNeon fissures across the seen arc's ceiling (1.2 wide, 0.4 proud), each
  with ash crust plates (6 x 0.6 x 4) along both edges and three ember drips (oreNeon balls 1.5 at +117 to +119).
- **The crucible's ceiling glow:** light 3 over the molten top lights the ceiling round 180; at +100 that patch is at
  rows 0.36-0.40 above the merlons.
- **Stalactite clusters:** ten (six in the seen arc: 145, 172, 205, 222, 240, 252; four elsewhere). Each three stepped
  blocks 10 x 10, 8 x 8, 6 x 6 from +120 down to +106 to +110, an oreNeon ember ball 3 across on the tip, lowest point
  +103 or higher. Every slice under +110.5 is 6 or more, or the ball.
- **Hung rock chunks (critique 6):** five, 8 to 12 across, +104 to +112, cliff colour, a glowNeon plate under each (6 x
  0.4 x 6). They read as "rock with glowing undersides within 20 of the ceiling" (the bible).
- **Heavy chains:** four (140, 200, 248, 300), from the ceiling down to +111, each ending in a 6 x 4 x 6 iron
  counterweight (no hooks).
- `hangFloor = 101`. Everything in Floating ends at +101 or higher; `cutRisks` checks it and the +110.5 rule.

---

## 11. The fall view and the pass: what reads at 0.5 to 3 s

From 10 above the shovel, 14 north, 37.6 degrees down (calculated, `fall.py`, desktop rows from the top):

1. **"Lava pouring into a lava ring" in a glance.** From camera +104 to +80 (shovel +94 to +70; part of a level III
   stop's 2.5 to 3.0 s, and most of a pass) the two falls are the two brightest lines straight ahead, at x
   0.39-0.40 and 0.60-0.61, rows 0.08-0.33, either side of the frame's middle. They pour into the lava ring, a bright
   orange arc across x 0.27-0.73 (rows 0.17-0.37).
2. **The dam between the falls.** Its crest with three glowing gates at x 0.43-0.57 (row 0.25 at camera +80, 0.34 at
   +94), the sluice sheets on its face below it, the black wall's ash lip as a pale ring (rows 0.25-0.38).
3. **The crown** at the right, x 0.73-0.85, rows 0.11-0.31 at camera +94: black spikes on the orange ring. Its right
   third is under the desktop's right fifth.
4. **The top edge:** the spire field's ash lip and the dark spire tips against the Ember Line, under the title.
5. **Colour:** dark mauve-brown walls (about half the frame outside the dirt and the HUD), orange and white-hot light
   (a quarter), the ash lips as pale rings.

**What does not read:** the crucible itself is never in a fall frame (it is above the top edge from camera +112 down,
and the camera is on or near the axis above that). In a level I stop's fall the camera never reaches full offset and
the frame is the crust and the dirt; in a level II stop's fall the falls' upper parts show at x 0.40/0.60 from camera
+104 to +80. The game draws those; the world cannot change them.

**The pass** (no dirt): the same frames as a level III fall, plus floor I under the black wall from camera +64 down:
the three sluice pools, the vents' sparks, the slag heaps.

---

## 12. The stop frames (calculated)

Desktop 16:9, side 5, 4-stud animal unless named. x is the screen column, rows from the top. "Behind" means behind the
animal stand-in. Each level: shallowest, middle, deepest stop with `intoStuds` 20, then notes.

### 12.1 Level I (+100, +93, +86.3; dirt to ring 160; animal x 0.45-0.56, top row 0.37)

| stop | left | centre-left: the focal point | right |
|---|---|---|---|
| **+100** | lantern 152 (x 0.07-0.11, rows 0.39-0.43); pour head E (0.23-0.26, 0.42-0.49) | **crucible rim and merlons** (0.29-0.43, 0.39-0.45), belly from the dirt (0.45-0.51); ceiling glow (0.36-0.40) | Spare Ladle (0.64-0.69, 0.45-0.50); spires and the Ember Line across (0.08-0.86, 0.43-0.48) |
| **+93** | lantern (0.33-0.38); pour head E (0.36-0.43) | **whole crucible** from its foot (rows 0.33-0.51) | ladle (0.41-0.46); Ember Line (0.39-0.45) |
| +86.3 | lantern (0.28-0.34); pour head E (0.31-0.38), fall E from the dirt (0.41-0.50) | crucible (0.28-0.46); pour head W above the animal (0.45-0.47) | ladle (0.37-0.42) |

- **Focal point:** the crucible's rim at 180, +111: elevation 5.2 degrees at +100, 9.1 at +93, 12.8 at +86.3, x 0.36.
  The patch is 194-213, so it is outside the patch at every stop.
- **10-stud animal** (x 0.44-0.59, top row 0.30): the crucible's east half shows (x 0.38-0.43), pour head E
  (0.33-0.35), lantern (0.22-0.25), ladle (0.70-0.75).
- **Phone:** crucible 0.33-0.43, pour head E 0.28-0.30, ladle 0.62-0.66, lantern 0.15-0.18. None under the title or the
  card.

### 12.2 Level II (+65.3, +60, +43.7; dirt to ring 128)

| stop | left | centre-left: the focal point | right |
|---|---|---|---|
| +65.3 | Ember Bridge (0.04-0.20, rows 0.39-0.51); lantern at the top band (0.12-0.18) | **crucible belly** (0.29-0.42, rows 0.17-0.31), rim to row 0.11; fall E (x 0.24, 0.26-0.50); fall W above the animal (0.30-0.37) | crown tips (0.58-0.64, 0.43-0.49); ladle (0.64-0.69, 0.25-0.30) |
| **+60** | bridge (0.34-0.47) | **belly** (0.13-0.27); fall E (0.22-0.52); pour heads (0.11-0.24) | crown (0.58-0.64, 0.40-0.50); ladle (0.21-0.27) |
| +43.7 | whole bridge to the lava (0.20-0.50) | the falls carry it: fall E full height (0.10-0.51), fall W (0.16-0.39); dam towers (0.26-0.44, 0.43-0.50); the belly reaches the top band | whole crown (0.30-0.50) |

- **Focal point:** the crucible's belly at 180, +100: elevation 18.2 degrees at +65.3, 20.9 at +60, x 0.36; and the
  east fall at 165 from the dirt up. At +43.7 the belly is at 28.6 degrees (the top band), so the falls and the crown
  are that stop's focal points.
- The foundry wall's detail band (+76 to +84) is at rows 0.32-0.46 across, the Ember Line at rows 0.19-0.34.
- **10-stud animal at +60:** crucible 20 of 30 points (x 0.39-0.48, rows 0.29-0.39), fall E (0.34), crown (0.66-0.73),
  bridge (0.20-0.31), ladle (0.69-0.74).
- **Phone at +60:** crucible 0.33-0.43 (26 of 30 points clear of the title), crown 0.59-0.64, ladle 0.62-0.65, bridge
  0.12-0.26.

### 12.3 Level III (+22.7, +17, +1; dirt to ring 96)

| stop | left | centre-left: the focal point | right |
|---|---|---|---|
| +22.7 | bridge at the top (0.04-0.20, rows 0.01-0.35); BasaltOrgan | **dam sluices** (0.31-0.41, rows 0.38-0.49), towers (0.26-0.44, 0.26-0.35), fall E (x 0.24) and fall W (x 0.45) rising behind | crown (0.56-0.64, 0.17-0.38); VentBay and its lamp |
| **+17** | bridge (0.00-0.24, partly the top band) | **sluices** (0.34-0.49, +20 to +40), towers (0.22-0.31), both falls (rows 0.02-0.35) | crown (0.13-0.34) |
| +1 | | **whole dam** (0.17-0.52), towers (0.09-0.20) | crown (0.03-0.24, partly the top band) |

- **Focal point:** the dam's middle sluice mouth at 180, ring 89, +37: elevation 6.7 degrees at +22.7, 9.8 at +17, 18.0
  at +1, x 0.36. The wing sluices at 169.4 and 190.6 flank it.
- The black wall's detail band (+24 to +42) runs across rows 0.27-0.51.
- **10-stud animal at +17:** the dam's east half (x 0.37-0.43; the animal hides the west), fall E (0.34, rows
  0.14-0.45), fall W above the animal (0.17-0.29), crown (0.65-0.72), bridge (0.21-0.32).
- **Phone at +17:** dam 0.32-0.45, crown 0.59-0.64, bridge 0.12-0.26.

### 12.4 The two fallbacks

**If Max undoes the side trial (side 0; the patch 171-189).** The 180 column goes behind the animal up to 10.7
degrees. The lead still reads, because its masses stand either side:
- level I (+100, +93): both pour heads at x 0.39-0.42 and 0.58-0.61 (rows 0.44-0.49 at +100), the merlons above the
  animal from +86.3 (12.8 degrees), the lantern at 0.30-0.32; the ladle goes under the right fifth;
- level II (+60): the whole crucible above the animal (x 0.44-0.56, rows 0.15-0.27), both pour heads, both falls (rows
  0.26-0.51); the crown partly under the right fifth;
- level III (+17): both falls (x 0.41 and 0.59), the dam's towers above the animal's top (rows 0.25-0.31) and the wing
  sluices at its edges.

**If Max undoes `intoStuds` 20 (the shallowest level I stop is +110 again).** The band is an 8% slot (rows
0.43-0.51). In it: the crucible's rim and merlons, +111 to +116 (x 0.29-0.42, rows 0.47-0.51); the whole cage lantern
(+111 to +117); the Ember Line's top (+110 to +114) behind the spire points (+112 to +118); the crucible's ceiling glow
(rows 0.44-0.46). The cut rule already covers +86.333 to +110, so nothing thin is cut there.

---

## 13. Light per level (lesson 3)

Eleven PointLights, Shadows off, each bulb hidden in a part (`Biome.light`, biome 5's `lamp`), on the lead and the
heroes. Plus the landing's (`Shared.landingLight`). Brightness and range are the plan; tune at the first capture.

| # | level | light | where | colour | range | brightness |
|---|---|---|---|---|---|---|
| 1 | I | pour head E | (26, +108, 98) | (255, 128, 64) | 20 | 1.2 |
| 2 | I | pour head W | (-26, +108, 98) | (255, 128, 64) | 20 | 1.2 |
| 3 | I | molten top | (0, +116, 98) | (255, 150, 80) | 26 | 1.0 |
| 4 | I | Spare Ladle | 228, ring 118, +108 | (255, 128, 64) | 18 | 1.0 |
| 5 | I | cage lantern | 152, ring 124, +114 | (255, 176, 110) | 18 | 0.9 |
| 6 | II | crucible belly | (0, +90, 98) | (255, 150, 70) | 24 | 1.4 |
| 7 | II | crown pool | 218, ring 114, +48 | (255, 140, 60) | 26 | 1.4 |
| 8 | II | bridge underside | 154, ring 112, +72 | (255, 140, 60) | 22 | 1.3 |
| 9 | III | dam front | (0, +28, 84) | (255, 200, 140) | 30 | 1.8 |
| 10 | III | crack lamp | 158, ring 95, +26 | (255, 190, 120) | 24 | 1.5 |
| 11 | III | vent lamp | 222, ring 95, +28 | (255, 190, 120) | 24 | 1.5 |

- **The steps:** level III is yellow-white and brightest (1.5 to 1.8, ranges 24 to 30) on the darkest wall; level II is
  orange (1.3 to 1.4) on the lifted wall; level I is ember red and dimmest (0.9 to 1.2), with the bright Ember Line and
  grey smoke over it. Hue from the bottom up: about 60 (yellow), 45 (orange), 35 (red).
- **A lit focal point in every frame:** I the crucible's hot band, mouths and ceiling glow (lights 1 to 3); II the belly
  (6) and the falls; III the sluices (9).
- **Glow at the player's height:** I the belly band at +103 to +105 (the eye is at +102 or +95); II the falls at the
  eye; III the sluice sheets at the eye.
- **Mood without shadows:** ColorShift_Bottom (255, 140, 60) makes every underside warm (the ceiling, the crucible's
  belly, the bridge, the hung chunks); ColorShift_Top (170, 140, 120) keeps tops ashy. None of it needs shadows.

---

## 14. Level marks

1. **Three walls, three looks:** the black wall with its dam and cracks (III), the ash-rock foundry wall with straps,
   valves and vents (II), the bright banded backdrop behind dark spires (I). Where the wall changes, the level changes.
2. **Two ash lips** (`capTop = "cap"`, `capLip = 2`, `capLipColor = "ash"`, no `ledgeShade`; critique 2): the black
   wall's top at +42.667 and the foundry wall's at +85.333, pale rings round the whole band. From level III the lower
   lip runs across rows 0.24-0.38; from level II the upper one across rows 0.31-0.41. In the fall the lower lip is the
   ring that shows.
3. **The flow steps once per level:** sluices (III), falls into the lava ring (II), the crucible (I).

---

## 15. The kit and the props (a band above each level's dirt)

Kit pieces (`Biome.groups` with placements, biome 5's `rows` for stepped stacks). All CanQuery off. Sizes are bodies;
everything 6 or more across up to the cut level's top stop.

| piece | parts | size | where |
|---|---|---|---|
| EmberVent | 5 | stepped 10, 8, 6 to +6, glowNeon slot (CutOK strip), ember emitter (some) | floor I |
| SlagHeap | 4 | stepped 12, 8, 6 to +8, slag | floor I, floor III |
| CrackBlock | 3 | 6 x 6 x 6 cliff cube, stepped oreNeon crack (the ore) | floor I, alcoves |
| LavaPool | 4 | stepped octagon 10, lava, glowNeon vein | floor I (fall view only) |
| BasaltStump | 3 | 8 x 8 to +10, slag top | floor I, floor II |
| SmokeStack | 4 | 6 x 6 to +18, ash cap, smoke emitter | floor III |
| AshPile | 3 | stepped 12, 8, 6 to +6, ash | floor III |
| EmberBall | 1 | ball 1.5 to 3, oreNeon or glowNeon | everywhere (exempt) |

Groups: **VentYard** (one vent, two slag heaps, crack block), **PoolCorner** (pool, two stumps, balls), **SpireYard**
(smoke stack, ash pile). Placements: VentYards at 140, 220, 300 and 40 on floor I (ring 76 to 88); PoolCorners at 120
and 250 on floor I; SpireYards at 200 and 320 on floor III. v001's ChainYard is dropped (thin posts in the cut range).

The bands per level (lesson 4):
- **III (stops +9.7 to +22.7):** the black wall's cracks, column tops, spills and vent grille at +20 to +42 on every
  side of the seen arc; floor I pieces under it (seen at the deepest stops).
- **II (stops +52.3 to +65.3):** straps, vent grilles, valve wheels and drapes at +58 to +84; the crown's spikes and the
  bridge piers rise through the dirt.
- **I (stops +92 to +100):** spire bodies through the dirt, their points at +112 to +118, the stalactites' ember balls
  at +103 to +110, the hung chunks, chains and lantern.

---

## 16. The backdrop

Four bands on ring 160 (8.3), plain colour, back3 tiled. The Ember Line (back5, +106 to +114) is the brightest plain
colour in the biome and is never Neon (no bloom wall). In front of it stand the spires. The north half of the backdrop
has the same bands.

---

## 17. Particles (30 emitters; critique 13)

Every end size 0.8 or more. Smoke ends at least 4 under the ceiling (lifetime x speed checked by the generator).

| set | count | where | look |
|---|---|---|---|
| lava embers | 6 | lava ring at 150, 170, 190, 210, 230, 250, +43.5 | orange sparks rising 20 to 30, size 0.8 to 1.2 |
| fall splashes | 2 | the falls' feet, +44 | sparks and grey heat smoke |
| sluice splashes | 3 | the dam's pools, +1 | sparks, smoke (fall view and deep stops) |
| pour heads | 2 | under the mouths, +104 | a short spark shower |
| molten top | 1 | over the crucible, +113 | thin heat smoke, ends by +116 |
| crown pool | 1 | +47 | embers |
| smoke stacks | 4 | stack tops, +104 to +110 | grey smoke drifting, ends by +116 |
| ceiling smoke | 4 | 150, 190, 230, 300 at +112 | slow dark grey sheets (the bible's "ash clouds"), size 6 to 10 |
| ash fall | 3 | +100 to +116 in 145-245 | pale grey flakes falling slowly, size 0.8 |
| floor vents | 3 | three EmberVents | sparks and smoke |
| Spare Ladle | 1 | +110 | thin smoke |

---

## 18. The ambience preset (snippet `research/phase3/impl/b06_ambience.luau`)

Keys as the retuned family (BiomeAmbience, 2026-12-05). The world session appends "EmberCore" to `BiomeAmbience.order`.

| key | value | note |
|---|---|---|
| Brightness | 0.3 | |
| Ambient | (234, 224, 218) | vertical faces at about their own colour |
| ColorShift_Top | (170, 140, 120) | ashy tops |
| ColorShift_Bottom | (255, 140, 60) | light from below on every underside |
| ExposureCompensation | 0 | |
| GlobalShadows | false, ClockTime 12, GeographicLatitude 23.5 | the underground rule |
| ColorCorrection | Contrast **0.05**, Saturation 0.08, TintColor **(255, 250, 245)** | critique 1 |
| Bloom | Intensity 0.7, Size 24, Threshold 1 | Neon only |
| Atmosphere | Density 0.22, Offset 0, Color (130, 64, 46), Decay (80, 38, 30), Glare 0, Haze 0.2 | tune at capture |

---

## 19. Streaming

StreamingMinRadius 320, target 1024 (as every biome). `ModelStreamingMode = Atomic` only for `GreatCrucible`,
`ObsidianCrown` and `EmberBridge` (biome 5's precedent, `B.atomic`): their parts span up to 120 studs and must not
arrive in pieces during a fall. Everything else streams by part. The Spare Ladle and the lantern are small enough to
stay default.

---

## 20. The budget (calculated estimate; `budgetReport` counts at the build)

| part of the biome | parts |
|---|---|
| shell, trim, backdrop, landing (BiomeBuild) | 380 |
| lead: crucible 70, spouts and heads 30, falls and splashes 40, dam 60 | 200 |
| heroes: crown 60, bridge 45; ladle and lantern 35 | 140 |
| wall III: seam fields 13 x 7, organs 2 x 15, spills 6 x 3, vent bay, lamp | 160 |
| wall II: seam fields, straps, valve bays 3, vent bays 2 | 230 |
| spires 26 x 6, smoke stacks 4 x 4 | 170 |
| lava ring: panels, veins, plates, hot spots, bubbles | 190 |
| ceiling: fissures, plates, drips, stalactites, chunks, chains | 230 |
| kit groups and placements | 130 |
| alcoves 8, animal spots 11 | 110 |
| particle hosts 30, light bulbs 11 | 41 |
| **total** | **about 1,980 parts** |

Instances: about 2,500 (parts, 30 emitters, 11 lights, textures, models, markers), inside the 3,000-10,000 cap and
beside CP3a's measured 2,649-3,478 and biome 5's 2,094. Lights 11 + landing. Emitters 30 (cap 40). No scripts.

---

## 21. Config (`gen/ConfigB06.luau`) and splices

The table, in the order biome 5's config uses (sketch; every number in the build comes from here):

```
index = 6, key = "EmberCore", name = "Ember Core", folder = "B06_EmberCore", seed = 606, strongTile = true,
ceilingTile = true,
terraces = { { floor = 0.4, inner = 64, outer = 96 }, { floor = 128 / 3, inner = 96, outer = 128 },
	{ floor = 256 / 3, inner = 128, outer = 160 } },
capTop = "cap", capLip = 2, capLipColor = "ash", capTopTile = { 1, 3 },
cliffColors = { [3] = "ashRock" },
backdrop = { ring = 160, bands = { { 6, "back3", tile = true }, { 8, "back5" }, { 8, "back4" },
	{ 104 / 3 - 22, "back3", tile = true } } },
trim = { { 2, "ash" }, { 4, "cliff", tile = true }, { 2, "back3" } },
nameSides = { 6, 12, 18 }, wallMargin = 0.5,
drop = { stops = { { 1, 128 / 3 - 10 }, { 128 / 3 + 1, 256 / 3 - 10 }, { 256 / 3 + 1, 110 } },
	reach = { 96, 128, 160 }, thin = 6, wallGap = 3, hangThin = 110.5,
	walls = { { 96, 0, 128 / 3 }, { 128, 128 / 3, 256 / 3 }, { 160, 256 / 3, 120 } } },
hangFloor = 101,
colors = { ... 5.3, each with a comment },
atomic = { "GreatCrucible", "ObsidianCrown", "EmberBridge" },
lead = { angle = 180, ring = 98, tiers = {...}, merlons = {...}, lugs = {...}, spout = {...}, head = {...},
	fall = { x = 26, z = 99, width = 6, depth = 4, top = 104, core = 2, bands = { 56, 68, 80, 92 } },
	dam = { blocks = {...}, steps = {...}, gates = { -17, 0, 17 }, towers = {...}, wheels = {...} } },
crown = { angle = 218, ring = 114, spikes = 7, radius = 10, lean = 10, ... },
bridge = { from = 147, to = 161, ring = 112, deck = { 76, 80 }, gap = 6, ... },
ladle = {...}, lantern = {...},
wallThree = { seams = {...}, spills = { 63.6, 136.6, 156.6, 228.6, 266.6, 318.6 }, groups = {...} },
wallTwo = { straps = { 58, 78 }, valveBays = { 140, 236, 345 }, ventBays = { 172, 250 }, ... },
spires = { count = 26, seen = { 140, 250, 14 }, rings = { 132, 156 }, gap = 6, steps = {...}, points = { 112, 118 } },
lava = { inner = 97.5, outer = 127, rise = 0.4, plates = 30, ... },
ceiling = { fissures = 6, stalactites = {...}, chunks = 5, chains = { 140, 200, 248, 300 } },
kit = {...}, groups = {...}, placements = {...}, alcoves = {...}, spots = {...},
particles = {...}, lights = { ... 13 },
```

Splices for the world session (snippets, nothing edited by this biome's session):
1. `WorldConfig`: `Config.B06 = require(script.Parent.ConfigB06)` and `BuiltBiomes = 6` at the build.
2. `WorldConfig.Shared.nextMarker.neon[6] = { "glowPart", 1 }` (biome 5's notch shows biome 6's glow; measured
   colour).
3. `BiomeAmbience`: the preset (18) and "EmberCore" appended to `order`.
4. `Dev.MODULES`: add `Biome06`, `ConfigB06`.

---

## 22. The generator (`gen/Biome06.luau`)

### 22.1 Outline

1. Helpers copied from `gen/Biome05.luau` (they are local there): `look`, `ball`, `rod`, `post`, `disc`, `between`,
   `rows`, `atomic`, `sideOf`, `fits`, `walls`, `emit`, `host`, `lamp`. New: `octagon(parent, name, cf, across,
   height, look)` (two crossed squares), `stack(parent, base, steps)` (stepped stacks, each step a body), `strip(...)`
   (face strips; sets `CutOK`), `crack(...)` (stepped glowNeon crack).
2. `Biome.shell` and the landing (BiomeBuild), with the keys in 21.
3. `lead()` with sets high, mid, low (Section attribute); `crown()`; `bridge()`; `hung()` (ladle, lantern).
4. `wallThree()`, `wallTwo()`, `spires()`, `lavaRing()`, `ceiling()` (fissures, plates, drips, stalactites, chunks,
   chains into Floating).
5. `Biome.groups` with the kit and placements; alcoves (`Biome.alcove`); `animalSpots()` (markers).
6. `particles()` and `lights()` from the config tables.
7. `B6.build(cfg)` returns (root, markers); `B.heroesOnly` builds the shell, the lead and the heroes only (greybox).

### 22.2 The cut check (`B6.cutRisks(root, cfg)`, dev, returns a list, changes nothing)

Biome 5's `B5.cutRisks` reads `cfg.B05`, so Biome06 has its own copy reading `cfg.B06`, with two additions:
- Floating: every part's lowest point at `hangFloor` (+101) or higher, **and** every part under `drop.hangThin`
  (+110.5) is 6 or more across or a Ball.
- Folders checked: Heroes, Props, Flow, Lead.
Acceptance: an empty list.

### 22.3 Builder features: none new

Biome 5's features cover Ember Core: `terraces` on the level lines, `cliffColors` (the foundry wall), `capTop`,
`capLip`, `capLipColor` (the ash lips), `capTopTile`, `backdrop.bands` (the Ember Line), `trim`, `Biome.light`,
`Biome.groups` with placements, `onWall` with `along` (the dam's wings, the bays), `alcove`, the landing. The lava ring
and the dam are this biome's own dressing. Two things would be nice later, not needed now: a shared `cutRisks` in a
common module (biomes 5 and 6 carry copies), and a per-terrace lip colour (not used: one ash lip reads on both walls).

---

## 23. Checks and acceptance

1. WorldChecks ALL CHECKS PASS (0 parts in the dig cylinder, 0 overlaps, markers, 8-12 AnimalSpots).
2. Self-test FOUND n of n; `budgetReport` under the caps (20).
3. `B6.cutRisks` empty.
4. **FloorEdges "B06: L1 clear; L2 clear; L3 clear"**, normal and wide scans (1.5).
5. Captures with `DropShots` (tilt 15, side 5): fall to +17, a pass, stops +100, +93, +60, +17 with the 4-stud stand-in,
   and the same stops at side 0 and +110 for the fallbacks (12.4). HUD zones drawn.
6. In each stop frame, the focal point of 12.1 to 12.3 is outside the animal (calculated now; to confirm).
7. The cream Neon swatch measured (5.5).
8. Council: fall, pass, +100, +93, +60, +17; median per criterion, bar 8.5.

---

## 24. Open questions for the world session

1. **The ring-64 caps** (2.2): biome 5's deck cap shares a plane with Ember Core's trim (+124.4 to +128), and Ember
   Core's floor I cap does the same to biome 7. Studio only. A shared fix, or accept?
2. **Which trials stay:** v002 is designed for side 5 and `intoStuds` 20 and checked for both fallbacks. If either is
   undone for good, the council stops change (+110 instead of +100).
3. **The cream Neon** is fit-predicted white, not measured. Measure it at the first capture.
4. **The landing in the wide FloorEdges scan:** a ray at h + 0.6 meets its deck's pit face (+102 to +104) for dirt at
   +101.4 to +103.4, 0.6 to 2.6 under the deck's top, which only the wide set reaches. Biome 5 scans clear with the same landing; if Ember Core does not, the fix is the
   landing's (shared).
5. **The splices** of 21 (WorldConfig, nextMarker[6], BiomeAmbience order, Dev.MODULES).
6. **The bible's cross-section text** (2.3) and the heroes' new places (25).

---

## 25. What changed against the bible (for the record and the bible's rebuild)

1. The cross-section is on the level lines (2.1), not v001's crust +12, black wall +12-+60, lava ring +60, spire field
   +76.
2. The Lavafall Dam is the lead's low section at 180, not a separate hero at 90.
3. The crucible is level, 30 across at the rim, with two spouts and two falls into the lava ring (not one fall down the
   black wall to the floor).
4. The Obsidian Crown is at 218 on the lava ring; the Ember Bridge at 147-161 over it, stone, level, broken.
5. The compass pieces are retired (brief v3).
6. The backdrop runs back3, back5, back4, back3 from the ceiling down (the Ember Line in the middle), not dark at the
   top to bright at the foot.
7. Two Neon colours from the palette plus one near-white; no saturated off-chart Neon.

---

## 26. The critique's findings and what v002 did

| # | critique item | decision | where in v002 |
|---|---|---|---|
| 1 | Major: the grade (Contrast 0.12, warm tint) darkens the darks | Fixed: Contrast 0.05, Saturation 0.08, Tint (255, 250, 245); the model labelled "expect about 0.03 lower" | 18, 5.2 |
| 2 | Major: the fallback wall argued wrong; darks swallowed within 0.025 of the wall | Fixed. The wall is the bible's adopted #5E4648, so the fallback is moot. `ledgeShade` dropped, `capTop = "cap"`, `capLip = 2`. Changed from the critique: `capLipColor = "ash"`, not rockLight (rockLight steps only 0.05 over the foundry wall). Rock lifted further than asked, to (132, 112, 108), as wall II's value step. Every dark re-based to step 0.08 or more, v001's swallowed darks dropped | 5.3, 5.4, 14 |
| 3 | Major: the crown's body at wall value; sheen too thin; pool unseen; bases overlap | Fixed: obsidian (90, 80, 98), 0.11 under the ash-rock wall behind it; 2-stud sheen facets; 7 spikes 51.4 degrees apart, 6-wide bases 3 apart. The pool's surface cannot be seen from any stop (it is over level III's eye and under level II's dirt); its light (7) and the fall view carry it | 7.1, 13 |
| 4 | Major: bare tile fields on 17 of 24 sides | Fixed: seam fields on every side without a group, dam or alcove, on both walls; six spills including 63.6, 228.6, 318.6; a wall group at 345 | 8.1, 8.2 |
| 5 | Minor: compass N with landing parts | Rejected as moot: the compass rule is replaced by brief v3; no compass pieces | 0.11 |
| 6 | Minor: hung chunks straddle the top-floor eye line | Fixed in the new terms: the top-floor view is gone; chunks are 8-12 across at +104 to +112, chunky under +110.5, glowing undersides | 10 |
| 7 | Minor: S and N glow close; identical plates; widen the molten dome; per-direction banner | Moot for the compass (retired). The molten top is a cream octagon 24 across; the name plates stay BiomeBuild's | 6.1, 0.11 |
| 8 | Minor: the fall overlaps the chute | Fixed: no chute; the falls stand alone in the lava ring, 3 clear of the towers and 5 of the cap edge (calculated) | 6.2 |
| 9 | Minor: chain lengths wrong; eyes; lugs -5 to 0 | Fixed: lengths computed from lug top to ceiling plate with an assert; no eyes; lugs on the rim band | 6.1 |
| 10 | Minor: BandTests targets | Replaced: the checks are FloorEdges, `cutRisks` and the stop-frame captures at the council stops | 23 |
| 11 | Minor: bodies off the 2-stud grid | Fixed: sizes and positions on the grid from each piece's floor; exceptions listed | 3.3 |
| 12 | Minor: FallMid on a flow; BridgeGap too low | Fixed: spots replanned, none on a flow; the bridge spot on the deck at +80, off the gap | 8.4 |
| 13 | Minor: particles under 0.8; stack smoke cut by the ceiling; ash cloud height | Fixed: end sizes 0.8 or more; smoke ends 4 under the ceiling (checked); ash clouds are ceiling smoke at +112 | 17 |
| 14 | Minor: lavaHot 2 degrees from pink, hypersensitive | Fixed: lavaHot dropped; cream (255, 236, 210) renders white by the fit, clipped and insensitive | 5.5 |
| 15 | Minor: Ember Stone floats over its cradle; inverts the ore | Moot: the compass piece is retired. The ore look is the CrackBlock (dark block, oreNeon crack) sitting on its floor or plinth | 15, 8.4 |
| 16 | Minor: dam towers hide the Lantern Spire | Fixed: the towers are 8 tall (+46 to +54); the Lantern Spire is retired | 6.3 |
| 17 | Minor: plain ceiling, fissures do not read | Fixed: ash crust plates along six fissures, ember drips, stalactites with ember balls, the crucible's ceiling glow | 10 |
| 18 | Minor: the crucible needs GlowExempt | Fixed: GlowExempt on the lead's, the dam's and the crown's Neon | 5.5 |
| 19 | Minor: organ widths, bridge sag, spill geometry, text slips | Fixed: organ columns 4/6/8 on the grid; the bridge is level stone on piers; spills computed from the lip; the text rewritten | 8.1, 7.2 |
| 20 | Minor: ChainBay hooks read as a dungeon; valve wheel | Fixed: ChainBay replaced by ValveBay (pipes, valve wheel, gauge, no hooks); valve wheels also on the dam | 8.2, 6.3 |
| | Kept as good: tilt math, places, palette discipline, framework fit, budget, nothing round | Kept: palette discipline, framework fit, budget, nothing round (except hot balls). Changed: the tilt (the crucible is level for the twin pour) and the places (moved for the stop camera) | 0, 4 |

### 26.1 Brief v3 and the coordinator's later points, and where v002 meets them

| point | where |
|---|---|
| Stop frames at shallowest, middle, deepest per level, and at +100, +93, +60, +17 | 12 |
| No focal point only inside 194-213; fallback patch 172-188 | 12.1-12.4 |
| Level I's focal point in the +100 band; something in +110 to +118 | 6.1, 12.1, 12.4 |
| Light per level with a warm or cool step and a value step | 5.4, 13 |
| Detail just above each level's dirt heights | 8, 15 |
| The cut rule for everything in the dirt's reach | 3.2, 22.2 |
| The defects of biome 5 (Neon hue shift, grey ovals, slabs, pale on pale) | 5.5 (cream), 5.3 (dark anchors, value steps), 7.2 (the bridge is a silhouette, not a slab) |
| The fall view and the pass | 1.4, 11 |
| Floor edges: every floor on a level line | 1.5 |
