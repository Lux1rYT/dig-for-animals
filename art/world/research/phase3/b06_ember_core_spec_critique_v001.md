# Biome 6, Ember Core: critique of build spec v001

Date: 2026-12-02. Adversarial critic, CP3b stage 1. Target: `research/phase3/b06_ember_core_spec_v001.md` (1,094 lines,
79 KB). No other repo file was changed.

## How I checked

- **Read:** the spec in full; `impl/CP3B_BRIEF.md`, `IMPL_BRIEF.md`, `FIX2_BRIEF.md`, `FIX3_BRIEF.md`;
  `BIOME_BIBLE.md` entry 6; `PHASE3_5TO10_PLAN.md`; `reveal_spec_v001.md`; `cp3a_council_v003.md` and its evidence
  sheet; `research/render_check_v001.md`; the b04 spec v002 and its critique.
- **Code (it wins over the spec):** `BiomeBuild`, `Kit`, `SharedBuild`, `BandTests`, `View`, `Shots`, `BiomeReveal`,
  `BiomeAmbience`, `WorldChecks` (`propOverlaps`), `WorldConfig` (Shared, Tile, BuiltBiomes), `Biome04` + `ConfigB04`,
  and `scratchpad/tools/compass_measure_v2.luau`.
- **Pictures, for calibration:** `WREV_b04_hold_100`, `WCP3_b04_bottom_raised_W`, `WCP3_b04_top_level_N`.
- **The author's models:** I re-ran `reveal2.py`, `compass2.py`, `compass3.py` and `views.py`. They reproduce the
  spec's numbers.
