# Biome 5, Sudsy Springs: critique of build spec v001

Date: 2026-12-02. Adversarial critic, CP3b stage 1. Target: `research/phase3/b05_sudsy_springs_spec_v001.md` (995 lines,
69 KB). No other repo file was changed.

## How I checked

- **Read:** the spec in full; `impl/CP3B_BRIEF.md` (its "v2, Shovel Drop" section first), `IMPL_BRIEF.md`,
  `FIX3_BRIEF.md`; `BIOME_BIBLE.md` "### 5. Sudsy Springs"; `swap_entries_critique_v001.md` section 5 and the
  decisions; the world rubric; the b06 critique for the format.
- **Game code (read only):** `DropController.luau` (fallPose, landPose, buildLanding, the rise), `DropMath.luau`,
  `LevelMath.luau`, `BiomeBands.luau`, `GroundFill.luau`, `GameConfig` (Drop, Levels, GroundFill, debris),
  `Gui/DropHud.luau` (layout) and `Gui/Device.luau` (HudScale), `DiveService.streamDrop`.
- **Framework (it wins over the spec):** `BiomeBuild`, `Kit`, `Art`, `SharedBuild` (notchBack, bottomCap), `Checks`,
  `WorldChecks`, `LihFolkWorld` (auditWorld, budgetReport), `WorldConfig` (Shared, BuiltBiomes), `Biome03` +
  `ConfigB03`, `Biome04`'s `fits()`, `Dev.luau`, `_load.luau`, `BiomeAmbience`, `BiomePalette`.
- **The author's models:** I re-ran `cam.py`, `stops.py`, `colours.py`, `colours2.py` and `budget.py`, and read
  `scene.py`, `scene2.py`, `scene4.py`, `views4.py` and the `v4_*` frames. `cam.py` is a faithful port of the code.
  The camera table, the frontier times, the stop rows, the budget and the colour distances reproduce.
