# Biome 8, Star Side: critique of spec v001

- **Date:** 2026-12-08. Adversarial read of `b08_star_side_spec_v001.md` against brief v5 and v4 (rulings R1 to R5,
  Round, Foliage) and the code. The code wins over any text.
- **How checked:** read `BiomeBuild` (shell, colour keys, terrace and backdrop asserts), `Kit`, `Art.pivotBottom`,
  `WorldConfig` (Shared, `nextMarker`, `BuiltBiomes`), `SharedBuild`, `Checks.digCylinder`, `WorldChecks`
  (`propOverlaps`, `audit`, markers, budget), `LihFolkWorld.auditWorld` and `isAreaClear`, `FloorEdges`, `DropShots`,
  `BiomeAmbience`, `BiomePalette[8]` and `[9]`, `Dev.actions.biome`, `ConfigB06` and `ConfigB07`, `Biome07` (helpers,
  `emit`, `spot`, `between`, `B7.cutRisks`, build asserts), the b07 critique and the b06 and b07 councils. Ran
  `B7.cutRisks`' `across()`, `levelTilt()` and edge windows by hand on every spec part. Recomputed the stop frames with my
  own copy of `stopPose` (tilt 15, side 5, 4- and 10-stud stand-ins, 16:9 and 844 x 390), the fall and the pass, the
  colours under the preset's linear model, the cloud overlaps (separating axes) and the fallback tilt. Scripts: scratch
  `b08crit\proj.py`, `stops.py`, `rocket.py`, `heroes.py`, `crust.py`, `fall.py`, `fins.py`, `clouds.py`,
  `colors.py`, `phone.py`, `misc.py`. Nothing run in Studio.
- **Counts:** 5 blockers, 6 majors, 10 minors.

---

## Blockers (the first build or the first check run fails)

### B1. Two particle hosts above +116 assert in `emit()` (17)

`emit()` (Biome07, copied per 22.1) asserts for every emitter whose direction is Top or whose spread is over 90 that
`host.Y + lifetime x speed + size / 2 <= ceiling - smokeClear` = **+116**. The **nose glint** host is at **+118.75 with
spread 180**: it fails by 2.75 studs plus half its size, whatever its speed. The first `Dev.run("biome", 8)` stops there.
The **satellite blink** (+116.5) fails the same way if it gets the glints' spread; the **cloud-edge sparkles** (+115.5,
"down") fail if their spread is over 90.
**Fix:** nose glint host on the cone's pit face at +112 to +114, direction Front, spread 60 or less; satellite blink
direction Front, spread 90 or less; cloud-edge sparkles direction Bottom, spread 90 or less. State each spread in 17.

### B2. VentLight's bulb is inside the dig cylinder (13)

VentLight sits at **(0, +5, in 18)**: ring 82 - 18 = **64.0**. Its 1-stud bulb (`Shared.lightBulb`) spans ring 63.5 to
64.5. `Checks.digCylinder` counts any part whose footprint comes nearer than 63.99 to the axis below the dig floor: the
line "Biomes ... in the dig cylinder 1" FAILS. Section 3.7 rule 5 ("its lights 65.5") is right for NoseLight and
CapsuleLight only.
**Fix:** in 17 (ring 65, bulb 64.5 to 65.5, as WindowLight and RingLight), and assert every bulb's nearest point at
ring 64.5 or more.

### B3. `B8.cutRisks` cannot be empty (acceptance 4), even with R-B8-1

`Afloat` keeps the cut rule (3.6). Five parts are under 6 across inside a level's stops:
1. **Two wheel spokes.** Radius 5 to 10 is **5 long**. At 22.5 and 202.5 degrees the 6-stud side is the most vertical
   axis (cos 22.5 = 0.92), so `across()` = min(5, 6) = **5**; they span about +65 to +73 and +59 to +67, inside level
   II's stops. (The spokes at 112.5 and 292.5 pass: across 6.) Section 7.1's "every part 6 or more across" is wrong for
   these two.
