# Biome 7, Upside Outback: critique of spec v001

- **Date:** 2026-12-08. Adversarial read of `b07_upside_outback_spec_v001.md` against brief v4 (rulings R1-R5) and
  the code. The code wins over any text.
- **How checked:** read `BiomeBuild`, `Kit`, `Art` (`ringFace`, `place`, `pivotBottom`), `WorldConfig` (Shared,
  `nextMarker`, `bottomCap`, `BuiltBiomes`), `SharedBuild`, `WorldChecks` (`propOverlaps`, `audit`, markers),
  `LihFolkWorld.auditWorld` (floating, buried, overlap, **pivot**), `FloorEdges`, the game's `src/Shared/GroundFill`,
  `DropShots`, `BiomeAmbience`, `BiomePalette[7]`, `Dev.actions.biome`, `BiomeReveal.data`, `AmbienceTools.zonesSource`,
  `ConfigB06`, `Biome06` (helpers, `B6.cutRisks`, build asserts), the b06 councils, CP1's Neon notes, the bible's
  biome 7. Ran `B6.cutRisks`' `across()`, bounds and edge windows by hand on every spec part. Recomputed the stop frames
  with my own projection (DropShots.stopPose, tilt 15, side 5, 4- and 10-stud stand-ins, 16:9 and 844 x 390) and the
  fall and pass (`fallPose`). Scripts: scratch `b07crit\proj.py`, `c1.py` to `c6.py`. Nothing run in Studio.
- **Counts:** 4 blockers, 6 majors, 10 minors.

---

## Blockers (the build or a check fails)

### B1. Hung kit models pivot at their top: the audit fails on every one (15, 22.2 "Hang rows")

The spec puts each hang-row model's pivot at its **top centre**. `auditWorld` (run by WorldChecks on Floating, Props
and the rest) reports `pivot` when `|pivot.Y - minY| > 0.25 x height`. A gum 19 tall pivoted at its top is off by 100%.
Every placed GumA/B/C, Tuft, TuftGrass and Budgie (about 21 gums, 14 to 16 tufts, 12 to 15 budgies) is a top-level
unit in its group folder, so the line "B07 audit" reads `pivot ~50`: **FAIL**. Biome 6 pivots every hung model at its
lowest point (`Art.pivotBottom(m, base * CFrame.new(0, lowest, 0))`).
**Fix:** kit models keep `Art.pivotBottom` (bottom centre). `hangGroups` places each at
`ceilingFrame * CFrame.new(x, -h, z) * yaw`, with `h` the template's height read once
(`template:GetExtentsSize().Y`, or a `height` column in the kit table). The same for the code-built Floating models
(fences, mailbox, pipe, puffs): `pivotBottom` at their lowest point.

### B2. Prop overlaps between models (10.2, 9.2, 9.3)

`WorldChecks.propOverlaps` tests every model against every other (0.3 tolerance, parts over 0.6 thick):
1. **Fence run 186 to 200 at ring 120 goes through the gum clump at (194, 120).** Six posts evenly over the run land
   at 186, 188.8, 191.6, **194.4**, 197.2, 200; GumA's trunk (2 x 2) is at the clump's centre, 194.0 ring 120, 0.84
   studs from that post (1 x 1): 0.66 of overlap. The keep-outs (4) cover hero footprints only, not fences.
2. **The drum mailbox (232, ring 100) is inside the tree's keep-out** (218 to 234, rings 94 to 114). It stands 11.4
   from the tree's axis; the bulge (octagon 20, apothem 10, corners 10.8, +108 to +116) meets the drum (3 x 3 x 4,
   +110 to +113): up to 0.6 of overlap if its long side points at the tree, and the post clears the bulge's corner by
   0.07.
3. **The pipe** runs from the stock tank (in TopsyWindmill) to the rainwater tank (in RoofDownHomestead); its ends
   sink into two other models, and its middle crosses the homestead's keep-out (the rainwater tank sits in it).
