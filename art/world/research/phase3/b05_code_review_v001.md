# Biome 5, Sudsy Springs: code review v001

Date: 2026-12-05. Adversarial code review before the first build (spec v002 section 22 item 9).
Targets: `gen/Biome05.luau` (790 lines), `gen/ConfigB05.luau` (333 lines), and the splice snippets
`research/phase3/impl/b05_ambience.luau`, `b05_worldconfig.luau`, `b05_loaders.luau`. No other repo file was changed.
No Studio place was built, changed, saved or played; Studio was not used at all.

## How I checked

- **Read in full:** both new files, the three snippets, spec v002 (sections 0 to 27), `CP3B_BRIEF.md` (v2 first),
  `IMPL_BRIEF.md`, `FIX2_BRIEF.md`, `FIX3_BRIEF.md`.
- **Framework read (the code wins):** `BiomeBuild`, `Kit`, `Art`, `SharedBuild` (notchBack, bottomCap), `Layout.band`,
  `Checks` (digCylinder, footprint, pitFloor), `WorldChecks` (propOverlaps, audit, biomeMarkers, run), `LihFolkWorld`
  (auditWorld, isAreaClear, budgetReport), `WorldConfig` (Shared, BuiltBiomes, the requires), `BiomePalette[5]` and
  `[6]`, `BiomeAmbience`, `AmbienceTools`, the ambience preview, `Dev`, `_load`, `BiomeReveal` (what it reads from a
  biome config), and `Biome03` + `ConfigB03` as the pattern.