2. **Three dome tops on the Asteroid Base:** the big dome's 4-square step (+72 to +74), the middle dome's 4 (+69 to
   +71), the small dome's 3 (+68 to +69). All inside level II's stops (to +75.3). Section 7.2 marks the mast tip as the
   only thin part.
3. The base's two tubes give no length: a tube under 6 long between the domes is a sixth entry.

**Fix:** spokes radius 4 to 10.5 (6.5 long, both ends buried in the hub and the module); dome steps 12, 8, 6 / 8, 6 /
6 (nothing under 6), or start every step under 6 at +75.4 or higher; tubes 6 or more long. Assert `across >= thin` for
every Heroes part whose span meets a stop range.

### B4. Neighbouring cloud banks overlap; `propOverlaps` fails 4 pairs (10, 23.2)

Each bank is its own model, 20 x 20 (upper tier) centred on ring 76. Banks 12 degrees apart are 15.9 studs apart
centre to centre. Separating-axis penetration of the upper tiers: **6.1 studs** for 142/154, 206/218 and 218/230,
**3.7** for 230/244 (the 14 x 14 lower tiers clear). `WorldChecks.propOverlaps` excuses foliage only when **both
parts** carry the attribute `Foliage` (`p:GetAttribute`, `q:GetAttribute`); section 10 puts `Foliage` on the model, and
23.2 expects 0 overlaps because "the clouds' tiers are one model". As specified, "B08 props against each other: 4":
FAIL.
**Fix:** set `Foliage` on every cloud part, as Biome07 does on each crown block (and say so in 10), or build each
cluster (142+154, 206 to 244) as one model.

### B5. Seeded backdrop paint will most likely cross a corner and assert in `fitsSpan()` (16, 22.2)

22.2 draws each star's centre "along in -20 and 20" and calls `fitsSpan` (limit 20.56 on ring 160). A 2 x 2 star with
its centre beyond 19.56, or a 3-wide cross beyond 19.06, asserts. With about 153 stars (25% 2 x 2, 5% crosses) the
chance that no star asserts is about **0.30**: roughly 7 builds in 10 stop on a star. The nebula bumps (8 to 14 wide,
seeded), the far-belt rocks (4 to 10 wide) and the comet tails ("down-right", no extent given) have the same risk.
**Fix:** draw every seeded paint piece's centre in +-(20.56 - width / 2) (or redraw until it fits); give the comets'
extents in the config and assert them.

---

## Majors (a rule broken, or a scored frame clearly weak)

### M1. Level I's slot is the darkest field in its own frame (V, 1.4, 10, 16)