**Fix:** fence posts skip a 4-stud gap round every trunk (or move the run to ring 128); mailbox to 238 ring 104 or
226 ring 120 (outside 218 to 234 inside ring 114); the pipe model gets `LF_AllowOverlap` (as the landing's rails) and
runs outside ring 92 until its last segment, which comes in at along -15.

### B3. `B7.cutRisks` cannot be empty as specified, even with R-B7-1 (acceptance 4)

Run through `B6.cutRisks` (`across()` = Across, else the smaller of the two sizes that are not the most vertical axis):
1. **Blade tips at 18, 162, 198 and 342 degrees are 4 across.** A tip is 4 long x 6 wide x 6 deep (6.3, `tipLength`
   4). At 18 degrees its 6 width is the most vertical axis (cos 18 = 0.95), so `across` = min(4, 6) = **4**. The four
   tips span about +55 to +72, inside level II's stops and reach: 4 entries. Section 6.3's "6 and 6" is wrong for them
   (right for the 54-degree blades).
2. **The 7 mesa runnels** (1.5 wide, 0.4 proud, +84.333 to +112) cross level I's stops (+86.3 to +100), are 0.4
   across, not wall-mounted (far side ring about 148, the wall is 160) and not in the CutOK list (3.2.3): 7 entries.
3. **The ute's windscreen and side windows** (+108.5 to +111, 0.2 proud, Hung) are under `hangThin` 110 and 0.2
   across, not CutOK: about 3 entries.
4. **Gum branches:** a 1.5 x 5 box tilted 30 degrees spans 5 cos 30 + 1.5 sin 30 = **5.08** vertically, not the
   stated +110 to +114. Centred at +112 its low corner is +109.46: "1.5 across under hangThin" for every branch (about
   42 entries).
5. **Platform budgies:** body 1.6 + head 1 = 2.6 tall under the front bar's underside (+85.333) reach +82.73, not
   +83.7, and the deck's top is only 1 stud under the bar. In Floating they break `hangFloor` 101; in the windmill model
   their bottom is an edge at +82.73, inside level II's band (+44.01 to +83.29).
**Fix:** `tipLength` 6 (the near-level blades then run radius 4 to 10.5); runnels and the ute's glass `CutOK` (exactly
the flat-strip case); branches with their lowest corner at +110 or more (centre +112.54), asserted; drop the three
platform budgies (on the rail's top they would end at +88.9, inside level I's band) and perch them on a fence.

### B4. The first `Dev.run("biome", 7)` asserts (5.4, 22.1)

1. **`ute` and `trimGreen` are used as colour keys** (7.2 windows and rail, 7.4 body and cab, 5.1) but are not in
   the `B07.colors` table of 5.4 (`wheel` is). `look()` asserts "no colour 'ute'". Add both (34, 179, 58) with a
   comment.
2. **The rule 1 assert** (22.1.3, "every standing top in a rule 1 window") fires on the tree's sun shaft, whose top is
   +54 (3.2 lists it as `EdgeOK`). Exempt `EdgeOK` tops in the assert, or assert only the parts 3.2's table lists.
3. Do not copy Biome06's `walls()`: it reads `T[3].inner` unconditionally and B07 has two terraces. In Biome06
   `alcoves` entries use 3 for wall III and 2 for wall II; B07's `{ 2, 150 }` must mean terrace 2's cliff (ring 112).
   Say which convention Biome07 uses.

---

## Majors (a rule broken, or a frame clearly weak)

### M1. R-B7-1 is broader than it needs to be (0.2, 3.5, 24.1)

The ruling's premise, that the wheel has no horizontal edge where the dirt meets it, is false for the level top rim
piece: it is 3 thick, +82.75 to +85.75, so its underside at **+82.75 is a level face 7.45 over the +75.333 stop**,
inside level II's band (to +83.29). The level bottom piece is already clean (+40.75 to +43.75 misses both bands).
**Fix, so the asked ruling shrinks to a general one:** make the top piece **2.4 thick (+83.35 to +85.75)**: it then sits
in the I/II window with both faces, and `across` stays 6. Then ask only for 24.1 (a)'s face test (a part counts for
rule 2 only where a face lies within 10 to 15 degrees of level). Every remaining wheel part is tilted 18 degrees or
more, the head cylinder is round, and no rim rotation is needed. Without any ruling the wheel cannot pass.

### M2. The sun sits in the animal's hidden patch at the scored level II stop (7.5, 12.2)

