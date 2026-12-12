# CP3b brief: spec, then build, one biome (5 Sudsy Springs or 6 Ember Core), 2026-12-02

## v5, after biome 7 (2026-12-08): adds to v4 (v4 stays in force)

Biome 7 (Upside Outback) scored 5.0 before and after its fix round (`research/phase3/b07_sample_council_v001.md`).
Its middle level was strong; these cost the points:
1. **One readable focal piece per level, not a crowd.** Biome 7's top level hung six props (house, tank, windmill root,
   tree belly, ute, gum clumps) in one band; no seat found a focal point. Give level I one big, bright, simple shape in
   front, and keep the rest of the hung band sparse and lower in value.
2. **Light effects are not slabs.** Opaque Neon columns read as "flat yellow bars, not light". Make a light shaft from
   a soft translucent sleeve plus particles or a Beam, with at most a thin bright core.
3. **Stay in the stud/voxel language.** Smooth balls and plain smooth rings read as off-style beside stepped voxel
   shapes. Build round silhouettes from stepped boxes. Where the edge rule forbids level tops in a band, use pieces
   turned so no face is within 20 degrees of horizontal (the `Round` exemption), or move the piece out of the band.
4. **No large plain wall at any level.** A level III wall needs painted pattern, value steps or a scene across the seen
   arc (biome 7's blank cloud wall cost a point from every seat until it became sky with clouds).
5. **Neon calibration:** (204,112,26) renders warm gold, (226,96,24) orange; pale oranges render lemon yellow.
6. **Value structure per level comes first (Max, 2026-12-08, after four rounds of biome 7 at 5.0).** In the spec, give
   each level a value plan before any prop: what is darkest, what is lightest, and the one focal piece that carries the
   biggest step against what is behind it. Colour passes after the build did not move biome 7's median at all.
7. **The top level must carry the biome's identity on its own.** Most drops stop on level I and the game's crust and
   dirt take most of that frame: what shows in +86 to +120 has to say which biome this is. Biome 7 put its best material
   (the sky) below level II and showed only the underside of things at level I.
8. **Studs on organic shapes:** crowns, bushes and clouds as level studded Plastic boxes (`Material.Plastic`, every face
   `SurfaceType.Studs`), not balls or turned cubes (turned cubes read as "faceted low-poly"). Ruling (world session,
   2026-12-08): foliage hanging in open air, marked `Foliage`, is exempt from rule 2; the cut rule still holds.
9. **Biome 8 (Star Side) met the bar on its first build (8.75)** with this method: a value plan per level in the spec,
   the critic step, then v002 and the code. One lead whose section changes per level (nose, window, fins) named the level
   in every frame. Its one weakness, from all three seats: level I's focal piece (the nose cone) was too small under the
   crust. Make level I's focal piece big: about a third of the frame's width at +100, not a distant cone. Also give
   secondary heroes a lighter rim so they part from a dark backdrop. Afloat bodies in open air are exempt from rule 2
   like Foliage (world session, 2026-12-08).

## v4, after biome 6 (2026-12-07): this section wins over everything below it, v3 included

**Biome 6 (Ember Core) scored 5.8, then 6.3 after fix round 1** (`research/phase3/b06_sample_council_v001.md`,
`b06_fix1_council_v001.md`); a last round on level I followed. The master chat (on Max's behalf) set the process for
7-10: **one build, one council, at most one fix round, then move on**, because the seats move about 1.5 points between
rounds on their own (one seat went 7.1 to 5.4 on frames that fixed what it named).

**The stop rule is final** (Max, 2026-12-05, "lets do first level"; `GameConfig.Drop.reach`): level I's shallowest stop
is `firstLevelStuds` 20 under the ceiling, levels II and III `intoStuds` 10 under their top line. Stops: **level I +100
to +86.3, level II +75.3 to +43.7, level III +32.7 to +1** (v3's "intoStuds 20 everywhere" is gone). `landTilt` 15 and
`landSide` 5 stay. `gen/FloorEdges.levels()` reads them. Capture at +100, +93, +75.3, +60, +43.7, +32.7, +17, +1, the
fall (shovel +80 before a +17 stop) and the pass (shovel +95, no dirt).

**The world session's rulings (2026-12-07), in force:**
- R1, rule 2 (no proud band 0 to 8 studs over a stop) covers **horizontal edges** only: a top edge, sill, ledge, lip
  or strap edge. Vertical pieces rising out of the dirt pass. A strip **0.6 proud or less is paint** (Max accepted
  0.6-deep layers in biome 3).
- R2, BiomeBuild's 1-stud cap overhang stays as in biomes 1-6.
- R3, hung pieces keep `hangFloor` 101 (one over the highest stop) and chunky bodies under `hangThin` 110.
- R4, a floor-standing top is safe at +1.3 or under, +40.7 to +44, +83.3 to +86.6, or +108 and up (rule 1).
- R5, at most 12 lights (all on the lead and heroes) and 30 emitters; the build asserts both.

**Lessons from biome 6, to meet in the spec:**
1. **BiomeBuild needs `ceiling`, `plate`, `plateText` and `recess` in `B0N.colors`**, or the shell build errors.
2. **Every wall piece calls `fits()`** (a piece crossing a corner of the 24-gon asserts); at most 12 AnimalSpots
   (`Biome.alcove` makes one per alcove).
3. **Wall-mounted models under a terrace need `LF_AllowBury` as well as `LF_AllowFloat`:** the audit drops its ray
   from above and meets the terrace first (44 wall-paint models failed the first check run).
4. **The top-level stops are every biome's weakest frames.** The game's crust and dirt fill most of the frame; level I
   is a band from the dirt (+86.3 to +100) to the ceiling (+120). Put a big, bright focal piece in +101 to +118 (it hangs,
   so it is never cut), a lit horizon behind it (a backdrop band can be Neon: `backdrop.bands` entries take
   `neon = true` since 2026-12-07), and keep the level I foreground from merging into one dark mass (a value step between
   neighbouring props).
5. **Grade and haze:** keep the preset's grade in the family (Contrast 0.12 to 0.16, Saturation 0.15 to 0.25) and the
   atmosphere thin (Density 0.15 or less, Haze 0.1 or less). Biome 6's first preset (0.05 / 0.08, Density 0.22) read as
   muddy to every seat.
6. **Neon renders brighter and shifts hue** (a pale orange rendered lemon yellow): pick Neon colours a step darker and
   more saturated than the target, and look at one capture before the council.
7. **No blank slabs:** a run of same-colour columns reads as one slab. Alternate colours and give each a seam.
8. **Dark iron with Neon accents** reads better than pale iron under a warm haze: a hero needs a value step against
   the ceiling and wall behind it.
9. Biome 6's wall-mounted dressing, cut check (`B6.cutRisks`) and edge rule handling are a working template: copy
   them.

## v3, after biome 5 (2026-12-05): this section wins over everything below it, v2 included

**Max accepted biome 5 (Sudsy Springs) on 2026-12-05 ("Accept, go to 6-10").** It scored 8.8 with the game's tilted
stop camera and 5.8 with the old one (`research/phase3/b05_fix1_council_v001.md`). The world fix round alone moved
nothing; the camera did. Biomes 6-10 are designed for the tilted camera from the start, with these lessons.

**The stop camera is tilted now** (`GameConfig.Drop.camera.landTilt = 15`, in the game-code chat's build; copied in
`gen/DropShots.stopPose`):
- r = max(size, 2); feet = (0, stop height, -3.2) (the animal 3.2 north of the axis); position = feet + (0, 4 + 0.3r,
  -max(12, 2.4r)); aim = feet + (0, 0.5r, 0). The camera is then swung 15 degrees down round the aim, and kept at
  least 1.5 studs over the dirt. Field of view 70.
- For the 4-stud stand-in this puts the camera about 2 studs over the dirt, 12.4 studs north of the animal, looking
  level and south. The horizon is the middle of the frame: the lower half is the game's dirt, the upper half is the
  biome.
- **Two trials Max said yes to (2026-12-05, "Yes, try both"; in the dev place, not committed, he may still undo
  them):**
  - `GameConfig.Drop.camera.landSide = 5`: after the pose above, the camera moves 5 studs along world +X (its left)
    and still looks at the animal. The view turns about 22 degrees toward angle 270.
  - `GameConfig.Drop.reach.intoStuds = 20` (was 10), for every level: the shallowest stop is 20 studs under the
    level's top, and the luck share moves it down at most 0.6 x the room left. Without a head start the stops fall in
    **level I +100 to +92, level II +65.3 to +52.3, level III +22.7 to +9.7** (band-relative); a head start can go down
    to 1 above the level's bottom line.
- **The stop frame with both trials** (calculated for a 16:9 frame from the pose; not measured on a phone):
  - from the horizon up to about 28 degrees above it (the DropHud covers the top 12%);
  - the arc seen from the axis is about **140-245 degrees**, centred near 202; the HUD's right fifth covers beyond
    about 245;
  - **the animal hides about 193-214 degrees**, from the dirt up to about 10 degrees above the horizon.
- `gen/DropShots.luau` captures this pose (`stopPose` has `tilt` and `side`; defaults 15 and 5). It is not in
  `Dev.MODULES`: reload it by hand (HTTP GET into `ServerStorage.WorldGen`) after an edit.

**Lessons from biome 5, to meet in the spec, not in a fix round:**
1. **The animal hides what is straight behind it.** The stand-in covers about 17 degrees of the frame's width, from the
   dirt to about 10 degrees above the horizon. Biome 5's tub sat straight behind it (camera unshifted) and was hidden
   at most stops. With the side trial the hidden patch is about **193-214 degrees**, not 180. So:
   - the lead at 180 now shows beside the animal; keep it there;
   - put no level's focal point only inside 193-214; a piece there must be taller than about 10 degrees above the
     horizon at that stop, or have a twin outside the patch;
   - if Max undoes the side trial, the patch goes back to about 172-188: design so the lead still reads then (wider
     than the patch, or masses on both sides of it).
2. **The shallowest stop of level I is +100** (with `intoStuds` 20; it was +110), so level I's frame is a band of
   about 20 studs between the dirt and the ceiling at +120. Put level I's focal point in it: ceiling pieces that hang
   down to about +105, crowns that reach into the band, a lit band near the crust. If Max undoes the trial it goes back
   to a 10-stud slot at +110: keep something in +110 to +118 as well.
3. **Light and mood were 1 from every seat (W4).** Build them in: each level has its own light (a warm or cool step
   and a value step from level to level), at least one lit focal point inside each level's stop frame, glow on the
   lead at the player's height, and a mood that reads without shadows (phones below quality 4 have none).
4. **Every level's frame needs detail at its own height.** In biome 5 the stop frames were a thin strip until the
   mid-wall ledges, shelves and props went in. Design a band of props just above each level's possible dirt heights,
   all round the seen arc.
5. **The dirt cuts props at stops.** Every slice the dirt can make through a prop is round or at least 6 studs across:
   no thin legs, holes or arched handles in the dirt's reach (the prop research's rule 19).
6. **Defects that cost points in biome 5, avoid them:**
   - Neon on a saturated colour renders as a hot glow of another hue (violet came out pink). Use plain colour plus a
     small light-coloured glint, or Neon only on near-white.
   - Pale discs and flat tops on a pale wall read as grey ovals; give props a dark or saturated anchor (rule 11).
   - A flat slab reads as nothing; every prop needs a silhouette that names it.
   - A pale vertical piece on a wall of the same hue vanishes (the tap). Keep a value step between a hero and its
     backdrop.
7. **The fall view held up** (the tops of the lead and the bottles read). Keep the lead's crown and the terrace rings
   readable from above.

**Scoring:** the council judges the fall, the pass and the stop frames with the game's current pose (tilt 15, side 5)
at **+100, +93, +60 and +17** in each biome's own band (level I's shallowest and a typical level I stop, then a level
II and a level III stop), with the HUD zones marked and the dirt, crust, HUD and stand-in named as fixed. Median per criterion, bar
8.5, at most three fix rounds.

**Not in force any more:** the floor-look pick (the game draws its own dirt at the stop, and the floor-look council
showed the floor is not the lever).

## v2, Shovel Drop (2026-12-02, later): this section wins over the sections below it

**Max picked the game's core loop: Shovel Drop.**
- The player throws the shovel from the rim. The camera falls with it down the pit's axis past every open biome and
  its three levels. The shovel stops on the axis inside the deepest open level, an animal bursts out, and the climb
  back up passes every biome again.
- The hand dig is retired. A player no longer stands on a floor in the band, so the standing views below (the reveal's
  hold frame, the top-floor compass strip) are no longer the design views.
- Max also decided that every biome has three levels. Biome 5 is built alone, as the sample for his review; biomes
  6-10 wait for it.

**The levels** (the game-code chat's contract): thirds of the whole 128-stud band.
- In band-relative studs above the band's bottom, the level lines are at **+85.333** (level I/II) and **+42.667**
  (level II/III). Level I's top is the band's top (+128), but its open part starts under the 8-stud trim, at the
  ceiling (+120).
- **The stop depths:** the shovel stops inside the deepest open level, between 10 studs under the level's top (under
  the ceiling for level I) and 1 stud above its bottom line:
  - level I: +110 down to +86.3;
  - level II: +75.3 down to +43.7;
  - level III: +32.7 down to +1.

**The views that matter now** (`src/Client/Controllers/DropController.luau`, read only; numbers in `GameConfig.Drop`;
axis (0, y, 0); north = -Z, south = +Z = angle 180):
1. **The fall:**
   - Field of view 70, no roll. The camera is 10 studs above the shovel: on the axis inside the crusts (client-drawn,
     at each band's top, with a 9-stud shaft); in open air it eases 14 studs north of the axis (back to the axis over
     26 studs before the next crust).
   - It looks at a point 4 under the shovel and 0.3 x the offset south, pitch at most 84 degrees down. So it faces
     south and down: from the code (`fallPose`), at the full 14-stud offset the look is atan(14 / 18.2), about 38
     degrees down (the chat's summary said 70; the code wins). On the axis it clamps at 84 degrees, almost straight
     down.
   - A biome passed on the way deeper takes 0.5-0.8 s (about 180-240 studs a second). The biome it stops in takes up
     to 3 s, slowing to 35%.
   - The same rule runs in reverse on the climb back up.
   - What reads: colour at a glance, the tops of big forms (the lead's crown seen from above), terrace rings as level
     marks, the south wall's lower section ahead. Fine clutter strobes at that speed.
2. **The stop pose (one per level):**
   - The animal comes out 3.2 studs north of the shovel, facing north. The camera stands max(12, 2.4 x size) studs
     north of the animal, 4 + 0.3 x size above the floor, and looks south at the animal's middle, slightly down.
   - Behind the animal is the south wall and the lead at that depth, about +-50 studs of height round the stop depth.
     The two heroes at about 140 and 220 sit near the frame's edges.
   - **The client's ground fill:** at the stop depth the game draws dirt from the pit's edge out to the first wall or
     object it meets (GroundFill). Everything below that plane, inside its reach, is hidden: the player's ground is
     dirt, not a terrace, except when the stop is near a level line.
   - The DropHud covers the top band of the screen and its right fifth.
3. **Every stop depth must have something worth seeing behind the animal.** The lead and the south wall need detail
   along their whole height, in three sections, one per level, not just a crown. Each level needs its own focal point
   at the player's height.

**Terraces on the level lines (Max's yes):**
- Terrace floors at +0 (at the pit's edge), +42.667 and +85.333 exactly. A stop near a line then meets a terrace
  flush, and from every stop in a lower level the upper terraces read as ledges, the level marks.
- Off the 2-stud grid by 0.667 is fine for these heights only.
- Things standing on lower terraces meet the dirt plane of a stop above them: design them to look right where the
  dirt cuts them (a heap emerging from the ground reads; a thin pole cut mid-height does not).

**What this replaces below:**
- Design rules 1 (the reveal frame) and 2 (the compass pieces) are replaced by the views above. Keep `lead.angle` 180.
- The spec's "compass pieces" and "reveal frame" sections become:
  - "the fall view" (what reads at 0.5-3 s from 10 above the shovel, facing south and down);
  - "the stop poses" (one per level: what stands behind the animal at the shallowest, middle and deepest stop of each
    level);
  - "level marks".
- Add "streaming": big pieces that must arrive whole, and anything that would pop in on a fast fall.
- Everything else below stands: palette ownership, value ladder, hanging, budgets, hard rules, file ownership,
  compile-only.

**The world fixes already in** (2026-12-02):
- the notch's back panel (`SharedBuild.notchBack`);
- the bottom cap (`SharedBuild.bottomCap`), which moves under biome 5 when `BuiltBiomes` becomes 5.

**Captures:** the world session captures the sample from these poses (fall frames at several depths, a stop in each
level), not from the CP3a shot list.

Read this whole brief first. Then read `IMPL_BRIEF.md`, `FIX2_BRIEF.md` and `FIX3_BRIEF.md` in this folder: their
rules hold where this brief does not change them (file ownership, `--!strict`, seeded randomness, no magic numbers,
compile check, short report). Where they differ, this brief wins.

## What you do, in two stages

1. **Stage 1, now: the spec.** Write `research/phase3/b0N_<name>_spec_v001.md`. Then stop and report. An adversarial
   critic reads it next.
2. **Stage 2, when the world session messages you:** revise the spec to v002 from the critique, then write the code
   (`gen/Biome0N.luau`, `gen/ConfigB0N.luau`, snippets) and compile it. Keep your context between the stages.

## Where things are

- Repo `D:\roblox obs\dig-for-animals\art\world`. Generators in `gen\` (the source of truth). The world plan for
  this work is `PHASE3_5TO10_PLAN.md`; read its "Lessons from CP3a" section.
- **Your biome's bible entry:** `BIOME_BIBLE.md`, section 2 (Ember Core is final there; Sudsy Springs comes in your
  prompt as a draft file until the bible is rebuilt).
- **Patterns, current after fix round 3** (read the code, it wins over any older note): `gen/Biome03.luau` +
  `gen/ConfigB03.luau` (a bright biome), `gen/Biome04.luau` + `gen/ConfigB04.luau` (a dark biome), plus
  `BiomeBuild.luau`, `SharedBuild.luau`, `Kit.luau`, `BandTests.luau`, `BiomeAmbience.luau`, `WorldConfig.luau`
  (the `Config.Shared`, `Config.Tile` and `BuiltBiomes` lines, and how `ConfigB03` is required).
- **Format examples:** `research/phase3/b03_wafer_cliffs_spec_v002.md` and `b04_glow_circuit_spec_v002.md` (their
  section lists are a good skeleton; they are longer than you need), and their critiques beside them (what a critic
  catches).
- **Older maps** (some facts are out of date: the code wins): scratchpad
  `C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4a21aa32-ca9e-4c5c-baa6-4e51e08fd4f9\scratchpad\map_framework.md`.
- Work files of your own (Python models and the like) go in the scratch folder your prompt names.

## Decisions in effect

- Max, CP1: the round pit (radius 64), 128-stud bands, one dig floor per player across the pit, the three swaps
  (5 Sudsy Springs, 7 Upside Outback, 9 Cheddar Moon).
- Max, CP2:
  - calmer, finer dig floors (done in the palette: do not touch);
  - generated parts now, Blender meshes later as they arrive (Max uploads meshes, so use none);
  - working names;
  - streaming 320 / 1024;
  - SlopLab owns assets: no new asset ids.
- Max, CP3a: the reveal camera (`research/phase3/reveal_spec_v001.md`), then biomes 5-10.

## Design rules from CP3a (these are where the score was lost; meet them in the spec, not in a fix round)

1. **The reveal's hold frame is the biome's first real view.** The camera holds on the bottom floor near the pit
   axis, about 12 studs behind and 3 above a 4.5-stud head, looking toward `B0N.lead.angle` (180 = south unless you
   choose otherwise) and lifted about 35 degrees, with a 70-degree vertical field of view, then pans 12 degrees
   either side. The player's own floor above is hidden in the shot. Design that frame:
   - the lead fills it from near the bottom to the ceiling;
   - the two neighbouring heroes sit at its edges, or one in each pan end;
   - nothing big blocks the lead at the pit side.

   In the spec, add a section "The reveal frame" that says what is in it, left to right, with the angles.
2. **Compass pieces** (FIX3 brief, Rule 1, geometry and tags exactly as written there): four, N/E/S/W, in the
   top-floor strip, each at least 14 studs high and 24 wide inside the strip, with a different silhouette and colour
   each. S is the lead's top or a part of it. Plan them from the start; give a table with ring, size inside the
   strip and colour.
3. **Mid-wall story groups** (FIX3 Rule 2): no big bare tile fields on the middle and upper walls. Use odd-numbered
   groups (one big, two middle, a few small), on ledges or wall-mounted, never floating.
4. **Palette ownership:**
   - Use only your biome's own palette roles plus secondary colours derived from them, which go in config `colors`
     with a comment.
   - Use at most two accent colours besides the wall family. Primary-colour clutter cost Wafer Cliffs a point.
   - Never use another biome's accent, and never pink (hue 330-25, Oklab chroma 0.08 or more).
   - No near-black part colours (luminance under 0.07) except the palette's own wall and floor roles.
5. **Value ladder:** the lead is the lightest (bright biome) or brightest-glowing (dark biome) mass, then the
   heroes, then the walls. Floors stay calm. "Calm is not pale."
   - A dark biome needs lifted darks and lit edges, so the walls never read as one flat field.
   - Phones below quality 4 have no shadows: value and colour carry the look.
6. **Hanging things** hang visibly, on a cord, chain or stalk 1-2 studs thick, and carry `LF_AllowFloat`.
   - Nothing floats loose unless the bible says the biome floats.
   - Lanterns have a lantern silhouette (body, cap, base), not a spike.
7. **Budgets:**
   - under 10,000 instances per biome (CP3a built 2,649-3,478);
   - at most 12 PointLights, all with shadows off and all on heroes;
   - particles at most 40 emitters, client-cheap;
   - few see-through parts in any one view;
   - no scripts in the biome: particles only, nothing moves.
8. **Hard rules (unchanged):**
   - nothing inside radius 64 below the surface;
   - chunky blocks on a 2- or 4-stud grid;
   - decor has CanCollide, CanTouch and CanQuery off;
   - collision only where players stand;
   - 8-12 `AnimalSpot`s;
   - the framework's markers, plates and landing;
   - `build(cfg)` returns `(root, markers)` like the other biomes.

## Bands

Each biome is 128 studs tall. The CP3a contract gives the DigVolume tops and bottoms:
- B05 Sudsy Springs: -528 to -656;
- B06 Ember Core: -656 to -784.

Get the exact layout numbers (`L.ceiling` and so on) from the framework code, not from this line.

## The spec's sections (keep it to about 40-80 KB)

- decisions on one screen;
- the band, the floors and what each floor sees (computed);
- shape language and the contrast with both neighbours;
- the places and the angle plan, a table of what stands at which angle and ring;
- colours: the palette, the value ladder, secondary colours with their Oklab checks, Neon colours;
- the lead, then each hero;
- flow features;
- walls, alcoves and animal spots;
- the ceiling;
- floating and hanging;
- the compass pieces (table);
- mid-wall story groups;
- the kit and story groups;
- the backdrop;
- particles; lights;
- the ambience preset;
- the reveal frame;
- the budget estimate by category, computed;
- config: the keys and structure, with representative values. The full file comes in stage 2.
- the generator: its outline and sketches of the hard parts;
- checks and acceptance (`BandTests.views` targets, the compass measure, overlaps, budget);
- open questions for the world session or Max.

Plain English, short sentences, no em dashes in what you write.

## File ownership (strict: other sessions edit files in the same folders)

- **Stage 1:** your spec file only, plus your scratch folder.
- **Stage 2:**
  - `gen/Biome0N.luau` and `gen/ConfigB0N.luau` (new files);
  - snippets in `research/phase3/impl/` named `b0N_*.luau` (ambience preset, and anything outside your files as
    exact old and new text).
- Never edit `WorldConfig.luau`, `BiomeBuild.luau`, `BiomeAmbience.luau`, `BiomePalette.luau` (generated),
  `Shots.luau`, `ShotList.luau`, `Dev.luau`, `_load.luau`, `HubBuild.luau`, `Art.luau`, `Kit.luau`, or any file of
  another biome. The world session splices snippets in.

## Studio (compile only, in stage 2)

- The studio id changed after an update: `ba26da4e-c5fc-4497-8174-b524cf008d83`, Edit. The file server
  `http://127.0.0.1:34999/` serves `gen\`.
- Compile with `loadstring` as `IMPL_BRIEF.md` shows, and put HttpEnabled back as it was.
- Never build, change, save or play the place. Never touch the other open Studio window (the published game).
- Status line: `-- Status: reviewed, not run (2026-12-02): CP3b.`

## Report (your final message, short)

- **Stage 1:** the spec's path and size; the lead and the reveal frame in two lines; the compass pieces; the budget
  estimate; your open questions.
- **Stage 2:** the files written; the deviations from the spec and why; new config keys; snippets, and what the world
  session must splice.