At **+100** (and the same at +93) the biome owns rows 0.33 to 0.51 at 180: the ceiling (`back2`, rendered L **0.16**,
about sRGB (5, 8, 41)) over rows 0.33 to 0.42 and `back1` (L **0.13**, about (3, 5, 23)) over 0.42 to 0.51, before the
grade's Contrast 0.15 darkens both. Both fixed fields round it are lighter: the crust above at about 0.44 (brown, rows
0.12 to 0.33) and the dirt below at about 0.32 (half the frame). The lit pieces (nose x 0.29 to 0.43, satellite with dark
wings, the planet's top 0.08 x 0.09, cloud fringes 0.04 to 0.07 tall) cover about a third of the slot; two thirds is
near-black. The eye reads the crust and the dirt as the frame and the biome as a black gap: the CP2 "void ceiling", and
the darkness biome 6's council marked down on light.
- Brief v4 lesson 4 asks for "a lit horizon behind it"; the spec puts the palette's darkest colour at level I's horizon.
- The only mid-value paint (the nebula) sits in +75.3 to +85.3, under every level I dirt line: no level I frame ever
  shows it. Its reason ("never cut by the dirt line") is not a rule: paint 0.6 proud or less on ring 160 passes rule 2
  and does not touch FloorEdges.
- The ceiling's stars are 1 x 0.2 x 1 seen at 6 to 9 degrees: **0.5 to 1.1 px tall at 1080p, 0.2 to 0.4 px on a
  phone**. They will not read; the ceiling is a plain black lid.

**Fix:** move (or copy) the nebula into the level I slot, **+100 to +114 on ring 160, sides 135 to 165 and 210 to 255**,
keeping 165 to 200 dark so the nose still steps 0.6 against `back1`; ceiling stars as 3 x 3 and 4 x 4 Neon tiles (they
project 3 to 4 px tall at that angle), two or three times as many, concentrated over rings 66 to 110 where the frame sees
the ceiling; and check one +100 capture's mean value of the slot against the crust before the council.

### M2. At +100 the level I focal has no rocket cue above the dirt (6.3, V.2)

At +100 the dirt hides everything under +100. What shows is a **squat stepped cone, 19.5 tall on 28 wide (0.7 : 1)**, x
0.29 to 0.43, rows 0.35 to 0.52, white then aqua. The capsule shows 1.5 studs and its portholes (+95.5 to +100.5) a
0.5-stud sliver (rows 0.51 to 0.52). With no window, band or body under it, a white stepped pyramid on mud can read as
a ziggurat or a stepped tree. +100 is the scored level I frame and the most common shallow stop; brief v5 point 7 puts
the biome's identity there.
**Fix:** a ring of three portholes on the cone's first step at **+101.5 to +103.5** (Hung, CutOK, aquaNeon, on the pit
flat and the flats at +-45) and a 0.4-proud `cliff` band at +104 under the second step, so the nose reads as a cap on a
windowed body. Consider a 24-wide capsule and cone base (0.8 : 1).

### M3. The nose tip breaks the 2-stud ceiling margin (6.3, 21.1)

The tip ball ends at **+119.5**, 0.5 under the ceiling. The spec keeps `clear = 2` in its config, and ConfigB06 defines
it as "every standing top ends this far or more under the ceiling (+118)", asserted in biomes 2, 3 and 6. The rocket is
a standing tower.
**Fix:** cone steps at +101, +104, +107, +110 (28, 24, 20, 16), +112, +114 (12, 8) to +116, and the tip +116 to +118;
assert `top <= ceiling - clear` for the lead.

### M4. The fins' geometry sketch builds the wrong fin (3.5, 6.1, 22.2)

3.5 and 6.1 want each fin "12 wide x 6 thick (toward the pit)". 22.2 calls `between()` with `side` = the frame's in-axis
and `Size = (12, 41.2, 6)`. `between()` puts X on `side`, so the **12 runs toward the pit and the 6 faces the camera**:
the level III focal's fins become narrow struts, and their lowest corner rises to **+0.54**, 0.14 above the floor's top.
With the intended orientation the corners are **-0.91 and +40.91** (not -1.1 and +43.2), and the top outer corner, at
along 17.24, sticks **1.25 studs out of the lower stage** (flat at 16) just under the collar.
**Fix:** `Size = (6, 41.2, 12)` with X the in-axis; end the centre line at along +-10 at +38 so the top corners stay
inside the stage; correct the numbers in 3.5 and 6.1.

### M5. The fallback for R-B8-1 fails the cut rule (3.6)

"Positions and frames stay the same within 0.02" is not true: turning a model 25 degrees about its bottom centre moves
every high part. The base pivots at +56; its 2 x 2 mast tip (+76 to +84) goes to **+73.3 to +80.5** (or +75.0 to +82.2
the other way), into level II's stops: a cut-rule entry. The Dish Field pivots at +24; its 3 x 3 stands (+34 to +38) go
to **+31.0 to +34.6** one way, into level III's stops, and the 1.5 feeds with them. The base's domes and dishes then also
sit tilted on their rocks.
**Fix:** if R-B8-1 is refused, tilt only the plain asteroids; keep the base and the Dish Field level and move their
level edges into the windows (rock tops at +43.6 or +83.3 to +86.3), or rerun every height and the cut rule on the
tilted geometry and assert them in code.