The hidden patch recomputes to **194 to 212** (spec 195 to 212, right). The sun at 210 projects to x 0.52 to 0.58; the
4-stud stand-in covers x 0.446 to 0.565, top row 0.372. The share of the disc behind the stand-in: **90% at +75.3, 62%
at +60**, 0% at +43.7. Its centre is 9.7 degrees over the horizon at +60, under the brief v3 lesson 1 line (about 10
degrees). +60 is the council's level II frame, and 5.5 names the sun as level II's light.
**Fix:** keep side 210 and lift the centre to **+104 with a 20 disc and a 30 ring** (fits 15 of 20.56): 0% hidden at
+60 and +43.7, 80% at +75.3, where the wheel's top arc carries the frame. Moving it sideways does not work cheaply:
218 to 220 straddle the 24-gon's corner at 217.5; at 222 only a disc 16 or less fits (along -8.4).

### M3. The warm Neons are paler than the ones that already turned lemon or white (5.6, brief lesson 6)

CP1: pale warm glows render plain white and orange renders yellow; biome 6's back5 (242, 154, 58) rendered lemon, so
its Ember Line went to (226, 96, 24). Here `horizonGlow` (232, 186, 130), `sunNeon` (240, 200, 120) and `shaftGlow`
(236, 198, 124) are all paler and less saturated than (242, 154, 58). Level I's "gold horizon", the "gold white" sun
and the "warm" shafts will most likely render pale lemon to white. The temperature ladder of 5.5 (cool white III, blue
II, warm gold I) then loses its warm step. 5.6 calls horizonGlow "a step darker and more saturated than the target";
it is the opposite.
**Fix:** pick them the way biome 6 fixed the Ember Line, a step deeper than the wanted render (for example a horizon
near (226, 140, 40)), and capture the swatch row of 23.7 before the first full capture, not with it.

### M4. Level III's focal point is a pale translucent glow in front of the whitest wall (6.4, 12.3)

The lead's shaft is `shaftGlow` at transparency 0.55 with a `glowNeon` (white) core, standing 34 to 40 studs in front of
the cloud wall (`cloud`, rendered about 0.94). It shows at x 0.34 to 0.39: at +32.7 only a 6% stub (rows 0.45 to 0.51);
at +17 it runs from the dirt to row 0.31, and from 0.51 to 0.36 its background is the white wall; at +1 almost all of it
is. A 45%-opaque near-white glow over white is biome 5's lesson ("a pale vertical piece on a wall of the same hue
vanishes"), made worse by M3. The tree's shaft is the same at x 0.64 to 0.66. Neon at transparency 0.55 is also
outside the measured Neon chart, and the 4 emitters inside the shafts can sort badly against the translucent part.
**Fix:** an opaque core 2 to 3 wide in a saturated warm Neon, measured (the colour and value anchor), with the 0.55
sleeve round it; and a cool backing on the wall behind each shaft (a `cloudDeep` billow column 12 wide at 180 and 226,
flat paint, 0.6 proud). Move the motes' hosts to the shaft's front face, outside the part.

### M5. Level I's lead is an open lattice, and the strongest mass is off the frame's left edge (6.1, 7.2, 12.1)

At +100 one leg is 4% of the frame wide (x 0.27 to 0.31), the braces are 2 studs and the globe is 2% x 3% (x 0.35 to
0.37, rows 0.46 to 0.49). The section reads as four thin legs against the land. Biome 6's council still called a
solid 36-stud crucible "small and far" at level I after fix round 2 (lesson 4: "a big, bright focal piece"). The
brightest mass at level I, the homestead, is at x **-0.03** to 0.19 (footprint), and its rainwater tank at along -15 is
off-screen at x about -0.12 (spec: -0.02 to 0.17). The mesa behind it (x -0.10 to 0.10, rows 0.33 to 0.50) is almost
wholly covered by it: two heroes spend the same left edge.
**Fix:** give the high section one solid lit mass in +104 to +118, for example a pump house or head box 16 to 20 across
between the legs at +106 to +116 with the globe (6 or 8) under it, or the stock tank moved under the tower's middle.
Move the homestead to 152 ring 86 (footprint x 0.03 to 0.22) and its rainwater tank to the out side (in -12).

### M6. The windmill's legs fill the animal spot and the platform lamp (6.2, 8.3, 13)

