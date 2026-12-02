# Wafer Cliffs build spec v001: adversarial critique (v001)

Date: 2026-12-01. The critic step of `PHASE3_PLAN.md` stage 4. Subject: `research/phase3/b03_wafer_cliffs_spec_v001.md` (1,301 lines, read in full). Nothing in the repo or in Studio was changed; this file is the only write.

**What I read.** The six scratchpad maps. The real files: `BiomeBuild.luau`, `Art.luau` and `Kit.luau` (all); `Biome02.luau` (helpers, pillars, falls, wallDetail, floating, spots, build); `WorldChecks.luau` (rules, propOverlaps, audit) and `LihFolkWorld.auditWorld`; `Shots.luau`; `BandTests.luau` and `View.luau` (sampling); `BiomeAmbience.luau` and `AmbienceTools.resolve`; `_load.luau` and `Dev.luau` (module lists, the biome action); `WorldConfig.luau` (Tile, Shared, anchors); `BIOME_BIBLE.md` (intro rules, entry 3); `render_check_v001.md`; `PHASE3_PLAN.md`; `fix_b01_b02_spec_v001.md` (its framework edits land first). Pictures: `WCP2_b01_top_level_S` and `WCP2_b02_top_level_S`.

**How I computed.** Python in `C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4a21aa32-ca9e-4c5c-baa6-4e51e08fd4f9\scratchpad\b03crit\`: Oklab and luminance (`col2.py`, `colours.py`, `ladder.py`, `final_cols.py`), the level look of `Shots.PARAMS` (`views2.py`, `lead_top.py`), 24-gon corner tests (`corners.py`), an OBB overlap test with propOverlaps' 0.3 shrink (`floaters.py`). "Side face" = the part colour times the WaferCliffs Ambient (236,226,212) in linear light. With the sun straight overhead, that is what every wall and tier side shows. It is a model, not a render. Pixel rows are for the 1358x753 frame unless a phone (667x375) is named.

---

## MUST FIX

### M1. Four alcoves and one far silhouette straddle 24-gon corners

- **Where:** config `alcoves` (spec lines 888-892) and `far.items` (line 935).
- **What is wrong:** `Biome.alcove` builds every part in the frame of one flat side. `Biome.onWall` picks the nearest side centre (BiomeBuild.luau:367-371). The cake wall's flat face is ±12.64 studs at ring 96, and the arch and jambs are 12 wide. So an alcove fits only within ±3.96 degrees of a multiple of 15. Computed:
  - Doors 40 and 140 sit 8.40 studs off their side's centre. Their arches run 1.76 studs past the corner.
  - Door 292 and high alcove 112 sit 11.79 off centre. Arch, jambs, ledge and recess run 5.15 studs past the corner. Their backs sink up to 1.33 studs into the next side's face; their fronts stand off it.
  - Far stack 232 (18 wide, ring 160, half-side 21.06) runs 7.58 studs past the corner. Its outer third is buried in side 16's band.
- The checks will not catch it. The shell is not a prop unit, and the drips and layers carry `LF_AllowOverlap`. It will show as half-buried doors.
- **Fix:**
  - Doors: 40 → 30, 140 → 135, 292 → 285. Move `DoorStep` to 285 with its door. Terrace spot 30 can stay (it is 22 studs in front of the door) or move to 16.
  - Middle alcove 286 → 285, so it sits squarely over the door.
  - High alcove 112 → 105 (under the dispenser) or 120.
  - Keep 72, 150 and 316; they are within tolerance.
  - Far stack 232 → 225. The cakes at 34 and 244 overhang by 0.12; 33 and 243 clear it.
  - Add an assert in `wallDetail` and `far`, with `along = ring * math.tan(math.rad(angle - side))`: `assert(math.abs(along) + width / 2 <= Kit.halfSide(cfg, ring), ...)`.

### M2. The value ladder is a tie, not a ladder (repeats CP2's Blossom Valley failure, finding 3 / P5)

- **What the spec claims:** "The hero alone has pure white (L 1.00)"; the cap and other icing are "a hair darker".
- **Computed side faces:** hero white 0.917; plate 0.901; cap 0.898; landing rails 0.893; icingWarm 0.887; vanilla 0.883. The steps are 0.016-0.034, under the 0.06 the palette itself calls a visible step (`palette_check` rule 1). Sunlit tops all clip to white. On screen the hero ties with:
  - **A full-width light band in every level view:**
    - Top floor: the trim's `icingWarm` stripe, rows 270-284, across the whole frame right above the first-sight strip. That is where Crystal Falls' Neon ring sat when the council called it the brightest, largest shape (R3:68).
    - Middle floor: the plateau's cap lip on the eye line, rows 322-342, with about 90 `icingWarm` drips under it down to row 382.
    - Bottom floor: the lower terrace's cap lip on the floor horizon, rows 370-398 (14 px on a phone). In the bottom close shot the lip fills 36% of the frame (it spans 3.6 to 29.4 degrees below the eye, 8 studs away).
  - **The light plates** (`#FFF8EE`, 58 px tall, 119 px wide), centred over the E, S and W first-sight frames.
  - **The ceiling and flow pieces:** the four canes (half `vanilla`), the three pours, the dispenser's dome (`icingWarm`).
  - **The other landmarks:** pure `#FFFFFF` is also on the lollies' 21-cell checker heads and sticks and on the dispenser's posts (spec lines 318 and 850). So even "pure white" does not single out the lead.
  - From the middle floor, T3's white icing (band 70-72) sits exactly in front of the white cap lip (68-72), so the tower's edge merges into the wall top.
