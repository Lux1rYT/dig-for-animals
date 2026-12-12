# Biome 6, Ember Core: build spec v003

- **Date:** 2026-12-07. Replaces v002 (`b06_ember_core_spec_v002.md`, kept as it was).
- **Answers:** the critique `b06_ember_core_spec_critique_v002.md` (28 items; table in section 26) and the world
  session's rulings of 2026-12-07 (R1 to R6, section 0.1). Max said "go" on 2026-12-07.
- **Designed for:** the game's stop pose (`DropShots.stopPose`, tilt 15, side 5) at the final stops: **level I +100 to
  +86.3** (`firstLevelStuds` 20), **level II +75.3 to +43.7**, **level III +32.7 to +1** (`intoStuds` 10). No fallbacks
  are designed any more (R5).
- **Files:** `gen/ConfigB06.luau` (every number), `gen/Biome06.luau` (the generator and `B6.cutRisks`), the preset in
  `gen/BiomeAmbience.luau` (record: `research/phase3/impl/b06_ambience.luau`), and the splices of section 21.
- **Numbers:** "calculated" means the scripts in the session scratch folder `b06v3\` (`geo.py` copies
  `DropShots.stopPose` and Biome05's `fits()`; `frames.py`, `crown.py`, `spires.py`, `ceil.py`, `t1.py`, `t2.py`).
  Nothing here is measured in Studio yet.
- **Status of the code:** written 2026-12-07; reviewed, not run (no Luau compiler on this PC; Studio not opened).

---

## 0. Decisions on one screen

1. **The cross-section sits on the level lines**, as biome 5's: floor I +0.4 (the cinder floor), floor II +42.667 (the
   lava ring), floor III +85.333 (the spire field). The black wall on ring 96 (level III), the foundry wall on ring 128
   (level II), the backdrop on ring 160 with the Ember Line (level I). The dirt always runs into a wall.
2. **The lead is the Great Crucible at 180, in three sections.** High (level I): an iron crucible 30 across, hung on
   chains, rim +110 to +113, a cream molten top, two spouts and pour heads. Middle (levels II and I): two 6 x 6 lavafalls
   from the pour heads (about 165 and 195) into the lava ring. Low (level III): the Lavafall Dam, one block on the black
   wall, three glowing sluices under iron gates, a cream sill, a hot crest band.
3. **The lead stands left of the animal** (x 0.24 to 0.45; the animal is x 0.43 to 0.59) at every stop.
4. **Three rules from the Shovel Drop** (section 3): the cut rule, rule 1 (floor tops) and rule 2 (the edge rule).
   `B6.cutRisks` checks all three and the hung pieces. Acceptance: an empty list.
5. **Each level has its own light and value.** III: yellow-white light on the darkest wall. II: orange light on the
   lifted ash-rock wall. I: ember red, dark spires against the bright Ember Line. **Nine PointLights**, all on the lead
   and the heroes, plus the landing's: 10 of 12.
6. **Walls II and III carry flat paint** (0.6 or less proud) below the windows: glowing cracks, cooled drapes, straps,
   plates. Proud detail only where no stop sees an edge: the windows +40.7 to +44 and +83.3 to +86.6, and +108 up.
7. **Heroes:** the Ember Bridge (piers at 146 and 160, deck +83.333 to +85.333) and the Obsidian Crown (218, on the lava
   ring). Level I's flanks: the Spare Ladle (228) and a cage lantern (152), both hung.
8. **Palette:** own accent and glow only; one extra Neon, cream (255, 236, 210), fit-predicted white.
9. **Shape language:** boxes, stepped stacks and regular octagons; chains. Round only for hot things (ember balls,
   bubbles, rivets).
10. **Budget** (calculated estimate): about 1,370 dressing parts plus the shell's about 380; 10 lights; 25 emitters;
    11 AnimalSpots; Atomic streaming for the lead and the two heroes.

### 0.1 The world session's rulings (2026-12-07)

| # | ruling | where |
|---|---|---|
| R1 | Rule 2 covers horizontal edges (top edge, sill, ledge, lip, strap edge) 0 to 8 studs over any stop. Vertical pieces rising out of the dirt pass. A strip 0.6 proud or less is flat paint. FloorEdges' `minStep` 0.3 stays. | 3.4 |
| R2 | BiomeBuild's cap overhang stays. No change. | 3.4 |
| R3 | Rule 2 covers wall bands. Hung pieces keep `hangFloor` 101 and chunky bodies. | 3.5 |
| R4 | The bridge deck rises into +83.333 to +85.333, no parapet over +86.333; checked by calculation at +75.3, +60, +43.7. | 7.2, 12.2 |
| R5 | Stops final: I +100 to +86.3, II +75.3 to +43.7, III +32.7 to +1. | 1.2 |
| R6 | At most 12 lights, all on heroes; at most 30 emitters. | 13, 17 |

---

## 1. The band, the levels and the views (calculated)

### 1.1 Numbers

| | band | world y | depth under the rim |
|---|---|---|---|
| band top | +128 | -656 | 648 |
| ceiling (the crust's bottom) | +120 | -664 | 656 |
| line I/II | +85.333 | -698.667 | 690.667 |
| line II/III | +42.667 | -741.333 | 733.333 |
| band bottom (the bottom cap's top with `BuiltBiomes = 6`) | 0 | -784 | 776 |

### 1.2 Stops and the dirt (R5)

A stop falls in **level I +100 to +86.3, level II +75.3 to +43.7, level III +32.7 to +1** (FloorEdges'
`levels()`, which reads `firstLevelStuds` and `intoStuds` from GameConfig; `FloorEdges.LEVELS`). `drop.stops` in the
config holds the exact ends: +1 to +32.667, +43.667 to +75.333, +86.333 to +100. No stop falls in +32.667 to +43.667,
+75.333 to +86.333 or +100 to +120.

The game's ground (GroundFill) stops at the first part that answers queries and is 6 or more across. Every dressing
part has CanQuery off (Kit's default), so the dirt reaches the shell: level III **ring 96**, level II **ring 128**,
level I **ring 160**.

### 1.3 The stop camera and the HUD

The pose (tilt 15, side 5): for a 4-stud animal the camera is 1.99 over the dirt, 12.4 north of the animal, then 5
east, looking at the animal's middle. The animal covers x 0.43 to 0.59, its top at row 0.37 (16:9).

| animal, side | camera (x, over dirt, z) | arc seen at ring 112 | HUD's right fifth from | animal hides | animal's top |
|---|---|---|---|---|---|
| 4, side 5 | (5, 2.0, -15.6) | 145-260 | 244 | 194-213 | 10.1 degrees, row 0.37 |
| 10, side 5 | (5, 1.5, -26.9) | 130-255 | 238 | 181-208 | 15.8 degrees, row 0.30 |

The phone (844 x 390) sees wider (139-266 at ring 112). Its luck card (x 0.69 to 0.93, rows 0.02 to 0.28) covers what
is 17 or more degrees up beyond about 237; its title (x 0.35 to 0.65, rows 0.01 to 0.14) the top middle. The desktop's
top 12% and right fifth are HUD. So: left of the animal 145-194 (the lead, the bridge), right of it 213-244 (the crown,
the ladle).

**The slot per stop** (rows from the top; the dirt's far edge is at row 0.51 at every stop):

| stop | ceiling's front edge (ring 64) | top of the reach wall | the band's share above the dirt |
|---|---|---|---|
| **+100** | 0.341 | 0.43 (backdrop +120) | 17% |
| +93 | 0.279 | 0.40 | 23% |
| +86.3 | 0.219 | 0.37 | 29% |
| **+75.3** | above the frame | 0.46 (wall II +85.333) | 51% |
| +60 | above | 0.39 | 51% |
| +43.7 | above | 0.30 | 51% |
| **+32.7** | above | 0.45 (wall III +42.667) | 51% |
| +17 | above | 0.35 | 51% |
| +1 | above | 0.25 | 51% |

### 1.4 The fall and the pass

The fall camera is 10 over the shovel, on the axis inside the crust, easing to 14 north, 37.6 degrees down at full
offset, field of view 70. Time in the band (3.0 s x the share crossed, at least 1.2 s; calculated): level I stops
1.2 s; level II 1.2 s (+75.3) to 2.0 s (+43.7); level III 2.2 s (+32.7) to 3.0 s (+1). A pass takes 0.5 to 0.8 s.

### 1.5 The floor edge (Max, 2026-12-05)

The gate: **"B06: L1 clear; L2 clear; L3 clear"**. How Ember Core meets it:
1. Every floor is on a level line: +0.4, +42.667, +85.333. Each is under its own level's dirt (lowest stops +1,
   +43.667, +86.333) and 10 or more over the highest stop of the level below (+32.667, +75.333).
2. Every dressing part has CanQuery off, so the scan meets only the shell and the landing.
3. The lava ring's panels (+42.667 to +43.067) are under the deepest level II stop.
4. v002's open question 4 (the landing in the wide scan) is dropped: with level I ending at +100 the rays pass under
   the deck (+102 to +104); FloorEdges' top probe starting above the ceiling is the world session's (critique 21).

FloorEdges sees only the shell. What it cannot see (dressing tops 0.3 to 8 over the dirt) is rule 1 and rule 2, which
`B6.cutRisks` checks (3.3, 3.4).

---

## 2. The cross-section on the level lines

### 2.1 The profile

| piece | ring | from | to | what it is |
|---|---|---|---|---|
| floor I, the cinder floor | 64-96 | cap -3.6 | **+0.4** | calm cap top (tiled), ash lip; vent plates, cinder patches, slag pools, the dam's pools: all flat |
| wall III, the black wall | 96 | +0.4 | +38.667, cap to **+42.667** | palette wall #5E4648 with our tile; cracks, drapes, spills, colonnades, the dam |
| floor II, the lava ring | 96-128 | | **+42.667** | plain lava panels 97.5 to 127, 0.4 thick; the crown, the bridge's piers, the isle, the falls' feet |
| wall II, the foundry wall | 128 | +42.667 | +81.333, cap to **+85.333** | ash rock (132, 112, 108) with our tile; straps, valve bays, vent bays, cracks, drapes |
| floor III, the spire field | 128-160 | | **+85.333** | 26 spires to +115.333 or +117.333, four smoke stacks |
| wall I, the backdrop | 160 | +85.333 | +120 | back3 (tiled), the Ember Line (back5, +110 to +118), back4, back3 (tiled) |
| ceiling | | | +120 | palette wall colour, tiled; fissures, stalactites, counterweights |
| trim (under the crust) | 64 | +120 | +128 | ash, wall (tiled), back3 |

`terraces = { { floor = 0.4, inner = 64, outer = 96 }, { floor = 128 / 3, inner = 96, outer = 128 }, { floor = 256 / 3,
inner = 128, outer = 160 } }`. BiomeBuild builds terrace 2's cliff (the black wall, ring 96, +0.4 to +38.667) and
terrace 3's (the foundry wall, ring 128, +42.667 to +81.333, `cliffColors[3] = "ashRock"`); each cap overhangs 1 stud
(ring 95 and ring 127) over its 4 studs.

### 2.2 The bible's cross-section (text for the world session)

"Floor I, the cinder floor (+0), from the pit edge to ring 96. The black wall on ring 96 up to the lava ring (+42.667).
The lava ring from ring 96 to 128. The foundry wall on ring 128 up to the spire field (+85.333). The spire field from
ring 128 to 160, its spires reaching 2.7 to 4.7 studs under the ceiling. The backdrop on ring 160: smoke-red bands with
a bright Ember Line from +110 to +118. The Great Crucible hangs at 180 with its rim 7 under the ceiling; its two spouts
pour two falls into the lava ring; under it the Lavafall Dam lets the lava ring down the black wall through three
sluices."

---

## 3. Shape language and the three rules

### 3.1 Against both neighbours, and the shapes

- **Above, Sudsy Springs:** pale mint, round, soft, violet. Ember Core is its opposite: dark, angular, stepped, hot.
- **Below, Upside Outback:** sunny sandstone and hanging land. The crucible's chains and pouring hand it the hanging
  theme.
- **Shapes:** boxes, stepped stacks of boxes, and **regular octagons**: four boxes D long and D x tan 22.5 (0.414 D)
  wide, turned 0, 45, 90 and 135 degrees about one axis. Their union is exactly the octagon D across the flats (its
  vertices at 0.541 D; critique 7). Each of the four boxes carries the attribute `Across = D`, which the checks read.
- **Chains:** links 2 long, 1.2 wide, 0.4 thick, every second one turned 90 degrees; the generator computes the length
  from the piece's top to its ceiling plate (+119) and asserts a whole number of links within 0.1.

### 3.2 The cut rule (unchanged in substance from v002)

1. Every dressing part has CanQuery off.
2. Inside the reach at stop heights (III: ring under 96, +1 to +32.667; II: under 128, +43.667 to +75.333; I: under
   160, +86.333 to +100), every part's horizontal slice is 6 or more across (its `Across`, or the smaller horizontal
   size), or the part is a Ball, or wall-mounted (its far side within 3 of the cliff standing at those heights), or
   `CutOK`.
3. **CutOK** marks only a flat strip on a body (0.6 or less proud of it) that the cut takes with the body: cores on
   falls and sluices, the dam's insets, the crown's sheen facets and hot spot, the crucible's hot band and cracks, the
   pour heads' mouths, the crust bands round the falls, the valve pipes' bands.
4. `B6.cutRisks` reads Heroes, Props, Flow, Lights and Floating (critique 4, 11). Transparent parts (bulbs, hosts) are
   skipped.

### 3.3 Rule 1: floor tops

A standing top T is safe at **T <= 1.3, 40.7 to 44, 83.3 to 86.6, or 108 and up** (the coordinator's rule; the windows
are the rounded stops plus `minStep` 0.3, and the top stop plus `wallStuds` 8). In Ember Core:

| top | value |
|---|---|
| floor I kit (vent plates, cinder patches, slag pools) | +0.8 to +1.0 |
| the dam's pools | +0.8, +1.0 |
| AlcoveIII's ledge | +1.0 |
| the colonnades' column tops | +41 to +43.667 |
| the lava ring, its veins and plates; the fall splashes | +43.067 to +44.0 |
| the crown's island, pool, hot spot | +43.667, +43.867, +43.967 |
| the lava isle; the dam's crest | +44.0 |
| AlcoveII's ledge | +43.667 |
| the crown's short spikes (body / tip) | +83.667 / +85.667 |
| the bridge's piers / deck / parapets | +83.333 / +85.333 / +86.333 |
| the valve pipes | +85.333 (flush with floor III) |
| the spires' bodies, the stacks | +109.333; steps and caps above |

### 3.4 Rule 2: the edge rule (R1, R2)

No **horizontal edge** (a part's top or bottom) between a level's first stop + `minStep` and its last stop +
`wallStuds`, inside that level's reach, unless the part is flat paint. With FloorEdges' rounded stops the windows are:

| level | reach | edges not allowed in |
|---|---|---|
| III | ring under 96 | +1.31 to +40.69 |
| II | ring under 128 | +44.01 to +83.29 |
| I | ring under 160 | +86.61 to +107.99 |

- **Flat paint:** the part stands `drop.flat` (0.6) or less proud of the face the dirt meets there: the wall, or within
  the cap's 4 studs, the cap's face (ring 95 or 127). Measured square to the flat side each corner stands in front of.
- **Vertical pieces** rising out of the dirt pass (pipes, falls, columns, piers, spire bodies, spikes); only their ends
  count, and those are placed outside the windows.
- **Exempt:** balls; `CutOK` strips (flat paint on a body); `EdgeOK` (the edge is inside another part: the falls' tops
  inside the pour heads, the colonnades' slag under their ash tops); hung pieces (R3, 3.5).
- **BiomeBuild's cap overhang** (1 stud, +38.667 to +42.667 and +81.333 to +85.333) stays (R2).
- `B6.cutRisks` lists each breach as "<part> has an edge at +h over level N's stops, p proud".

### 3.5 Hung pieces (R3)

Every part in Floating, and every part with `Hung = true` (the crucible's high section in Heroes), ends at `hangFloor`
**+101** or higher; under `hangThin` **+110** it is 6 or more across, a ball or CutOK. No stop reaches +101, so these
are never cut; rule 2 does not apply to them. The lowest: the crucible's foot +101, the ladle +102, the stalactites'
balls +102.6, the pour heads +104, the counterweights +107.

### 3.6 Rules for the builder

1. Sizes on the 2-stud grid from the floor a piece stands on (the floors at +42.667 and +85.333 are a third off the
   world grid). Rivets 1 x 1 x 1; strips 0.2 to 0.6 proud.
2. Transparency 0 or 1. SmoothPlastic and Neon only.
3. Every colour in `B06.colors` with a comment, or the palette.
4. Anchored; CanCollide, CanTouch, CanQuery and CastShadow off on all dressing (Kit's defaults).
5. Nothing inside ring 64; nothing in the notch at north.
6. **Every wall piece calls `fits()`** (or `fitsSpan()` for a crack's wandering run): it ends 0.5 or more inside its
   flat side's corner (limit 12.14 on ring 96, 16.35 on ring 128). Biome06 asserts it for every crack, drape, strap,
   spill, colonnade column, bay and alcove.

---

## 4. The places and the angle plan

Angles from the axis, 0 north, clockwise. Seen arc 145-244; the animal hides 194-213.

| angle | ring | level | piece |
|---|---|---|---|
| 135, 237, 345 | 128 | II | ValveBays (237 at the right edge; 135 and 345 for the fall view) |
| 136.6, 63.6, 207, 228.6, 266.6, 318.6 | 96 | III | spills over the black wall's lip |
| 146-160 | 112 | II | **Ember Bridge** (piers 146 and 160) |
| 150, 240 | 96 | III | basalt colonnades (24 wide, two rows) |
| 152 | 124 | I | cage lantern (hung, +111 to +119) |
| about 165 and 195 | 100-106 | I-II | **the twin falls** (from the pour heads into the lava ring) |
| 168, 225 | 128 | II | VentBays |
| 160-200 | 86-98 | III | **Lavafall Dam** (the lead's low section, along -20 to +20) |
| 180 | 98 | I | **Great Crucible** (lead.angle) |
| 218 | 111 | II-III | **Obsidian Crown** |
| 228 | 118 | I | **Spare Ladle** (hung) |
| 250 | 112 | II | lava isle (a spot) |
| 120 (III), 255 (II) | | | the two alcoves |
| 140-250 | 134-154 | I | spires, densest (14 of 26) |

---

## 5. Colours

### 5.1 Palette (BiomePalette[6], unchanged)

| key | colour | use |
|---|---|---|
| cliff | (94, 70, 72) #5E4648 | the black wall, spires, stacks, stalactites, bridge piers, crust bands and plates |
| cap | (122, 84, 70) | calm cap tops (`capTop = "cap"`), alcove ledges, host cubes (unseen) |
| pop (accent) | (255, 74, 31) | the animal spots' pads |
| glow, glowNeon | (255, 90, 10); Neon renders #FF6D00 (measured) | falls, cracks, spills, sluices, mouths, slots, veins, fissures |
| oreNeon | (255, 74, 31); Neon renders #FF3300 (measured) | ember balls (splashes, drapes, spires, stalactites, drips, ladle) |
| back3, back4, back5 | #A8401A, #D9641E, #F29A3A | the backdrop; back5 is the Ember Line |

### 5.2 The model

A vertical face is lit by Ambient (234, 224, 218), a top by Ambient + 0.3 x ColorShift_Top, a bottom by Ambient + 0.3
x ColorShift_Bottom (the b04 critic's model, linear, exposure 0, before the grade). Expect the screen about 0.03 lower
than the model. The grade is a starting point (18).

### 5.3 Secondary colours (`B06.colors`)

BiomeBuild's keys first (critique 1: without them `Kit.dress` sets a nil colour and the shell stops):

| key | colour | use |
|---|---|---|
| ceiling | (94, 70, 72) | the slab's underside (the palette wall, tiled) |
| plate | (206, 192, 182) | the name plates and their corners (ash; under the crust) |
| plateText | (255, 188, 120) | the names |
| recess | (132, 104, 96) | `Biome.alcove`'s recess (slag's value, +0.11 over the black wall) |

The biome's own (each steps 0.08 or more in Oklab L from what it stands against, or is a light or Neon):

| key | colour | lit vertical L | stands against | use |
|---|---|---|---|---|
| ashRock | (132, 112, 108) | 0.515 | black wall 0.386 | wall II |
| ash | (206, 192, 182) | 0.747 | both walls | cap lips, stack caps, column tops, gauges, fissure crusts, ash flakes |
| iron | (120, 106, 106) | 0.492 | back4, ceiling | crucible, pour heads, spouts, chains, plates, gates, straps, pipes, plaques, ladle, lantern |
| ironLight | (156, 138, 132) | 0.593 | back3 | rim, merlons, rivets, ladle rim and lugs, wheels, hubs, pipe bands, alcove arches |
| hot | (232, 120, 52) | 0.639 | iron | the belly's band, splash rings, the dam's crest band, bubbles |
| lava | (238, 110, 40) | 0.660 (top) | cap, cliff | lava panels, splash and pool octagons, the crown's pool |
| damStone | (156, 118, 100) | 0.549 | black wall | the dam |
| obsidian | (90, 80, 98) | 0.409 | ash rock 0.515 | the crown |
| sheen | (176, 168, 182) | 0.678 | obsidian | the crown's facets |
| bridgeStone | (176, 150, 134) | 0.634 | ash rock | the bridge's deck and parapets |
| slag | (132, 104, 96) | 0.497 | black wall | colonnade columns, the isle, floor I patches and rims |
| emberRock | (150, 84, 62) | 0.478 | both walls | cooled drapes (each carries a glowNeon crack) |
| smoke | (120, 108, 112) | | | particles only |
| cream | (255, 236, 210), Neon | white (fit) | | cores, mouths' cores, molten top, lantern bulb, the dam's sill, the crown's hot spot |
| lightHot, lightWarm, lightEmber, lightLantern | (255, 200, 140), (255, 150, 75), (255, 128, 64), (255, 176, 110) | | | the lights' colours only |

### 5.4 The value ladder per level

| level | the wall | brightest plain | the Neon | the light |
|---|---|---|---|---|
| III | black wall 0.386 | damStone 0.549, ash lip | cream sill and cores, glow sluices, cracks, spills | yellow-white, 1.8 |
| II | ash rock 0.515 | bridgeStone 0.634, hot | the falls, vent slots, cracks | orange, 1.3 to 1.4 |
| I | backdrop 0.47 / 0.59 / 0.70 behind spires at 0.386 | the Ember Line 0.701 | ember balls, the molten top, the lantern | ember red, 0.9 to 1.2 |

### 5.5 Neon

| Neon | part colour | renders | status |
|---|---|---|---|
| glowNeon | palette glowPart | #FF6D00 | measured (CP1) |
| oreNeon | palette orePart | #FF3300 | measured (CP1) |
| cream | (255, 236, 210) | white | calculated (the fit clips every channel over 133); **measure at the first capture** |

v002's `GlowExempt` is dropped: only Biome04's own glow check reads it.

---

## 6. The lead: the Great Crucible in three sections

`lead.angle` 180. One Model `GreatCrucible` in Heroes (Atomic, LF_AllowFloat and LF_AllowBury). Every part has
`Element = "lead"` and `Section` "high", "mid" or "low". **Its frame:** `Kit.frame(cfg, 180, 98, band bottom)`:
"along" is clockwise, which at the south is **west** (along < 0 is east), "in" is toward the pit (north), "up" is band
studs (critique 17).

### 6.1 High: the crucible (level I's focal point; every part `Hung`)

| part | heights | size | colour |
|---|---|---|---|
| foot | +101 to +103 | octagon 12 | iron |
| lower belly | +103 to +105 | octagon 22 | iron |
| belly | +105 to +110 | octagon 28 | iron |
| hot band | +107 to +108.2 | octagon 28.8 (0.4 proud), CutOK | hot |
| belly cracks, 8 | +105 to +107 and +108.2 to +110, stepped 1.5 along the flat | 1.2 wide, 0.6 proud, CutOK | glowNeon |
| rim | +110 to +113 | octagon 30 | ironLight |
| rivets, 12 | centred +111.5, two per flat on the six flats without a spout | 1 x 1 x 1, half sunk | ironLight |
| molten top | +113 to +113.4 | octagon 24 | cream |
| merlons, 4 | +113 to +115 on the diagonal flats, outer face flush | 4 x 2 x 2 | ironLight |
| chains, 4 | from the merlons' tops (+115) to the plates | 2 links each | iron |
| ceiling plates | +119 to +120 | 6 x 1 x 6 | iron |
| spouts, 2 | along 15 to 23, in -5 to 1, +110 to +112; a glowNeon strip 2 wide on top (+112.2, CutOK) | | iron |
| pour heads, 2 | along 23 to 29, in -5 to 1, +104 to +113 | 6 x 9 x 6 | iron |
| mouths | on the heads' pit face: glowNeon 4 x 5 (+106 to +111), cream core 2 x 3 (+107 to +110) 0.2 in front; CutOK | | |
| head chains | +113 to +119, 3 links each, and plates | | iron |

- Critique 8: the cracks are 0.6 proud against the band's 0.4 and are broken at the band, so no two faces share a
  plane; every core stands 0.2 in front of its own sheet.
- The cut: no stop reaches +101; the bowl is 12 to 30 across.

### 6.2 Middle: the twin falls (levels II and I)

- **Falls:** along +-23 to +-29, in -5 to 1 (6 x 6, critique 5; ring about 100 to 106), glowNeon, from floor II
  (+42.667) to +105, their tops inside the pour heads (`EdgeOK`). World: the east fall at about 165, the west at
  about 195, ring 103 at the middle.
- **Cores:** cream, 2 wide, 0.2 proud on the pit face, to +104 (CutOK).
- **Crust bands:** cliff, 6.8 x 1 x 6.8 (0.4 proud all round) at +54, +66, +78, +90 (CutOK): the fall reads as flowing.
- **Splash at each foot:** a lava octagon 10 (+42.667 to +43.467) and a hot octagon 8 (to +44.0) round the fall (6
  would hide inside the 6 x 6 fall); three oreNeon ember balls 1.5, half sunk in the lava's top, 0.75 clear of the fall.
  Tops at +44.0 or under (rule 1).
- **Seen:** the east fall at x 0.24 from the dirt up at every level II stop (from row 0.30 at +75.3, from 0.44 at
  +60); at level III it rises over the black wall's lip (row 0.43 at +32.7) to the frame's top. The lava ring itself is
  never seen from a stop (critique 20): level II's dirt covers it and level III's eye is under it; the splashes'
  particles rise over the lip.

### 6.3 Low: the Lavafall Dam (level III's focal point; critique 23, 25)

One block, along -20 to +20, in 0 to 9 (face at ring 89 at the middle), +0.4 to **+44**, damStone. Its back is at in 0
(ring 98), 2 studs inside the black wall's shell at the middle and inside it where the wall turns at sides 165 and 195,
so no gap shows at the corners. It is the lead's body, not a wall piece; its insets are flat paint on its face:

| inset (on the face, CutOK) | heights | width | proud | colour |
|---|---|---|---|---|
| sluice sheets at along -12, 0, 12 | +0.4 to +32 | 6 | 0.2 | glowNeon |
| sluice cores | +0.4 to +32 | 2 | 0.2 more | cream |
| gate frames | +32 to +40 | 8 | 0.2 | iron |
| gate mouths | +33 to +39 | 4 | 0.2 more | glowNeon |
| mouth cores | +34 to +38 | 2 | 0.2 more | cream |
| the sill, across the dam | +40 to +41 | 40 | 0.2 | cream |
| the crest band | +42 to +44 | 40 | 0.2 | hot |
| valve plates at along +-18 | +34 to +38 | 4 | 0.2 | iron |
| valve hubs | +35 to +37 | 2 | 0.2 more | ironLight |

- **Pools** on floor I in front of each sluice, centred 5 in front of the face: a lava octagon 10 (+0.4 to +0.8) and a
  glowNeon octagon 6 (to +1.0).
- No footing step, no wings, no towers. The dam's top (+44) and its insets keep every edge outside the windows of rule
  2 or flat.
- **Seen** (calculated): at +32.7 the crest at row 0.43, the sill 0.46, the mouths 0.49 (x 0.31 to 0.41); at +17 the
  crest 0.32, the sill 0.35, the mouths 0.37 to 0.38; at +1 the whole dam, crest 0.20, mouths 0.25. The glow sits in
  +32 to +44, just over the shallowest level III dirt.
- **Light 5** (DamLight) in front of the middle gate, (0, +36, in 12) = ring 86.

---

## 7. The heroes

### 7.1 Obsidian Crown (218, ring 111; levels II and III, right of the animal)

Frame `Kit.frame(cfg, 218, 111, band bottom)`.
- **Island:** obsidian octagon 28, +42.667 to +43.667 (ring 97 to 125 on its axis).
- **Pool:** lava octagon 12, +43.467 to +43.867; **hot spot** cream octagon 4 to +43.967 (CutOK).
- **Spikes:** seven 6 x 6, upright (no lean; critique 15), on a radius of 10 at 25.7 + 51.4 k degrees from the pit
  side; each square turned to face the middle (its rotation snapped to the nearest quarter turn). Neighbours 0.6 apart
  at their inner corners; 0.52 or more from the pool (calculated). The back spike's far face is at ring 124, 4 inside
  the foundry wall.
  - three tall at the back: body to +109.667, tip 4 x 4 to +111.667, point 2 x 2 to +113.667;
  - four short at the front: body to +83.667, tip 4 x 4 to +85.667 (both edges in the +83.3 to +86.6 window).
- **Sheen:** a facet 2 wide, 0.2 proud, on each body's face toward the pit (CutOK).
- **Light 6** (CrownLight) at +46 over the middle; an ember emitter at +44.4.
- **Spot** CrownRim on the island's top in the front gap (out 12.5), 0.42 clear of the nearest spikes.
- **Seen:** x 0.59 to 0.60. At +75.3 the short tops at row 0.45, the tall at 0.31; at +60 rows 0.35 / 0.22; at +43.7
  the whole crown, rows 0.13 to 0.51; at +32.7 rows 0.08 to 0.44; at +17 0.08 to 0.34. Clear of the phone's title and
  card.

### 7.2 Ember Bridge (piers 146 and 160, ring 112; level II, left; R4)

Frame: the chord's middle at the band's bottom, +X from the pier at 146 to the pier at 160 (chord 27.30), +Z toward
the pit.
- **Piers:** two 10 x 10, cliff, +42.667 to +83.333 (one size, no step; critique 24).
- **Deck:** bridgeStone, 8 wide, **+83.333 to +85.333**, from 4 past each pier to a broken gap 6 wide in the middle:
  each half a main piece and a jag 2 long and 5 wide offset 1.5 (the -X end's toward the pit, the +X end's away).
- **Parapets:** 1 x 1 on the main pieces, +85.333 to **+86.333**.
- **Drips:** three oreNeon balls 1.5 under each broken end, touching the deck's underside (critique 14).
- **Light 7** (BridgeLight) under the gap at +81; spot BridgeDeck on the +X half at along 11.
- **Seen (calculated, R4):** at +75.3 the deck at rows 0.43 to 0.44, 3.7 degrees up; at +60 rows 0.29 to 0.33; at
  +43.7 rows 0.14 to 0.22; always x 0.02 to 0.19. So it reads at all three; no causeway.
- The piers stand 2.6 clear of the east fall and the splash ring 0.9 clear of pier B (calculated).

### 7.3 Level I's flanks (hung, the Floating folder)

- **Spare Ladle** (228, ring 118): body iron octagon 10 (+102 to +108), rim ironLight octagon 12 (+108 to +110), a pour
  lip 6 x 2 x 6 toward the pit (6 across; critique 17) with an oreNeon ember ball 2 on its tip, two lugs 2 x 3 x 2 on the
  rim (+110 to +113), chains to ceiling plates 4 x 1 x 4. **Light 8** inside (+107), a smoke emitter over it (+110.6).
  Seen at +100 x 0.67, rows 0.44 to 0.50; at +75.3 rows 0.29 to 0.36.
- **Cage lantern** (152, ring 124): an iron floor 6 x 1 x 6 (+111 to +112), four corner bars 1 x 1, a cream bulb 2 x 2 x
  2 at +114, an iron cap (+116 to +117), a chain and a plate. **Light 9** in the bulb. Seen at +100 x 0.10, rows 0.39 to
  0.43.

---

## 8. The walls, alcoves and animal spots

### 8.1 Wall III, the black wall (ring 96, level III)

Everything here below +40.7 is flat paint (0.6 or less proud); proud detail only in +40.7 to +44.
- **Cracks** (21 sides): glowNeon 1.2 wide, 0.4 proud, from the floor (+0.4) to +30, +34 or +38; vertical runs of 4,
  6 or 8 (seeded, `seed + n`), each joined to the next by a level jog of 2 toward the side's middle and back. No two
  pieces overlap. `fitsSpan()` checks each crack's whole run.
- **Drapes** (7, at 15, 45, 75, 105, 255, 285, 330): emberRock 5 wide, 12 to 16 tall, hanging from under the cap
  (+38.667), 0.4 proud; a step 3 wide and 2 tall under it; a glowNeon crack 1.2 wide 0.2 in front; two oreNeon studs
  (balls 1.5, centred on the wall face) under the slab's ends.
- **Spills** (6: 63.6, 136.6, 207, 228.6, 266.6, 318.6; critique 2 moved 156.6 to 207): glowNeon 3 wide, 0.4 proud, a
  cream core 1 wide 0.2 in front; three pieces each: on the cliff (+0.4 to +38.667), on the cap's face (ring 95, +38.667
  to +42.667), and over the lip from ring 94.6 back to the lava ring's edge (97.5) at +42.667 to +43.067, its core on
  top to +43.267 (flush with the lava, no shared plane).
- **Basalt colonnades** at 150 and 240 (critique 2: two rows, 24 wide): five columns each, `{ along, width, proud, top }`
  = { -10, 4, 4, 41 }, { -5, 6, 6, 43.667 }, { 0, 4, 4, 42 }, { 4, 4, 6, 43 }, { 9, 6, 4, 41.5 } (mirrored at 240), slag
  from the floor with a 1-stud ash top. Wall-mounted for the cut rule; every top in +40.7 to +44 (asserted).
- **AlcoveIII** at 120: `Biome.alcove`, ledge top +1.0 (rule 1), recess 0.4 and arch 0.6 proud (flat).
- Dropped from v002: the six spot-less alcoves, the VentBay grille and the CrackLamp with lights 10 and 11 (critique 2,
  3, 9, 22).

### 8.2 Wall II, the foundry wall (ring 128, level II)

Below +83.3 everything is flat paint, except vertical pipes whose ends are outside the windows.
- **Straps:** iron 32 wide, 1.2 tall, **0.6 proud** (flat), at +54 and +72 on sides 150, 165, 180, 195, 210, 225, 255,
  three rivet balls (1) on each.
- **ValveBays** at 135, 237, 345 (14 wide; critique 2): two iron pipes 4 x 4 at along +-5 from floor II to +85.333 (into
  the cap, flush with floor III), ironLight bands round them (+56, +70; CutOK); between them an iron plaque 6 x 8 (+60 to
  +68, 0.4 proud), a wheel 4 x 4 (+61 to +65) and an ash gauge 2 x 2 (+65.5 to +67.5), each 0.2 in front of the plaque.
- **VentBays** at 168 and 225 (critique 2: 172 crossed a corner): an iron plate 8 x 10 (+57 to +67, 0.4 proud), three
  glowNeon slots 6 x 1 0.2 in front.
- **Cracks** on 18 sides (to +74 or +80) and **drapes** on 7 (emberRock 6 wide, 14 to 18 tall, from under the cap at
  +81.333), as wall III.
- **AlcoveII** at 255: ledge top +43.667 (rule 1), recess and arch flat.

### 8.3 Wall I and the spire field (ring 160 and 128-160, level I)

- **Bands** (top first): back3 2 (+118 to +120, tiled), **back5 8 (+110 to +118, the Ember Line)**, back4 8 (+102 to
  +110), back3 the rest (+85.333 to +102, tiled). 2 + 8 + 8 + (104/3 - 18) = 104/3 (critique 19).
- **Spires** (26; 14 in 140-250; at least 14 apart centre to centre, 9 from the spots, 13 from the stacks; the list is
  in the config): one 8 x 8 body from +85.333 to **+109.333** (no step ledge in the level I window; rule 1), a 6 x 6 step
  to +111.333, a 4 x 4 step to +113.333, a 2 x 2 point to +115.333 ("low"; "ball" adds an oreNeon ball 1.5 to
  +116.833) or +117.333 ("tall"). Each turned to face the axis. Every top at +118 or under (asserted; critique 6).
- **Smoke stacks** (150, 190, 232, 300): 6 x 6 to +109.333, an ash cap 8 x 8 to +111.333, smoke from +112.
- **Seen:** at +100 the Ember Line at rows 0.44 to 0.47 behind the spire points.

### 8.4 Animal spots (11; critique 3)

| spot | where | top |
|---|---|---|
| AnimalSpot_Alcove1 (AlcoveIII) | wall III at 120 | +1.0 |
| AnimalSpot_Alcove2 (AlcoveII) | wall II at 255 | +43.667 |
| CinderEast, CinderWest, CinderNorth | 160 ring 78, 205 ring 76, 330 ring 80 (8 or more off the yards and the dam's pools; critique 16) | +0.4 |
| CrownRim | the crown's island, front gap | +43.667 |
| LavaIsle | 250, ring 112, slag octagon 10 | +44.0 |
| BridgeDeck | the bridge's +X half | +85.333 |
| SpireEast, SpireWest, SpireNorth | 165, 240, 20 at ring 144 | +85.333 |

WorldChecks wants 8 to 12. None is on a fall, spill, sluice or pool.

---

## 9. Flow

1. **The twin falls** (about 165 and 195) from the pour heads to the lava ring.
2. **The lava ring:** 24 plain lava panels (`Kit.ringSolid`, ring 97.5 to 127, +42.667 to +43.067; the model carries
   LF_AllowOverlap: it is a floor layer the heroes stand in); per side a glowNeon vein 2 wide, 0.2 proud (radial 100 to
   107, a jog of 5 at 107 to 109, radial 109 to 118, seeded); 30 crust plates (cliff, 4 to 8 across, 0.3 proud, centres
   ring 104 to 120, seeded); 20 hot bubbles (balls 1.2 to 2.4, half sunk).
3. **The dam's three sluices** down the black wall to three pools on floor I.
4. **Six spills** over the black wall's lip.
5. "The crucible pours into the lava ring, and the dam lets it down the black wall."

---

## 10. The ceiling

- **Ceiling:** palette wall colour with our tile (`ceilingTile`).
- **Fissures** (6, at 150, 175, 215, 245, 110, 290 on rings 140 to 142): stepped glowNeon runs 1.2 wide, 0.4 deep
  (+119.6 to +120), each run along or across its frame; ash crust plates 2 wide, 0.6 deep along both sides of each run
  longer than 6.2 (trimmed 2.6 at each end so no two meet); three oreNeon drips 1.5 under the first runs, touching the
  fissure.
- **Stalactites** (10, v002's floating chunks became these; critique 14): 10 x 10 (+120 to +116), 8 x 8 (to +112), 6 x
  6 to the tip (+106 or +108), a glowNeon plate 6 x 0.4 x 6 under the tip and an oreNeon ball 3 under the plate (lowest
  +102.6). Places with rings in the config.
- **Counterweights** (4, at 145, 200, 248, 300): iron 6 x 4 x 6 at +107 to +111 on a 4-link chain from a ceiling plate.
- **Keep-out:** nothing in 165 to 195 inside ring 115 (the crucible's column; critique 16). Every ceiling piece is 4.8
  or more from every other high piece (calculated).
- **Smoke and ash:** three slow smoke sheets (hosts at +110: 160, 235, 290), two ash falls (+116: 175, 225).

---

## 11. The fall view and the pass

From 10 above the shovel, 14 north, 37.6 degrees down (v002's numbers; the geometry they rest on is unchanged):
1. **"Lava pouring into a lava ring":** the two falls are the brightest lines ahead (x 0.39 to 0.40 and 0.60 to 0.61),
   into the lava ring's orange arc (x 0.27 to 0.73).
2. **The dam between them:** its hot crest band and cream sill, three gate mouths, the sluices down its face.
3. **The crown** at the right on the orange ring; its right third under the desktop's right fifth.
4. **The top edge:** the spire field's ash lip and the spire points against the Ember Line.
5. **The pass:** floor I under the black wall: the three pools, the vent sparks, the colonnades.

The crucible is never in a fall frame (above the top edge). The world cannot change that.

---

## 12. The stop frames (calculated)

Desktop 16:9, side 5, 4-stud animal (x 0.43 to 0.59, top row 0.37). Rows from the top; the dirt's far edge is at row
0.51; anything lower is under the dirt.

### 12.1 Level I (dirt to ring 160)

| stop | left | centre-left: the focal point | right |
|---|---|---|---|
| **+100** | lantern (x 0.10, rows 0.39-0.43); pour head E (0.24, 0.42-0.49); stalactite 150 (0.09, 0.49) | **crucible rim, molten top, merlons** (x 0.36, rows 0.43 rim top); belly to the dirt (0.46-0.51) | ladle (0.67, 0.44-0.50); spire points and the Ember Line across (0.44-0.47) |
| +93 | lantern (0.34-0.38); pour head E (0.37-0.43) | **whole crucible** (rim 0.38, foot 0.46) | ladle (0.40-0.46) |
| +86.3 | lantern (0.29-0.33); pour head E (0.32-0.38) | crucible (rim 0.34, foot 0.42); pour head W (x 0.45, 0.38) | ladle (0.36-0.42) |

Focal point: the rim at 180, x 0.36, outside the patch at every stop.

### 12.2 Level II (dirt to ring 128) — **+75.3 is the new shallowest stop**

| stop | left | centre-left: the focal point | right |
|---|---|---|---|
| **+75.3** | **bridge deck** (x 0.02-0.19, rows 0.43-0.44, 3.7 degrees up); lantern (0.10, 0.21-0.25) | **the whole crucible** (x 0.36: rim 0.26, belly 0.28, foot 0.34); pour head E (0.24, 0.24-0.30); fall E from 0.30 to the dirt; fall W (x 0.45) above the animal | crown: short tops row 0.45, tall points 0.31 (x 0.59-0.60); ladle (0.67, 0.29-0.36); the foundry wall's top 0.46 |
| **+60** | bridge deck (0.29-0.33) | crucible (rim 0.16, belly 0.16, foot 0.24); fall E (0.44 at +70, to the dirt) | crown (short tops 0.35, tall 0.22); ladle (0.20-0.27) |
| +43.7 | bridge (0.14-0.22) | the falls carry it: fall E from 0.32 (at +70) down; the crucible at the top band (rim 0.05, foot 0.13) | whole crown (0.13-0.51) |

The +75.3 frame is the best level II frame (critique 25): the crucible beside the animal from foot to merlons, the
bridge on the left, the crown's points on the right.

### 12.3 Level III (dirt to ring 96) — **+32.7 is the new shallowest stop**

| stop | left | centre-left: the focal point | right |
|---|---|---|---|
| **+32.7** | bridge (rows 0.04-0.14); fall E rising over the lip (x 0.24, from row 0.43 to the top) | **the dam's glow band** (x 0.31-0.41): crest 0.43, sill 0.46, mouths 0.49; the black wall's lip at 0.45 | crown (x 0.59, rows 0.08-0.44); colonnade 240's tops (0.75, 0.43); the Ember Line high (0.16-0.20) |
| +17 | fall E (0.12 at +70 to the lip) | **dam**: crest 0.32, sill 0.35, mouths 0.37-0.38, sluices below | crown (0.08-0.34) |
| +1 | | **whole dam**: crest 0.20, mouths 0.25, sluices to the dirt | crown (top band to 0.24) |

At +32.7 the dam's crest, sill and mouths stand 0.3 to 11 over the dirt; every one is a flat inset (0.2 proud) on the
dam's face, which rises 11.3 over the dirt as a wall.

### 12.4 Other animals and the phone

- **10-stud animal** (x 0.44 to 0.59, top row 0.30): everything moves down about 0.10; the crucible's east half, pour
  head E and fall E stay left of it; the crown and the ladle right.
- **Phone:** crucible x 0.33 to 0.43, ladle 0.62 to 0.66, lantern 0.15 to 0.18, crown 0.59 to 0.64, bridge 0.12 to
  0.26: none under the title or the card at the stops above (v002's phone numbers; the places that changed moved less
  than 0.01 in x).

---

## 13. Light per level (critique 4, 9; R6)

Nine PointLights, shadows off, all on the lead and the heroes, plus the landing's: **10 of 12**, two spare for the
council's fix round. Each bulb is `Biome.light`'s 1-stud Neon cube made **unseen** (Transparency 1) at the point the
light comes from; `B6.cutRisks` skips transparent parts, so no glowing dot shows and none is cut. Positions in the
lead's frame are (along, up, in).

| # | name | level | where | colour | range | brightness |
|---|---|---|---|---|---|---|
| 1 | MoltenTopLight | I | lead (0, +115, 0) | lightWarm | 26 | 1.0 |
| 2 | UnderFootLight | II | lead (0, +98, 0), under the foot | lightWarm | 24 | 1.4 |
| 3 | PourHeadLightE | I | lead (-26, +108.5, 2.5), before the east mouth | lightEmber | 20 | 1.2 |
| 4 | PourHeadLightW | I | lead (26, +108.5, 2.5) | lightEmber | 20 | 1.2 |
| 5 | DamLight | III | lead (0, +36, 12), ring 86 before the middle gate | lightHot | 30 | 1.8 |
| 6 | CrownLight | II | crown (0, +46, 0) | lightWarm | 26 | 1.4 |
| 7 | BridgeLight | II | under the bridge's gap, +81 | lightWarm | 22 | 1.3 |
| 8 | LadleLight | I | inside the ladle, +107 | lightEmber | 18 | 1.0 |
| 9 | LanternLight | I | the lantern's bulb, +114 | lightLantern | 18 | 0.9 |

`B6.build` asserts lights (the landing's included) <= `limits.lights` (12). Mood without shadows: ColorShift_Bottom
(255, 140, 60) warms every underside; ColorShift_Top (170, 140, 120) keeps tops ashy.

---

## 14. Level marks

1. **Three walls, three looks:** the black wall with its dam, cracks and spills (III); the ash-rock foundry wall with
   straps and bays (II); the bright banded backdrop behind dark spires (I).
2. **Two ash lips** (`capTop = "cap"`, `capLip = 2`, `capLipColor = "ash"`): the black wall's top (+42.667) and the
   foundry wall's (+85.333). From +32.7 the lower lip is at row 0.45; from +75.3 the upper at 0.46.
3. **The flow steps once per level:** sluices (III), falls (II), the crucible (I).
4. `nextMarker.neon[6] = { "glowPart", 1 }`: biome 5's notch shows Ember Core's glow before it opens.

---

## 15. The kit (floor I)

All flat: every part 0.6 or less thick, tops +0.8 to +1.0 (rule 1). ReplicatedStorage.WorldKit.EmberCore, round rows.

| model | parts |
|---|---|
| VentPlate | iron plate 8 x 0.4 x 8, three glowNeon slots 5 x 0.2 x 1.2 |
| CinderPatch | slag 12 x 0.2 x 8, two glowNeon crack strips |
| SlagPool | slag rim 12 x 0.2 x 12, lava 9 x 0.2 x 9, glowNeon 4 x 0.2 x 4 |

Groups: **VentYard** (VentPlate, CinderPatch at along 11, out 2, turned 15) at 140, 228, 300, 45 on ring 80;
**PoolCorner** (SlagPool, CinderPatch at along -13, out -1, turned -20) at 110 and 255 on ring 82. Spark emitters over
the vent plates at 140 and 228 (+1.4). v002's SlagHeap, CrackBlock, LavaPool, BasaltStump, AshPile and SpireYard are
dropped (flat tops in the windows; critique 24).

---

## 16. The backdrop

Four bands on ring 160 (8.3), plain colour, back3 tiled. The Ember Line (back5, +110 to +118) is the brightest plain
colour and never Neon. The spire points (+115.3 to +117.3) stand in front of it.

---

## 17. Particles (25 emitters; critique 18; R6)

Every end size 0.8 or more. The generator asserts for every emitter that rises (emitted up, or spread over 90): host +
lifetime x speed (+ half an upward acceleration x lifetime squared) + half the end size <= ceiling - 4 (+116).

| set | count | host | spec |
|---|---|---|---|
| lava embers | 4 | lava ring at 153, 205, 235, 262 (ring 104), +43.6 | lavaEmbers, up |
| fall splashes | 2 | in front of each fall's foot, +44.6 | splash, up, falling back |
| sluice splashes | 3 | over the dam's pools, +1.6 | splash |
| pour sparks | 2 | under the mouths, +105.4 | pourSparks, down |
| molten smoke | 1 | over the molten top, +113.6 | ends +115.8 |
| crown embers | 1 | the crown's pool, +44.4 | crownEmbers |
| stack smoke | 4 | over the stacks, +112 | ends +116.0 |
| ceiling smoke | 3 | 160, 235, 290 at +110 | size 6 to 8, ends +116.0 (critique 18) |
| ash fall | 2 | 175, 225 at +116 | down |
| vent sparks | 2 | over two vent plates, +1.4 | |
| ladle smoke | 1 | over the ladle, +110.6 | ends +114.9 |

`B6.build` asserts emitters <= `limits.emitters` (30).

---

## 18. The ambience preset

In `gen/BiomeAmbience.luau` (spliced 2026-12-07) and recorded in `research/phase3/impl/b06_ambience.luau`. Every key of
the family is given (critique 12), so nothing is inherited from Sudsy Springs.

| key | value |
|---|---|
| ClockTime, GeographicLatitude, GlobalShadows | 12, 23.5, false (the underground rule) |
| Brightness | 0.3 |
| Ambient = OutdoorAmbient | (234, 224, 218) |
| ColorShift_Top / Bottom | (170, 140, 120) / (255, 140, 60) |
| EnvironmentDiffuseScale, EnvironmentSpecularScale, ExposureCompensation | 0, 0, 0 |
| Atmosphere | Density 0.22, Offset 0, Color (130, 64, 46), Decay (80, 38, 30), Glare 0, Haze 0.2 |
| grade | Brightness 0, **Contrast 0.05, Saturation 0.08 (a starting point)**, Tint (255, 250, 245) |
| Bloom | Intensity 0.7, Size 24, Threshold 1 |

Critique 13: the family is now 0.12 to 0.16 in contrast. 0.05 is a starting point for a dark biome; tune it at the
first capture against Sudsy Springs and Glow Circuit, and measure the wall's render then.

---

## 19. Streaming

`ModelStreamingMode = Atomic` for `GreatCrucible`, `ObsidianCrown` and `EmberBridge` only. `atomic` is a set
(`{ GreatCrucible = true, ... }`; critique 10).

---

## 20. The budget (calculated estimate)

| part of the biome | parts |
|---|---|
| shell, trim, backdrop, landing (BiomeBuild) | about 380 |
| lead: high 89, mid 36, low 49 | 174 |
| crown 37, bridge 16, ladle 21, lantern 9 | 83 |
| wall III: cracks about 190, drapes 35, spills 42, colonnades 20 | about 287 |
| wall II: cracks about 160, drapes 35, straps 56, valve bays 27, vent bays 8 | about 286 |
| spires 113, stacks 12 | 125 |
| lava ring: panels 72, veins 72, plates 30, bubbles 20, hosts 4 | 198 |
| floor I groups 40, spark hosts 2; alcoves 6, isle 4, spot pads 11 | 63 |
| ceiling: stalactites 50, counterweights 24, fissures 64, haze hosts 5 | 143 |
| light bulbs | 9 |
| **total** | **about 1,750 parts** (the cracks vary with the seeded steps, +-60) |

Lights 10 (cap 12). Emitters 25 (cap 30 by R6, 40 by the budget). Instances about 2,200 (mobile cap 10,000).

---

## 21. Config and splices

`gen/ConfigB06.luau` holds every number: the shell keys (`terraces`, `capTop`, `capLip`, `capTopTile`,
`capLipColor`, `cliffColors`, `backdrop`, `trim`, `nameSides`, `wallMargin`), `drop` (stops, reach, thin, wallGap,
walls, edges, flat, minStep, wallStuds), `hangFloor`, `hangThin`, `clear`, `smokeClear`, `colors`, `atomic`,
`heroesOnly`, `limits`, `lead`, `crown`, `bridge`, `ladle`, `lantern`, `wallThree`, `wallTwo`, `alcove`, `alcoves`,
`alcoveLedge`, `spots`, `isle`, `spireField`, `lava`, `ceiling`, `kit`, `groups`, `placements`, `vents`, `ventUp`,
`texture`, `host`, `particles`.

Splices (made 2026-12-07, minimal, LF kept):
1. `gen/WorldConfig.luau`: `Shared.nextMarker.neon[6] = { "glowPart", 1 }`; `Config.BuiltBiomes = 6`; a BIOME 6 banner
   and `Config.B06 = require(script.Parent.ConfigB06)` after `Config.B05`. With `BuiltBiomes = 6` SharedBuild moves the
   bottom cap under biome 6 (with biome 7's cracks), raises biome 5's notch back by the next-biome marker and draws the
   marker in biome 6's glow; the rail, ruler, BiomeReveal and checks reach biome 6. Nothing of biomes 1 to 5 changes
   otherwise.
2. `gen/Dev.luau` MODULES and `gen/_load.luau`'s list: `ConfigB06` after `ConfigB05`, `Biome06` after `Biome05`.
3. `gen/BiomeAmbience.luau`: "EmberCore" appended to `Ambience.order`; the preset after SudsySprings.
4. BiomeZones and BiomeRevealData are generated in Studio from `Ambience.order` and `BuiltBiomes`; no source edit.

---

## 22. The generator (`gen/Biome06.luau`)

### 22.1 Outline

1. Helpers (Biome05's, local there): `look` (Neon for glowNeon, oreNeon, cream), `ball`, `rows`, `roundKit`, `atomic`,
   `sideOf`, `fits`, `emit` (with the rising check), `host`, `lamp` (the unseen bulb). New: `span` (a box between
   ranges of a frame), `octagon`, `flatOf` (a frame on an octagon's flat), `chain`, `fitsSpan`, `walls`, `sideModels`
   (one model per flat side of a wall), `crack`, `drape`, `spot`.
2. `B6.build(cfg)`: the shell and the landing (BiomeBuild); folders Heroes, Props, Flow, Floating, Markers, Lights;
   `lead`, `crown`, `bridge`, `flanks` (ladle and lantern) always; unless `heroesOnly`: `wallThree`, `wallTwo`,
   `spireField`, `lavaRing`, `floorOne` (Biome.groups and the spark hosts), `animalSpots`, `ceiling`. Then
   LF_AllowFloat and LF_AllowOverlap on every bulb, the light and emitter asserts, and `Biome.markers`.
3. Asserts in the build: colour keys; octagons and spans have size; chains are whole links; every wall piece fits; the
   colonnades' tops are in their window; spire and crown tops at +118 or under; the hung pieces at +101 or higher; the
   rising particles end by +116; lights <= 12, emitters <= 30.

### 22.2 `B6.cutRisks(root, cfg)` (dev; changes nothing)

Returns a list of strings: the cut rule (3.2), the edge rule (3.4) and the hung pieces (3.5), over Heroes, Props, Flow,
Lights and Floating. Attributes read: `CutOK`, `EdgeOK`, `Hung`, `Across`. **Acceptance: an empty list.**

### 22.3 Builder features

None new. BiomeBuild's `terraces`, `cliffColors`, `capTop`, `capLip`, `capLipColor`, `capTopTile`, `backdrop.bands`,
`trim`, `Biome.light`, `Biome.groups`, `Biome.onWall` with `along`, `Biome.alcove`, `Biome.emitter`, the landing.

---

## 23. Checks and acceptance

1. `Dev.run("biome", 6)` builds with no assert.
2. WorldChecks ALL CHECKS PASS: 0 parts in the dig cylinder, 0 overlaps, markers (BiomeNameplate 5, ElevatorStop 1,
   BiomeLanding 1), **11 AnimalSpots** (8 to 12), the audit (float, bury, pivots).
3. `budgetReport`: lights 10, emitters 25, under the mobile caps.
4. `B6.cutRisks` empty.
5. FloorEdges "B06: L1 clear; L2 clear; L3 clear".
6. Captures with DropShots (tilt 15, side 5): the fall to +17, a pass, and the stops **+100, +93, +75.3, +60, +43.7,
   +32.7, +17, +1** with the 4-stud stand-in; HUD zones drawn. Check the frames of 12 (focal points outside the
   animal).
7. The cream Neon swatch beside a glowNeon swatch (5.5).
8. Council: fall, pass, +100, +75.3, +60, +32.7, +17; median per criterion, bar 8.5.

---

## 24. Open questions

Answered from the code:
- **v002 #2, the trials:** settled by R5 (the stops above). No fallback frames.
- **v002 #4, the landing in the wide scan:** dropped. Level I ends at +100, under the deck (+102 to +104); FloorEdges'
  probe start is the world session's (critique 21).
- **v002 #5, the splices:** made (21).
- **v002's `drop.hangThin` +110.5:** now `hangThin = 110` at the top level (the ceiling's 2-stud grid; no stop reaches
  +101 any more).

Still open:
1. **The ring-64 caps** (v002 #1): BiomeBuild hangs terrace 1's cap 4 under its floor, so biome 5's deck cap reaches
   +124.4 to +128 in Ember Core's band and shares the pit-face plane with Ember Core's trim at ring 64. Ember Core's own
   floor I cap (to -3.6) ends inside the bottom cap's crust (-784 to -792) while `BuiltBiomes` is 6. Studio only, under
   the client's crust in every drop. A shared fix, or accept?
2. **The cream Neon** is fit-predicted white, not measured (5.5).
3. **The grade** (18): 0.05 / 0.08 against the family's 0.12 to 0.16; tune at the first capture.
4. **The bible's text** (2.2) and the heroes' places (25).
5. **Not run:** no Luau compiler here. The first `Dev.run("biome", 6)` is the compile check; the numbers above are
   calculated, not measured.

---

## 25. What changed against the bible

1. The cross-section is on the level lines (2.1).
2. The Lavafall Dam is the lead's low section at 180, one block with flat insets.
3. The crucible is level, 30 across at the rim, two spouts, two falls into the lava ring.
4. The Obsidian Crown at 218 on the lava ring; the Ember Bridge at 146 to 160 over it, its deck at +83.3 to +85.3.
5. The backdrop runs back3, back5 (the Ember Line, +110 to +118), back4, back3 from the ceiling down.
6. Two palette Neons plus a near-white cream.
7. Walls II and III carry flat paint only below the windows (rule 2); the bible's "riveted iron, valves and vents"
   become 0.4 to 0.6-proud straps, plaques and plates and vertical pipes.

---

## 26. The critique v002's 28 items and what v003 did

| # | item | v003 | where |
|---|---|---|---|
| 1 | Blocker: BiomeBuild reads `ceiling`, `plate`, `recess` | Fixed: all three in `B06.colors` (plus `plateText`) | 5.3 |
| 2 | Blocker: six wall pieces cross a corner | Fixed: CrackLamp dropped; wall II VentBay to 168 (10.71 of 16.35); wall III alcoves only at 120 (4.7); spill 156.6 moved to 207 (6.53); the dam is one block whose back is inside the shell (no wall pieces on 165 and 195); colonnades in two rows 24 wide (12.0 of 12.14); ValveBay at 135, 14 wide (7.0). Every wall piece calls `fits()` or `fitsSpan()` | 3.6, 8 |
| 3 | Blocker: 17 AnimalSpots | Fixed: two alcoves only; 11 spots | 8.4 |
| 4 | Major: bulbs in the air, inside the dirt's reach | Fixed: every bulb unseen (Transparency 1) where its light comes from; `cutRisks` reads Lights and skips transparent parts | 13 |
| 5 | Major: falls 4 deep in the config | Fixed: 6 x 6 (`inFrom -5`, `inTo 1`) | 6.2 |
| 6 | Major: spire points too high, off the grid | Fixed: one 8 x 8 body to +109.333, steps to +111.333 and +113.333, points +115.333 / +117.333, ball top +116.833; asserted at +118 or under. The critique's 10/8/6 steps at +93.3 and +101.3 are not used: they would be flat ledges in level I's window (rule 1) | 8.3 |
| 7 | Major: crossed squares make a star | Fixed: `octagon()` is four boxes; `Across` on each | 3.1 |
| 8 | Major: coplanar strips | Fixed: cracks 0.6 proud and broken at the band (0.4); every core 0.2 in front of its sheet; every proud value in the config | 6.1, 6.3 |
| 9 | Major: lights 10 and 11 off heroes; 12 of 12 | Fixed: dropped; 9 lights all on the lead and the heroes, 10 with the landing's | 13 |
| 10 | Minor: `atomic` a list | Fixed: a set | 19 |
| 11 | Minor: a Lead folder escapes the audit | Fixed: the lead is in Heroes; `cutRisks` reads Heroes, Props, Flow, Lights, Floating | 22.2 |
| 12 | Minor: config and splices missing | Fixed: `alcove`, `texture`, `host` in the config; the preset gives OutdoorAmbient and both scales; `_load.luau` spliced | 18, 21 |
| 13 | Minor: the grade's reason | Fixed as the critique asks: 0.05 is a starting point, tuned at the first capture against the family | 18 |
| 14 | Minor: loose hanging pieces | Fixed: the chunks became stalactites from the ceiling; the bridge drips and the fissure drips touch what they drip from | 7.2, 10 |
| 15 | Minor: crown spikes lean into the wall | Fixed: no lean; ring 111, radius 10; the back face at ring 124; the gap text says 0.6 at the inner corners | 7.1 |
| 16 | Minor: ceiling pieces without rings; spots in yards | Fixed: every ring in the config; 165-195 inside ring 115 free; Cinder spots at 160, 205, 330, 8 or more off the yards | 10, 8.4 |
| 17 | Minor: geometry and text slips | Fixed: the dam is +-20 with no wings or towers; mouths 4 x 6 (+33 to +39); stacks +109.333 with caps to +111.333; the crown island 1 tall; the ladle's lugs 3 tall; the lead's axes stated (along = west at the south); the pour-head mouths CutOK; the ladle's lip 6 x 2 x 6 | 6, 7.3, 8.3 |
| 18 | Minor: emitters 32; ceiling smoke too high | Fixed: 25; ceiling smoke at +110, size 6 to 8, ends +116 (asserted) | 17 |
| 19 | Minor: the spire points against back3 | Fixed: the critique's bands; the Ember Line +110 to +118 | 8.3, 16 |
| 20 | Minor: the lava ring is never seen from a stop | Fixed in the text: fall view only; at level III the falls rise over the lip and the splash particles show over it | 6.2, 9 |
| 21 | Minor: FloorEdges and the landing | Fixed: open question 4 dropped; the probe start is noted for the world session | 1.5, 24 |
| 22 | Blocker: wall dressing breaks rule 2 | Fixed: both walls carry flat paint (0.6 or less proud) below the windows; colonnade tops in +40.7 to +44 (asserted); straps 0.6; plaques, wheels, gauges, vent plates and slots 0.4 to 0.6; pipes vertical with their ends outside the windows; the six spot-less alcoves dropped; the two alcoves' ledges at +1.0 and +43.667; `cutRisks` checks the edge rule (R1, R3) | 3.4, 8 |
| 23 | Major: the dam under rules 1 and 2 | Fixed: one face plane, crest top +44, no towers, every inset 0.2 proud with its core 0.2 more | 6.3 |
| 24 | Major: tops 0.3 to 8 over the dirt | Fixed: the crown's island +43.667, pool +43.867; the isle +44; splashes +44.0; the dam's crest +44; one 10 x 10 pier; the floor I kit flat (+1.0 or under); floor III: no flat top in +86.6 to +108 | 3.3, 15 |
| 25 | Major: the frames at +75.3 and +32.7 | Fixed: both added (12.2, 12.3); the dam's glow in +32 to +44 (sill, mouths, crest band); the bridge deck at +83.333 to +85.333, reading at +75.3, +60 and +43.7 (R4) | 6.3, 7.2, 12 |
| 26 | Minor: the cap overhang under rule 2 | Left as it is (R2); `cutRisks` measures wall pieces in the cap's 4 studs from the cap's face | 3.4 |
| 27 | Minor: hung pieces under rule 2 | Ruled (R3): hung pieces keep `hangFloor` 101 and chunky bodies; `Hung` marks the crucible's high section | 3.5 |
| 28 | Minor: text and checks for the new rule | Fixed: the stop ranges (1.2), the slot table (1.3), the detail bands (8), section 12, the captures (23), FloorEdges' `levels()` cited | 1, 8, 12, 23 |

v002's section 26 (the v001 findings) stands; v003 reverses none of those decisions except where the table above says
so (the fallback frames, the BasaltOrgan, the alcoves, the lights 10 and 11, GlowExempt).