The legs' feet are 6 x 6 at (±6, ±6) on the deck (along 3 to 9, in 3 to 9 at +84.333, leaning outward). The
**WindmillDeck spot at (6, -6) is the centre of a leg's foot**, so an animal there stands inside it. The **platform lamp**
(2 x 2 x 2 at (8, 7), +84.333 to +86.333) is wholly inside the (6, 6) leg: the I/II line's only lamp is invisible, and
PlatformLight sits inside a solid leg. One model, so no overlap is reported.
**Fix:** spot at (0, -6) or (0, 0) (the free cross between the legs, clear of the post's top); lamp at (0, 7.5) on the
front edge, or on a rail post at (±9.5, 0).

---

## Minors

1. **The skin call (22.2) mixes heights.** `Art.ringFace(parent, cfg, name, apothem, yTop, height, thickness, look,
   spec)` takes yTop relative to ORIGIN and height in studs; `cliffTop, cliffTop - 0.4` is right for neither. Use
   `L.bottom + 128 / 3 - capThickness` and `128 / 3 - capThickness - 0.4`. `ringFace` also puts all 24 sides in one
   parent: for one `CloudWall_<side>` model each (8.1), call it per side with `spec` returning "skip" for the others.
2. **The tree's neck is not inside the top balls (7.1, `EdgeOK`).** The two 8-balls at (±4, +69) have a cross-section
   radius of 3.87 at +70; the neck's bottom corners (±4, ±4) and its mid-edges (0, ±4) are 4 and 5.66 from their
   centres. An 8 x 8 neck end shows. Make the neck an octagon 8 (corner 4.33) ending at +65 inside the 12-ball (radius
   5.2 there).
3. **The legs' tilted ends:** with the end centre on the deck's top, the lowest corner is +83.05 (0.28 under the
   deck's underside, seen from level II) and the opposite edge leaves a wedge up to 1.28 over the deck. Add a 6 x 1 x
   6 foot plate per leg (+84.333 to +85.333) and end the leg's centre inside it.
4. **Template trap:** Biome06's `mark()` sets `Hung` on every high-section part. Here only the globe and the tank may be
   Hung; the legs (+83.05) would fail `hangFloor`.
5. **White on white behind the wheel:** the painted cloud bank at (180, +60) sits behind the hub and the white tips at
   +60 (rows 0.46 to 0.51) and +43.7 (rows 0.40 to 0.44); `tip` and `hubWhite` (0.98) vanish on `cloud` (0.99). Move
   that bank to +88 or off side 180. The `sunRing` (L 0.948) is 0.022 to 0.025 from back1 and back2 behind it, under
   the spec's own 0.08 step.
6. **Bloom threshold 1.7** is above every preset (the highest is Sudsy Springs' 1.5). If the near-white Neon lips,
   gaps and sun do not reach it, the level marks are white on white with no halo. Start at 1.4 and tune.
7. **Against the bible**, for Max: the land renders at about L 0.89 by the spec's model, and the bible wants it "a step
   darker than the cap ... never the brightest field" (L 0.70 to 0.75); the crown (0.656) is now as dark as the wheel
   (0.670), and the bible keeps the wheel "the frame's one dark shape". Section 25 lists the crown but not the land.
8. **The alcove** recess (214, 222, 232) and arch (218, 226, 236) are 4 RGB apart and both on white: the spot's frame
   reads as one pale patch. Use `cloudDeep` for the recess.
9. **Deck wisps** at 205 ring 90 (+1.5, size 6 to 9) put big smoke puffs at the animal's feet in the hidden patch at
   every level III stop. Move that host to 230 or 165.
10. **Spec numbers to correct:** the homestead with its rainwater tank spans x -0.14 to 0.19 at +100 (not -0.02 to
    0.17); the fall frame's tree crown is x 0.75 to 0.97 (not 0.84 to 0.90); the platform budgies are 2.6 tall.

---

## Checked and fine

- Band numbers (-784, -792, -826.667, -869.333, -912); slab rings 66 to 168; trim 2 + 4 + 2 = 8; backdrop 2 + 8 + 12 +
  14 + 16 + 14 + 34/3 = 77.333 = 120 - 128/3 (assert within 0.01); terrace 1 builds no cliff (its cap -3.6 to +0.4),
  terrace 2's cliff +0.4 to +38.667 at ring 112, both caps with a 2-wide Neon lip; `capLipColor` and `capLipNeon` are
  legal with `capTop`.
- BiomeBuild's keys present: `ceiling`, `plate`, `plateText`, `recess`, `cloud`, `sunEdge`, `horizonGlow`, `cloudShade`,
  `track`, `pop`; `BiomePalette[7]` has every key `Biome.colors` reads, `glowPart` for `nextMarker.neon[7]`, and
  `Palette[8]` exists for the bottom cap's cracks.
- `fits()`: the sun's ring 18 of 20.51 at 159.6; cloud banks 15 of 20.56; billows ±13 of 14.17 at 111.4; the alcove's
  limit 14.25 at ring 112.
- The stop pose: camera (+5, s + 1.99, -15.62); the 4-stud stand-in x 0.446 to 0.565, top 0.372; the 10-stud one x
  0.436 to 0.587, top 0.298; the dirt's far edge row 0.509 to 0.512; hidden patch 194 to 212; seen arc 145 to 260 at
  ring 112 (139 to 265 on the phone); HUD fifth from about 243 to 245; angle-to-x at ring 120 matches to 0.01. The
  lead's and heroes' rows and columns at the nine stops match section 12 within 0.02 except where noted (Minor 10); the
  tree's crown on the phone is x 0.58 to 0.66, left of the luck card; the ute stays left of x 0.8.
- The fall and the pass: wheel x 0.39 to 0.61, rows 0.00 to 0.40 (shovel +80); lip row 0.28; gap row 0.60; pass
  platform row 0.15, wheel 0.16 to 0.49.
- GroundFill and FloorEdges: dressing has CanQuery off; walls are what is 6 or more in max(X, Z) and under 0.9
  transparency; level III stops on the cliff at 112 with the cap 10 or more over the dirt, levels II and I on the
  backdrop: "L1 clear; L2 clear; L3 clear" is expected.
- Edges at +83.333 (deck, mesa rim, tree shoulder) clear level II's band (to +83.29) by 0.043; puffs' tops +44.0 clear
  it (from +44.01); braces at +108 clear level I's (to +107.99). The head post's bottom is inside the cylinder
  (half-width 3.80 over 3); the lead shaft's top is fully under the bottom rim piece (10 wide under 12.06).
- Blades and rim pieces are 6 across in every orientation; the head cylinder is 8. Homestead, ute body, tank and crowns
  meet `hangFloor` and `hangThin` except the items in B3.
- Wall paint models carry `LF_AllowBury` (lesson 3); hosts, bulbs and spots carry `LF_AllowFloat`. The audit's bury ray
  for the lead and the tree meets floor I at +0.4 (0%).
- Lights 9 + 1 = 10 of 12, emitters 20 of 30, rising particles end by +111.5 (cap +116); 9 AnimalSpots (8 to 12);
  BiomeNameplate 5; DepthPlate 14 with `BuiltBiomes` 7.
- Splices: `Dev.actions.biome` requires `Biome%02d`; `BiomeReveal.data` and `zonesSource` read `BuiltBiomes` and
  `Ambience.order` (order[8] = "UpsideOutback"); `B07.lead.angle` feeds the reveal. The preset has every key and its
  grade and haze sit inside lesson 5.

## Verdict

The geometry and frame numbers are sound: my independent projection matches section 12 almost everywhere, the shell,
backdrop, palette and splices will build, and the dirt behaves as described. It is not ready for code. Four things
fail the first check run (hung pivots in the audit, fence, mailbox and pipe overlaps, a cutRisks list that cannot be
empty, and three asserts), and each has a small, exact fix. The design risks are larger. The asked ruling should
shrink to a general face test once the top rim is 2.4 thick. The sun is mostly behind the stand-in at the scored +60
stop. The warm Neons repeat the colour that already rendered lemon. Level III's focal point is a translucent pale glow
on a white wall. Level I's lead is a thin lattice beside a half-off-screen house, the frame the councils mark lowest in
every biome. Revise to v002 with B1 to B4 and M1 to M6, and capture a Neon swatch row before the first full capture.