- **My scripts:** in `C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4a21aa32-ca9e-4c5c-baa6-4e51e08fd4f9\scratchpad\b06crit\`:
  - `pc_v003\`, `pc_fbD\`: `palette_check.py` run on copies (v003 swaps; v003 swaps plus #5E4648);
  - `ncheck.py`: compass N with every landing blocker that measure v2 counts;
  - `cols.py`, `fixes.py`: renders under the spec's own light model, compass colour distances, lifted colours;
  - `grade.py`: the preset's ColorCorrection;
  - `glowshare.py`: the crucible's Neon share as Biome04's `glowShares` counts it.
- **Light model:** the spec's own (vertical face = Ambient; top = Ambient + Brightness x ColorShift_Top; bottom =
  Ambient + Brightness x ColorShift_Bottom; linear light, exposure 0).
  - For the grade I assume Roblox multiplies by TintColor, then applies Contrast about mid-grey and Saturation about
    luma, in display space.
  - That is an estimate, not a measurement. Every number that uses it says so.

---

## Findings

### 1. Major. The preset's grade darkens the darks the spec lifts, and the model leaves it out

**Section:** 0 item 5, 4.2 to 4.4, 16, 21.4, 21.5.

**Problem:** every rendered value in the spec is modelled with "no grade, no haze" (line 28). The preset then sets the
strongest grade of any biome. Counted, it puts the lifted wall and the white-hot core outside the spec's own
acceptance lines.

**Evidence:**
- **Contrast.** The preset's grade is Contrast 0.12, Saturation 0.08, Tint (255, 244, 236). The other presets use 0.08
  (Surface, Blossom Valley), 0.10 (Crystal Falls, Wafer Cliffs) and 0.05 (Glow Circuit).
  - Ember's is the highest contrast and the warmest tint, in the darkest-walled biome.
  - Glow Circuit chose 0.05 on purpose: "a lower contrast lifts the darks" (b04 spec v002, line 753).
- **The known bias.** Under Crystal Falls' preset (Contrast 0.10) this light model over-predicted the wall by 0.03
  Oklab L (b04 critique, "How I checked"). That is what an uncounted grade would do.
- **My estimate** (`grade.py`, assumption above):

  | | Spec grade (0.12, warm tint) | Glow Circuit-like (0.05, tint 255, 250, 245) |
  |---|---|---|
  | wall #5E4648: light / dark squares | 0.386 -> **0.353** / 0.316 -> **0.275** | 0.372 / 0.299 |
  | bible wall #4A3436: light / dark squares | 0.322 -> 0.283 / 0.266 -> 0.219 | 0.306 / 0.247 |
  | dig floor (top face) | 0.235 -> 0.181 | 0.213 |
  | lavaHot render (fit #FFD3AA, hue 64) | #FFD29C, hue **71**, C 0.086 | hue 69, C 0.081 |

  - Section 21.5 accepts "wall light squares L 0.36 to 0.42, dark squares 0.29 or more". Both fail under the spec's
    grade.
  - The bible wall would render about 0.28, darker than Glow Circuit's 0.31 that the seats called "monotone deep blue".
  - Section 21.4 accepts lavaHot's hue only from 55 to 70.
  - Through the grade, lavaDim (0.651) also rises past oreNeon (0.640): the 4.2 ladder's dim steps (0.02 to 0.03 L)
    are inside the error.

**Fix:** in the EmberCore preset, set
`grade = { Brightness = 0, Contrast = 0.05, Saturation = 0.08, TintColor = Color3.fromRGB(255, 250, 245) }` (Glow
Circuit's contrast).
- In the same estimate: wall 0.372, dark squares 0.299, floor-to-wall about 0.16, lavaHot hue 69.
- In 4.2 to 4.4, label every modelled L "model; expect about 0.03 lower (the Crystal Falls bias)", so 21.5 is judged
  against honest numbers.

### 2. Major. The fallback wall is the right call, argued on the wrong number, and it swallows the planned darks

**Section:** 0 item 5, 4.3, 4.4, 22 question 1.

**Problem:** the brief asks three things.
- **Is lifting it right?** Yes, but the reason is W4, not rule 3.
- **Is it still black rock?** No longer black, but still the darkest large mass.
- **Does it keep the chain's rules?** Yes.

The spec misses the cost. The secondary colours were set just over the near-black line, and the lifted wall now
sits in exactly that band, so the "planned darks" collapse into one value.

**Evidence:**
- **The chain's rules.** I ran `palette_check.py` on a copy with the v003 swaps and #5E4648 (`b06crit\pc_fbD\`):
  **0 problems.**
  - Tightest margins: cap +0.06 (rule +0.05), checker step 0.075 (0.06), floor 0.17 (0.10), borders dL 0.43 and 0.39
    (0.15), accent to own wall 0.31 (0.20).
  - Luminance 0.072 is only 0.002 over the near-black line.
- **The wrong number.** The spec's lead argument is the bible wall's modelled floor gap, 0.089 against the rule's 0.10.
  - The same model under-predicted Crystal Falls' floor-to-wall distance by about half: 0.035 modelled, 0.067 measured
    (b04 critique). So 0.089 is no evidence of a fail.
  - The real case is W4. With the grade counted, the bible wall renders about 0.28 (finding 1), under Glow Circuit's
    "monotone deep blue" 0.31.
  - Glow Circuit's accepted fallback is the same lift: #22366A (L 0.35) to #30487E (L 0.41). This one goes from 0.351
    to 0.423.
- **Black rock.** #5E4648 renders a dark warm grey-brown (0.35 to 0.39), not black. It stays the darkest large mass
  after the floor, and it is near neutral (hue 13, C 0.03), so "rock dark, lava carries the colour, no red-on-red"
  still holds.
- **The swallow.** Under the spec's own preset model (`fixes.py`), these keys render within +0.025 of the fallback
  wall (0.386):

  | Key | Over the wall |
  |---|---|
  | capShade, recess | +0.002 |
  | obsidian | +0.009 |
  | crucibleIron | +0.012 |
  | rock | +0.013 |
  | trimDark, plate | +0.014 |
  | ironDark | +0.018 |
  | smoke1 | +0.024 |
  | emberRock | +0.025 |

  - Nothing may be darker than the wall, because it is 0.072 and the floor for part colours is 0.07.
  - **Ledges:** 4.4 item 2's "dark band at the foot of each cap's front" (ledgeShade) is the wall's own value. Each
    ledge's only step is the 2-stud cap band at +0.058.
  - **Alcove backs** are the wall.
  - **Stalactites, hung chunks and crust plates** (`rock`) sit at the wall's and the dark smoke's value.
  - **The crown:** finding 3.

**Fix:** keep `wallFallback = true` and re-base the darks on it, all in ConfigB06.
- Drop `ledgeShade` (about 220 parts back).
- Set `capTop = "cap"`, `capLip = 2`, `capLipColor = "rockLight"`. These are BiomeBuild's own keys.
  - Every cap's 4-stud front and 2-stud lip become rockLight: about 0.494, +0.11 over the wall.
  - On cap 2, the lava lip covers the top 1.9 studs of that front.
- Lift `rock` to (116, 96, 94): renders 0.465 (+0.08); hue 25, C 0.026, so not pink.
- In 22 question 1, give the reason as "W4 and the Glow Circuit precedent", not the floor gap.

### 3. Major. The Obsidian Crown, the reveal's right-hand hero, is the wall's value

**Section:** 6.3, 4.2, 17.

**Problem:** the crown's body has no value step over the wall or the smoke behind it. Its two accents do not reach
the reveal camera. The spec's own 4.2 claims "every hero is a plain body a clear step over the wall (+0.16 to
+0.25)". FIX2 lesson 5 asks for "a body lighter or more saturated than the wall".

**Evidence:**
- **The body.** obsidian (86, 76, 90) renders 0.394, against the wall's 0.386.
  - From the bottom floor I traced what stands behind each spike height. Heights +68 to +100 map onto cap 3's front
    (0.39 to 0.44), then smoke3, smoke2 and smoke1 (0.49, 0.45, 0.41), then the ceiling (0.47).
  - So dL is 0.02 to 0.09, dark on dark.
- **The gloss.** The sheen strips are 0.6 wide. From the reveal camera, about 122 studs away, that is 0.28 degrees:
  about 1.5 px on a phone.
- **The pool.** It is at +65. The bottom floor's line over the lava lip is +67.7 at ring 112 (spec section 1), so the
  reveal never sees the pool. What remains is the CrownPool light on the far spikes' inner faces and the seams that
  face the pit.
- **The bases.** Nine 6-wide bases on a radius-11 circle are 7.5 apart.
  - Squared to the crown's frame, neighbours overlap by up to 0.7 near the diagonals.
  - Turned to face the pool, their inner corners still cross: each corner is 20.6 degrees off its spike's line, and
    the spikes are 40 apart.
  - So the lower half reads as one dark drum.

**Fix:** keep "stepped black spikes" (the bible), but let the gloss carry the value.
- **Facets:** a stepped sheen facet 2 studs wide down the pit-facing corner of every block, about a third of each
  visible face.
- **Body:** lift obsidian to (112, 100, 118): renders 0.476, +0.09 over the wall; hue 315, C 0.031, not pink.
- **Spacing:** use 7 spikes 51.4 degrees apart (the turned bases then clear by about 1.5 studs), or 4-wide bases.

### 4. Major. The black wall keeps bare tile fields on most of its sides (W5)

**Section:** 8.1, 8.2, 12, 5 (G4).

**Problem:** the black wall is the biggest surface in the reveal and in every bottom view. On 17 of its 24 sides it
carries a 1.2-stud line or one small alcove. Rule 2 ("no big bare tile fields on the middle and upper walls") is not
met. The bible already says "the wall is too dark for the tile alone".

**Evidence:**
- **Size.** Each side is 25.3 x 44 studs. The wall fills 54 to 84% of the reveal frame's height (section 17), and the
  same band of every bottom raised view.
- **Dressing per side** (sections 8.1, 8.2 and 12):
  - 9 sides carry only one or two stepped cracks, and G4 holds each at 3 to 6% of the side;
  - 8 sides carry one 9.4-stud alcove (about 8%);
  - 3 sides carry a wall group, and 3 the dam.
- **Per view** (my count from the places table, 7 sides each):
  - bottom raised S: 4 crack-only sides;
  - bottom raised N: 3 crack-only sides and 3 single-alcove sides;
  - bottom raised W: 3 crack-only sides.
- **How thin a crack is.** From the bottom floor it is about 0.7 degrees wide: the author's `views.py` gives a crack
  4 px wide on a phone.
- **The lava ring.** It is a 1.9-stud line from every pit floor; only the landing view sees its surface. The bible's
  three black-wall falls were merged into the dam's three short spouts, so nowhere does lava visibly come over the
  lip.
- **Calibration.** Glow Circuit's walls after fix round 3 carried towers, fronts, light strips and three machine
  groups, and still scored W5 = 1. "Wall tile variety" stayed in the seats' fix list (cp3a council v003).

**Fix:** dress the nine crack-only sides with mass, within budget (the biome is at 26% of the cap).
- **Seam fields:** each crack plus one stepped cooled-lava drape and one or two 2 x 2 ember pockets.
  - The drape: lifted `rock`, 4 to 6 wide, 0.6 proud, 10 to 16 tall.
  - About 10 to 12% of the side; raise G4's cap for these sides.
- **Short falls:** turn three of the five spills (63.6, 228.6 and 318.6) into stepped lavaDim falls 2 to 3 wide and
  12 to 20 studs long. These are the bible's black-wall falls, spread out, and still far shorter than the lead's.
- **One more wall group:** on 345, a crack-only side in the N view, the view with fewest groups. Keep that side's
  spill short.

### 5. Minor. Compass N passes by 2.9 points once every landing part is counted

**Section:** 11, 21.3.

**Problem:** N's 63.5% comes from a landing model that leaves out parts measure v2 counts.

**Evidence:**
- **What measure v2 counts.** `compass_measure_v2.luau` switches CanQuery on for every opaque part of World.Biomes and
  World.Shared, so every one is a blocker.
- **What the model leaves out.** The author's `landing()` has no side-rail upright posts and no DeckTrim.
  - The posts: BiomeBuild builds 2 x 3.2 x 2 at out 7 and 13, along plus or minus 14.
  - The DeckTrim: 30 x 1 x 1 at ring 84.5.
- **My re-run** (`ncheck.py`, on the author's own `solid.py` and `compass.py`):
  - with them: **62.9%**;
  - with the claws as blockers too: no change;
  - with the spec's own remedy (the stone raised 2 studs, the name signs included): 69.2%, box 7.5 x 10.6 degrees.

**Fix:** build N with the remedy from the start: pedestal +2, so the stone runs +98 to +116; tag from +98.

### 6. Minor. The hung chunks straddle the top floor's eye line and read dark on dark from there

**Section:** 10, 1 (eye-line traps).

**Problem:** the chunks sit in the spec's own top-floor trap (+109 to +115). From the top floor their glow is hidden
and their bodies vanish into the smoke. Earlier biomes lost W5 and W6 points on unreadable hanging pieces.

**Evidence:**
- **Heights.** Bottoms are 10 to 16 under the ceiling, so +104 to +110; tops are 6.4 higher, at +110.4 to +116.4.
  The chunks at 30, 120 and 300 straddle the camera eye (+111.74).
- **The glow.** Each lavaDim underside faces down, below the eye, so the top floor never sees it.
- **The body.** The `rock` sides (0.399) stand against smoke1 and smoke2 (0.410 and 0.448). From the N camera, the
  chunk at 30 maps onto backdrop heights +105 to +116.
- **Rule 6.** The brief wants hanging things to read, not just hang.

**Fix:**
- Lifted `rock` (finding 2) for the chunks.
- A 1.2-stud stepped crackNeon band round the upper block's four sides, so the glow reads edge-on.
- Bottoms 18 to 20 under the ceiling (+100 to +102), so every top (6.4 higher) stays under +109.

### 7. Minor. S and N glow in nearly the same colour, and E, S and W keep identical plates (W2)

**Section:** 4.2, 11, 3.

**Problem:** the four looks are told apart by silhouette, but two of the four dominant glows are close. Every CP3a
biome stayed at W2 = 1, and identical plates were one of the reasons.

**Evidence:**
- **Glow.** S's molten glow (glowNeon, #FF6D00) and N's ore (oreNeon, #FF3300) are 0.088 apart in Oklab.
- **Dark parts.** crucibleIron and emberRock are 0.065 apart.
- **Calibration.** Glow Circuit kept its pieces 0.16 to 0.24 apart (ConfigB04's compass comment).
- **Saturation.** E's ash has C 0.02, while FIX3 asks for a "saturated" body. Glow Circuit's white crane is the
  precedent, so this is acceptable.
- **Plates.** The trim plates at 90, 180 and 270 all read EMBER CORE. The seats asked for "per-direction cues
  instead of identical plates" (cp3a council v003).

**Fix:**
- Widen the lavaHot dome to 20 x 1 x 20. It is the only lavaHot the top floor sees, so S then reads white over
  orange, 0.31 from N's red.
- List the world session's per-direction banner fix in section 22.

### 8. Minor. The fall runs into the chute, a prop overlap between two models

**Section:** 6.1, 20.1, 20.2, 21.1.

**Problem:** 21.1 promises 0 prop overlaps, but the fall's top sinks into the bowl's chute, and the two are
different models.

**Evidence:**
- **Heights.** The fall's top is the tip at mid-thickness, +103.57. The chute's underside is +102.84 at the tip and
  +103.16 1.5 studs back.
- **Overlap.** The fall is 3 deep and centred on the tip's ring, so its back half sits 0.4 to 0.7 studs inside the
  chute over 6 x 1.5 studs.
- **Separate models.** GreatCrucible goes in Heroes and CrucibleFall in Flow (20.1), so both are top-level units.
- **The check flags it.** `WorldChecks.propOverlaps` (tolerance 0.3; neither part is thin) reports "GreatCrucible x
  CrucibleFall", and neither model carries LF_AllowOverlap.

**Fix:** put the fall wholly in front of the chute: its back face at the tip's ring, its top at the chute's underside
(tip.Y - chute.Y / 2 x cos(tilt)).

### 9. Minor. The crucible's chain lengths are wrong; the far chains are 2.7 studs

**Section:** 6.1, 20.2.

**Problem:** the text's chain lengths match neither its own lug size nor the sketch, and the sketch leaves the far
chains shorter than one link.

**Evidence:**
- **The sketch.** It hangs each chain from the eye's top: lug -3 to +2, eye +2 to +4, before the tilt.
- **After the 12-degree tilt** (`fixes.py`):
  - near eye top +108.84 at ring 89.9, far eye top +116.33 at ring 125.1;
  - to the anchor plates' underside (+119): near 10.2 studs, far **2.7** (under one 3-stud link).
- **The text.** It gives 13.9 and 6.8, with lug tops +106.1 and +113.2. A lug top at +2 gives +106.89 and +114.37.

**Fix:** drop the eyes (the last link hooks the lug) and seat the lugs at -5 to 0. Tops become +104.93 and +112.42;
chains 14.1 and 6.6 studs, two links at the back.

### 10. Minor. Two BandTests targets cannot be met as written

**Section:** 21.2.

**Problem:** two of the targets disagree with the spec's own tags and sightlines.

**Evidence:**
- **"lead top: 20% or more (the upper bowl)".** The upper bowl is tagged `compass` (6.1, "Element tags"). From the
  top floor, the `lead` element is only the hoist chains' top 17 studs, the pulleys and the fall's top 1.3 studs.
- **"cliff2 middle: about 8%".** The spec's own head-eye line at ring 96 is +57.7 (section 1), and cliff2 ends at +56.
  So it is 0%.

**Fix:** set lead top from the tags (about 5 to 10%, or drop the row) and cliff2 middle to 0.

### 11. Minor. Many hero bodies are off the 2-stud grid (a hard rule)

**Section:** 6.1 to 6.4, 9, 12.

**Problem:** CP3B rule 8 holds "chunky blocks on a 2- or 4-stud grid". ConfigB04 reads it as "bodies on the 2-stud
grid; poles 2 wide; trims 0.4 to 1". The code review will flag these.

**Evidence** (bodies, not trims):
- crucible: rim bars 3 x 3; T4 3 tall; drip 4 x 3 x 4; merlons 4 x 2 x 3; lugs 4 x 5 x 4; chute 6 x 1.5 x 5; chain
  links 2 x 3 x 1 and 1 x 3 x 2; the fall 3 deep;
- hoist links 3 x 6 x 1.5;
- crown island 3 tall; spike blocks split 5 : 3 : 2 (17.5, 10.5 and 7 for the 35 spike);
- stalactite blocks split 2 : 3 : 5 (1.6, 2.4 and 4 for the 8-stud one);
- dam spout lips 4 x 3 x 4; spout falls 3 x 1.5;
- bridge parapets 1 x 3;
- VentBay rivet plates 3 x 3.

**Fix:** round bodies to 2s. For example: rim bars 4 x 4, T4 4 tall, drip 4 x 4 x 4, lugs 4 x 4 x 4, chute 6 x 2 x 6,
links 2 x 4 x 2 and hoist links 4 x 6 x 2, island 4 tall, spike and stalactite blocks in whole 2s. Keep Neon trims at
0.4 to 1.

### 12. Minor. Two lights are badly placed

**Section:** 6.1, 6.2, 15.2.

**Problem:** CP3B rule 7 puts every PointLight on a hero. One light is not on a hero, and one sits too far below what
it should light.

**Evidence:**
- **FallMid** sits on the lava ring's lip band, a flow.
- **BridgeGap** sits on the lava (+60.4 to +61.4). The deck it should light from below is 19 studs up, and its range
  is 22, so the deck's underside gets almost nothing.

**Fix:** put FallMid on the fall's pit face at +58 (the lead) and BridgeGap on a broken end's face at +80.

### 13. Minor. Particles break the spec's own size floor, and the stack smoke cuts into the ceiling

**Section:** 15.1.

**Problem:** several emitters shrink under the spec's own floor, and two smoke emitters will be cut off flat by the
slab.

**Evidence:**
- **The floor.** The spec says "no particle under 0.8 studs at its smallest where it is seen from over 60 studs".
- **Under it:**
  - lava embers 1.2 -> 0.6 (with jitter 0.2, as small as 0.48);
  - crucible embers 1.0 -> 0.4;
  - splash 1.4 -> 0.5;
  - vent embers 1.0 -> 0.5.
- **Stack smoke.** It spawns 4 studs across on the tall stack's top (+116) and rises 4.5 to 15 studs. The ceiling is
  +120, so within a second the slab cuts it off flat, in the W compass view.
- **Ash clouds.** They are 10 to 16 across, "under the ceiling", with no height given.

**Fix:**
- Raise every end size to 0.8.
- Stack smoke: speed 0.5 to 1, lifetime 3 to 4, size 3 -> 5, a wide spread.
- Emit the ash clouds 10 studs under the ceiling.

### 14. Minor. lavaHot's part colour is 2 degrees from the pink band, and its render is hypersensitive

**Section:** 4.3, 4.5, 21.1, 21.4.

**Problem:** the white-hot part colour passes the pink scan by a hair, and a 1-unit change moves its render hue a lot.

**Evidence:**
- **Pink.** (255, 120, 108) is Oklab hue 27.1, C 0.167. The 21.1 pink scan passes it by 2.1 degrees.
- **Sensitivity.** The fit maps G 120 to 211 and B 108 to 170:
  - (255, 121, 107) renders hue 70.9;
  - (255, 122, 106) renders hue 76.7, a yellow cream.
- **No data.** No chart row was ever this pale in this hue. The CP1 chart notes "pale colours go white".

**Fix:** choose lavaHot from a chart row under the EmberCore preset (21.4) before it is written into the config. Say
in its config comment that the part colour is a salmon 2 degrees from the pink line, by design.

### 15. Minor. The Ember Stone hangs 2 studs above its cradle, and it inverts the ore it is named after

**Section:** 11.

**Problem:** the text leaves a gap under the stone, and the piece looks like the opposite of the dig ore.

**Evidence:**
- **The gap.** The cradle plate is +92 to +94, and the stone starts at +96. The author's model uses a 4-tall cradle,
  +92 to +96.
- **The ore.** The bible's ore of the same name is "a black block with a glowing crack through it". This piece is a
  glowing block with dark patches (60% oreNeon). Section 22 question 7 already worries it reads as an undiggable
  reward.

**Fix:** make the cradle 22 x 4 x 14 (+92 to +96). Settle the name in question 7 (for example "Ember Heart"), so the
giant piece is not the ore's twin.

### 16. Minor. From the bottom floor the dam's sluice towers hide the Lantern Spire's shoulders

**Section:** 6.4, 11.

**Problem:** the dam and the E compass piece share angle 90. From the bottom floor the dam stands in front of the
spire and its towers line up with the spire's shoulders.

**Evidence:**
- **The angles.** From the bottom E camera, the towers (along plus or minus 11 at ring about 92, caps to +76) cover
  3.9 to 8.2 degrees either side of the axis. The shoulders (along 11 to 21 at ring 140) cover 4.3 to 8.1.
- **Shoulders.** The towers hide them below about +105, and they end at +106.
- **Base.** The parapet hides the spire's base below about +88.
- **The model.** `views.py` lists the spire as seen from +76 to +118 from the bottom floor because it does not model
  the dam.

**Fix:** lower the sluice towers to 6 tall (+62 to +68, cap to +70). The shoulders then clear them above about +96.5.

### 17. Minor. The ceiling is plain, and its fissures do not read from the top floor

**Section:** 9, 17.

**Problem:** the bible's first-sight "glowing fissures round it" barely shows where the player first looks, and the
ceiling is a large plain field in the reveal.

**Evidence:**
- **The top floor.** With `ceilingTile = false` and ten 1.2-stud fissures, the top floor sees the ceiling only
  between 2.75 and 6.2 degrees up, at a grazing angle. A fissure that runs across the view is foreshortened to under
  0.1 stud.
- **The reveal.** The ceiling is 10 to 42% of the frame's height.
- **Calibration.** Glow Circuit's untiled ceiling carried boards. CP2's review said "a flat ceiling read as a void".

**Fix:** outside 150 to 210, hang flush cooled-crust plates along each fissure (lifted `rock`, 1 to 2 thick, 12 to
24 wide). Give the six fissures round the crucible a stepped 1 x 2 x 1 Neon drip at each outer end, so they read
edge-on.

### 18. Minor. The crucible needs GlowExempt for the spec's own "later check"

**Section:** 5 (G4), 6.1.

**Problem:** G4 exempts only the lava ring, the falls and the Ember Stone. The crucible's model would fail a
`glowShares`-style check.

**Evidence:**
- **The method.** Biome04's `glowShares` projects every part's box toward an eye on the axis at mid-band, with no
  occlusion.
- **The result.** It puts the GreatCrucible model at about 33% Neon (`glowshare.py`). The molten plate and the seams'
  crossed slabs count their hidden faces. The line is 1/6.

**Fix:** set GlowExempt on GreatCrucible (its Neon is a molten top, lava by G1). Check the dam's three spout falls
the same way, or move them into a Flow model.

### 19. Minor. Four geometry and text slips the code review would catch

**Section:** 6.2, 7, 12, 23.

**Problem:** four sizes or descriptions do not fit together.

**Evidence and fixes:**
- **BasaltOrgan.** Its seven columns are 36 studs of widths (8 + 6 + 6 + 4 x 4) in a group 16 wide. Fix: two rows,
  with a stated layout.
- **Bridge sag.** A half that sags 6 degrees about its outer end sinks 1.5 studs into the pier's corbel at along 14,
  or lifts 1.5 off its outcrop. Fix: sag only the inner 11 studs past the pier (a separate block).
- **Spills.** A spill on the lip band (ring 94.6 to 95) meets the wall face (ring 96) only after a 1-stud step under
  cap 2's overhang at +56. Fix: two pieces per drip.
- **Text.** 6.2 mentions "arches" under the bridge that no row builds. 23 does not list that the fall now drops free,
  5 to 7 studs in front of the wall, rather than "down the black wall". Fix: add both to v002.

### 20. Minor. The ChainBay's hooks tip the chain motif toward a dungeon

**Section:** 12.

**Problem:** the bible wants "a little dangerous, never scary; no skulls, bones or horror".

**Evidence:**
- A wall bracket with a hanging chain loop and two hooks, on a dark wall, reads as a dungeon or a butcher's hooks.
- Chains are already the most repeated shape here: the crucible's, the hoist's, the bridge's, the chunks' and two
  ChainYards.

**Fix:** replace the two hooks with a stepped iron valve wheel (two crossed slabs 4 x 4 x 1).

---

## What is good and must be kept

- **The reveal hold, as designed.** The lead is centred, with its fall from the crust (83.7%) to the anchor plates
  (22.6%). The hoist chains frame it at 33 to 44% and 56 to 67%. The bridge is left, the crown right, and 150 to 210
  is kept quiet. My re-run reproduces every row of section 17, including both pan ends.
- **The 12-degree tilt.** No flat rim sits on the top floor's eye line, and the top floor sees about 2.9 degrees of
  molten surface. The sketch's CFrame math is right: I re-derived the spout at ring 88.0, +103.6, and the drip at ring
  112.7, +88.1.
- **The compass plan.** Four silhouettes (bowl on chains, lantern tower, two chimneys, lump on a pedestal). S is the
  biggest (96.5%, 10.6 x 24.0 degrees); E and W pass comfortably. N stands beside the landing, not in front of the
  notch or the deck. Tagging only the strip parts as `compass` follows Biome04's precedent (the mast, the crane's top).
- **Palette discipline.**
  - No pink and no near-black part colour except the wall and the floor.
  - Only Ember's own accent and glow; the accent nudge was tested and declined with numbers.
  - The fallback passes the chain (0 problems).
- **Framework fit.** Every key and helper the spec names exists and is called with the right signature:
  - BiomeBuild keys: `ledgeShade`, `landingColors`;
  - the trim (a Neon lowest stripe, summing to 8), the backdrop list (summing to 44), `nameSides`;
  - `Biome.alcove`, `groups`, `onWall`, `emitter`, `light`; `Kit.ringSolid`; `Art.ringFace`;
  - `nextMarker`'s `glowPart`, and BiomeAmbience's positional order (flagged correctly).
- **Clearances.** Nothing is inside radius 64 (nearest 68.5). The hoist rig, the ChainYard and N are clear of the
  landing and the rail notch.
- **Budget.** 2,235 parts adds up and is conservative. 10 lights with no shadows, 28 emitters, no scripts, nothing
  moves.
- **Glow rules.** lavaHot only on the lead; cracks stepped and spaced; and a chart-row acceptance (21.4) before the
  Neon colours are final.
- **Eye lines.** The bridge deck moved off the middle floor's eye line (+80 to +85).
- **Shape language.** Nothing round; clear against both neighbours.
- **Animal spots.** Twelve, with alcoves at three heights.

## Verdict

**Revise to v002, then build. No blockers.** The geometry, the reveal frame, the compass plan and the fit to the
framework are sound, and I verified them.

The weak part is the value plan, in four majors:
1. set the grade like Glow Circuit's;
2. keep the fallback wall, but re-base the secondary darks and the ledges on it;
3. give the crown a body a step over the wall;
4. dress the black wall's crack-only sides with mass.

As written, the darks the spec plans as steps would render as one band, the W4 and W5 complaints the earlier biomes
got. The minors are config and geometry edits for v002. Two of them save a check failure in the first build: the
fall's overlap with the chute (8) and N's margin (5).
