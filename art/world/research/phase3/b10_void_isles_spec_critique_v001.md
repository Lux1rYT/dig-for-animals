# Biome 10, Void Isles: critique of spec v001

- **Date:** 2026-12-11. Adversarial read of `b10_void_isles_spec_v001.md` against brief v5 and v4 (rulings R1 to R5,
  Round, Foliage, Afloat) and the code. The code wins over any text.
- **Result:** 2 blockers, 4 majors, 12 minors. The shell config, colour keys, backdrop sums, the splices, DepthPlates,
  the bottom cap and `nextMarker` are right. The screen positions in V.1 are right. The first build stops on the cut
  rule. The value plan rests on a floor and crust that neither the game nor DropShots draws.

## How I checked

- **Read in full:** the spec (814 lines) and brief v5/v4.
- **Code read:**
  - `BiomeBuild.luau`: `colors`, `shell` (the cliff is skipped when `cliffTop` is under the band's bottom), `capTop`,
    the lip, the backdrop assert, `landing`, `markers`.
  - `Biome08.luau`, `Biome09.luau`: `cutRisks` (the cut rule, the edge rule, the hung check), `round()`, `lantern()`,
    `look()`, `host()`, `lamp()`, `emit()`.
  - `WorldChecks.luau` (`units`, `propOverlaps`, spots 8 to 12, the DepthPlate formula) and `LihFolkWorld.auditWorld`.
  - `SharedBuild.luau` (`bottomCap`, `notchBack`, `nextMarker`), `Checks.digCylinder`, `FloorEdges.luau`.
  - `DropShots.luau` (`stopPose`, and `scene`'s floor and crust colours).
  - Game side: `src/Shared/GroundFill.luau`, `GameConfig.GroundFill` and `FloorLooks.soil`, `FloorLooks.ground`,
    `DropController.buildLanding` and `buildCrust`, and `WorldMap` (a band's colour is its DigVolume's `digBase`).
  - Palettes and presets: `BiomePalette[9]` and `[10]`, `BiomeAmbience.order`.
  - Earlier work: `ConfigB08`, `ConfigB09` (`round`, `lantern`, `spot`), the b08 critique, the b09 council and its fix
    round 1.
- **Scripts** (in `C:\Users\Bruh\AppData\Local\Temp\claude\s\656888746223\scratchpad\b10crit\`):
  - `cam.py` is my own copy of `stopPose` (tilt 15, side 5, 4-stud stand-in, FOV 70, 16:9). It reproduces the spec's
    angle-to-x table (1.3) to 0.001 and the stand-in (x 0.446 to 0.565, top row 0.372).
  - `pieces.py` gives the screen boxes of every piece at the nine stops, with the dirt clipped at the stop.
  - `bands.py` gives the rows of the crust edge, the ceiling/sky seam, the level seams and the horizon.
  - `vm.py` is the spec's own b04 value model (`vals9.py`) under the section 18 preset.
- **Positions confirmed** (V.1 matches mine to about 0.02):
  - At +100 the Summit is x 0.044 to 0.388, rows 0.38 to 0.51. With the lantern and T3 it reaches row 0.331.
  - The moon lantern is at x 0.165 to 0.201.
  - The lead's column is x 0.25 to 0.46.
  - At +17 the II/III landing is at rows 0.27 to 0.39 and the newel at rows 0.35 to 0.52.
  - Note: the spec's own `stops_table.txt` is stale (it puts the lantern at x 0.34), but V.1 is right.

---

## Blockers

### B1. The first build asserts on the cut rule (3.2, 6.2, 7.1, 8.1, 9.3; `assertCut` true)

`B9.cutRisks` (which B10 copies) skips **only the edge rule** for `Foliage` and `Afloat`. The cut rule still flags any
part under `drop.thin` (6) across whose height crosses a stop range inside the reach. The thin-parts list in 3.2 misses
these:

1. **Grass tufts, 3 x 3 x 2 (`Foliage`), on tops inside stop ranges:**
   - the Foot Isle's four (+10.667 to +12.667, level III);
   - the obelisk island's four (+85.333 to +87.333, which crosses +86.333);
   - the Root Arch isles' 2 + 2 (+42.667 to +44.667, which crosses +43.667);
   - the landings' tufts (section 11 shows them; same heights as above);
   - isles 1 and 2 (+70 and +56, level II);
   - root chain B's tuft (in `Floating`, so the hung check applies: 3 across under `hangThin` 110).
2. **`round()` boxes.** Biome09's `round()` never sets the `Across` attribute. Biome08's `octagon()` and `disc()` do.
   Every box is therefore judged by its own narrow side:
   - Obelisk island `second` (14 x 8, +73.5 to +77): the two-box outline gives 14 x 4 and 7 x 8. That is 4 across, and
     it crosses level II's last stop, +75.333.
   - Obelisk island tip (8 x 6, +71 to +73.5): boxes 8 x 3 and 4 x 6.
   - Foot Isle `cliff` (14 x 12, +3 to +5): the three-box outline gives a 14 x 5 box, in level III.
3. **`isle()` tiers at 70 to 80% of the tier above** fall under 6. Section 8.1 also says "every tier 6 or more across",
   which the ratio cannot keep:
   - isle 2 (top 10 x 8): 8, then 6.4, then 5.1, then 4.1 (+50 to +56);
   - isle 1 (top 16 x 12): its third and fourth tiers drop to 4.1 to 7.7 (+62 to +70);
   - isle 3 (top 14 x 10): its tiers drop to 4.9 to 6.4 inside +94 to +100.
   - The two-box outline then halves the narrow side again: a 12.8 x 9.6 tier gives a 12.8 x 4.8 box.
4. **Paint that 7.1 does not mark `CutOK`:** the obelisk specks (1 x 1 x 0.2 at seeded heights from +87.3; those under
   +100 are in level I) and the 0.4-proud base rims.

`B10.cutRisks(root, cfg, { cutOnly = true })` comes back with roughly 25 to 35 lines, and `B10.build` stops.

**Fix:**
- **Tufts:** make them 6 x 6 studded clumps, or 0.6-tall flat patches marked `CutOK`. Or keep tufts only where a top
  plus its tuft ends at or under the window's end, and none on chain B. Tops are never seen from a stop (1.2), so
  nothing is lost.
- **`round()`:** set `Across = min(w, h)` on each box, as Biome08's `octagon()` does. Assert `min(w, h) >= thin` for
  any tier that crosses a stop range.
- **`isle()`:** clamp every tier at 6 x 6 and assert it. Isle 2 then has three tiers: 10 x 8, 8 x 6.4 and 6 x 6.
- **Paint:** mark every piece 0.6 proud or less `CutOK` by name: specks, base rims, corner strips and the newel's
  bands.

### B2. The value plan's fixed fields are not what the game or the captures draw (V, 5.1)

- **The floor.** The spec uses "the game's dirt (`digBase`, a lit top) 0.29".
  - Biome 10 has no entry in `GameConfig.FloorLooks.soil.byBiome`, which lists biomes 1 to 8. So `DropController` draws
    `FloorLooks.ground(digBase)`: (108, 88, 72) moved 0.16 toward (52, 43, 68), which gives **(99, 81, 71)**.
  - `DropShots.scene` draws the same, line 156.
  - Under the section 18 preset that renders **0.41 as a lit top, hue 49 (grey-brown)**.
  - That is 54% of every frame. It is lighter than every sky band: `back1` 0.14, `back2` 0.22, `back3` 0.32, `back4`
    0.38.
  - Level III's "darkest: back3 0.32, the dirt 0.29" is wrong. The step of the level III focal piece against the dirt
    is 0.34, not 0.43.
  - Biome 9's council already marked this: "the brown floor kills the mood".
- **The crust over level I.**
  - Today it is biome 9's ground look, (114, 93, 72), at **0.41 from below**. The spec says 0.48.
  - If Max takes the world chat's moon dust for biome 9 (Limestone (236, 222, 178), material factor 1.0), it renders
    **0.74 from below**. That ties the Summit's rim (`stone`, 0.75).
  - At +100 the crust is the largest light mass in the frame (21%, rows 0.12 to about 0.34). The focal piece would no
    longer carry the biggest step, and the eye goes up.
- **The captures cannot show either soil.** `DropShots.scene` always uses `FloorLooks.ground()` and never
  `FloorLooks.soil()`. Spec 21.2 rules out any DropShots edit.

**Fix:**
1. Propose biome 10's soil to Max through the game-code chat. One option: Slate at part colour (84, 70, 120). That is
   about (67, 56, 96) on screen and renders 0.35, hue 296, 0.20 from `back1`.
2. Write the V table twice: once with today's brown ground (0.41) and once with the proposed soil.
3. Plan level I for a crust at 0.74. Keep the Summit's lit rim and the moon lantern's white pane the only things at or
   over 0.7 inside rows 0.33 to 0.51, and keep the dark starfield band between the crust edge and the Summit. Also tell
   Max that a near-white biome 9 soil costs biome 10's level I step.
4. Name the floor and crust colours in the council evidence. Or have the world session let `DropShots.scene` call
   `FloorLooks.soil(index, digBase)`; biome 9's round 2 needs the same change.

---

## Majors

### M1. At +100 the Summit Isle sits on the horizon and does not read as floating (V.2, 6.4)

- At +100 the camera is at +101.99. The tip (+101) and the hangers (lowest +101) are 1 stud **under** eye level, and the
  low tier (+102 to +104) straddles it.
- The tip's bottom projects to rows 0.509 to 0.510, against a horizon at 0.510. The gap is 0: no sky shows under the
  isle.
- Every tier is seen edge-on, so "the stepped underside darkening to a violet tip" is not visible at +100. The isle reads
  as a stepped slab standing on the horizon line.
- At the same stop the other level I pieces also touch the ground:
  - the obelisks stand out of the dirt (rows 0.41 to 0.51);
  - both root chains end at +102 (row 0.501, horizon 0.509).
- Only the loose slabs and the 2.5-stud blocks visibly float.
- +100 is the shallowest and most common stop (brief v5 point 7). At +93 the same isle floats with a 0.059 gap.

**Fix:**
- Lift the Summit's whole underside to **+105 or higher**:
  - tip +105 to +106; low +106 to +107.5; body +107.5 to +109.5; second +109.5 to +111.5;
  - rim +111.5 to +113.5;
  - moon lantern +113.5 to +118 (post 0.6, frame 3.2, cap 0.6).
- Calculated gap under the tip at +100: 0.035 for a tip at +105, 0.042 at +106 (45 px at 1080p). At +93 the gap grows
  to 0.10. The rim's front edge rises to row 0.365.
- Let only thin hanging crystals reach down to about +103, as drips with void between them.
- End the root chains at +106 or higher (row 0.483).
- The council's two level I frames then differ as well: "hovering" at +100, "seen from under" at +93.

### M2. The stars are too small to read; biome 8's critique M1 and M6 again (10, 16)

- **Ceiling stars:**
  - They are 60% 1 x 1 and 0.3 thick under a ceiling seen at 6 to 12 degrees.
  - A 1 x 1 renders **1.5 px tall at ring 80, 1.05 at ring 100 and 0.58 at ring 140** (1080p; about 0.2 to 0.5 px on
    a phone), and 5 to 8 px wide.
  - They become flickering dashes, which is the spec's own worry (25.2).
- **Sky stars:** 60% 1 x 1. One stud on ring 160 is 4.4 px at 1080p and 1.6 px on a phone.
- Biome 8 v002 fixed exactly this, with ceiling stars as 3 x 3 and 4 x 4 tiles and sky stars mostly 2 x 2 and 3 x 3.

**Fix:**
- **Ceiling:**
  - Use 3 x 3 and 4 x 4 `paleNeon` tiles, concentrated over rings 66 to 110 where the level I frames see the ceiling.
  - Better still, hang small cubes (1, 2 and 3 studs, +116 to +119.7) whose vertical faces face the camera. They stay
    in `Floating` above `hangThin`.
- **Sky:** use 2 x 2, 3 x 3 and crosses, with no 1 x 1. This also answers biome 9's "stickers at one size".

### M3. Levels II and III read alike (6.2, 6.3; brief v5 point 9)

- Both levels use the same 18 x 12 x 4 slab, in the same colours, at the same radius, every 30 degrees.
- The only difference is the core:
  - level III has an 8 x 8 `stoneShade` newel (x 0.343 to 0.379 at +17, about 0.036 of the width);
  - level II has a 5-wide translucent Beam (about 0.02).
- The landing and the lantern differ, but the scored frames +60 and +17 both show "pale slabs spiralling over a round
  landing".
- Biome 8 won with a lead whose **silhouette** changed per level (nose, window, fins).

**Fix:** give each level's slabs a distinct form, for example:
- **Level II:** amethyst prisms hung under every slab (`Round`, 6 or more across) and slab undersides lit violet by
  PillarLight. A floating flight of crystal-bottomed slabs.
- **Level III:** treads that run into the newel (no gap), with `stoneShade` tops, and a darker, chunkier stair. A
  built stair round a column.

Also make one value step from level to level in the slab colour itself, not only in the lights.

### M4. The secondary heroes have no value step against their backdrop (7.2, 7.3; brief v5 point 9)

- **The Root Arch's roots:** `root` 0.37 on `back3` 0.32 is a step of 0.05. At +17 (rows 0.41 to 0.47) and +1 (0.30
  to 0.38) the arch, which defines the hero, dissolves into the sky. This is the hero of open question 5.
- **The Heart's `crystalDeep`:** 0.39 on `back3` 0.32.
- **The obelisk shafts at +100:** `cliff` 0.32 on the starfield 0.235. Only the 1-wide strips part them.

**Fix:**
- Roots: give them a lighter top or edge, `rim`-like at about 0.55, or lift `root` to about 0.5.
- Heart: put `crystalDeep` only on the faces turned away from the camera.
- Obelisks: make the corner strips 1.5 wide.
- Or drop the Root Arch (question 5) and save 26 parts.

---

## Minors

1. **Crust and starfield rows (1.4, V.1).**
   - At +100 the crust's far edge is at row **0.33 to 0.34** in the middle and 0.27 to 0.31 at the sides, not "about
     0.27".
   - The ceiling/sky seam is at 0.42 to 0.43, not 0.46.
   - The shares table looks right; the prose does not.
2. **SummitLight's ring.** The lantern at (along -30, in 18) is at **ring 76.2**, not 70. `bulbClear` still passes.
3. **Clashes inside the lead (6.1, 6.2, 6.4).**
   - The newel's 8 x 8 square reaches 4 (|sin| + |cos|) = 5.46 from the axis at theta 30 and -60. The slabs there sink
     **0.46** into it, so they are not "1 stud off".
   - The west hangers (along -4 and -3, +101 to +104) can meet slab 390's inner corner (along -2.7, top +101.33).
   - Fix: turn the newel 45 degrees or start the slabs at r 6, and give the hangers' "in" values.
4. **Obelisk caps against the blocks (7.1).** A 4 x 4 x 2 cap "at the tip" overlaps a block "1 over each tip".
   - If the blocks go 1 over the caps, the tallest block reaches +119.5 and breaks `clear` (+118).
   - Fix: make the cap the tip's top 2 studs.
5. **The lantern helper (6.2, 15).** Biome09's `lantern()` builds a standing lantern with `B.lantern` sizes and a
   hard-coded `glowNeon` pane. The spec's hung lantern (posts, plates, finial, chain) is new code.
   - `GLOWING` must also list `paleNeon`, `warmNeon` and `oreNeon`, or `look()` builds them as Plastic.
6. **Root chain heights (9.3).** Three 4-stud blocks down to +102 end at +114, but the strand starts at +116: there is a
   2-stud gap. Say which block is spaced.
7. **The rind (10).**
   - `Art.band` calls `spec(i)` and takes a look table. The call as written passes a colour and no function, so it
     errors.
   - "All round" puts the rind across the elevator notch (open at rings 64 to 70 at north) and the landing's hang
     posts. No check catches either, because the Landing is not a unit.
   - "Rind 24" is really 72 parts.
   - Fix: build the rind on sides 135 to 255 only.
8. **The floor's colour (5.2).** `capTop` "back4" equals band 4's `back4`, so in the pass the seam between the floor and
   the wall vanishes. The bible asks for a step of 0.10. Use `cliff` or `cap` for the floor top.
9. **AnimalSpots (8.5).**
   - The I/II landing's spot at (0, in 14) sits 1 stud outside slab 330's edge with 1.33 studs of headroom, so a
     4-stud animal would pass through the slab.
   - The two floor spots (148 and 252, +0.4) are under every stop's dirt and outside the seen arc.
   - The count, 10, passes.
10. **Box test against the spec's own rule (3.7).** Cube (222, ring 140, +83, size 3, tilted) comes 3.1 to 4.2 studs
    from the obelisk island's back edge, against the spec's own 4-stud assert. Move it to ring 144.
11. **The Beams (9.1).**
    - A FaceCamera vertical Beam collapses when seen from above (the pass, at up to 84 degrees down).
    - Pillars 2 and 3 end in `Flow` floor hosts outside their atomic heroes, so a Beam drops out while one host is
      streamed out. Put the floor hosts inside the hero models.
    - The dirt does cut a Beam cleanly, since Beams are depth-tested against the opaque GroundFill boxes.
12. **Level I clutter and Neon hue.**
    - `stone` cubes (0.75) at level I compete with the focal piece. Use `rim` or `crystal`.
    - The "magenta" pane (`oreNeon`, renders #BC01F2) is hue 315, the same as `back3` and `back4`. It reads violet; the
      magenta comes from `lightMagenta`.

---

## The open questions (spec section 26)

1. **`Afloat` and rule 1: yes, in code.**
   - The edge rule in B8/B9 `cutRisks` tests both the lowest and the highest point of a part, and returns before both
     for `Afloat`.
   - Nothing else checks floor-standing tops: FloorEdges sees only CanQuery parts.
   - So the spiral does not collapse. Ask the world session to write the reading down, because R4 says "floor-standing".
   - The cut rule still applies (B1).
2. **Beams: keep them.** They cut cleanly at the dirt, and Neon columns were biome 7's failure. Watch the pass and
   streaming (minor 11).
3. **The newel: keep it.** It is level III's main silhouette difference (M3). Fix the overlap (minor 3).
4. **The rind: keep it,** on the seen sides only (minor 7). Its value depends on the crust case (B2).
5. **The Root Arch:** keep it only with a value step for the roots (M4). Otherwise drop it.
6. **The fourth band: accept.** The sum is exactly 119.6, and the seams at +85.333, +42.667 and +20 all stay more than
   8 studs from any stop for FloorEdges.

## No wall at ring 128, and the last biome

- **The dirt does not need a wall.**
  - GroundFill's rays (120, `maxRadius` 190) pass the CanQuery-off dressing and stop on the backdrop on ring 160, which
    is built with `query`. The dirt runs to ring 161.5 at every stop.
  - FloorEdges' downward probe meets only band seams at least 17 studs above any stop, so "B10: L1 clear; L2 clear; L3
    clear" holds.
  - At the pit wall there is only the invisible PitBoundary.
- **What the player sees:** a dirt plain out to the painted sky at every stop, as in biome 8. Things read as floating
  only where sky shows between them and the horizon (M1).
- **The shell and the last biome are right as specified:**
  - the floor terrace builds no cliff (`cliffTop` -3.6 is under the band's bottom);
  - the bottom cap's top is at -1296, and `Palette[11]` is nil, so it has no cracks;
  - `nextMarker.neon[10]` puts a panel in biome 9's last 12 studs and lifts biome 9's notch-back low piece by 12;
  - DepthPlates are floor(1295 / 64) = 20;
  - `Ambience.order[11]` is "VoidIsles";
  - the 7 lights, 23 emitters and the budget (about 1,200 to 1,250 parts with the rind recounted) are inside the limits.

## Verdict

**Not ready for code.**
- **B1** is mechanical but certain: the first `Dev.run("biome", 10)` stops on `assertCut`.
- **B2** undermines the value plan, which brief v5 puts first. The dirt is brown 0.41, not violet 0.29, and the crust
  may come out at 0.74.
- Fix both in v002, together with **M1** (lift the Summit off the horizon at +100) and **M2** (stars big enough to
  read).
- M3 and M4 decide whether the levels II and III frames and the secondary heroes reach the bar.
- The geometry, the screen positions, the shell and the splices are sound.