- **My scripts** in `C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4a21aa32-ca9e-4c5c-baa6-4e51e08fd4f9\scratchpad\b05crit\`:
  - `check1.py`: the real DropHud rects per device, the fall and pass-through frames against them, the stop frames on
    a phone, the drain light's reach, the shower heads' fit, a 10-stud animal against the crown;
  - `check2.py`: `WorldChecks.propOverlaps`' own box test (15-axis, balls as cubes) between the hero models;
  - `check3.py`, `check3b.py`: how much of each shade ball shows, and where it faces;
  - `check4.py`: the bands of the level I stop frames.
- **Light model** (finding 4): the b04 critique's. A vertical face gets Ambient; a top face Ambient + Brightness x
  ColorShift_Top; a bottom face Ambient + Brightness x ColorShift_Bottom; linear light, no grade. Calibrated on
  Crystal Falls, it over-predicts walls by about 0.03 Oklab L and floor tops by about 0.06. Its numbers are estimates.

**Counts:** 0 blockers, 6 majors, 8 minors.

---

## Findings

### 1. Major. On phones the luck card covers the right-hand hero; the spec's HUD model is wrong for phones

**Section:** 0 item 4, 1.3, 7.2, 8.2, 12.

**Problem:** the spec models the DropHud as "the top band (rows 0 to 0.12) and the right fifth (x over 0.8)", with
the right edge at "about 218 degrees (16:9) or 225 to 230 (phone)", and says that on a phone "the HUD covers less of
the right side". The code says the opposite. On a phone the luck card is a quarter of the screen's width, and its
edge falls at about 212 degrees, over the Towel Shelf and the tap's west handle.

**Evidence:**
- **The rects** (`DropHud.layout` with `Device.HudScale`; viewport fractions):

  | Device | HUD scale | Title | Luck card |
  |---|---|---|---|
  | desktop 1920 x 1080 | 1.12 | x 0.40-0.60, rows 0.06-0.14 | x 0.87-0.99, rows 0.06-0.18 |
  | laptop 1366 x 768 | 1.12 | x 0.36-0.64, rows 0.08-0.19 | x 0.81-0.99, rows 0.08-0.25 |
  | phone 844 x 390, insets 47 / 47 / 21 | 0.92 | x 0.35-0.65, rows 0.01-0.14 | **x 0.69-0.93, rows 0.02-0.28** |
  | phone 800 x 360, no insets | 0.90 | x 0.35-0.66, rows 0.01-0.16 | x 0.74-0.99, rows 0.02-0.30 |

- **The card's edge as an angle** in the stop strip: about 212 degrees on the phone (211.8 on wall I, 212.1 on wall
  II, 212.7 on wall III), 225 on a 1080p desktop and 220 on a 1366 laptop.
- **Under the phone card** (the spec's own poses, `cam.land_pose`):
  - the Towel Shelf at +43.7 (x 0.71 to 0.74, row 0.24), +32.7 (0.72 to 0.75, 0.17) and +16.8 (0.72 to 0.76, 0.07)
    with a 4-stud animal, and its west end at +16.8 and +1 with a 10-stud animal;
  - the tap's west handle at +98.2, +86.3, +75.3 and +59.5 (x 0.69 to 0.71);
  - the tap's body and spout and the top of wall II's fall sit on the card's edge from +86.3 to +32.7.
- **The third story group** (Soap Dish Ledge, 240.8 to 247.2 degrees) is outside every 16:9 stop frame (they end at
  235 to 246) and under the HUD where a phone frame reaches it. It is never seen.
- The `v4phone_*` frames used the 0.8 / 0.12 rect, so they cannot show this.

**Fix:**
- Re-base 1.3 and 12 on the rects above (`stops.py` with one rect per device), and drop "the HUD covers less of the
  right side".
- Keep every right-hand piece that sits above row 0.28 left of about 210 degrees:
  - move the Towel Shelf into the bare field left of the fall on wall II (about 199 to 205 degrees);
  - move the tap and cascade about 3 degrees east and pull the handles in. The tub's west deck spill then moves in
    too: at 206 the deck pool would overlap it by about half a stud.
- Or ask the GUI chat to fade the luck card while the animal card shows; the card already repeats the luck.
- Spend the Soap Dish Ledge where a frame sees it (the Towel Shelf's old place, which desktops see), or drop it.

### 2. Major. In the fall the lead's top and its mid bath bomb sit under the title, and the gallery lip never shows

**Section:** 0 item 4, 1.2, 1.4, 11.2, 11.3, 13.1, 23 question 2.

**Problem:** the title is centred, so it covers the lead's own column. The band the spec offers as the fall's read
of the lead ("from the dirt up to +88", "the violet bath bomb at +78 ... the accents in it") is behind the title. The
spec's claim that the three lips nest in a pass-through does not hold: the gallery lip is only ever at the frame's
top edge.

**Evidence:**
- **The lead's column:** at camera +94 the lead spans about x 0.39 to 0.61. The title spans x 0.40 to 0.60 (desktop)
  or 0.35 to 0.65 (phone), down to row 0.14.
- **Heights:** at camera +94 the title's bottom row (0.136) meets the lead (ring 124) at +68.3, and the frame's top
  at +87.8. So the lead from +68 to +88 is under the title or in the top-bar row above it.
- **The mid bath bomb** (x 0.54):
  - camera +98 and +94: its centre at row 0.08, under the title on desktop and on the phone;
  - camera +90: row 0.05; camera +86: row 0.02, in the desktop top-bar row; out of the frame by camera +82;
  - on the phone it is under the title at every camera height while it is in the frame.
  - The spec's own `v4_fall_stop17_cam94` shows it inside the grey HUD band.
- **The gallery lip** (ring 143, +85.333), in a pass-through:
  - at 180 degrees it is in the frame only at camera +94 to +96, rows 0.011 to 0.016;
  - at 150 degrees, camera +92 to +96, rows 0.004 to 0.025;
  - never lower, so it stays under the title or in the top bar.
  - The shelf ring is the one lip a fall shows: rows 0.14 to 0.28 from camera +105 to +70.
- **Question 2:** lowering the lead to about +84 would put its new top into the band that is under the title at
  camera +94, so the fall gains nothing from it.

**Fix:**
- Rewrite 1.2, 11.2, 11.3 and 13.1. The fall reads:
  - the heap from the dirt up to about 25 studs under the camera; the low lobes' tops (+54 to +61) are seen from
    above at camera +82 to +61;
  - the tub's violet body and white rim;
  - one level ring (the shelf), and in a pass-through also the deck's pit edge.
- Drop the mid bath bomb as a fall accent; it stays for level II.
- Answer question 2 now: keep the crown at +116.
- If the fall needs a top-down accent, add a small violet fizzing bomb on a low lobe's top (+55 to +60) at along -12
  to -18, left of the shovel and of the title.

### 3. Major. At level I the "strip" is mostly the crust, and a big animal hides the whole crown

**Section:** 0 item 4, 1.3, 12 (level I), 23 question 3.

**Problem:** the level I rows give the strip as "0.12 to 0.33". At the shallowest stop most of that is the client's
crust and the ceiling, and the band's own content is a 5 to 7% slot. The spec says a 10-stud animal "hides the
lead's middle ... and the lead shows either side". That holds for the wide tub and heap. It fails at level I, where
the crown is narrower than the animal.

**Evidence:**
- **The bands** (`check4.py`, 16:9, straight ahead; the world is the ceiling band plus the backdrop band):

  | Stop | Animal | Crust's far edge | Ceiling meets backdrop | Dirt's far edge | World |
  |---|---|---|---|---|---|
  | +110 | 4 | 0.263 | 0.288 | 0.332 | **7%** |
  | +110 | 10 | 0.417 | 0.429 | 0.467 | **5%** |
  | +98.2 | 4 | 0.141 | 0.235 | 0.332 | 19% |
  | +98.2 | 10 | 0.323 | 0.383 | 0.467 | 14% |
  | +86.3 | 4 | over the HUD | 0.180 | 0.332 | 21% |
  | +86.3 | 10 | 0.226 | 0.337 | 0.467 | 24% |

  At +110 the frame is therefore about 90% client brown: crust above, dirt below.
- **The occlusion.** A 10-stud animal (7 wide, its front face 20.5 studs from the camera) covers x 0.43 to 0.57
  from row 0.334 down: about 26 studs either side at the crown's distance.
  - The crown's cut at +98.2 spans x 0.45 to 0.55 (19 to 20 studs along) and rows 0.38 to 0.47. So it is wholly
    behind the animal at +98.2 and +110.
  - At +86.3 only its top row shows.
  - The row "+98.2, animal 10: crown (0.38 to 0.39)" names a piece the player cannot see.

**Fix:**
- Correct the level I rows with the bands above.
- Make question 3 a precondition of Max's review, not an open question. The world session asks the game-code chat
  for a candidate land pose (aim at the animal's top, or lift it about 10 degrees, and hide the crust in the land
  pose). Then it captures 22.5's stops with both poses, so the sample is not judged on 90%-brown frames.
- Say in 12 that at level I a big animal hides the crown; the sides carry those frames (bottle caps, teal head,
  tap, arches).

### 4. Major. Under the preset every light sunlit top blooms, not only the foam's, and 22.7's wall band is out of reach

**Section:** 5.4, 17, 22.7.

**Problem:** the value ladder is model colour only, and the preset is not modelled. Under the light model, the deck
mint tops, the lips, the pale lilac and even the wall-mint tops pass the bloom threshold. The fall looks 37.6 degrees
down, where tops dominate, so there the shelf's calm top blooms like the foam. "Floors stay calm" and "only Neon and
the foam's sunlit tops glow" (17) fail in the fall. The acceptance line in 22.7 for the wall cannot be met.

**Evidence** (model estimates):
- **Vertical faces:**
  - the wall renders L 0.77 (#6EC9A0), so about 0.74 measured with the known bias; 22.7 accepts 0.85 to 0.88,
    which would need an Ambient near white;
  - the foam's sides render 0.88, still 0.12 over the wall, which is good.
- **Tops** (linear luminance; Threshold 1.1):

  | Top | Luminance |
  |---|---|
  | foam and lips | 1.67 |
  | water | 1.52 |
  | deck mint (back3) | 1.38 |
  | pale lilac | 1.27 |
  | wall mint | 1.14 |

- **Undersides.** ColorShift_Bottom (64, 86, 80) lights the lobes' undersides to 0.92, above their sides (0.88). So
  the heap's undersides are lifted, not shaded (see finding 5).
- **Precedent.** Wafer Cliffs' preset comment already says its sunlit tops bloom.

**Fix:**
- Set bloom `Threshold` to about 1.5. In the model that sits between the deck tops (1.38) and the foam and lips
  (1.67). Or keep 1.1 and lower `Brightness` to about 0.55: deck tops 0.97, foam tops 1.18.
- Re-base 22.7 on the model: wall light squares about 0.74 to 0.78 on vertical faces; the foam's sides at least
  0.10 over them; floor tops under the bloom line.
- Confirm with one capture at camera +94 (the shelf ring behind the heap) before the stop captures.

### 5. Major. The foam's shade balls face away from every camera

**Section:** 5.4 (the phone clause), 6.4.

**Problem:** the four foamShade under-balls sit straight under their lobes. That puts them inside the lobes in front
of them, so almost none of the lilac faces a camera. On phones without shadows the heap then has no lilac and little
shading. The spec's answer to rule 5's phone clause ("the lilac under-balls give the heap its shading") does not
hold.

**Evidence** (`check3.py`: points on each ball's surface that lie outside every white ball and the tub, counted when
they face the pit, where every camera is):

| Under-ball | Exposed surface | Facing the pit |
|---|---|---|
| mid lobe, d 30 | 228 sq studs | 0 |
| crown base, d 22 | 81 | 0 |
| mid east, d 22 | 53 | 5 |
| mid west, d 22 | 82 | 4 |

- The low spill ball (0, 44, -1, d 34) reaches +61 at ring 111. It stands in front of the mid lobe's crescent
  (+43 to +47) for every camera.
- With finding 4's ColorShift_Bottom, the undersides also render lighter than the sides.

**Fix:**
- Put the shade where the cameras look. Use small foamShade crease balls on the pit side, where two lobes meet. For
  example, (0, 58, 6, d 14) between the spill and the widest lobe shows 89 sq studs toward the pit (`check3b.py`).
- Add one crease ball east and one west at about +50, and one under the crown's front at about +86.
- Drop the four hidden under-balls, and re-run an exposure check from the stop cameras.

### 6. Major. The drain's warm light, the biome's only warm note, lights nothing the cameras see

**Section:** 3.1, 7.3, 16, 24.

**Problem:** the spec says the warm light "lights the plug's underside and the soap steps beside it". With range 18
it reaches neither. It sits under the dirt in every stop, and the steam cannot take its colour. So the bible's "glow
deep in the Great Plug's drain" that hints at the lava is invisible in every v2 view.

**Evidence:**
- **Distances:** the light is 2 studs under the grate at 136 / r84. The plug's axis is 38.1 studs away (about 26 to
  its nearest surface), and wall III is 44 studs away.
- **The dirt:** every stop's dirt (+0.97 or higher) covers the drain and the light's whole 18-stud circle.
- **The steam:** the plume is particles, and `Biome.emitter` sets LightInfluence 0.
- So only a pass-through, once biome 6 exists, could show the lit deck.
- **The other lights:** the heap light sits inside the mid lobe, so the lobes' visible faces turn away from it.

**Fix:**
- Give the plume's two emitters a warm-to-white ColorSequence, for example (255, 214, 180) at birth fading to white.
  The plume is the one drain element every level III stop sees.
- Move the drain out to about 134 / r106. Its steam keeps its column in the frame (2 degrees further from the soap
  fall), the side-135 soap bars sit about 5 studs behind its rim, and the puddle at 146 / r118 stays about 5 clear.
  Then give the light range 30 at +2, so it lights the soap steps behind the steam (22 studs away) above the dirt.
- Re-check the chain's length (the plug is then about 40 studs away) and the PoolCorner at 120 / r100 (its pool is
  about 5 clear; check its stools and towel).

### 7. Minor. The arcade collides with the pipes, the gallery basin and the towel rail

**Section:** 8.3, 9.4, 7.2, 4 (the towel rail at 132).

**Problem:** there is one arch at the middle of every side, and three other pieces sit on those same spots.

**Evidence:**
- **The pipes.** They go "up the backdrop" at 120 and 240, which are sides' middles. With their centre 1.5 off the
  face, their front is 3.0 proud.
  - They run through the arch's opening (2.6 proud), far dome (2.3), sky (2.0) and moulding (1.5): a white strip
    half buried up the middle of two arches.
  - The gallery joint ball sits inside the opening box.
  - `propOverlaps` flags each Pipe x Arch pair: 2.6 studs deep against its 0.3 tolerance.
- **The gallery basin** (ring 151, d 14) reaches ring 158. The 210 arch's opening face is at 157.4, so the basin is
  0.6 inside it: BigTap x Arch210 is flagged.
- **The towel rail** "on the backdrop at 132" lies on the 135 arch, whose piers span about 129.5 to 140.5 degrees.
  The spec gives it no size, ring or height, yet it is a named focal point (`stops.py` "towel", 156 / +106).

**Fix:**
- Run each pipe's backdrop leg between arches: at along -18 on side 120 and +18 on side 240, with a jog along the
  gallery. That leaves 1 stud to the piers and 1.6 to the corner.
- Put the basin at ring 150, or make it d 12.
- Give the towel rail rows. On the 135 arch, keep it in front of the piers (back face at ring 157 or nearer), with
  its holders on the piers' faces.

### 8. Minor. The teal shower head and the big foam-puff balls cannot meet the +111 rule

**Section:** 10, 3.2 rule 3.

**Problem:** between +111 and the ceiling (+120) there are 9 studs. Two pieces need more.

**Evidence:**
- **The teal head:** a disc d 24, 3 thick, turned 15 degrees needs 24 sin 15 + 3 cos 15 = 9.11 studs, before "a
  vertical run from the slab, an elbow ball d 2.5, a short run". The white heads (d 14, 6.5 studs) fit.
- **The puffs:** a puff ball d 12 sunk 1 stud into the slab bottoms at +109.

**Fix:**
- Make the teal head d 16 at 15 degrees (7.0 studs) or d 18 at 10 degrees (6.1). It stays the biggest head, and
  about 2.5 studs remain for the pipe.
- Use puff balls of d 8 to 10 only.

### 9. Minor. Three places where faces share a plane

**Section:** 7.2, 8.3, 2.2 and 22.2.

**Evidence:**
- **The falls' tops.** Caps 2 and 3 overhang their cliffs by 1 stud. Their lips span rings 127 to 129 (up to
  +42.667) and 143 to 145 (up to +85.333).
  - A fall slab with its back on the cliff face that runs up to the lip's top overlaps the lip by 1 stud.
  - Over 1 x 12 studs its top face lies in the lip's top plane, so it flickers where the water meets the white lip.
  - The level III fall sees this at x about 0.7 from camera +94 to +70, and pass-throughs see it too.
- **The arch heads.** The far dome (d 14) and the two small domes (d 7, along plus or minus 7.5) are all 2.3 proud.
  - Above +101 they overlap in a lens about 3 x 2.5 studs on each side.
  - That makes 48 flickering lenses across the 24 arches, about 15 px across at 1080p from the level I and II stops.
- **Ring 64.** Once biome 6 is built, terrace 1's cap face at ring 64 (band -3.6 to 0) shares a plane with biome
  6's trim.
  - The client crust hides it in every drop.
  - But 22.2's "none once biome 6 exists" is not true in Studio.

**Fix:**
- End each fall 0.2 under the lip's top, or start its back on the cap's front face (ring 127 or 143) and let a
  separate pour piece cross the lip 0.2 proud.
- Set the small domes at 2.2 proud, behind the far dome.
- Note the ring-64 face in 22.2 and in question 10 for Ember Core's v002; the thin-cap option (question 1) removes
  it.

### 10. Minor. The audit will flag the tap model as buried, and 22.1's pass line is wrong

**Section:** 7.1, 7.2, 21.1, 22.1.

**Problem:** auditWorld's buried test casts a ray down at the centre of each unit's box, onto the area's own floors.
It flags the unit when more than 35% of its height is below the floor it hits.

**Evidence:**
- **BigTap** runs from the deck pool's domes (bottom -5) to the handle balls (+116). Its box centre is about ring
  132, over the shelf, so (42.667 + 5) / 121 = 39% reads as buried.
- **BottleHuddle** runs from the puddle (rings 110 to 126) to the bottles (to ring 143). Its centre falls near ring
  127, the shelf's front. If the ray lands on the shelf, it reads 42%.
- **Precedent.** Biome02, Biome03 and Biome04 set `LF_AllowBury` on every model that spans terraces (Biome02 lines
  335 and 463; Biome03 455 and 798; Biome04 877 and 962).
- **Pivots.** The audit also flags a pivot more than a quarter of the footprint from the box's centre. Biome03 sets
  every pivot with `Art.pivotBottom`.
- **The pass line.** WorldChecks passes a biome only with audit "0" in every kind, not "0 floating" as 22.1 says.

**Fix:** set `LF_AllowBury` on BigTap and BottleHuddle, put `Art.pivotBottom` on every unit, and write "audit 0" in
22.1.

### 11. Minor. The loader lists and one config key are missing

**Section:** 20 ("Outside my files"), 3.3, 21.5.

**Evidence:**
- **The loaders.** `Dev.MODULES` (Dev.luau lines 17 to 19) and `_load.luau` list only ConfigB01 to 04 and Biome01
  to 04.
  - `Dev.load` fetches only that list, so ConfigB05 never reaches WorldGen.
  - WorldConfig's `Config.B05 = require(script.Parent.ConfigB05)` would then fail for every Dev action, the hub and
    the checks included.
- **wallMargin.** Biome04's `fits()` asserts with `B.wallMargin` (ConfigB04: 0.5). Section 20 does not list it.

**Fix:**
- Add "ConfigB05" and "Biome05" to both lists, as exact old and new text in the stage 2 snippets.
- Add `wallMargin = 0.5` to ConfigB05. The soap courses still pass (16 <= 16.85 - 0.5).

### 12. Minor. The cut check cannot reach its target, and it misses what it should catch

**Section:** 3.2, 21.4, 22.3.

**Problem:** rule 1 calls a cut ball a dome, then rule 2 bans anything under 6 studs across. The check measures
world-axis bounds, so it flags small balls and passes thin slabs that stand at an angle.

**Evidence:**
- **Flagged by its own logic:**
  - the 14 chain balls (d 2.4, on the deck up to +2.8, inside level III's range);
  - the 7 drain holes (d 3);
  - the 6 heap bubbles (d 3 to 5);
  - the 2 soap bubbles (d 5 on the puddle);
  - the plug's handle (d 4 bar and posts, +23 to +27);
  - the soap dish's bar ends (d 4, +44.7 to +48.7).
  - So the target "empty except the stream" fails.
- **Missed:**
  - a 3-thick slab at 146 degrees has world extents of about 9.1 x 7.5, so the soap fall counts as "not thin";
  - "wall-mounted" counts ring 128 even above +42.667, where wall III ends. At level II stops (+43.7 to +46.7) the
    soap fall's top stands free, 17 studs in front of wall II.
  - The stream's 3-wide core strip needs CutOK too.

**Fix:**
- Apply rule 2 to non-balls only.
- In the check, skip `Shape == Ball`, and take an upright part's own smaller horizontal size, not its world bounds.
- Count a part as wall-mounted only where a cliff exists at that height: wall III to +38.667, wall II to +81.333,
  the backdrop above +85.333.
- Tag the stream's core CutOK, and list the soap fall's top as accepted (it reads as a pour into the ground).

### 13. Minor. The borrowed lilac lives on in the game's own biome 5 debris

**Section:** 5.2, 23 question 4, 24.

**Problem:** the spec removes `#D0AAFC` from the biome, but the game's debris for biome 5 still uses it.