- **Fix, config (in scope):**
  - `icingWarm` (252,242,230) → **(235,223,206)** `#EBDFCE`: L 0.909, side 0.835, 0.082 under the hero, 0.078 from the wafer. It covers the wall drips, pours, dome, cupcake icing and sprinkle patches.
  - `vanilla` (251,241,223) → **(233,218,191)** `#E9DABF`: L 0.893, side 0.821.
  - `plate` (255,248,238) → **(235,223,206)**. It is still a light plate, with the choc text 0.49 away.
  - `trim` → `{ { 2, "choc" }, { 4, "cliff", tile = true }, { 2, "caramel" } }`.
  - Lollies: `checker = { "pop", "vanilla" }`, `stickColors = { "vanilla", "pop" }`. Dispenser posts: `vanilla`.
  - Keep `icing` `#FFFFFF` on the lead only: tiers, icing slabs, candle bands.
- **Fix, bible (Max decides, and before the build, not after):**
  - Cap `#FFF6F0` → **`#F3E6D4`**: L 0.930, side 0.855, 0.062 under the hero.
  - It passes rule 4 (cap ≥ wall + 0.05 = 0.915; margin 0.066). B02's and B04's accents stay at least 0.15 away (0.206 and 0.201).
  - Re-run `palette_check` and the rendered cap check.
  - Without this the bottom floor's whole horizon and the middle floor's eye line stay hero-white whatever else changes.

### M3. The falls' feet are never seen (repeats R3:73 and R2:44)

- **What is wrong:**
  - `fall.foot` 14x2x3 (band 8-10) stands behind basin walls 3 tall (band 8-11).
  - From the bottom floor (eye band 11.74), the sightline over the rim falls to band 10.9 at the foam (ring 91-94). The foam is hidden by 0.9 studs.
  - The splash (speed 4-9 up, accel -30) rises at most 9²/60 = 1.35 studs, to band 11.35. Only 0.4 studs of specks clear the rim.
  - In the bottom close shot (eye band 8.5) the line over the rim is band 11.75 at the foam, so foam, pool and splash are all hidden.
  - The middle and top floors' sightlines are far above. So in every test view each fall ends behind a biscuit box.
  - `footBlob` is in the config, but `chocoFall` never builds it.
- **Fix:**
  - `basin = Vector3.new(22, 2, 14)`, so the walls run band 8-10.
  - `surface = 1.5`, so the chocolate sits at band 8-9.5. Then place `BasinDeep` at `low + F.surface - F.deep.Y / 2 + F.deepLift`. The sketch's `low + F.surface / 2 + F.deepLift` would bury it inside the thicker surface.
  - `foot = Vector3.new(14, 4, 4)` (band 8-12), and build the 4x4x4 blob on it (band 12-16).
  - Splash `speed = { 8, 12 }` (it then rises 1.1-2.4 studs).
- **Computed result:** the foam shows 2.2 studs over the rim from the bottom floor and 1.5 from the close view, and the blob shows whole.

### M4. The west half has no empty ground; the even rhythm comes back (R5:125, R2:46)

