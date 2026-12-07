# Biome 6, Ember Core: critique of build spec v002

Date: 2026-12-05. Adversarial critic. Target: `research/phase3/b06_ember_core_spec_v002.md` (952 lines). No other repo
file was changed.

## How I checked

- **Read:** the spec in full; the v001 critique; `impl/CP3B_BRIEF.md` (v3 section and the rules below it);
  `b05_fix1_council_v001.md`.
- **Code (it wins over the spec):** `BiomeBuild`, `Kit`, `Biome05` + `ConfigB05`, `FloorEdges`, `DropShots`,
  `WorldConfig` (Shared, nextMarker, bottomCap), `WorldChecks` (`propOverlaps`, PARAMS), `BiomeAmbience`, `Dev`,
  `_load`, `SharedBuild`, `BiomePalette`, and the ceiling asserts of `Biome02` and `Biome03`.
- **My script:** `C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4a21aa32-ca9e-4c5c-baa6-4e51e08fd4f9\scratchpad\b06crit2\chk.py`.
  It copies `DropShots.stopPose` (tilt 15, side 5, 4-stud animal, 16:9) and Biome05's `fits()`. It reproduces the
  spec's screen numbers (crucible x 0.36, crown 0.60, ladle 0.67, bridge 0.04 to 0.20) within 0.01.
- **Measured facts used:** ceiling underside +120; biomes 2-3 keep 2 studs under it (`clear = 2`, `clearCeiling`);
  biome 5 has no clearance key, but its highest standing piece (the tap handles) ends at +118, and its ceiling pieces
  sink 0.2 into the slab. So the margin is 2 studs for standing pieces.
- **The new stop rule** (coordinator, mid-review): level I +100 to +86.3 (`firstLevelStuds` 20); levels II and III back
  to `intoStuds` 10: II +75.3 to +43.7, III +32.7 to +1. Its findings are items 22 to 28.

## Counts

- **Blockers: 4** (items 1, 2, 3, 22).
- **Majors: 9** (items 4 to 9, 23, 24, 25).
- **Minors: 15** (items 10 to 21, 26, 27, 28).

---

## Blockers

### 1. BiomeBuild reads three colour keys the spec drops or never lists. The shell build stops with an error

**Sections:** 5.3, 8.4, 10, 21.

**Problem:**
- `Biome.shell` builds the slab with `color = C.ceiling` (BiomeBuild line 107).
- The name plates and their corners use `C.plate` (lines 152, 156).
- `Biome.alcove` builds the recess with `C.recess` (line 581).
- Section 5.3 says `ceiling` and `recess` are "dropped". `plate` is never listed. Only `plateText` is.
- `Biome.colors` does not supply any of the three. `Kit`'s `dress()` then sets `p.Color = nil`, which throws.
  Nothing of the biome gets built.

