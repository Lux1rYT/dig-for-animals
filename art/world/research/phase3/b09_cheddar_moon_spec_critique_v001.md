# Biome 9, Cheddar Moon: critique of spec v001

- **Date:** 2026-12-09. Adversarial read of `b09_cheddar_moon_spec_v001.md` against brief v5 and v4 (rulings R1 to R5,
  Round, Foliage, Afloat) and the code. The code wins over any text.
- **How checked:** read `BiomeBuild` (shell, colour keys, terrace and backdrop asserts, `untiledCliffs`, `cliffColors`),
  `Kit`, `Art` (`ringFace`, `tileWall`, `pivotBottom`), `WorldConfig` (Shared, `nextMarker`, `bottomCap`,
  `BuiltBiomes`), `SharedBuild`, `Checks.digCylinder`, `WorldChecks` (`propOverlaps`, `audit`, markers, budget),
  `LihFolkWorld.auditWorld` and `budgetReport`, `FloorEdges`, the game's `src/Shared/GroundFill` and `GameConfig`,
  `DropShots`, `BiomeAmbience`, `BiomePalette[9]`, `BiomeReveal`, `Dev`, `_load`, `ConfigB08` and `Biome08` (helpers,
  `emit`, `lamp`, `spot`, `B8.cutRisks`, build asserts), the b07 and b08 critiques, the bible's biome 9. Ran
  `B8.cutRisks`' `across()`, `levelTilt()`, `proud()` and edge windows by hand on every spec part. My own scripts in
  `C:\Users\Bruh\AppData\Local\Temp\claude\s\656888746223\scratchpad\b09crit\`: `proj.py` (a copy of `stopPose`),
  `frames.py` (every focal piece at the nine stops, 4-stud, 10-stud and phone), `raster.py` and `ascii.py` (a per-pixel
  map of what each stop frame shows: wedge, wall, ceiling, sky patch, each backdrop band), `fall.py` and `fallmap.py`,
  `hotel.py`, `lant.py`, `patch.py`, `mc.py` (Monte Carlo of two seeded asserts), `vals.py` and `colors.py` (values and
  Oklab), `widen2.py` (the M1 fix). Nothing run in Studio.
- **Counts:** 2 blockers, 3 majors, 12 minors.

---

## Blockers (the first build or the first check run fails)

### B1. The "no star inside the sun or the moon" assert fires on almost every seed (16)

Section 16 draws 12 stars per side in +86 to +119 across the whole side (+-20.56) and asserts that none lands in the
sun's disc (side 180, halo 16 centred at along 11.2, +106) or the far moon (side 195, 12 at along -8.4, +110). The discs
cover a large share of that field. Monte Carlo with the spec's mix (40% 2 x 2, 40% 3 x 3, 20% 5-wide crosses):

| test | side 180 (sun) | side 195 (moon) | either side |
|---|---|---|---|
| star box overlaps the disc's square | 0.98 | 0.93 | **0.999** |
| star centre inside the disc | 0.90 | 0.71 | **0.97** |

The first `Dev.run("biome", 9)` stops in `space()`. Without the assert it is worse: stars are 0.3 proud and the sun's
halo is 0.3 proud, so a star on the halo z-fights.
**Fix:** drop the assert and order the depths so the discs always win: stars 0.25, halo 0.3, sun 0.5, moon 0.35,
craters 0.45 (a star under a disc is then simply hidden). Or redraw a hit star a bounded number of times and skip it
after that. State which in 16.

### B2. On the four big-hole side-stripes the M slot overlaps S1 (8.3)

A 24 hole's centre is drawn in along [-4.35, -3], so its right edge is at **+7.65 to +9**; S1's centre is in
[8.5, 12.35], so its left edge is at **+4.5 to +8.35**. Heights overlap too (M24 spans the whole stripe, S1 its upper
part). "Three slots that cannot overlap (asserted)" fails on 195-III, 210-III, 240-III and 225-II: deterministically if
the slots are asserted from the config, and with probability 0.998 per build if each draw is asserted (0.78 per
side-stripe). Without the assert the two rim discs, both 0.2 proud, z-fight.
**Fix:** no S1 on the big side-stripes (they keep the 24 house and its ladder), or fix M24 at along -4.35 (right edge
7.65) and S1 in [12.15, 12.35]. Assert the slot rectangles from the config at build start, so a seed can never decide.

---

## Majors (a rule or a claim broken, or a scored frame clearly weaker than planned)

### M1. The level II opening is never seen, and levels II and III lose their blue (1.4, 9.2, 11, 12, 14.1, V)

I rasterised every stop frame (what the first surface along each pixel's ray is). The level II opening (sides 180 and
195, +42.667 to +85.333, 176 to 199 degrees on ring 128) lies behind the wedge's face and the stand-in at every stop:
`back2` plus `back3` cover **0.3% or less** of any stop frame (+75.3: 0.3%, +60: 0.0%, +43.7: 0.2%, +32.7 and +17: 0).
In the fall (shovel +80) the slope covers it too: the sill at +42.667 projects to x 0.48 to 0.63 at row 0.25, and the
slope there is at x 0.615, so only a 0.01 to 0.05 strip right of the slope shows, not "x 0.45 to 0.65". So:
- the sills at +42.667 (14.1's first level mark), tooth 2 and the rind faces on it are never in a frame;
- "the broken side reads as one diagonal cut through the levels" (9.2) does not happen: only the level I opening reads;
- 12's "+32.7: back3 over the animal" is wrong (a 1.6% sliver of `back1`), and V.1's "+60 back2 0.40 to 0.49" is
  covered by the slope and the stand-in.

All the blue at level II comes through the level I opening above the I/II line, and it shrinks fast: **share of the
frame that is blue (sky patch or backdrop): +75.3 15%, +60 10%, +43.7 4%, +32.7 2%, +17 0.4%, +1 0%**. From +43.7 down,
V's "two families" structure is cream (0.86) against yellow (0.78): the wedge's slope edge above the animal stands on
the yellow wall (tooth 3 and side 210), a 0.08 step carried only by the 2.5-stud rind strip (7 px on a phone). That is
the spec's own first worry (25.1), and it happens at the scored +17 frame.
**Fix (pick one, in v002):**
- (a) open stripe II one side further, to side 210 (skip sides 12 to 14 in `MoonWallII`, move tooth 3 to side 210's
  clockwise end; stripe I unchanged). The opening then sits behind the slope's edge above the animal. Blue share
  recomputed: **+43.7 4% to 7%, +32.7 2% to 6%, +17 0.4% to 5%, +1 0% to 3%**, and the slope's edge above the animal
  stands on `back1` to `back3` instead of the wall (at +17 from row 0.19 down to the stand-in's head). Move the 210-III
  big hole (see minor 9). FloorEdges stays clear (the dirt meets ring 160 there, band tops 10 or more over every stop,
  as at 180 and 195).
- (b) or close the level II opening (stripe II whole, no tooth 2) and drop the claims above; it buys nothing seen.

### M2. The ceiling holes have no list and no bounds (10.3)

"8 in the seen arc right (205 to 250, rings 76 to 124: sizes 24, 14, 14, 8, 8, 14, 8, 24), 16 round the rest (sizes 8 to
24)" gives ranges, not positions. Each hole's rim octagon is d + 4 across, corners at (d + 4) / 2 / cos 22.5. A 24 hole at
ring 76 reaches **ring 60.8**: `Checks.digCylinder` fails ("Biomes ... in the dig cylinder") and the rim hangs under the
trim and the client's crust. A 24 hole at ring 124 reaches **139**: through the moon wall's top (ring 128 to 136, stripe I
to +120). The 16 others have no rings at all.
**Fix:** write the full list in 10.3 (angle, ring, size) and assert for each: ring - (d + 4) / (2 cos 22.5) >= 66.5
(under the slab, clear of the trim) and, where stripe I stands, ring + (d + 4) / (2 cos 22.5) <= 127.5. The 24s then sit
between rings 81.7 and 112.3.

### M3. The budget is undercounted, and a third of the paint is where no camera looks (20, question 6)

20 counts the 48 other side-stripes at "about 9" parts. Each has M and S1, two holes of two octagons each (16 parts),
plus a house on every other side (+1): **about 17, so 816, not 432**. Stars include 20% crosses (2 parts). Recount: wall
paint about 1,316 (not 990), space paint about 101; **total about 2,610 parts, up to about 3,260 with the 25% overrun**,
about 3,100 to 3,700 instances. That is still under the 10,000-instance cap, so no check fails, but the spec's numbers
and question 6's "save about 400" rest on the wrong count.

Most of that paint is never seen. The stop frames see 142.5 to 243 on ring 128 (the HUD fifth beyond); the fall camera,
14 north of the axis with a 51-degree half-width, sees about 127 to 233; the climb and the reveal look south too.
Never in any frame: the north and side sectors (sides 255 to 120, 45 side-stripes, about 765 parts), side 255's three
stripes (x 0.84 or more at every stop, under the HUD; 90 parts), and 165-III, 165-II, 180-III, 195-III (behind the
wedge at every stop and in the fall; 120 parts): **about 975 parts**. The four "fall" strings at 70, 110, 290 and 320 are
also outside every frame (behind the fall camera or past its edge: 32 parts), and so is the crumbs host at 300.
**Fix:** paint only sides 135 to 240, skip the four hidden side-stripes, drop the four unseen strings and that host:
about **1,600 parts**. Answer to question 6: do not mix in Cylinder discs (smooth circles beside octagons break the
v5 point 3 language); skip the unseen sides instead.

---

## Minors

1. **Holes cut the wedge's outline; one leaves the face (6.3 to 6.5).** The assert only tests the slope side. The 14 at
   (-40, +10) spans along **-47** to -33, one stud past the tall end (-46): a sliver of paint in the air at the +1 stop.
   The deep discs (0.35 proud) of the 8s at (-42, +111) and (-42, +55) lie over the tall-end rind band (0.3, along -46 to
   -43.5), and (-42, +111) over the top band too, at the summit's top-left corner (the level I focal's outline); the rims
   of (-38, +70) and (-40, +33) run under the band. Keep every hole 1 inside the bands (along >= -42.5 + r,
   up <= 112.5 - r, up >= 3.4 + r) and assert all four sides; drop (-42, +111), there is no room left of the house.
2. **The mice do not fit +116 to +118 (6.3, 3.2.5).** Body 1.2, head 1.2 and ears 0.8 stacked reach **+119.2**; the
   spec asserts the mice at `ceiling - clear` (+118). Give each part's heights (for example body +116 to +117.2, head
   beside its front +116.6 to +117.8, ears to +118 beside the head) or leave the mice out of the `clear` assert.
3. **The teeth stop 0.5 short of the corners (8.2).** The half side at ring 128 is 16.85; teeth at -16.35 / +16.35 (the
   paint margin) leave slits 0.5 wide at the face and 2.6 at the back, through to space, at 142.5, 172.5 and 202.5
   degrees. The 202.5 slit (+42.667 to +110) is a vertical blue line at x 0.50 above the stand-in at every level II stop
   (rows 0.26 to 0.37 at +60, 0.18 to 0.37 at +43.7). Run the teeth to the corner (+-16.85): `wallMargin` is for paint,
   not wall.
4. **The summit spot (question 7).** WedgeSummit's pad top is +116.3: a 4-stud animal reaches +120.3 (into the crust), a
   10-stud one +126.3, and no stop camera (all at +102 or lower) sees the top face. Drop it (9 spots, inside 8 to 12) or
   move it to a stop-visible place. The porch and balcony pads sit on 3-deep strips; a 4-stud animal is 3.6 deep and
   sinks 0.3 into the face or the top block.
5. **Two template traps (22.1, 22.2).** `Kit`'s `dress()` is local; `Instance.new("WedgePart")` defaults to Anchored
   false and CanCollide, CanQuery, CanTouch and CastShadow true. Unset, WorldChecks reports it unanchored and GroundFill
   stops at the slope (81.9 across). The slope's rind strip via B8's `bar(…, w, h)`: for a line in the face's plane
   `lookAt` puts `w` on the axis square to the face, so "2.5 wide, 0.3 deep" must be `w = 0.3, h = 2.5`; the other way
   builds a 2.5-deep fin that `CutOK` hides from every check.
6. **Ladder 1 z-fights the base band (6.5).** Both 0.3 proud over along -25.5 to -22.5, +0.4 to +2.4. Use 0.35 for
   ladders on the wedge (the deep discs are 0.35 too, so 0.4) or start the ladder at +2.4. Ladders end 2.5 and 4.4
   below their doors (+64.7 against the door at +67.2; +17 against +21.4).
7. **Level I's wall houses and the sun sit at the dirt line at +100 (8.3, 16, V.2).** Stripe I's M is centred at
   +97.3 to +100, so at the most common stop half the hole and the door (+94.5 to +102) are under the dirt; V.2's
   "rope ladder" there does not exist (stripe I has masts). The sun's halo (+98 to +114) is clipped by the +100 dirt and
   sits on it (rows 0.45 to 0.51). Put stripe I's M at +105 to +107 with a 4-stud mast beside it, and the sun at +110
   (it fits the band).
8. **The plain ceiling is the largest field of the level I slot.** At +100, without the crust: ceiling 33%, blue 26%
   (patch 14%, `back1` 12%), wedge 23%, wall 17%; V's "0.44 of its width blue" is the width at one row, not the slot. At
   +60 a yellow band (rows 0.21 to 0.26) splits the blue right of the slope: the ceiling between rings 128 and 160 over
   the opening, which the patch (strips 9 and 10 only 26 and 12 wide) does not cover. Paint the ceiling over the opening
   `skyHole` (rings 128 to 166, 145 to 200): the crust broken open above the broken side.
9. **Pieces where the frame cannot use them (8.3, 10.4, 7).** The big holes 195-III and 210-III are behind the wedge or
   the stand-in at every level III stop (195-III in the fall too); put the big holes on 225 and 240. The 246 lantern is
   at x 0.78 to 0.82, half under the HUD fifth. The Hotel's top block reaches x **0.80** (its right top corner at along
   19, +105.7), not 0.76; the spec's keep-out (strings at 0.60 and 0.78 against the Hotel at 0.66 to 0.76) does not hold
   on screen.
10. **The 10-stud and phone lines (V.1).** The 10-stud pose moves the camera (24 back, 1.5 up, tilted up), so the 4-stud
    positions do not carry over: at +100 the summit is x 0.23 to 0.42, the sun (0.43 to 0.47) and the far moon (0.49 to
    0.51) are wholly behind the 10-stud animal at every level I stop, the right mouse house is a third behind it at +60
    and +43.7, and the Hotel runs to x 0.83. Phone: the sun's halo is x 0.39 to 0.42 (not 0.41 to 0.43).
11. **Acceptance misses the shared rebuild (21.3, 23).** With `BuiltBiomes = 9`, `Dev.run("shared")` must follow:
    otherwise "Shared: DepthPlate 16 of 18" fails and biome 8's bottom cap stays inside biome 9's slab (-1048 to
    -1040). Add it before the checks.
12. **The break's shape and small numbers (question 3, 10.1, 18, 11).** At the stops the opening's corners are off the
    frame's left edge or behind the stand-in; the only straight edge seen is the right jamb (x 0.48 to 0.50) above the
    animal. It does not read as a "square hole", but give the stripe ends and tooth faces two or three round bites
    (octagon crescents, flat paint 0.2 proud) to keep the bible's round language. The sky patch is 11 x 8 = 88 deep
    (rings 68 to 156, not 70 to 154; still clear of the trim). The wedge's lit top is about 1.30 linear, not 1.15 (still
    under the 1.4 line); LanternLight 4 studs from the cream face plus SummitLight belongs in the swatch row's cream
    check. The fall: the II/III porch is at row 0.39, not 0.47.

---

## Answers to the open questions asked

- **1, the moon wall as Biome09's own Shell parts:** fine. Nothing reads BiomeBuild's cliffs by name or folder.
  GroundFill and FloorEdges stop at any part in Workspace.World with CanQuery on, Transparency under 0.9 and
  max(Size.X, Size.Z) 6 or more: every stripe piece (33.7 x 8) and tooth (7 x 8) qualifies. My step check: L1, L2 and L3
  clear (sill and band tops 9.97 to 10.03 over the extreme stops, the slab at +128). The audit masks the Shell's
  `LF_Ground` (only Terraces and Landing are ground), which is harmless because the wall paint carries `LF_AllowFloat`
  and `LF_AllowBury`. Keep the rind faces CanQuery off (an 8-deep end strip would otherwise be a wall to GroundFill). Tag
  the stripes `LF_Ground` yourself: BiomeBuild tags the Shell before Biome09 adds to it.
- **3, rectangular opening:** acceptable with the bites of minor 12; M1 decides whether a level II step exists at all.
- **6, cylinders for fall-only holes:** no; see M3.
- **7, a spot on the wedge's top:** no; see minor 4.

## Checked and fine

- Band numbers (-1040, -1048, -1082.667, -1125.333, -1168). Trim 2 + 4 + 2 = 8. Backdrop 104/3 + 3 x 64/3 +
  (64/3 - 0.4) = 119.6 (assert within 0.01). The single terrace builds no cliff (cap -3.6 to +0.4), a 2-wide `rind` lip,
  the calm top tiled; `capLipColor` without `capLipNeon` is legal with `capTop`.
- Colour keys: `ceiling`, `plate`, `plateText`, `recess`, `floorTop`, `rind` present; no own key is overwritten by
  `Biome.colors`; `Palette[9]` has every key read, `glowPart` for `neon[9]`, `Palette[10]` for the bottom cap. Own
  colours: luminance 0.071 or more, no pink, 0.127 or more from both neighbours' accent and glow (Oklab, recomputed).
  Rendered values under the preset's linear model match V within 0.01 (wedge 0.857, wall 0.775, ceiling from below
  0.754, `back1` 0.376, `holeDeep` 0.386).
- Stop pose: camera (5, s + 1.985, -15.62); 4-stud stand-in x 0.446 to 0.565, top 0.372; angle-to-x on ring 128 as 1.3.
  The summit (x 0.077 to 0.35, rows 0.353 to 0.51 at +100), its house, lantern, mouse row (x 0.084 to 0.388, rows 0.349
  to 0.492 at +60), Big Hole (x 0.151 to 0.301, rows 0.304 to 0.496 at +17), sun, far moon and Hotel match V.1 and 12
  within 0.02 except minor 9. The sky patch is what lies above the summit's top edge at +100, +93 and +86.3 (rings 86 to
  110, inside the patch at every column).
- The wedge: one smooth WedgePart (55.0 degrees, `across` 20, bounds -1 to +116), so no slope step puts an edge in any
  band; the full-height corner assert and the CFrame in 22.2 are right for Kit's measured WedgePart axes. A stepped slope
  would have failed rule 2 in all three bands.
- Rule 1 and rule 2: porches (+41.667/+42.667, +84.333/+85.333), Hotel block tops (+42.667, +85.333), sills, teeth tops
  (+85.333, +110), puddle (+1.2), dimples (+0.6), every spot pad and the wedge's top all sit in the windows or outside
  the bands (1.31 to 40.69, 44.01 to 83.29, 86.61 to 107.99). The Hotel's top block is Round (`levelTilt` 22, slice 9),
  its low corner +81.6 inside the mid block, its top corner +113.2. Rope ends are `EdgeOK`; all paint is 0.6 proud or
  less and `CutOK`. No part under 6 across spans a stop outside the wall-mounted paint. `B9.cutRisks` should be empty.
- Hung: every Floating part at +110.2 or higher (lantern bases), strings' low corners about +110.9. Ceiling clearance:
  wedge +116, Hotel mast tip +117.
- Lights 7 + the landing = 8 of 12, every bulb's nearest point 68.2 or more from the axis; emitters 24 of 30; the rising
  ones end by +108.4 (cap +116); 10 AnimalSpots; BiomeNameplate 5; DepthPlate 18 with `BuiltBiomes` 9.
- Keep-outs: the wedge's foot is 8.7 from the Hotel's nearest corner; dimples and floor spots clear every footprint; no
  prop model overlaps another (thin ceiling paint is skipped by `propOverlaps`).
- Splices: `Dev.actions.biome` requires `Biome%02d`; `BiomeReveal` reads `cfg.B09.lead.angle`; `Ambience.order[10]`;
  SharedBuild's notch back and marker logic as 21.3; the preset's grade and haze sit inside lesson 5, bloom 1.4 over the
  wedge's lit top.

## Verdict

The geometry is careful and my projections match the spec almost everywhere: the wedge, the Hotel, the shell, the stop
rule, FloorEdges and the splices will build and pass. It is not ready for code. Two seeded asserts (stars in the sun and
moon, the big holes against S1) stop the first build on nearly every seed, and the ceiling holes need a list with bounds
before the dig-cylinder check can pass. The design risk is the one the spec names itself: the level II opening sits
behind the wedge in every frame, so from +43.7 down the lead's edge meets the yellow wall with almost no blue; widening
stripe II's opening to side 210 is the cheapest cure. Fix B1, B2 and M1 to M3 in v002, trim the unseen paint, and put a
+17 capture beside the +100 one before the council.