- **A Python port of the dressing:** every builder of `Biome05` (lead, huddle, tap and cascade, plug and drain, soap
  courses, wall groups, arcade, towel rail, kit and groups with `Art.place`'s pivot logic, portholes and mats, pipes,
  ceiling) with Roblox CFrame maths (`Kit.frame`, `Biome.onWall`, `CFrame.Angles`, `CFrame.lookAt`, `UPRIGHT`,
  `INTO`, `Art.pivotBottom`). 667 dressing parts in 98 units. On it I ran:
  - `WorldChecks.propOverlaps`' own test (15-axis box test, every part as its Size box, so balls are cubes; tolerance
    0.3; thin and see-through parts and `LF_AllowOverlap` skipped);
  - `B5.cutRisks` line by line;
  - `auditWorld`'s buried test (ray from above the unit's box centre onto the terrace caps, the only ground the
    biome audit keeps);
  - `Checks.digCylinder`'s footprint rule;
  - a scan for coplanar, overlapping faces with the same normal;
  - the proposed fixes, re-checked.
  Scripts: `C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4a21aa32-ca9e-4c5c-baa6-4e51e08fd4f9\scratchpad\b05review\`
  (`port.py`, `config.py` (ConfigB05 transcribed), `build.py`, `checks.py`, `detail.py`, `coplanar.py`, `search.py`,
  `kitcheck.py`).
- **Snippets:** each OLD block compared byte for byte with the current file (Python `in` test, LF endings, tabs).

**Severity scale.** Blocker: the build errors, or a `WorldChecks.run` line FAILs, so the build cannot be accepted as
written. Major: it builds and the world checks pass, but a spec acceptance item fails, a hard rule's intent is broken,
or something is visibly wrong. Minor: small, cosmetic, fragile, or a process note.

**Counts:** 4 blockers, 4 majors, 5 minors. No finding is a build error: every call, key, assert and size checked
out (see "Checked and sound" at the end).

---

## Findings

### 1. Blocker. The near shower heads cut 2.6 studs into the near foam puffs (and the quiet pair at 300 touches)

**Where:** `ConfigB05.luau:273` (showerHeads), `:277` (foamPuffs); built by `Biome05.luau:625-664`.

**Problem:** the shower head at 162 / r86 and the foam puff at 155 / r90 occupy the same space; so do 198 / r86 and
205 / r90 (the puff with the bath bomb), and, less, 300 / r110 and 300 / r120. These are the "near pair" that carry
the level I stop frames' sides (spec 1.3, 10), so the mash is in the views that matter most. `WorldChecks.propOverlaps`
reports all three pairs, so the line "B05_SudsySprings props against each other" FAILs.

**Evidence (port, `detail.py`):**
- The puff at 155 has balls 5 apart along the ring; its +5 ball centre is at (33.5, 83.7), 7.2 studs from the head's
  axis at (26.6, 81.8). The head's disc reaches 7 (d 14), the ball 4. The head spans +111 to +117.5, the ball +112.2
  to +120.2. Deepest real penetration of the head into a puff ball: **2.59 studs** (both near pairs), 0.34 at 300.
- `propOverlaps` box test: `FoamPuff2 x ShowerHead3`, `FoamPuff3 x ShowerHead4`, `FoamPuff6 x ShowerHead7`.
- Spec 21.3 says "Between models the plan keeps 2 studs or more"; the plan never checked heads against puffs.

**Fix:** move the puffs, not the heads (the heads' ring sets the +111 line): `{ 151, 90 }`, `{ 209, 90, true }`,
`{ 300, 124 }`. Re-checked in the port: 0 overlaps with every head (152 / r94 and 208 / r94 also pass). Both near
puffs stay within 30 degrees of 180 and outside the crown's 12-degree sky.

### 2. Blocker. Kit items of the corner groups overlap as boxes (five pairs)

**Where:** `ConfigB05.luau:303` (PoolCorner), `:304` (BucketCorner), `:310` (placements 234 / r86 and 218 / r98).

**Problem:** `Biome.groups` clones each kit item as its own top-level Model, and `propOverlaps` tests units against
each other with Size boxes. The violet stool in every PoolCorner sits inside the pool's box, and the PoolCorner at 234
puts its violet stool against the BucketCorner's stool at 218. Five FAIL pairs.

**Evidence (port):**
- `0N_PoolCorner_*:BathStoolViolet x 0N_PoolCorner_*:PoolSmall` at 116, 234, 90 and 270: the rim's box is 16 x 16, the
  leg's 6 x 6, centres 10 along and 9 out, so the boxes share 1 by 2 studs (over the 0.3 tolerance). The real
  cylinders are 2.45 apart, so it only looks fine.
- `02_PoolCorner_234:BathStoolViolet x 03_BucketCorner_218:BathStool`: the two stools' axes are 8.89 apart (seats d
  8): a real gap of 0.89, boxes overlapping.

**Fix:** PoolCorner `{ "BathStoolViolet", -11, 9, 0, 1 }` and BucketCorner `{ "BathStool", -11, 3, 0, 1 }` (the stool
on the bucket's other side, 8 clear of the deck pool). Re-checked in the port with finding 1 and 3's fixes: **0 overlap
pairs** in the whole biome.

### 3. Blocker. Each pipe's top joint ball overlaps an arch pier as a box

**Where:** `ConfigB05.luau:262` (pipes, jog -18 / 18); `Biome05.luau:588` (j6) and `:596-598` (joint balls).

**Problem:** `ball()` builds every ball with `CFrame.new(at)`, so its box is aligned to the world, not to the wall. On
sides 120 and 240 that box is turned 30 degrees to the wall, and its half-width along the wall is 2 x (cos 30 + sin
30) = 2.73, not 2. The top joint j6 sits at along -18 (side 120) and +18 (side 240), so its box reaches along 15.27
while the pier's face is at 16: 0.73 of overlap, over the 0.3 tolerance. `WarmPipe1 x Arch120` and
`WarmPipe2 x Arch240` FAIL. The real ball only touches the pier.

**Fix:** `jog = -18.5` and `18.5`: the box then reaches 15.77 (0.23 in, under the tolerance); `fits()` gives 19.5 <=
20.57, and the pipe is still 1.57 from the corner. Re-checked in the port. (Alternatives: build the joint balls with
the side frame's rotation, or tag Joint5 and Joint6 `LF_AllowOverlap` as deliberate contacts.)

### 4. Blocker. The audit reports both warm pipes as buried (35.3 %)

**Where:** `Biome05.luau:582-583` (only `LF_AllowFloat` is set on `WarmPipe{n}`).

**Problem:** `auditWorld`'s buried test drops a ray onto the biome's own floors at the centre of the unit's bounding
box. A pipe's box runs from ring 123.3 to 161.7 (its joint balls' world-aligned boxes included) and along 0 to the
jog, so its centre stands at apothem 142.5: over the
bath shelf's cap (127 to 144), not the gallery's (from 143). The ray hits +42.667; the pipe's box runs from +0.4 (the
foot of LegIII) to +120 (the top of LegI). Fraction under ground: 42.267 / 119.6 = **0.3534 > 0.35**, so "audit:
buried 2" and the biome's audit line FAILs. Spec 25 #10 added `LF_AllowBury` to BigTap and BottleHuddle for the same
reason but missed the pipes, which also climb all three floors.

**Evidence:** port, `checks.py`: `WarmPipe1 frac 0.3534 (ground 42.667, minY 0.400, maxY 120.000, centre apothem
142.50) NO AllowBury`, and the same for WarmPipe2. The margin is 0.4 studs, so float32 cannot save it.

**Fix:** `m:SetAttribute("LF_AllowBury", true)` beside line 583, with a comment as BigTap has.

### 5. Major. The towel rail hangs in the air: its holders are 10 studs above the piers they are meant to sit on

**Where:** `Biome05.luau:514-531` (holder at line 525); `ConfigB05.luau:210-218`.

**Problem:** spec 8.3 and 21.3 put the holders "on the piers' faces" and the code places them at the piers' along
(+-14) and proud (2.8 to 4.0). But the piers are `spring` tall: they end at **+101**, and the holders are at **+111 to
+113**. Nothing is behind them: the moulding disc (d 30 at +101) spans only +95.6 to +106.4 at along 14. So the rail,
its holders, the towel and its fold stand 2.8 to 3 studs in front of the bare tiled backdrop with no support. The
model carries `LF_AllowFloat`, so the audit cannot see it. The rail is in the level I frames (x 0.12 to 0.18, spec
1.3), seen obliquely at 135 degrees, where the gap shows. Hard rule: no loose floating parts.

**Fix:** make the holders wall brackets: size `(2, 2, rail.out)` centred at `rail.out / 2` out, at along +-16 (just
outside the moulding's box, which ends at +-15, so `propOverlaps` stays clean), and the rail 34 long (`fits()`: 36 / 2
= 18 <= 20.57). Re-checked in the port: no new overlap pair.

### 6. Major. Every pool of the PoolCorner group floats 1 stud above the deck

**Where:** `ConfigB05.luau:299` (`{ "Dome", "ball", 6, 0, 0, 4, -1, 2, ... }`); `Biome05.luau:117`
(`Art.pivotBottom(m, CFrame.identity)`); `Art.place` (`m:PivotTo(cf)`).

**Problem:** the half-sunk dome's bottom is at y -1 of the rows, so it is the lowest point of the PoolSmall template.
`Art.pivotBottom` puts the template's pivot there, and `Art.place` puts that pivot on the floor. So the whole pool
rises 1 stud: rim, water and middle stand on nothing, and only the side dome touches the deck. The audit misses it
(the model's box bottom is on the deck, so its floating rays find ground). Four pools: 116 and 234 (the seen arc's
edges), 90 and 270. At a stop the dirt hides the gap (it lies at +0.4 to +1.4), but the later pass-through (spec 1.4
lists "pools") and any Studio capture show a hovering pool.

**Evidence:** `kitcheck.py`: `PoolSmall {'Rim': 1.4, 'Water': 1.4, 'Middle': 1.4, 'Dome': 0.4}` (band studs; the deck is
+0.4). Every other kit model has its lowest part at y 0, so only PoolSmall is affected.

**Fix:** set the dome's y to 0 (its centre at 3, so 3.8 of it rises out of the 2.2 water: still a dome), or keep -1
and, in `roundKit`, put the template's pivot back on the rows' base plane after `pivotBottom` (the audit's pivot rule
allows 1 of 6 studs).

### 7. Major. The Towel Shelf's three towels share one front plane in three colours (z-fighting)

**Where:** `ConfigB05.luau:228-229` (TowelShelf rows), also `:285-288` (TowelStack, smaller).

**Problem:** the three towels are cylinders along z, all 6 long at z 2.5, so all three front discs lie in the plane z =
5.5. Their circles overlap: violet and pale lilac (centres 5 apart, r 3) share a lens 1 stud deep and 3.3 wide; the
white top towel overlaps each by 0.41. Three colours in one plane flicker. The Towel Shelf at 199.5 is the piece the
spec places "in the bare field left of the fall" for every level II and III stop (x 0.62 desktop, 0.60 phone), facing
the camera; the copy at 60 has the same fault. The kit's TowelStack (gallery, 165 and 195) has the same layout with a
0.17-stud lens between the white roll and each lower roll.

**Evidence:** `coplanar.py` lists `TowelShelf1.Towel ~ TowelShelf1.Towel` and `TowelShelf4.Towel ~ TowelShelf4.Towel`
(same normal, same plane, overlapping). Every other coplanar pair it finds is either one colour (soap bars and their
end discs, ledges and their ends, the soap and its ends) or bottom faces resting on a floor.

**Fix:** stagger the towels' z by 0.2 (for example 2.3, 2.5, 2.7, the top towel set back) or their lengths (6, 6.4,
6.8). In TowelStack make the white roll 8.4 long (or shift it 0.2 along x).

### 8. Major. `B5.cutRisks` returns 38 entries; about half are real breaks of the spec's own cut rule

**Where:** the parts listed below; the check at `Biome05.luau:673-748`; the target in spec 21.2 and 22.3 ("an empty
list").

**Problem:** spec 3.2 rule 2 says nothing that is not a ball and is under 6 across stands free across a stop height
inside the dirt's reach unless within 3 studs of a cliff, with two listed exceptions (the stream, the soap fall). The
port runs the check exactly and finds 38 entries. These 18 are what the rule forbids:

| part | across | spans (band) | stops of |
|---|---|---|---|
| GreatPlug HandlePost x2, HandleBar | 2, 4 | +20.6 to +29.1 | level III |
| BottleHuddle Pump1 (B1), Spout1 | 4, 2 | +94.7 to +98.7 | level I |
| BottleHuddle Pump4 (B4) | 4 | +74.7 to +75.3 | level II |
| BigTap HandleStem x2 | 2 | +109 to +110 | level I (the +110 stop) |
| TowelRail Fold | 1 | +108 to +110 | level I (5 out from the backdrop) |
| TowelShelf Roll x4 (199.5 and 60), BottleRacks Small | 4 | +56 to +62 | level II (4.5 to 5 out from wall II) |
| WarmPipe RunGallery x2, RunJog x2 | 2 | +86.3 to +87.3 | level I (6 to 18 out from the backdrop) |

The other 20 are check artefacts (finding 9). Either way the acceptance item fails as written.

**Fix:** per piece: move it out of the stop range, make it 6 or more across or a ball, or bring it within 3 studs of
its wall; where the look is wanted, add it to spec 3.2's exception list and tag it `CutOK`. Cheap options: the tap's
axis `y = 105` (stems +110 to +112, handle tops +118, still 2 under the ceiling); the towel rail 2 higher; a ball
handle on the plug; on the gallery, the pipe runs half sunk into the floor (`runUp` 0 there) with the exact stops of
finding 9.

### 9. Minor. `B5.cutRisks` reports false positives, mislabels the levels, and rounds its stop heights

**Where:** `ConfigB05.luau:53` (`stops`); `Biome05.luau:715-731` (the test), `:727` (the message); the parts below.

**Problem:**
- **Rounded literals.** `stops = { { 1, 32.667 }, { 43.667, 75.333 }, { 86.333, 110 } }` are rounded, but the
  geometry uses 128 / 3 and 256 / 3. LegII's top is 256 / 3 + 1 = 86.33333 > 86.333, so `a < b` holds by 0.0003 and
  both pipes' LegII are reported ("+86.3 to +86.3"). LegIII's top (43.66667 < 43.667) escapes by the same accident.
- **Flat or attached details** the rule is not about: the four bottle labels (0.6-thick discs on a d 14 bottle), the
  seven drain holes (0.2 tall, flat on the grate), the four RollEnd discs (0.4) of the PoolCorner towels, the two
  SoapEnd caps of the shelf's soap dish (the ends of a 6-wide soap).
- **A threshold coin-flip.** The tipped bottle's neck is d 6 and its length is computed (`(b - a).Magnitude`, float32);
  `across < 6` then depends on rounding. The port reports it.
- **Level names inverted.** The message prints `k`, the index into `stops`, so the deck's stops print as "level 1",
  while the spec and the game call them level III.

**Fix:** write the stops exactly (`{ 1, 128 / 3 - 10 }, { 128 / 3 + 1, 256 / 3 - 10 }, { 256 / 3 + 1, 110 }`) or compare
with `a < b - 0.01`; tag the labels, holes, roll ends and soap ends `CutOK` (a row option `cutOK = true` for kit and
wall-set rows); compare `across < D.thin - 0.01`; print `({ "III", "II", "I" })[k]`.

### 10. Minor. The stream lands on the basin's front rim; its core strip stops 0.2 above the rim

**Where:** `ConfigB05.luau:145` (`spout.out = 13`), `:146`, `:149` (`basin.out = 10`); `Biome05.luau:353-357`.

**Problem:** the stream is centred 13 out (11 to 15) and the basin 10 out (water 5 to 15, rim 4 to 16). So the stream's
front corners and its whole core strip (15 to 15.4 out) stand over the white rim, not the water. Both end at the water's
top (+87.533) while the rim's top is +87.333: the glow strip ends in the air 0.2 over the rim.

**Fix:** centre the stream over the water, for example `spout.out = basin.out = 11` with `body.to = 10.2` (the elbow d 8
still hides the body's end; the basin's front then reaches the gallery cap's front edge at ring 143 and its back is 2.4
clear of the opening), or put the core strip at the stream's back.

### 11. Minor. `fits()` is given a width narrower than the Soap Dish Ledge really is; at 214.5 it passes the corner

**Where:** `ConfigB05.luau:240` (`width = 14`), `:245` (SmallDish and Bubble at x 5); `:222` (214.5);
`Biome05.luau:478`.

**Problem:** the small dish is d 6 at x 5, so the set spans x -7 to **+8**, not +-7. At 214.5 (side 210, along 11.33 at
ring 144) the dish reaches along 19.33, past the side's corner at 18.96 (and 0.87 past the margin `fits()` asserts). It
does not enter the next wall (it stands 4.7 in front of side 225's face), but it overhangs the wall's corner and the
ledge's rounded end, unsupported for 1 stud.

**Fix:** SmallDish and Bubble at x 4 (the set is then +-7 and still fits at 214.5 with 0.13 to spare), or move the set
to 214.

### 12. Minor. The first `Dev.run` after the splices fails once

**Where:** `research/phase3/impl/b05_loaders.luau` header (lines 1-8), `b05_worldconfig.luau` header (lines 8-9).

**Problem:** `Dev.run` first calls `Dev.load()` of the Dev module already in the place, which iterates the **old**
`Dev.MODULES` (no "ConfigB05"). It loads the new `WorldConfig` source, whose edit 3 requires `script.Parent.ConfigB05`,
which is not there yet, so the first action that requires WorldConfig errors. The second run uses the freshly loaded
Dev and works. The snippets' order note ("splice ... into the loader lists first") does not cover this, because
splicing `Dev.luau` in the repo does not change the Dev module in the place.

**Fix:** add to both headers: "after splicing, run `_load.luau` once (or `Dev.run('compile')` once) before any action
that requires WorldConfig".

### 13. Minor. Terrace 1's pit face (band -3.6 to 0) will share a plane with biome 6's trim; track it in Ember Core

**Where:** `ConfigB05.luau:30` (`floor = 0.4`); framework `BiomeBuild.shell` (caps hang 4 under their floor).

**Problem:** known and accepted in spec 2.2 and 22.2: the deck cap's ring-64 face (white lip over the ledge shade)
reaches 3.6 studs into band 6, where biome 6's trim face lies on the same apothem with the same normal: a Studio
z-fight of two colours, hidden in play by the client's crust. Nothing in the world session's or Ember Core's files
tracks it yet. The deck cap also overlaps biome 6's slab (rings 66 to 128), unseen. Today (`BuiltBiomes = 5`) the
bottom cap's top lies inside the deck cap and nothing is coplanar; the deck's top is 0.4 above it.

**Fix:** none in biome 5. Put it in Ember Core's spec: start biome 6's top trim stripe 3.6 lower, or set its face back
0.05 from ring 64, or skip the trim's face there.

---

## Checked and sound

- **Build errors:** none found. Every framework call matches its signature (`Kit.box`, `Kit.frame`, `Kit.at`,
  `Kit.halfSide`, `Kit.folder`, `Art.model`, `Art.pivotBottom`, `Art.kitFolder`, `Art.tag`, `Art.place` through
  `Biome.groups`, `Biome.shell`, `Biome.landing`, `Biome.markers`, `Biome.light`, `Biome.emitter`, `Biome.onWall`,
  `Biome.layout`). Every config key `Biome05` reads exists, every colour key `look()` asserts exists in
  `Biome.colors` (the palette's keys plus `B05.colors`), every particle spec and texture key exists. The shell's
  asserts pass: trim 2 + 4 + 2 = 8; backdrop 120 - 104 / 3 = 256 / 3; lips under each terrace's depth; ledge shade 1 <
  4; landing colour keys valid. Every `fits()` passes (port). No zero or negative sizes. All placement angles are
  integers, as `Biome.groups`' `%d` needs.
- **Units:** degrees go through `math.rad`; band heights are added to `L.bottom` (world) consistently; the arcade's
  `spring` is correctly relative to the gallery floor.
- **Terraces on the level lines:** +0.4 (agreed), 128 / 3, 256 / 3 exactly.
- **Dig cylinder:** nothing inside ring 64; the nearest dressing is 78.4 from the axis (port, corners).
- **Landing, notch back, bottom cap, next slab:** nothing of the dressing within 340 to 20 degrees inside ring 100;
  nothing in the notch (rings 64 to 70 at north). The parts below band 0 (spill domes, pool domes, soap bubbles, the
  pool's dome) lie inside the deck cap and the bottom cap, unseen.
- **Budgets:** 6 PointLights + the landing's = 7, `Shadows = false`; 28 emitters (lead 7, BigTap 7, plug 2, pipes 4,
  ceiling 8); about 1,660 parts with the shell; no scripts; 24 see-through hosts.
- **Colours** (Oklab, computed): no pink (violet hue 303, pale lilac 305, foam shade 295; peach only in the light and
  the steam); no luminance under 0.07 (darkest part colour: the violet, 0.151).
- **Decor:** every dressing part, host, bulb and spot is built with Kit's default look: CanCollide, CanTouch and
  CanQuery off, CastShadow off.
- **Markers:** 12 AnimalSpots (8 portholes, 4 mats) with the tag and `Biome`, `Where`, `LF_AllowFloat`,
  `LF_AllowOverlap`; 3 trim plates + 2 landing signs = 5 nameplates; the landing's stop; `Biome.markers`.
- **Audit apart from finding 4:** pivots at the bottom centre on every unit (each builder ends with `pivotBottom`,
  kit clones keep their template's pivot); floating: the units without `LF_AllowFloat` either stand on a floor or
  touch a masked shell part (the tub and BigTap reach into the bottom cap and the cliffs).
- **`build(cfg)` returns `(root, markers)`**; the four Atomic names match the models.
- **Snippets:** all OLD texts match the current files exactly (`Dev.luau` 17-19, `_load.luau` 16, `WorldConfig.luau`
  1023, 1052 and 1116, `BiomeAmbience.luau` 27); the GlowCircuit preset closes at line 135 as stated. Edit 1's
  `neon[5]` moves biome 4's notch-back low piece up 12 studs, by design (the marker takes its place in the same plane).
  `Dev.actions.biome(5)` finds `Biome05` by name; `BiomeReveal` reads only `name` and `lead.angle`; the ambience zones
  and preview handle a sixth zone generically.

## The fixes together

With the config changes of findings 1, 2 and 3 (puffs 151 / 209 / 300 r124, the two stools at along -11, jog +-18.5)
and finding 5's holders, the port's `propOverlaps` returns **0 pairs**. Finding 4 is one attribute. Findings 6 and 7 are
row edits. Finding 8 needs a decision per piece; finding 9's changes remove the 20 artefacts.

The spec's next revision should drop or correct three claims these findings contradict: 21.3 "between models the plan
keeps 2 studs or more" (findings 1 and 2; `propOverlaps` treats balls and cylinders as boxes, which the plan did not
model), 22.1 "audit 0 in every kind" and "prop overlaps 0" (findings 1 to 4), and 21.2 / 22.3 "an empty list"
(findings 8 and 9).