**Evidence:**
- `GameConfig.Drop.debris.byBiome[5]` soap colours are { 244, 250, 247 } and { 208, 170, 252 } (GameConfig.luau
  line 498). The second is `#D0AAFC`, 0.017 from Crystal Falls' accent.
- Biome 5's crust burst (18 pieces), its fall trail and the stop's bursts throw half their soap pieces in that
  colour, in every biome 5 fall.

**Fix:** add it to question 4 and to section 24 for the game-code chat: soap in cap white and pale lilac (229, 214,
249) or foamShade (210, 204, 232).

### 14. Minor. Sizes off the spec's own 2-stud grid, and three slips

**Section:** 3.3, 6 to 8, 14 (sizes); 8.1, 8.2 (slips).

**Evidence:**
- **Off the grid.** 3.3 asks for even sizes (details of a stud or less excepted). These are odd:
  - the tub's rim, 5 tall;
  - the arch's opening, 25 wide, and its piers, 3 wide;
  - the soap fall, 9 x 3;
  - the pools' rims, 3 tall;
  - the mid bath bomb, d 9;
  - the small far domes and the cascade's foam, d 7;
  - the stool's leg, 5 tall; the RolledTowel, 7 long; the drips, d 7 and 9.
- **The Towel Shelf's clearance** is 0.8 from the wall II fall, not 1.8: the fall's right edge is at along +3.49 on
  side 210, and the ledge starts at +4.3.