### M6. Every level's wall reads as plain navy (16, brief v5 point 4)

Stars per side are 8 / 5 / 4 (`back1` / `back2` / `back3`), 70% of them 1 x 1. On ring 160 a stud is **4.4 px at 1080p
and 1.6 px on a phone**, so most stars are 1 to 2 px dots on the phone, one per 440 square studs in `back3`. Level III's
frames show the most wall (at +1 rows 0.17 to 0.51 across the frame): navy with about 30 specks, the far belt and comet
A. Biome 7's blank cloud wall cost a point from every seat.
**Fix:** 15 to 25 stars per side, mostly 2 x 2 and 3 x 3 with crosses; a faint diagonal band of `back4` / `back5` dust
strips (0.2 proud) across 140 to 255 at each level's working heights (+5 to +30, +48 to +72), so each level's horizon
has a value step and a pattern.

---

## Minors

1. **`spot()` template trap (8.4, 21.1):** Biome07's `spot()` reads `B.alcove.spot` and `B.alcove.spotColor`; B08 has
   no alcove and a `spot` key. Copied as is, the first spot errors. Read `B.spot.size` and `B.spot.color`.
2. **The engine glow is not lit (6.1, 17):** `Biome.emitter` sets `LightInfluence = 0`, so VentLight never lights the
   vapour. The vapour also rises to **+25.5** (fins' feet) and **+37.5** (hatch), not "+22 or lower", and the hatch's
   plume (on the pit flat) veils the pit-flat porthole at the +32.7 stop. Give it `lightAqua` to `cloud` with
   LightEmission 0.3, lifetime 3 to 4, and move the hatch host to a +-45 flat.
3. **"The only white" renders light blue:** under Ambient (178, 186, 226) the hull renders about (169, 178, 222), the
   station (117, 129, 184) and the clouds (122, 132, 189): the value steps hold, the hue is one blue. NoseLight 1.6 at
   2.5 to 9 studs may push the cone's lit faces over the bloom threshold 1.0 and blur its steps. Put the hull and the
   cone under NoseLight in the swatch row.
4. **L1 and the east fin (4):** L1 is RockSmall (its +8 to +16 matches, so its top tier is 10 x 10, not 12 x 12); it
   clears the fin's outer edge by 1.9 to 4 studs at any yaw, not 6. A RockMid there would hit the fin at yaws near 30 to
   60 degrees. Assert the keep-out.
5. **Name the asteroids' folder:** in Floating, every one fails `cutRisks`' hangFloor check ("hangs down to +8"). Use
   Props.
6. **Craters at 165 and 200** sit under the fins' feet (ring about 88); `LF_AllowOverlap` hides it from the check, the
   pass shows it. Move them to 150 and 215, or ring 110 or more.
7. **R-B8-2 bends rule 1 as well as rule 2:** the cone's step tops at +104 and +107 are standing tops in +86.6 to +108.
   Biome 7's precedent (tank, globe) covered hung bodies. Name both rules in the ask.
8. **Round tip:** the 3-stud ball (and the lamp balls) are the smooth shapes v5 point 3 warns about; an octagon 4 then
   2 reads in style.
9. **Cloud aqua edge** is 0.6 tall: about 2.4 px on a phone at +100. Make it 1.2 to 1.6 tall (hung, so its depth is
   free).
10. **Numbers to correct:** cone top at +75.3 is row about 0.15, not 0.10; L2 at +17 is behind the east fin (fin x 0.15
    to 0.33), not left of it; 8.2 says two dust emitters, 17 three; the porthole ring's "four flats" lists three; comet B
    (side 210) is in the hidden patch at every level I stop; R3 (x 0.55 to 0.59) is mostly behind the stand-in at level
    II; the satellite's top (row 0.36) touches bank 154's underside at +100; the preset key is `TintColor`, not `Tint`.

---

## Checked and fine

- Band numbers (-912, -920, -954.667, -997.333, -1040). Trim 2 + 4 + 2 = 8. Backdrop 104/3 + 128/3 + (128/3 - 0.4) =
  119.6 = 120 - 0.4 (assert within 0.01). The single terrace builds no cliff (its cap -3.6 to +0.4), a 2-wide Neon lip
  (`capLipColor` and `capLipNeon` legal with `capTop`), panels +0.4 to +120.
- Colour keys: `ceiling`, `plate`, `plateText`, `recess` present; every trim and band key and `aquaNeon` resolve;
  every other key the spec uses is in 5.4; `BiomePalette[8]` has every key `Biome.colors` reads, `glowPart` for
  `neon[8]`, and `Palette[9]` exists for the bottom cap. Own colours: luminance 0.078 or more, no pink, 0.105 or more
  from Cheddar Moon's accent and 0.15 or more from Upside Outback's (Oklab, recomputed).
- Stop pose: camera (5, s + 1.985, -15.62); 4-stud stand-in x 0.446 to 0.565, top 0.372; 10-stud x 0.436 to 0.587, top
  0.298; hidden patch 194 to 212; seen arc 147 to 258 on ring 160; HUD fifth from 243; angle-to-x at ring 120 within
  0.01. The rocket's, wheel's, base's, Dish Field's, satellite's, planet's and asteroids' rows and columns at all nine
  stops match V.1 and 12 within 0.02, except Minor 10. Fall (+80): main stage x 0.41 to 0.59, rows 0.01 to 0.41, window
  0.13 to 0.25, necklace 0.24 / 0.32. Pass (+95): lip row 0.70 / 0.74.
- Edge windows from `edges` (1.31 to 40.69, 44.01 to 83.29, 86.61 to 107.99): collars (+41.0 / +43.667, +83.333 /
  +86.333), lower stage top +41.5, main stage +43.0 to +83.5, necklace modules +40.7 to +43.667 and cables all clear;
  fins (29.5 degrees), wheel modules and hub (22.5) pass Round; capsule top EdgeOK inside step 1; strips 0.6 proud or
  less are CutOK; wall paint is wall-mounted for the cut rule and 0.6 or less proud.
- Hung: cone from +101, satellite +103 (6 across), thin wings and dish from +110, clouds +116.
- GroundFill and FloorEdges: dressing has CanQuery off, the dirt reaches ring 160 at every level; the band joints give
  steps of 9.97 and 10.03 at the top stops: "L1 clear; L2 clear; L3 clear" holds.
- Audit: `pivotBottom` puts every pivot at the box's bottom centre; the rocket "touches" the bottom cap and the pit
  panels, so it is not floating; wall paint is LF_AllowBury; bury rays meet the floor at +0.4.
- Lights 9 + 1 = 10 of 12, emitters 23 of 30, AnimalSpots 9, BiomeNameplate 5, DepthPlate 16 with `BuiltBiomes` 8.
- Splices: `Dev.actions.biome` requires `Biome%02d`; `Ambience.order[9]` = "StarSide"; SharedBuild's notch back and
  marker logic match 21.3; the preset's grade and haze sit inside lesson 5.

## Verdict

The geometry and frame numbers are sound: my projection matches the spec almost everywhere, the shell, bands, keys and
splices will build, and the dirt behaves as described. It is not ready for code. Five things stop the first build or the
first check run: a glint emitter above +116, a light bulb in the dig cylinder, five thin parts in `cutRisks`, four
cloud-bank overlaps, and seeded stars that cross the side corners. Each has a small, exact fix. The design risk is level
I. Its slot is the darkest field in its own frame, the only mid-value paint is at heights level I never sees, and at
+100 the rocket shows a squat stepped cone with no window. Revise to v002 with B1 to B5 and M1 to M6, then put the hull,
`aquaNeon` and a +100 capture in front of the swatch-row check before the council.