- **Computed** (the author's own `groups2.py` extents): lower-terrace dressing at:
  - 237.0-256.0 (CupcakeCorner)
  - 259.0-276.0 (LollyGrove)
  - 285.9-299.3 (DoorStep)
  - 309.7-323.7 (CocoaPatch)
  - 322.3-337.7 (basin 1)
  - plus pillar feet at 256 and 306 and spots at 260 and 298.
- The widest empty arc between 237 and 338 is 11 degrees. The stated gaps between Cake Court, Lolly Lawn and Fountain Steps are 2 and 5 degrees (open item 10 admits one of them).
- The east side is the same from 52 to 114: basin 3, GumdropGarden 74.8-94.5, LollyGrove 97.0-114.0.
- From the bottom floor, the W level view (about 219-321) shows dressing every 4-24 degrees across the whole frame.
- The B01/B02 fix spec sets the standard (P6): five places with empty ground between them. This spec does not meet it in the west.
- **Fix:** one lower-terrace group per place.
  - Delete `{ "LollyGrove", 268, 82, 1 }` and `{ "CocoaPatch", 316, 74, 1 }`.
  - With M1, DoorStep moves to 285.
  - Move spot 298 to 310.
  - The result is empty arcs of about 20 degrees (259-279) and 30 degrees (292-322), each holding only a pillar foot and one spot.
  - Optional: delete LollyGrove@106 to open 95-128 on the east side.
  - Re-run `world.py`.

### M5. Hero, flow and wall parts are off the 2-stud grid, though the spec says they are on it

- Spec line 499 says: "Sizes are on the 2-stud grid. The exceptions are details of 1 stud or less."
- It is not so. These are config rows, not kit placeholders:

| Part (spec line) | As written | Change to |
|---|---|---|
| Flames (820) | 4x3x4 + 2x2x2; candles 6/8/6 | 4x4x4 + 2x2x2 with candles 4/6/4, so the tips end at bands 116/118/116. Or see S1. |
| Fountain trays (857) | 3 thick | 2 thick (bands 90-92 and 104-106) |
| Fountain finial (858) | 8x3x8, 4x3x4, 4x3x4 | 8x4x8, 4x4x4, 4x2x4 (top still at band 116) |
| Fountain column | 31 tall | 32 tall |
| Fall lip roll (878) | 12x4x3 | 12x4x4 (rings 92-96) |
| Fall foot and basin (880-881) | 14x2x3; basin 3 tall | M3's sizes |
| Mug overflow (882) | 4x9x0.5 | 4x8x0.5 |
| Alcove ledges (889-893) | tops 1.5 / 18 / 49.5 above the terrace (bands 9.5 / 26 / 57.5); ledge 1 thick, so door ledges float 0.5 above the terrace | `ledge = Vector3.new(10, 2, 3)`, tops 2 / 18 / 50 above the terrace (bands 10 / 26 / 58). Door ledges then sit on the terrace and the others on the choc layers; arches end at bands 20 / 36 / 68 and touch the layer above. |
| Cane crook (870) | offsets 1, 3, 9 | `{ {0,104,4,4}, {2,108,4,4}, {4,112,4,4}, {8,116,8,4}, {12,112,4,4}, {12,108,4,4}, {12,104,4,4} }`: every block joins the next, 16 wide, the apex still touches the ceiling, the hanging end reaches band 104 (33 parts per cane) |
| Lead front drips (816, 1070) | every 5 studs from the left edge | `dripEvery = 4`, centred (S6) |
| Drip lengths (794-797, 815) | 3, 5, 7 among them | 2, 4, 6, 8 only |
| Far silhouette steps (936) | shrink x0.7 (16 → 11.2 → 7.84) | fixed 4-stud steps (16, 12, 8) |

- Kit placeholders are in S13 (Blender meshes replace them later).

### M6. The particle-size change collides with the B01/B02 fix spec

- Spec §15.4 (line 1238) edits `Biome.emitter` at BiomeBuild.luau:390 with an absolute `envelope` key.
- `fix_b01_b02_spec_v001.md` P10 (its line 781) edits the same line with a relative `sizeJitter` key.
- Max ordered biomes 1 and 2 fixed first, so that edit lands first. Every `envelope` in `Config.B03` is then ignored, and B03's particle sizes only ramp: the CP2 particle lesson fails silently. If B03's edit lands instead, it overwrites the fix spec's.
- **Fix:** drop the BiomeBuild row from §15.4. Use `sizeJitter`:
  - drops 0.3, splash 0.3, fountain drops 0.3, sprinkles 0.35, sweets 0.25;
  - embers 0.25 and sparkle 0.3 if they are kept (see S9).

---

## SHOULD FIX

**S1. The lead's first sight is a bar on the floor horizon, and its flames are under 3 degrees.**
- Computed (top floor, S look): T5 shows from band 103.0, so T5 and its icing read as a white-and-blue bar 207x12 px on rows 388-400. The floor edge is row 398. On a phone the bar is 103x6 px.
- The candles are 42-53 x 39-55 px. The flames are 28-35 x 20-22 px, which is 14-17 x 10-11 px on a phone (about 2.6 x 2.0 degrees).
- That is the "box on the floor horizon" read of R3:63, made thinner.
- **Option:**
  - Tier heights 18/16/16/14/12 put T5's icing top at band 96, under the top floor's sightline (band 101-103 over rings 73-93). Then no bar shows.
  - Candles 12/16/12 tall carry first sight, with 4x4x4 + 2x2x2 flames (tips at 114/118/114).
  - T2 moves to band 30-48 (26-44 above the bottom floor, inside the 25-45 window).
  - Re-check the T4/T5 corner clearances and how much of T3 the middle floor still sees.

**S2. Report the lead's top-floor share honestly.**
- The `leadTop` element turns the CP2 target "lead seen 50% from the top floor" into a pass by renaming. About 15 of the lead's 111 studs show.
- Report `lead` + `leadTop` as one share, and keep `leadTop` as an extra line.
- State that the 50% target is waived for a stepped mound on the lowest terrace, and let Max confirm.

**S3. The ceiling attachments are pairs and singles, one per region, not clusters of 3 and 5.**
- The pours sit at 24/150/246 (gaps 126, 96 and 138 degrees). With the crook apexes at 46/128/256/306 they make (24, 46), (128, 150), (246, 256) and (306).
- Make SE and SW triples: add a short pour or a hanging cane within 10-15 degrees of each pair, at least 20 studs from the candles (210, ring 79).
- Keep NE as five pieces (pour A, crook 46 and the three clouds) and crook 306 as one.

**S4. The crook curls contradict the stated rule.**
- §8 says each crook bends away from its nearest landmark. But pillar 256's nearest hero is the lollies (280, 24 degrees away) and pillar 306's is the fountain (330, 24 degrees). Both curl +1, toward them.
- Either set `curl = -1` on 256 and 306, or change the sentence (bending toward the lollies does frame them in the W view).

**S5. Drips cut into the arches and past the corners.**
- `dripClear.alcove = 7` lets a 4-wide drip (±2) start 5 studs from an alcove's middle. That is inside the 12-wide arch (±6), at the arch's own band (the rows from 20, 36 and 68 hang through the arches). Set `alcove = 9`.
- The 5-per-side row puts its end drips at ±10.11 with ±1 jitter. A 4-wide one reaches 13.11 on a 12.64 half-side, 0.47 past the corner. Clamp `along` to ±(half − width/2).

**S6. The lead's details are lopsided.**
- The front drips sit at x = −w/2 + 1 + 5i: flush with each tier's left edge and 2 studs short of its right (T1: −31 to 29).
- The dots sit at −23 to 17 on T2 and −13 to 11 on T4.
- Centre both rows: `x = (k − (n + 1) / 2) * pitch`, with n = floor(w / pitch); pitch 4 for drips and 8 for dots.

**S7. There is saturation off the hero.**
- The six balloon sweets are `pop`, but they are decor, not rewards (nothing picks them up).
- `lemon` and `apricot` (chroma 0.120 and 0.119) sit on the balloons, gumdrops, macaroons, sprinkles and the cupcake drop. That is above the wall's 0.090.
- Fix: sweets in `caramel` with `vanilla` twists; `apricot` → (233,180,140) `#E9B48C` (C 0.082); `lemon` → (234,219,154) `#EADB9A` (C 0.085), or keep lemon on 2-stud parts only.

**S8. The flame colour.**
- (a) `#FFC233` x0.58 is Star Side's glow row. It was measured in the close view under the surface's daytime preset, and `render_check_v001.md` (Limits) says the underground ambience and bloom change how Neon reads. Its render `#FFB900` has L 0.83, about the wafer wall's side face (0.80) under this preset. So the flames stand out only by hue and bloom.
- (b) `#FFB900` is 0.113 from Blossom Valley's rendered glow `#E68F00`, with a 13-degree hue gap. That is exactly the pair `palette_check` rule 10 flags (under 30 degrees and under 0.15). It is also the reason §4 gives for keeping the palette glow violet.
- Take one capture of a candle under the WaferCliffs preset before the build (open item 1). Put the rule-10 pair to Max with the palette pass.

**S9. Two emitters nobody can see.**
- Embers (size 0.4) and Sparkle (0.5) are under 2 px on a phone from every test floor (75-110 studs away).
- The embers also rise into the ceiling within about 3 studs (speed 1.5-3, accel +1, lifetime at most 1.4, starting at band 117).
- Drop both (16 → 14 emitters), or size them 1.2-2.

**S10. One BandTests target cannot be met.**
- The target is "Middle: `cliff2` ≥ 20%". BandTests' eye is at band 64.5 at the pit centre, and its floor-edge sightline at ring 96 is band 57.7.
- So at most 10.3 of the wall's 60 studs show: 17%. Set the target to ≥ 15%.

**S11. Stale anchors and small errors.**
- `WorldConfig` is being edited by two sessions. Now `Config.BuiltBiomes` is at line 974 (the spec says 960), `Config.B02` closes at 1572 and `function Config.square` is at 1574 (the spec says 1558/1560). Anchor by key instead: "after the closing brace of `Config.B02`, before `function Config.square`".
- T3's worst corner clearance is 0.44, not 0.46 (92·cos 15° + 22·sin 15° = 94.56 against 95).
- T4's back corners reach 95.20 on the planes of sides 13 and 15. They rest on the plateau cap's top at band 72, which is harmless, but "the backs stay at least 0.5 in front of the wall's next-side planes" is wrong for T4.
- §0 says 1,630 parts / 1,960 instances; §13 says 1,620 / 1,950.
- The backs step out (88 → 94) while the fronts step in, so T2-T4 overhang the tier below at the back by 2-3 studs. It is unseen from the pit, but say so.

**S12. Follow the framework edits that land first** (`fix_b01_b02_spec_v001.md`).
- The trim's lowest stripe becomes an `Art.band` (closed corners): +42 parts for B03. Add them to §13.
- SharedBuild's next-biome marker lights the last 12 studs of Crystal Falls' band in `Palette[3]`'s glow x0.75. So Wafer Cliffs is announced in violet, a colour it otherwise shows only at the landing's DeckGlow and lamp. x0.75 is not on the Neon chart (x0.65 rendered `#9D0CFF`, x0.8 `#E02EFE`). Put it to Max with S8.
- If the optional "next: <name>" landing sign is taken, `BiomeNameplate` becomes 4 for every biome (§16 says 5).

**S13. Kit placeholders are off the grid** (lower priority, because Blender meshes replace them).
- Gumdrop drops 3 tall.
- BalloonSweet: sweet and twists 3 tall, knot 1.
- Cupcake wrapper 5.
- WaferFence cream 5.
- CocoaMug 9 tall plus a 1-stud rim.
- ChocolateBlock: squares 3.6x1.4x3.6 on a 3.4-tall bar. Use 4x2x4 squares on a 12x2x8 bar, 4 tall in all.
- LollipopTree: swirls 2x2x2.4, and a head at y 9.
- CottonCloud offsets 1 and 3; RockCandy offsets 0.6.
- The group scales 0.6-1.6 move every placed part off the grid. Use scale 1, and add big and small variants as kit rows (the bible already lists "gumdrop, small" and "gumdrop, large").

**S14. Take the bible changes to Max before the build.**
- The spec changes entry 3's first-sight line and its cross-section:
  - a sponge ceiling with three pours instead of "a ceiling of white icing with long drips";
  - standing canes whose crooks touch the ceiling instead of "giant candy canes hanging down";
  - the backdrop reversed (caramel at the top);
  - the plateau at +72 instead of +92;
  - landmarks of 44 instead of 50-60;
  - a top tier 24 wide instead of 12.
- §17 item 4 records these only as an "As built" note after the build. List them as decisions in the CP3a request instead.

**S15. The plates sit at the centre of every E, S and W first-sight frame** (rows 226-284, x 619-739), directly over the dispenser (E) and the lollies (W).
- With M2's colour they no longer out-light the hero.
- Also consider moving `nameSides` off the compass centres (for example 5, 13, 19). Check first what reads the `Facing` attribute: BiomeBuild.luau:111-115 writes "5" and so on for those sides.

**S16. The SE gap is the busiest view from the middle floor.**
- 118-160 holds pillar 128, door 140 (135 after M1), spot 146, middle alcove 150, three balloons and pour B. The ground is nearly empty, but the balloons hang at the middle floor's eye line.
- Move the SE balloon trio into the NE cluster, or drop it (−24 parts).

**S17. Fall 2's source does not read.**
- The source is a chocolate bar 3.4 tall lying 2-10 studs behind the lip. About 2.3 studs of it show above the lip roll from the bottom floor, and about 3.3 from the middle floor.
- Give it a source that stands up, 8-10 tall (a tipped pot or a stacked bar), like fall 3's mug.

**S18. No shot shows the landing.**
- Every player arrives on the deck (band 104, rings 64-84). From its rail they look down on the plateau's 64-deep cap-white top (32 studs below) and the lower terrace (96 below).
- Add one landing shot (from the deck's back rail, looking north and down) to §16.

**S19. T4 reads weakly from the middle floor.**
- T4 (white, band 72-88) is seen against back3 and back4 through the haze (side faces 0.835 and 0.775 against the hero's 0.917). Its stepped edges are weak.
- Put back4 at the foot and back3 above it, or add a caramel far-cake silhouette at 200-220 behind the lead.

**S20. The recesses are flat dark boxes, and `choc` sits on the near-black line.**
- The recesses are flat 8x8 `choc` panels at L 0.417: the "flat dark boxes" of R5:127. The fix spec lightens B01/B02 recesses to L 0.554.
- Use `milkChoc` (L 0.529) for the recess and add a 4x4 `choc` inner panel or a 2x2 `biscuit` knob on the doors.
- Optionally lift `choc` (99,68,52), luminance 0.0700 (the rule asks for above about 0.07), to (104,72,56) `#684838`: luminance 0.079, still 0.137 under the floor in Oklab.

---

## Checked and holding

- **Config against the framework:**
  - The trim stripes sum to 8. The backdrop bands sum to 48 (ceiling 120 − plateau 72).
  - Every colour key exists.
  - The terraces give Cliff1 at band 0-4, Cliff2 at band 8-68 on ring 96, and Cap2 over rings 95-160.
  - The alcove keys match `Biome.alcove` (BiomeBuild.luau:409-424). Every group and kit name used exists.
- **Calls and signatures** in §15 match the real files: `Biome.alcove/onWall/light/emitter/groups/angleGap`, `Art.ringFace/place/pivotBottom/buildKit/model`, `Kit.frame/box/halfSide/sideAngle`. `NEON` comes with the Biome02 skeleton.
- **Module lists:** `Biome03` and `Biome04` are already in `_load.luau:15` and `Dev.MODULES` (Dev.luau:15-17).
- **Top-floor geometry reproduces:** sightlines at band 103.8/100.7/97.4/94.2 at rings 66/96/128/160, and the strip at rows 286-398.
- **Headroom:** everything ends at or under band 120 (flame tip 119, the crook apex touching 120, clouds at most 117.6).
- **Dig cylinder:** the nearest parts are the lead's board and T1 icing at ring 65.
- **Floating pieces:** clouds, balloons, cane stems and crooks, and pours show 0 overlapping pairs in an OBB test with a 0.3 shrink.
- **Audit attributes:**
  - Falls carry Float and Bury.
  - Alcoves, clouds, balloons, pours, far silhouettes, layers and drips carry Float; layers and drips also carry Overlap.
  - Pivots set by `Art.pivotBottom` pass the pivot test.
- **Pink and near-black:** no colour in 330-25 degrees with chroma 0.08 or more. Nothing is below luminance 0.070.
- **Budget:**
  - My recount of the shell gives 414 parts: slab 76, trim 66, plates 3, Cliff1 25, Cap1 76, Cliff2 24, Cap2 72, backdrop 72.
  - Textures come to 197, plus 4 on the fences.
  - The lead is 102 parts; the wall drips are about 218.
  - About 1,620 parts (+42 with S12), about 1,950 instances, 5 lights and 16 emitters, against caps of 10,000 / 12 / 40.
- **Ambience:** the preset's keys match `AmbienceTools.resolve`. The order line and `ambienceInstall` are right.

## Not checked

- No render. The side-face values are a linear model (part colour x ambient), without bloom, haze or the tile.
- I did not run Studio or BandTests, and I did not reproduce the Random(303) drip jitter.