**Fix:** in `B06.colors`, with comments:
- `ceiling = Color3.fromRGB(94, 70, 72)` (the palette wall, as section 10 intends; ConfigB05 does the same);
- `plate` (for example `ash`'s value; the plates are under the crust);
- `recess` with a step of 0.08 or more over the wall (for example slag), or do not use `Biome.alcove` (item 3).

### 2. Six wall pieces cross a corner of the 24-gon. `fits()` asserts

**Sections:** 6.3, 8.1, 8.2, 8.4, 22.1.

**Problem:** 22.1 copies `fits()` from Biome05. It asserts |offset from the side's middle| + width / 2 <= half side
- 0.5. That limit is 12.14 on wall III (ring 96) and 16.35 on wall II (ring 128). Calculated:

| piece | angle, ring | side | needs | limit |
|---|---|---|---|---|
| CrackLamp (6 wide) | 158, 96 | 165 | 14.79 | 12.14 |
| VentBay on wall II (8 wide) | 172, 128 | 165 | 19.72 | 16.35 |
| alcoves on wall III (Biome04's 9.4 ledge) | 70 and 290, 96 | 75, 285 | 13.10 | 12.14 |
| spill (3 wide) | 156.6, 96 | 150 | 12.61 | 12.14 |
| dam wings "against the corner" (10 wide) | 165 and 195, 96 | | 12.64 | 12.14 |
| BasaltOrgan in one row (8 + 2 x 6 + 4 x 4 = 36) | 150 and 255, 96 | | 18.0 | 12.14 |
| ValveBay, if wider than 10.3 | 140, 128 | 135 | 17.2 at 12 wide | 16.35 |

The organ's one-row layout is v001 finding 19, which v002 marks fixed but never gives a two-row layout.

**Fix:**
- CrackLamp to 140 (side 135: needs 11.4).
- Wall II VentBay to 168 (needs 10.7).
- Wall III alcoves to 75 and 285.
- Spill to 155 (needs 9.9).
- Dam wings: state their outer end 0.5 from the corner (|along| at most 7.14).
- BasaltOrgan: two rows, at most 24 wide, with the layout written in the config.
- ValveBay at 140: 10 wide at most, or move it to 135.
- Add one line to 22.1: "every wall piece calls `fits()`".

### 3. Biome.alcove makes an AnimalSpot on every alcove: 17 spots, over WorldChecks' 12

**Sections:** 8.4, 23.1.

**Problem:**
- `Biome.alcove` always builds `AnimalSpot_Alcove{n}`, tagged `AnimalSpot` (BiomeBuild lines 586 to 590).
- Eight alcoves give 8 spots. The table's nine others (Cinder x3, CrownRim, LavaIsle, BridgeDeck, Spire x3) give 17.
- `WorldChecks.PARAMS.animalSpots` is { 8, 12 }. Acceptance 23.1 fails.
- The alcove's "crack block on a slag plinth" also sits on the ledge where the spot goes.

**Fix:** build only AlcoveIII (120) and AlcoveII (260) with `Biome.alcove`. Build the other six as plain recesses in
Biome06, with no spot. That makes 11. Or drop the six. Item 22 argues for dropping them anyway.

---

## Majors

### 4. Five light bulbs hang in the air. Four sit inside the dirt's reach at stop heights

**Sections:** 13, 6.1, 6.3, 7.1, 7.2, 22.2.

**Problem:**
- `Biome.light` makes a 1-stud Neon bulb in glowNeon at the given point. Section 13 promises "each bulb hidden in a
  part". These five are in no part:

| light | at | what is there |
|---|---|---|
| 3 molten top | (0, +116, 98) | air, 4.4 over the molten top, among the merlons |
| 6 crucible belly | (0, +90, 98) | air, 4 under the foot (+94) |
| 7 crown pool | 218, ring 114, +48 | air, 1.6 over the pool |
| 8 bridge underside | 154, ring 112, +72 | air, under the deck's broken gap |
| 9 dam front | (0, +28, 84) | air, 5 in front of the dam's face (ring 89) |

- Bulbs 6 to 9 are thin parts inside the dirt's reach at stop heights: cut-rule breaches.
- They show as glowing dots at focal points:
  - bulb 9 sits on the dam's middle sluice at every level III stop under +27.5;
  - bulb 6 hangs under the crucible in every level II frame.
- Biome05 puts its bulbs in a `Lights` folder, and `cutRisks` reads only Heroes, Props, Flow and Floating. So the
  check stays empty while the dots show.

**Fix:**
- Bury each bulb in a part:
  - 3 in the rim band at +111;
  - 6 in the foot at +95;
  - 7 in the pool or the island at +45;
  - 8 in a broken end's underside at +77, or in a pier;
  - 9 in the dam's middle gate frame or body (ring 91, +30).
- Make `B6.cutRisks` read `Lights` too. Or assert in `lamp()` that the bulb lies inside a named host part.

### 5. The falls are 4 deep in the config and 6 deep in the text

**Sections:** 6.2, 21.

**Problem:**
- 6.2 says each fall body is "6 wide, 6 deep" at z 97 to 103.
- The config sketch has `fall = { x = 26, z = 99, width = 6, depth = 4 }`. That is z 97 to 101.
- At depth 4 every level I and level II stop cuts a 6 x 4 slice. `cutRisks` lists both falls at both levels.

**Fix:** `depth = 6, z = 100` in the config. Keep the crust bands 6.4 x 6.4.

### 6. Spire points with ember balls reach +119.5, inside the 2-stud ceiling margin. The grid makes low points impossible

**Sections:** 8.3, 3.2 rule 4, 3.3 rule 1.

**Problem:**
- Points end "+112 to +118", and a third carry a 1.5 ball "on the point". So the ball tops reach +119.5, 0.5 under
  the ceiling. Biomes 2-3 assert 2 studs. Biome 5's tallest standing piece ends at +118.
- The 6 x 6 step must reach +110 (3.2 rule 4). On the 2-stud grid from +85.333 that means +111.333, because
  +109.333 leaves +109.3 to +110 thin.
- After that, a 2-tall tip and a 2-tall point end at +115.333 or +117.333. "+112 to +113" cannot be built on the grid.

**Fix:**
- Points at +115.333 (with a ball: top +116.8) or +117.333 (no ball).
- Assert in `spires()` that every top is at most ceiling - 2.
- Write the step heights in the config: 10 x 10 to +93.333, 8 x 8 to +101.333, 6 x 6 to +111.333.

### 7. "An octagon is two crossed squares" builds an eight-point star, 41% wider at the points

**Sections:** 3.1, 22.1 (`octagon()`), 6.1, 7.1, 7.3, 15.

**Problem:**
- The union of two D x D squares, one turned 45 degrees, has eight points at 0.707 D from the centre. A regular
  octagon D across the flats reaches only 0.541 D.
- Every clearance and screen number in the spec assumes the octagon:
  - the crucible rim (30) reaches 21.2, not 15. Its frame span becomes x 0.27 to 0.44, touching the 10-stud
    animal's edge (0.44);
  - the spouts "from the rim's faces (x 15)" start inside a point;
  - the crown island (28) reaches ring 133.8, 5 studs into the foundry wall. Its pit-side point reaches ring 94.2,
    0.8 past the black wall's cap edge, over the lip;
  - "merlons, one per side" has 16 star edges to choose from.

**Fix:** define `octagon(D)` as the union of four boxes, D long and 0.414 D wide, turned 0, 45, 90 and 135 degrees.
That union is exactly the regular octagon. Or keep the star on purpose and restate every size point to point.

### 8. Coplanar strips will z-fight on the lead at eye height

**Sections:** 6.1, 6.2, 6.3, 8.1, 9.

**Problem:**
- The hot band (+103 to +105) and the eight belly cracks (+101 to +107) are both "0.4 proud" on the belly. Where
  they cross, their front faces share a plane: hot plastic against glowNeon.
- This is level I's "glow at the player's height" (13), in every level I frame.
- No core strip has a proud value: the falls' cream cores, the sluice cores, the spill cores, the pour-head and dam
  mouths. Built at their sheet's proud distance, they z-fight the same way. Biome 5 wrote `coreProud = 0.4`.

**Fix:**
- Cracks 0.6 proud, or broken at the band.
- Every core 0.2 in front of its own sheet.
- Put each proud value in the config, as ConfigB05 does.

### 9. Twelve lights is the brief's cap. Lights 10 and 11 are not on heroes. v001 finding 12 was answered as animal spots

**Sections:** 13, 20, 26 (row 12).

**Problem:**
- 11 lights plus the landing's makes 12, which is rule 7's cap. Biome 5 shipped with 8, and its one fix round had
  to add a light. Ember has no room for a fix round.
- Rule 7: "all on heroes". Light 10 (CrackLamp) and light 11 (VentBay) are on wall dressing. That is the breach
  v001 finding 12 raised.
- Section 26 row 12 answers it with "spots replanned ... the bridge spot on the deck". That is the animal spot,
  not the lights.

**Fix:**
- Drop lights 10 and 11. Light 9 (range 30) already reaches the black wall either side of the dam.
- Or move both into the dam's wing gates, so they sit on the lead.
- That gives 9 plus the landing: 10, with two spare for the council's fix round.

---

## Minors

### 10. `atomic` is a list. Biome05's helper reads it as a set, so nothing streams Atomic

**Sections:** 19, 21. Biome05's `atomic()` tests `B.atomic[m.Name]`. With `{ "GreatCrucible", ... }` the lookup is
nil, silently. **Fix:** `atomic = { GreatCrucible = true, ObsidianCrown = true, EmberBridge = true }`.

### 11. A "Lead" folder would escape the world audit

**Section:** 22.2.
- `WorldChecks.PARAMS.dressing` is Heroes, Props, Flow, Floating, Lights, Markers. A new `Lead` folder is skipped by
  the float and bury audit.
- **Fix:** keep the lead in Heroes, as Biome05 does. Check Heroes, Props, Flow and Lights in `cutRisks`.

### 12. Config and splices the spec assumes but does not list

**Sections:** 18, 21, 22.1, 24.5.
- `B.alcove` (recess, ledge, arch, spot, archColor, spotColor) for `Biome.alcove`: absent from the sketch.
- `B.texture` and `B.host`: Biome05's `emit()` and `host()` read them.
- The preset leaves out OutdoorAmbient, EnvironmentDiffuseScale and EnvironmentSpecularScale. Missing keys keep the
  preset above, so Ember inherits Sudsy Springs' mint OutdoorAmbient (212, 226, 222). Give them: OutdoorAmbient =
  Ambient, both scales 0.
- `_load.luau` carries its own module list beside `Dev.MODULES`. Add Biome06 and ConfigB06 there too.

### 13. The grade's reason is out of date

**Sections:** 18, 5.2, 26 row 1.
- v001 finding 1 copied Glow Circuit's Contrast 0.05. Glow Circuit was retuned on 2026-12-05 to Contrast 0.16 and
  Saturation 0.25. The family is now 0.12 to 0.16.
- Ember's 0.05 and 0.08 sit far outside it. The "expect 0.03 lower" bias came from the old Crystal Falls preset.
- **Fix:** call 0.05 a starting point and tune it at the first capture against the family's neighbours. Measure
  the wall's render then, not before.

### 14. Three loose "hanging" pieces (brief rule 6)

**Sections:** 10, 7.2.
- The five hung rock chunks (+104 to +112) have nothing holding them.
- The bridge's ember balls (+72 to +75) end 1 under the deck (+76).
- The fissures' drips (+117 to +119) end 0.6 under the fissure (+119.6).
- **Fix:** a 4 x 4 cliff stalk from each chunk to the ceiling (or make the chunks stalactites). Every ball touches
  what it drips from.

### 15. The crown's back spikes lean into the foundry wall

**Section:** 7.1.
- Seven spikes on radius 10, leaning out 10 degrees. Whatever the rotation, the spike nearest the wall reaches
  ring 131 to 132 by +76 to +82. The wall face near 218 is at about ring 129, so it runs 2 to 3 studs into the wall
  and its cap overhang.
- "The bases are 3 apart": turned to face the pool, neighbouring 6 x 6 bases come within about 0.6 at their inner
  corners.
- **Fix:** ring 112 and radius 8, or lean only the five pit-side spikes. Correct the gap text.

### 16. Ceiling pieces have angles but no rings. Two land on the lead

**Sections:** 10, 8.3, 8.4, 15, 17.
- Missing positions:
  - rings for the stalactites, heavy chains, ceiling smoke and smoke stacks;
  - angles and rings for the hung chunks, the fissures and the four "elsewhere" stalactites.
- A stalactite at 172 and ceiling smoke at 190, near ring 98, sit on the crucible column. The rim spans 171 to 189,
  and the east lug and its chain are at x 15 to 19.
- The spots CinderEast (140, ring 80) and CinderWest (225, ring 80) fall inside the VentYards placed at 140 and 220
  on ring 76 to 88.
- **Fix:** give every ring. Keep 165 to 195 inside ring 115 free of ceiling pieces. Move the two spots 8 or more
  studs off the yards.

### 17. Geometry and text slips the code review would catch

**Sections:** 6.2, 6.3, 7.1, 7.3, 8.3, 15, 3.3.
- **The dam:**
  - "40 wide, x -20 to +20", but 24 plus two 10-wide wings on the turned sides reach about +-22.3;
  - the towers "x 16 to 24" stick past that end;
  - the mouths are "4 x 4" but "+34 to +40" (6 tall).
- **The smoke stacks:** 8.3 says to +104; the kit says +18 over floor III (+103.333); the particles say "+104 to
  +110".
- **The 2-stud grid** (v001 finding 11, marked fixed):
  - the crown island is 3.333 tall;
  - the dam footing ends 15.6 over its floor;
  - the ladle's lugs are 1.5 tall.
- **Axes:** "x" in section 6 is world east. Biome05's lead frame "along" is clockwise, which is west at the south.
  Say which one the config uses, or the falls and lights 1 and 2 come out mirrored.
- **CutOK:** the pour-head mouths (glowNeon 4 x 5, +105 to +110) are not marked CutOK, yet level I stops cut them.
- **The ladle:** its pour lip has no size. Under +110.5 it must be 6 across or a ball.

### 18. Emitters: 32, not 30. The ceiling smoke breaks the spec's own 4-stud line

**Sections:** 17, 15.
- The two SpireYards (200 and 320) each hold a SmokeStack with an emitter. That is 32 (cap 40, so fine).
- Ceiling smoke at +112 with size 10 reaches +117, against "smoke ends at least 4 under the ceiling".
- **Fix:** count 32, or drop the yards' emitters. Ceiling smoke at +110, size 6 to 8.

### 19. The spire points stand against back3, not the Ember Line

**Sections:** 8.3, 16, 12.1.
- From +100, a point at ring 144 projects onto the backdrop at about +102 + 1.1 x (H - 102). Points at +112 to +118
  land on +113 to +119.6. Most of them are in back3 (+114 to +120), not the Ember Line (+106 to +114). Only the
  bodies and the tips are dark on bright.
- **Fix:** bands `{ 2, "back3", tile }, { 8, "back5" }, { 8, "back4" }, { 104 / 3 - 18, "back3", tile }`. That puts
  the Ember Line at +110 to +118. The sum is still 104 / 3, so BiomeBuild's assert closes.

### 20. The lava ring is never seen from a stop

**Sections:** 6.2, 9, 12.2.
- At level II the dirt reaches ring 128 and covers the ring (top +43.067). At level III the eye is under +34.7,
  below the ring's top.
- So "pours into the lava ring" reads only in the fall frame. In 12.2, "whole bridge to the lava" at +43.7 means "to
  the dirt".
- **Fix:** correct the text. At level III the falls' feet show as going down behind the black wall's lip. Put the
  splash smoke where it rises over that lip.

### 21. FloorEdges cannot see a low step under the ceiling. Open question 4 cannot come up

**Sections:** 1.5 item 4, 24.4.
- FloorEdges' top probe starts at dirt + 40 (`P.from`). For every level I stop that is above +120, so it lands on the
  slab or on biome 5 and reads a step of 24 or more.
- At the fallback stops +101.4 to +103.4, the landing's deck (+102 to +104) is a real curb. The scan will still say
  "L1 clear".
- In play the landing is behind both cameras, so nothing shows. Under the new rule, level I stops end at +100 and the
  rays pass under the deck.
- **Fix:** for the world session: start the probe under the ceiling (`from` = min(40, ceiling - dirt - 1)). For Ember:
  drop open question 4.

---

## The new stop rule (coordinator, 2026-12-05): findings

Stops now: **I +100 to +86.3, II +75.3 to +43.7, III +32.7 to +1.** The pose is unchanged.

The spec's cut rule (3.2) already used these ranges for levels II and III, so it still holds. Level I's never-cut band
grows to +100 to +120. But the spec's lesson-4 plan ("detail just above each level's dirt") was built for the old
shallow stops +65.3 and +22.7.

The coordinator's two rules:
- **Rule 1, floors and tops:** a top T is safe at T <= 1.3, 40.7 to 44, 83.3 to 86.6, or 108 and up.
- **Rule 2, proud bands on a wall,** spanning b to y: unsafe if any stop lies in (b - 8, y). Safe only for
  40.7 <= b with y <= 43.7; 83.3 <= b with y <= 86.3; or b >= 108.

The level lines 0.4, 42.667 and 85.333 still pass rule 1.

### 22. Blocker. The wall dressing of walls II and III breaks rule 2 almost everywhere

**Sections:** 8.1, 8.2, 8.4, 15 ("the bands per level").

| piece | spans | unsafe at stops |
|---|---|---|
| wall III VentBay grille | +24 to +32 | III +16 to +32 |
| wall III CrackLamp block | about +23 to +29 | III +15 to +29 |
| BasaltOrgan column tops (ledges) | +16 to +36.4 | III +8 to +32.7 |
| seam-field drapes, both walls (1 proud; no heights given) | anywhere in +1 to +83 | III or II |
| spill bottoms (vertical; see note) | end at +22.7 to +34.7 | III +14.7 to +32.7 |
| wall II iron straps | +58 and +78 (1.2 tall) | II +50 to +59.2 and +70 to +75.3 |
| wall II VentBay grilles | +62 to +70 | II +54 to +70 |
| ValveBay wheels | +76 to +84 | II +68 to +75.3 |
| ValveBay pipes (vertical) | +44 to +82 | II, all |
| ValveBay gauge and plate (no heights) | inside +44 to +82 | II |
| alcove ledges and arches, walls III and II (no heights) | below +40.7 on III; +44 to +83 on II | III or II |

- At the new shallowest level II stop (+75), the +78 strap sits 3 studs over the dirt, at row 0.50, on the dirt's
  far edge (0.51). It reads as the curb rule 2 is meant to stop.
- Reading rule 2 literally, vertical pieces that rise out of the dirt (pipes, spills, cracks) also fail. I read its
  intent as horizontal edges: a top edge, sill or ledge within 0 to 8 studs over a stop. **Please confirm.**
- Treat strips 0.3 proud or less (FloorEdges' `minStep`) as flat.

**Fix:** rewrite lesson 4 for walls II and III:
- **Flat detail on the wall bodies:** colour panels and Neon strips 0.2 proud; the cracks and seams as flat strips.
- **No ledges, sills, straps or grilles below +40.7 on wall III, or between +44 and +83.3 on wall II.**
- **Proud detail only in the two windows** +40.7 to +43.7 and +83.3 to +86.3: the caps' faces, the ash lips, and
  one bolted iron band or valve row there.
- **Height from the level above:** pieces standing on floors II and III, seen over the lips (the falls, the crown,
  the spires).
- **Drop the six spot-less alcoves** (this also fixes item 3). Make the two spot alcoves flush recesses: ledge top
  at or under +1.3 on wall III, and at or under +44 on wall II.

### 23. Major. The dam, the lead's low section, under rules 1 and 2

**Section:** 6.3.
- Read literally, the whole dam (+0.4 to +46, 6 to 8 proud) fails at every level III stop. Read by its intent, its
  face reads as a wall wherever its top stands 8 or more over the dirt. Its inner edges fail either way:
  - **the footing's step** at +16 (8 proud against the body's 6): III +8 to +16;
  - **gates, mouths and wheels,** +33 to +42, each a frame with a bottom edge over the dirt: III +25 to +32.7;
  - **the crest top** +46: at II +43.7 to +45.7 it is a curb 0.3 to 2.3 tall at x 0.30 to 0.42, mid-frame. Rule 1
    wants 44 or less;
  - **the towers** +46 to +54: stumps 0 to 8 tall at II +43.7 to +54.
- **Fix:**
  - one face plane from the floor to the crest, with no footing step;
  - the crest top at +44 at most (for example +42.667 to +44, flush with the lip);
  - drop the towers, or make them flush raised panels on the face;
  - gates, mouths and wheels as insets 0.2 proud, with the cream cores 0.2 in front of them;
  - the sluice sheets as they are (flat strips).

### 24. Major. Tops 0.3 to 8 over the dirt (rule 1) that FloorEdges cannot see

**Sections:** 6.2, 6.3, 7.1, 7.2, 8.4, 15.

FloorEdges sees only the shell, because dressing has CanQuery off. These read as mud-circle edges all the same. Most
applied under the old rule too, at head-start stops.

| top | at | problem | fix |
|---|---|---|---|
| crown island / pool | +46 / +46.4 | II +43.7 to +46.4 | island +42.667 to +44, pool top +44 or less; spikes from +44 |
| LavaIsle (spot 250) | +46 | same | +44 or less, or a stepped rock with no flat top |
| fall splash blocks | +45 | II +43.7 to +45 | +44 or less |
| dam crest | +46 | item 23 | +44 or less |
| bridge deck | +76 to +80 | II +68 to +75.3: at +75 a slab 1 over the dirt | see item 25 |
| bridge pier step (10 to 8) | +50 | II +43.7 to +50 | one 10 x 10 pier, no step |
| floor I flat tops (BasaltStump 8 x 8 at +10.4, CrackBlock at +6.4) | +6 to +10 | III +1 to +10 | stepped or peaked tops 6 or less across (heaps read; the brief allows them) |
| floor III flat tops (AshPile +91.3, spire step ledges +93.3, +101.3) | | I +86.3 to +100 | the same |

### 25. Major. The new shallowest stops +75 and +32: what the frames show (calculated; add both to 12 and 23.5)

**+75 (level II).** Dirt to ring 128; the foundry wall stands 10.3 over it.
- **The focal point works.** The whole crucible is in the frame beside the animal: x 0.36; foot row 0.37, belly
  0.27 to 0.33, rim 0.23, merlons 0.20. The best level II frame.
- Fall E at x 0.25, rows 0.31 to 0.51.
- The crust's edge is at rows 0.10 to 0.12; the HUD's top 12% covers only that.
- The spires and the Ember Line (rows 0.35 to 0.38) show over the foundry lip (0.46). The ladle is at x 0.67, rows
  0.31 to 0.36.
- **The heroes fail.**
  - The crown shows only its tips and points: seven stubs, rows 0.47 to 0.51.
  - The Ember Bridge is a slab 1 stud over the dirt, rows 0.48 to 0.51.
- Phone: the crucible (x about 0.39) is clear of the title (to row 0.14); the ladle (x 0.64) is clear of the card.

**+32 (level III).** Dirt to ring 96; the black wall stands 10.7 over it (lip at row 0.44).
- **The focal point is buried.** The sluice sheets end at +33, 1 stud over the dirt. Left of the dam: a row of
  gates, mouths and wheels on the dirt line (rows 0.44 to 0.50), the crest at 0.41, the towers to 0.34.
- The VentBay, the CrackLamp and lights 9 to 11 are under the dirt. With shadows off the lights still reach the
  dam's face, but their fixtures are gone.
- The crucible is above the frame (row 0 or less). Fall E (x 0.25) runs from the lip to the top.
- The crown is clear: x 0.60, rows 0.21 to 0.43. The bridge deck is at rows 0.14 to 0.17, just under the HUD.
- The ladle (rows 0.06 to 0.10) is under the desktop HUD and the phone title. That is fine for a level I flank.

**Fix:**
- **Level III:** put the dam's glow into +32.7 to +42.667:
  - a flush cream sill line across the dam at +38 to +40;
  - the mouths as the brightest flat insets;
  - the crest's face as a lit band.
  The falls and the crown carry the upper frame.
- **Level II:** give up the bridge as a level II slab. Either:
  - raise the deck into the window, +83.333 to +85.333, with no parapets over +86.333; or
  - make it a causeway on the lava, top +44 or less.
  The crucible carries +75 on its own.
- **Section 12:** add rows for +75.3 and +32.7, and replace "+65.3" and "+22.7" as the shallowest stops.

### 26. Minor. BiomeBuild's own cap overhang fails rule 2 read literally

**Shell.** The cap overhang is 1 proud: +38.667 to +42.667 on wall III and +81.333 to +85.333 on wall II.
- With b = T - 4, it is unsafe at III +30.7 to +32.7 and II +73.3 to +75.3.
- This holds for every biome on the level lines, so it is a world-session question, not Ember's.
- From the camera it is a 1-stud cornice 6 to 8 over the dirt.

### 27. Minor. Hung pieces at level I against rule 2 read literally

**Sections:** 6.1, 6.2, 7.3, 10.
- Rule 2 read literally wants every bottom edge at +108 or higher over level I stops. These sit lower:
  - the belly's ledge at +100 and the hot band at +103;
  - the pour heads at +104;
  - the ladle at +102;
  - the chunks at +104;
  - the stalactite tips at +103 to +110.
- The rim (+108 to +112) passes exactly.
- The brief's lesson 2 asks for "ceiling pieces that hang down to about +105". So the two rules conflict. My reading:
  rule 2 covers wall bands; hung pieces keep `hangFloor` 101 and chunky bodies. **The coordinator should rule.**

### 28. Minor. Text and checks to update for the new rule

**Sections:** 0 item 4, 1.2, 1.3, 8.1, 8.2, 12, 15, 23.5, 24.2.
- Stop ranges: 1.2's "+65.3 to +52.3" and "+22.7 to +9.7".
- 1.3's slot table: add +75.3 and +32.7.
- The "detail band" lines in 8.1, 8.2 and 15.
- 12.2 and 12.3: the shallowest rows.
- 23.5: add the captures at +75 and +32.
- 12.4's `intoStuds` fallback: it now applies to level I through `firstLevelStuds`.
- `drop.stops` already spans the wide ranges, so keep it.
- `FloorEdges` already has the new rule (`LEVELS` = `{ { 100, 86.3 }, { 75.3, 43.7 }, { 32.7, 1 } }`, and
  `FloorEdges.levels()` reads `firstLevelStuds` from GameConfig). The spec's 24.4 should cite `levels()`, not the old
  `{ 65.3, 43.7 }` row.

---

## Section 26: does v002 fix the v001 findings?

- **Fixed as stated:** 3 (the crown's value, rebased on the ash-rock wall it stands against), 4, 8, 9, 10, 14, 16,
  17, 18, 20. Moot: 5, 7, 15.
- **Fixed, but the fix breaks something:**
  - 2: dropping `recess` and `ceiling` breaks the build (item 1);
  - 1: the grade's precedent is stale (item 13);
  - 6: the chunks now float with no stalk (item 14);
  - 13: the ceiling smoke reaches +117 (item 18).
- **Not fixed:**
  - 12: the row answers animal spots, not the two badly placed lights; lights 10 and 11 still break "all on heroes"
    (item 9);
  - 19: the organ's 36 studs of columns still have no two-row layout (item 2);
  - 11: off-grid sizes remain (items 6, 17).

## Checked and fine

- **Bands close.** The backdrop (6 + 8 + 8 + 104/3 - 22 = 34.667, ceiling to +85.333) and the trim (2 + 4 + 2 = 8)
  pass BiomeBuild's asserts. The cap lips fit every terrace (97 < 128, 129 < 160). `cliffColors[3]` is the foundry
  wall.
- **Ceiling:** nothing standing reaches +120. The crucible's chains and plates and the pour-head chains end at the
  slab, as hung pieces should. Only item 6 is inside the 2-stud margin.
- **Floor edges (shell):** the floors on the level lines pass both the old and the new stop rules. The dirt runs to
  rings 96, 128 and 160 with walls 10 or more tall.
- **hangFloor:** every Floating piece ends at +101 or higher (ladle +102, stalactite balls +103, chunk plates +103.6),
  and is 6 across or a ball under +110.5. The only unknown is the ladle's lip (item 17).
- **Focal points vs the animal and the HUD,** at +100, +93, +60 and +17:
  - every focal point is outside x 0.45 to 0.56;
  - at +60 the rim and merlons are under the HUD, but the belly (rows 0.15 to 0.21) carries the frame, as the spec
    says;
  - nothing that matters sits in the right fifth or under the phone card.
- **Shared planes with biome 5:** biome 5's deck cap and Ember's trim share ring 64 from +124.4 to +128. DropShots'
  crust fills apothem 4.5 to 64 there, so only Studio shows it (open question 1). The lava panels are 0.4 thick, under
  `propOverlaps`' thin line, so the island, the piers and the falls sitting in them do not flag.
- **Budget:** about 2,000 parts and 2,500 instances, beside biome 5's 1,654 and 2,094. Emitters 32 of 40 (item 18).
  The lights are item 9.
- **Splices:** `nextMarker.neon[6] = { "glowPart", 1 }` matches SharedBuild's loop. `Dev` builds `Biome%02d` by name.

## Verdict

**Revise to v003 before building.**
- Three blockers fail at the first build or the first check: item 1 (a build error), item 2 (`fits()` asserts) and
  item 3 (17 AnimalSpots). Each is a config edit.
- The new stop rule (item 22) is the real work. Walls II and III lose their proud dressing, and lesson 4 has to come
  from flat detail, the two lip windows and the levels above.
- After that: the dam's crest and inner edges (23); the bridge at +75 (25); the floating bulbs (4); the fall depth
  (5); the octagon definition (7).
- The lead's level I and level II sections are sound and get better under the new rule. At +75 the whole crucible
  stands beside the animal.