- **The suds.** The top soap course (+28 to +38) ends 0.67 under cap 2's overhang (+38.667), and the lower course
  ends 2 under the upper one. So "two suds balls (d 6) on each top bar" have no room.
- **The pass-through speed** is 150 studs a second (120 studs in 0.8 s), so 2.5 a frame, not 2.7. The conclusion
  stands.

**Fix:**
- Round to 2s: rim 4 or 6; opening 24 with piers 4 wide at along plus or minus 14 (they still hide the moulding's
  lower ends); fall 8 x 2 or 10 x 2; rims 2 or 4; bomb d 8 or 10; domes and foam d 6 or 8.
- Set the suds in front of the bars' tops, or drop them.
- Correct the three numbers.

---

## What is good and must be kept

- **The camera work.**
  - `cam.py` ports fallPose, landPose and the timeline line for line. I re-derived the 37.6-degree look at full
    offset (+94), the frontier times (1.2 to 2.98 s, full offset after 0.65 to 0.84 s at levels II and III), the
    stop rows (dirt's edge at 0.332 and 0.467) and the stop ranges (denMargin 1, intoStuds 10).
  - "The crown can never be in a fall frame" is right.
  - The rise uses the same south-facing pose. So the quiet arc really is unseen: at the crust the climb looks 84
    degrees down into the dirt.
- **Terraces on the level lines, the deck at +0.4.** Biome.shell hangs each cap under its floor, and the bottom cap's
  top is band 0. With floor 0 the two planes would coincide. The fix costs nothing visible.
- **The cut rule's core.**
  - Dressing never answers queries (Kit.box sets CanQuery only with collide or query), and GroundFill skips parts
    under 6 across or see-through. So the dirt runs through the lead to the shell.
  - The heap is one connected mass at every stop height. I checked the cuts at +43.7, +75.3, +86.3, +98.2 and +110.
- **The three-section lead,** with a focal point at each level's height, and the tub's rim raised to +38 so it shows
  at every level III stop.
- **The lilac fix.** `#D0AAFC` is 0.017 from `#C9A6FF` (I re-ran it); foamShade is 0.114 from it.
- **The framework keys are real and used right:** terraces, `capTop` / `capLip` / `capTopTile`, `ledgeShade`,
  `landingColors` (keys and colour names), the trim summing to 8, the backdrop list meeting its assertion (104 / 3),
  `nameSides`, `lead.angle`, and `nextMarker`'s `orePart`.
- **The budget adds up.**
  - 1,678 parts; my recount of the shell (slab 76, trim 117, terraces 225 / 240 / 240, backdrop 24) matches
    `Art.band` and `Art.ringFace`.
  - 7 lights with no shadows, 27 emitters, no see-through parts, no scripts.
- **The hero clearances.** Under `propOverlaps`' own box test (balls as cubes), the plug, the tub, the puddle and the
  soap fall do not overlap (`check2.py`).
- **The palette.** No pink and no near-black part colour; one accent family; teal in the wall's hue.
- **The streaming math** (206 / 211 studs) and the Atomic heroes.
- **The bible's "Not this" holds.** There is no toilet shape and no duck; the chain lies on the deck, not from the
  ceiling; nothing floats loose.
- **The right open questions,** above all the thin cap (question 1) and the camera (question 3).

## Verdict

**Revise to v002, then build. No blockers.** The geometry, the cut rule, the framework fit and the budget are sound,
and I verified them against the code.

The weak part is what the player actually sees. That is six majors:
1. re-base the HUD on DropHud's real rects, and move the right hero clear of the phone's luck card;
2. correct the fall claims (the title covers the lead's top; one lip, not three) and settle question 2 for +116;
3. state level I honestly, and make the land-pose change a precondition of Max's review;
4. fix the bloom threshold, and re-base 22.7 on the light model;
5. move the foam's shade to the pit-side creases;
6. bring the warm note into view (warm steam, the drain at about 134 / r106, a longer range).

As written, the stop frames would score W1 low (90% brown at +110, and the right hero under the card on phones). The
fall would lose its "white foam over calm floors" read (W4), and the only warm note would never show (W4). The
minors are edits for v002. Three of them save a failed check in the first build: the arcade collisions (7), the
buried tap model (10), and the loader lists (11).
