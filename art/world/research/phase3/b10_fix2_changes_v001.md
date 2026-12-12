# Biome 10, Void Isles: fix round 2 (2026-12-11)

- **Input:** the "Fix round 1" section of `b10_sample_council_v001.md` (median 6.7: AD 6.67, PA 6.67, Skeptic 5.83),
  the frames in `screens/drop_b10_v002/hud/` (sheet `DROP_b10_sheet_hud_v002.jpg`), and the world session's fix list
  for round 2.
- **Soils:** Max's final picks, unchanged: the lavender floor and the dark moon-rock crust.
- **Files changed:** `gen/ConfigB10.luau`, `gen/Biome10.luau`, `gen/BiomeAmbience.luau` (the VoidIsles preset only, its
  grade).
- **Backups:** `versions/ConfigB10_pre_b10f2_2026-12-11.luau`, `versions/Biome10_pre_b10f2_2026-12-11.luau`,
  `versions/BiomeAmbience_pre_b10f2_2026-12-11.luau` (the world's `versions/` folder, `art/world/versions/`).
- **Status:** reviewed, not run. No Luau compiler on this PC, so the first `Dev.run("biome", 10)` is the compile check.
  No Studio, no saves, no commits.

## How the screen numbers were made

The same ray caster as round 1. It copies `DropShots.stopPose` (tilt 15, side 5, 16:9, vertical FOV 70), casts 240 x
135 rays per stop and keeps the first hit. It now also knows the Moon Lighthouse, the narrower Summit, the bigger moon
lantern, the level II lantern and the moved landings. A screen box is the smallest box round all rays that hit the piece
first. The stand-in is the council's: x 0.445 to 0.565, rows 0.37 to 0.63. Pixel sizes are for a 1920 x 1080 frame. The
scripts (`fix2.py`, `fix2final.py`, `fix2check.py`) are in the session scratchpad, not in the repo.

## 1. Level I's landmark: the Moon Lighthouse (fix 1)

### What it is

A lighthouse, a shape a kid names at a glance. It is a white moonstone tower with three beacon-red bands, a gallery, a
lamp room with a big warm gold pane, a stepped red roof and a white tip. It floats on its own small isle, like the
biome's other isles. It is the closest thing here to biome 8's white rocket: one tall, named, pale form.

I picked a tower over the other options. A spire rising from the Summit would merge with it, and the Summit's mass is
what the seats called "a stripey blob". A light pillar is a thin FaceCamera stripe with no outline to name. The
lighthouse stands apart from the Summit on open sky, and it brings a warm accent in the same piece.

- **Place:** `Kit.frame(cfg, 151.5, 72, band bottom)`, the tower's axis on the frame's origin. That is the left third,
  close to the pit. Its nearest corner is 66.05 from the axis (pitClear 64.5).
- **Model:** `MoonLighthouse` in Heroes, Afloat, atomic streaming. It has its own builder, `lighthouse()` in Biome10.
- **Light and glint:** LighthouseLight (lightWarm, range 24, brightness 1.2) at the pane's middle, +110.85, ring 72. A
  warm glint (`glintWarm`) sits in front of the pane at ring 67.9.

| Piece | Heights | Size (studs) | Colour |
|---|---|---|---|
| Isle, 4 stepped tiers | +73.5 to +84.5 | 20 x 18 down to 7 x 6, centre 3 studs outward | rim, stoneDark, cliff, second |
| Tower, 6 stepped rounds ("three" outline, studded) | +84.5 to +107 | 10, 10, 9, 9, 8, 8 across | stone and beacon, alternating |
| Gallery | +107 to +108 | 12 | stoneShade |
| Lamp room (the lantern helper) | +108 to +114.3 | plate 9.5, pane 7 x 4.5, cap 8.5 | warmNeon pane, stoneShade frame |
| Roof, 3 stepped rounds | +114.3 to +117.5 | 8, 5.5, 3 | beacon |
| Tip | +117.5 to +118.0 | 1 | paleNeon |

The tip ends at +118, the ceiling's margin (asserted). The tower bands from +90 up are 3.5 studs tall, so each stop sees
at least one red and one white band.

### Screen maths at +100 and +93

| Stop | Piece | x | Rows | Size (px) |
|---|---|---|---|---|
| +100 | Lighthouse | 0.077 to 0.185 | 0.322 to 0.522 | 207 x 216 |
| +100 | its lamp room | 0.106 to 0.165 | 0.367 to 0.419 | 113 x 56 |
| +100 | Summit | 0.206 to 0.381 | 0.359 to 0.485 | 336 x 136 |
| +100 | moon lantern (pane) | 0.277 to 0.319 (0.281 to 0.310) | 0.441 to 0.507 (0.456 to 0.493) | 81 x 71 (56 x 40) |
| +100 | level I slabs | 0.352 to 0.444 | 0.426 to 0.515 | |
| +93 | Lighthouse | 0.077 to 0.185 | 0.241 to 0.522 | 207 x 303 |
| +93 | its lamp room | 0.106 to 0.165 | 0.278 to 0.337 | 113 x 64 |
| +93 | Summit | 0.206 to 0.381 | 0.285 to 0.433 | 336 x 160 |
| +93 | moon lantern (pane) | 0.277 to 0.319 (0.281 to 0.310) | 0.374 to 0.441 (0.389 to 0.426) | 81 x 72 (56 x 40) |
| +93 | level I slabs | 0.335 to 0.456 | 0.374 to 0.515 | |

- **Against the ask** (rows 0.29 to 0.55, x 0.08 to 0.38): the lighthouse stands at x 0.08 to 0.19, from the dirt line
  (row 0.522) up. The Summit and the moon lantern carry on to x 0.38, so the whole left third is level I's. The top row
  is set by the ceiling's margin. At +100 nothing at ring 72 can reach higher than row 0.322, because +118 is the limit.
  At +93 the lighthouse reaches row 0.241.
- **Clear of the box:** its right edge is 0.185, 0.26 left of the stand-in's edge (0.445).
- **Backdrop:** every ray round its outline at +100 and +93 hits the ceiling's underside (0.235 from below) or sky band 1
  (0.141), plus the dirt line under it. No other model touches its outline.

| Outline part | Value | Over the ceiling band (0.235) | Over sky band 1 (0.141) |
|---|---|---|---|
| Tower, white (stone, vertical) | 0.747 | 0.51 | 0.61 |
| Tower, red (beacon, vertical) | 0.515 | 0.28 | 0.37 |
| Roof underside (beacon, from below) | 0.545 | 0.31 | 0.40 |
| Gallery and lamp frame (stoneShade) | 0.623 | 0.39 | 0.48 |
| Lamp pane, tip | Neon | glows | glows |

Every outline step is 0.27 or more. The ask was 0.2. The beacon renders (171, 62, 55), hue 27: a clear red, not a violet.

### Lower stops

- +86.3: rows 0.159 to 0.522, the same x.
- +75.3: the whole lighthouse stands at x 0.035 to 0.210, from the floor line (its isle crosses +75.3) up to row 0.033.
  The lamp room is at rows 0.056 to 0.130, so it sits mostly in the top HUD band there.
- +60 and +43.7: the isle and the lower tower show at the top left (rows 0.004 to 0.374, and 0.004 to 0.204).

### Clearances (oriented boxes, from `fix2check.py`)

| Other piece | Gap (studs) |
|---|---|
| Summit, tier 1 | 5.95 |
| I/II landing | 10.38 |
| Slab 270 | 10.91 |
| Moon lantern | 12.39 |
| Slab 330 | 14.24 |
| Rubble (nearest) | 56.02 |

WorldChecks.propOverlaps tests parts, not model boxes, so these gaps are what the gate sees. `B10.clearances` (a dev
report, not a gate) compares whole model boxes. It may list MoonLighthouse against TumbledownSteps, because the lead's
box is large. That is expected.

## 2. The Summit narrowed

It is 32 wide, was 50. The centre moved to along -12 (was -21). Its east end is kept at along 4, so the slab gaps hold
(slab 420: 4.33, slab 450: 2.00, no slab corner inside a tier). Its west end now stops at x 0.206 at +100, which leaves
open sky round the lighthouse.

| Tier | Before (w x d, colour) | After (w x d, colour) | Heights |
|---|---|---|---|
| 1 | 50 x 24, stone | 32 x 24, stone | +113.5 to +116.5 |
| 2 | 48 x 23, stoneShade | 30 x 23, stoneShade | +111 to +113.5 |
| 3 | 46 x 22, rim | 28 x 22, stoneDark | +109 to +111 |
| 4 | 42 x 20, stoneDark | 24 x 13, stoneDark | +107.5 to +109 |
| 5 | 36 x 17, cliff | 18 x 11, cliff | +106 to +107.5 |
| 6 | 28 x 13, second | 12 x 9, cliff | +104.5 to +106 |
| 7 | 16 x 8, second | 8 x 6, second | +103 to +104.5 |

The top three tiers form a lip. The belly under it is set back to 13 deep or less. There are fewer colour bands: five
colours, with tiers 3 and 4 and tiers 5 and 6 sharing one each. Round 1 had six colours in seven tiers. That answers "a stripey blob". At +100 it fills x
0.206 to 0.381 and rows 0.359 to 0.485 (round 1: x 0.077 to 0.38, rows 0.34 to 0.51).

## 3. The moon lantern: big and warm (fix 2)

| | Round 1 | Round 2 |
|---|---|---|
| Place | along -38, in 10 (ring 86.8), from tier 5 | along -12, in 20 (ring 68.0), from tier 3 |
| Pane | 3.2 x 2.4, paleNeon (white) | 5.6 x 4.6, warmNeon (gold): 3.4 times the face |
| Plate, cap, post, finial | 4, 2.4, 0.6, 1.2 | 7, 5, 0.7, 1.5 |
| Heights | +101 to the cap's top +105.4 | +101 to the cap's top +107.9, chain to +109.6 |
| SummitLight | lightMoon, range 18, brightness 0.6 | lightWarm, range 20, brightness 1.0 |
| Glint | `glint` (pale) | `glintWarm` |

It hangs under the Summit's lip, in front of the set-back belly. It stays a stud in front of tiers 4 and 5 at their
heights (asserted). The stop camera sees it at x 0.28 to 0.32, rows 0.44 to 0.51 at +100 and 0.37 to 0.44 at +93. That
is clear of the box. Its bulb is at ring 69.05, its plate corners 65.06 from the axis, and its glint at ring 65.71.

With the lighthouse's lamp room (pane 7 x 4.5), level I now has two big warm panes in the left third.

## 4. Level II's warm accent

`warmLanternII` is the same lantern as level III's, hung under the I/II landing. It sits at along 2, in 17 (ring 71.0),
from +76 to the chain's end at +84.33. That is inside the no-stop window between +75.3 and +86.3, so its thin parts are
outside the cut rule. Its chain ends inside the landing's stone tier and passes beside the lower tiers. Its cap (+80.6)
ends under the landing (+81.33). It touches no slab or prism (the nearest prism top is 25.8 studs off).

- LanternLightII: lightWarm, range 20, brightness 0.9, at the pane's middle (+78.3). A warm glint is in front.
- On screen: x 0.365 to 0.385. Rows 0.478 to 0.507 at +75.3, 0.337 to 0.374 at +60, 0.196 to 0.241 at +43.7.

## 5. Hue: breaking the single violet (fix 3)

**Warm accents, new:**

- the lighthouse's red bands and roof (beacon, hue 27);
- its gold lamp;
- the gold moon lantern (was white);
- the level II lantern.

Level III's lantern and the rind's two holes stay warm.

**Cool accents, new:** `coolNeon` (120, 224, 255), cyan. Every third star of each sky side is cyan (28 of 98). So is
every third ceiling star cube (11 of 34) and every third star tile (7 of 22). The sky's random draws are unchanged, so
the stars keep round 1's places.

**The VoidIsles preset (BiomeAmbience):**

| Setting | Before | After |
|---|---|---|
| grade.Saturation | 0.2 | 0.12 |
| grade.TintColor | (240, 232, 255) | (246, 240, 255) |

Ambient, OutdoorAmbient, the ColorShifts, Brightness, the atmosphere and the bloom are unchanged, so the mood and the
value model hold. The grade simply pushes every colour less toward violet. The tint lifts red by 2.5% and green by 3.4%,
so whites and the lavender floor lose some of their violet cast against the navy sky. Saturation, lower by 0.08, lets
each colour keep more of its own hue. This is a modest change, as asked. The accents above do most of the work. The
values in this note leave the grade out, as in rounds 1 and v002. The backup is
`versions/BiomeAmbience_pre_b10f2_2026-12-11.luau`.

## 6. Landings clear of the box (fix 4)

| | Round 1 | Round 2 |
|---|---|---|
| Centre | along 0, in 0 | along -3, in 0 (both landings) |
| Tiers | 40, 30, 18 square | 36, 30, 20 square |
| Level III tufts | (-10, -12), (12, -10) | (-10, -12), (10, -9) |
| Level II tuft | (10, 12) | (5, 12) |
| Spots | (0, 14), (-12, -7) | unchanged |
| Screen x at +75.3 and +32.7 | 0.260 to 0.447 | 0.260 to 0.423 |

Each landing now ends 0.022 left of the stand-in's edge (0.445). Level II's flight (slabs, prisms, pillar B) does not
move at all. The spiral's axis stays inside every tier (asserted), so pillar B's hosts, the pool and the newel's cap
keep their seats. The newel's cap is inside landing III's lowest tier (asserted).

## 7. Rubble

The piece at (160, 74, +77) is gone. The lighthouse's isle crosses +75.3 in that place. Seven pieces remain.

## 8. Asserts added or changed (Biome10)

- `lantern()` takes an optional `frameKey` (lanternFrame without one).
- `hangWarm()` is a new helper for the two landing lanterns. It asserts:
  - the chain meets the landing's stone tier and ends inside it;
  - the chain passes beside the lower tiers;
  - the cap ends under the landing;
  - the lantern sits in its level's no-stop window;
  - it meets no tread or slab.
  It measures from the landing's centre.
- `landing()` centres on `(along, in)`. It asserts:
  - the pit test, now with the inn offset;
  - the axis inside every tier;
  - the pool inside the top tier.
  After landing III, the newel's cap is asserted under its lowest tier.
- `lighthouse()` is new. It asserts:
  - the tower's foot sits on the isle's top tier;
  - each round stands on the one under it;
  - the top is +118 or lower;
  - every part over a stop range is 6 or more across;
  - every corner is pitClear or more from the axis.
  `lamp()` checks its bulb against bulbClear, and `tiers()` checks the isle.
- `ceiling()` keeps star cubes `starClear` (9) plus their half away from the lighthouse's axis. In the Python copy, 0 of
  200 seeds fail, with at most 130 of 400 tries. The real draw uses Roblox's Random, so the first build is the proof; the
  assert names it if the cubes do not fit.
- `sky()` and `ceiling()` pick cyan for every third star, cube and tile.
- The lights loop takes `at = "warmII"`.

## 9. Expected counts

- **Lights: 9 of 12.** Round 1's 7, plus LighthouseLight and LanternLightII. SummitLight changes colour, not count.
- **Emitters: 24 of 30.** Round 1's 22, plus the lighthouse's glint and lantern II's glint. MoonGlint changes spec, not
  count.
- **Spots: 9.** Unchanged.
- **Parts: about 1,247**, which is 1,185 + 62 (the cap is about 1,450).

| Change | Parts |
|---|---|
| Moon Lighthouse: isle 11, tower 18, gallery 3, lamp room 8, roof 8, tip 2, glint host 1, bulb 1 | +52 |
| Level II lantern: 10, glint host 1, bulb 1 | +12 |
| Summit outlines (24 boxes to 22) | -2 |
| Landings (the 20 tier takes the four-box outline: 11 to 12 each) | +2 |
| Rubble piece removed | -2 |
| Moon lantern, stars, cubes, tiles | 0 |

- **Models:** Heroes +1 (MoonLighthouse), Props -1 (one rubble piece).

## 10. Not done, or out of scope

- **WorldConfig's B10 banner (lines 1203 to 1216) is stale.** It still describes the Summit with "the moon lantern under
  its belly" and lists three heroes. It does not name the lighthouse or the level II lantern. WorldConfig is out of
  scope for me, so I did not touch it. A suggested change for the world session: after "(level I; fix round 1, ...)",
  add "fix round 2 (research/phase3/b10_fix2_changes_v001.md): the Summit 32 wide with a big warm moon lantern under its
  lip, a warm lantern under the I/II landing, the landings moved clear of the stand-in, every third star cyan", and add
  "the Moon Lighthouse at 151.5 (level I's landmark)" to the heroes.
- **The level I slabs at +93** still reach x 0.456 (rows 0.374 to 0.515), 0.011 into the stand-in's left edge. Round 2
  does not change them.
- **Unused keys, kept:** the pale `glint` particle spec and the `lightMoon` colour (both marked in ConfigB10).
- **Not tuned in Studio:** coolNeon's rendered colour and the new grade need a look in the first capture.
