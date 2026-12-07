# Biome 5, Sudsy Springs: build spec v002

Date: 2026-12-05. CP3b, stage 2 (`research/phase3/impl/CP3B_BRIEF.md`, its top section "v2, Shovel Drop" first).
Status: the build spec. It revises v001 after the adversarial critique
(`research/phase3/b05_sudsy_springs_spec_critique_v001.md`: 0 blockers, 6 majors, 8 minors) and the world session's
answers (section 26). `gen/Biome05.luau` and `gen/ConfigB05.luau` are written to it and compile in Studio; nothing is
built or run. Section 25 answers every finding; section 27 lists what changed since v001 and why.

- **Scope:** biome 5 only, the sample Max reviews before biomes 6 to 10. Bible entry `BIOME_BIBLE.md` section 2,
  "### 5. Sudsy Springs" (v003), the drafter's notes (`scratchpad/swap/notes_b05.md`) and the critique decisions
  (`research/phase3/swap_entries_critique_v001.md`, section 5 and "Decisions and fixes"). Folder `B05_SudsySprings`,
  key `SudsySprings`, seed 505, soft tile.
- **Band:** top y -528, ceiling y -536, bottom y -656 (DigVolume -528 to -656). Heights below are **band studs** above
  the band's bottom: world y = -656 + band. A game depth (studs below the resting floor, y -8) is depth = 648 - band.
- **Conventions:** angles 0 = north, clockwise (90 E, 180 S, 270 W). A ring is studs from the pit's axis. In a
  `Kit.frame`, +X runs clockwise along the ring and +Z points at the pit. "Along" is studs clockwise. In a stop or
  fall frame (both look south), left is east (lower angles) and right is west.
- **Neighbours:** above, biome 4 Glow Circuit (built: dark navy blocks on a grid, cyan edge glow, amber windows);
  below, biome 6 Ember Core (spec v001: dark rock, jagged steps, lava). Biome 6 is not built: with `BuiltBiomes = 5`
  every throw that reaches this band stops in it.
- **"Computed"** marks numbers from my scripts in
  `C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4a21aa32-ca9e-4c5c-baa6-4e51e08fd4f9\scratchpad\b05\`:
  - `cam.py`: the drop's camera, copied line by line from `DropController.fallPose` / `landPose`, `DropMath.timeline`
    and `GameConfig.Drop` (read only; the critic re-derived it);
  - `rt.py`, `scene5.py`, `views5.py`: a small ray tracer of this plan (flat colours, the client's dirt and crust drawn
    as the code draws them). Frames in `frames\v5_*.png`. They are schematic, not renders;
  - `v2check.py` (`v2check.txt`): every focal point in every stop pose against the real DropHud rects on a 1080p
    desktop and an 844 x 390 phone, the fall's bath bombs against the title, and the bloom line under the preset;
  - `stops.py`, `falltime.py`, `arcs.py`, `fallarcs.py`, `colours.py`, `colours2.py`, `budget.py` (v001's, still valid
    where cited).
- **The critic's scripts** (`scratchpad\b05crit\check1.py` to `check4.py`) give the HUD rects and the level I bands
  quoted in 1.3.

---

## 0. Decisions on one screen

1. **The cross-section on the level lines.** Pool deck at +0 (built at +0.4, section 2.2), rings 64 to 128; bath
   shelf at **+42.667**, rings 128 to 144; tile gallery at **+85.333**, rings 144 to 160; the backdrop at ring 160 up
   to the ceiling (+120). Three walls step back, one per level, each with its own look: **III the soap steps** (ring
   128, soap bars), **II the tile wall** (ring 144, story groups, portholes, the cascade), **I the arcade** (ring 160,
   round-topped arches with the far halls painted in their heads).
2. **The lead, the Overflowing Tub, at 180 on ring 110**, in three sections: low the violet tub on four ball feet
   (rim +32 to +38) with foam spilling and dripping and a small violet bath bomb on the east low lobe (+49.5); middle
   the widest foam lobes with a violet bath bomb at +78; high the crown to +116 with the bath bomb on top (+118). The
   foam is balls, so wherever the client's dirt cuts it, it reads as foam rising out of the ground. Lilac shade sits
   in the creases on the pit side, where the cameras look (6.4).
3. **Heroes on the two sides of every stop frame:** left the **Bottle Huddle** on the shelf (134 to 158) with a tipped
   bottle pouring a violet soap fall down the soap steps, and the **Great Plug** on the deck (156) chained to its drain
   (134, ring 106), whose warm light and warm steam are the biome's one warm note; right the **Big Tap** (206, in the
   arch on side 210) whose stream feeds a **three-step cascade** down all three levels. Every right-hand piece above
   the phone card's bottom (row 0.28) stands left of about 210 degrees, because the phone's luck card begins at about
   212 degrees (1.3).
4. **The views, computed from the game's code** (section 1):
   - the fall at full offset looks **37.6 degrees down**; its frame runs from 2.6 to 72.6 degrees below the horizontal.
     The centred title covers the lead's own column above about 26 studs under the camera, so **the fall reads the
     heap from the dirt up to there, the tub's violet body and white rim, the low bath bomb and the shelf's ring**
     (section 11). The crown is never in a fall frame;
   - every stop frame is 54 to 71% client dirt. At level II and III the world gets a strip of about **21% of the
     frame's height (a 4-stud animal) or 35% (a 10-stud animal)**. At level I most of that strip is the crust and the
     ceiling: the band's own slot is **7% (4-stud) or 5% (10-stud) at +110**, 14 to 24% at +98.2 and +86.3 (1.3).
     A 10-stud animal hides the whole crown at +110 and +98.2; the near shower heads, foam puffs and the tap carry
     those frames (section 12). The game-code chat has a proposal for a raised stop camera; v002 works with today's
     `landPose`.
5. **The cut rule** (section 3.2): round where the dirt can cut; nothing that is not a ball and is thinner than 6
   studs stands free across a stop height; hung pieces end at +111 or higher; no dressing answers queries, so the dirt
   runs through the dressing and stops only at the shell. `B5.cutRisks` checks it.
6. **Colours:** the bible's lilac `#D0AAFC` is **Crystal Falls' accent** (`#C9A6FF`, Oklab 0.017 apart). The foam's
   creases take `foamShade #D2CCE8` (0.114 from it); the world session moves the bible's lilac to it. One accent
   family (violet and its pale tints) besides the mint wall family and the white. Every non-foam white is `softWhite`
   (224, 236, 231), so **under the preset only the foam's tops, the Neon skylights and the Neon bath bombs bloom**
   (5.4, 17).
7. **The compass pieces are retired** (agreed): the teal shower head moves to 148 and the violet towel rail to 135,
   both in the seen arc; the north thermometer is dropped.
8. **The quiet arc** (about 230 round through north to 110 degrees) is in no game camera, but players at the rim see
   it. It is lightly dressed: the tiled walls, the arcade, alcoves with the animal spots, two cheap story groups on
   wall II (60 and 300), two pool corners, ceiling pieces.
9. **Budget (counted from the code):** about 1,640 parts and 2,100 instances (21% of 10,000), 28 emitters, 6
   PointLights plus the landing's (shadows off), no see-through parts except the 24 unseen emitter hosts, no scripts.
10. **Streaming:** the lead (`OverflowingTub`) and the three heroes (`BottleHuddle`, `BigTap`, `GreatPlug`) are
    `Atomic` models; nothing else is. The place streams at 320 minimum, 1024 target (the farthest part of the band is
    211 studs from a stop point).

---

## 1. The band, the levels and the two views (computed)

### 1.1 Numbers

| | band | world y | depth |
|---|---|---|---|
| band top (DigVolume top) | +128 | -528 | 520 |
| ceiling (the crust's bottom) | +120 | -536 | 528 |
| line I/II | +85.333 | -570.667 | 562.667 |
| line II/III | +42.667 | -613.333 | 605.333 |
| band bottom (the bottom cap's top with `BuiltBiomes = 5`) | 0 | -656 | 648 |

Stops (`DropMath.reach`: 10 under the level's top, never closer than 1 to its bottom line): **level I +110 to +86.333,
level II +75.333 to +43.667, level III +32.667 to +1.** No stop falls in +32.667 to +43.667 or +75.333 to +86.333.

The client's ground (`GroundFill`): at a stop height h, 120 level rays at h + 0.6 go out from ring 63 and stop at the
first part that answers queries and is 6 or more studs across. So the dirt covers everything below h out to:
- level III: **ring 128** (the soap steps' face);
- level II: **ring 144** (wall II's face);
- level I: **ring 160** (the backdrop).

### 1.2 The fall (`fallPose`)

The camera is 10 above the shovel. Inside a crust it is on the axis; it eases 14 studs north over 26 studs after the
crust. It looks at a point 4 under the shovel and 0.3 x the offset south, never steeper than 84 degrees. Field of view
70 (16:9: 102 degrees wide).

| camera | offset | pitch down | frame top edge (degrees down) |
|---|---|---|---|
| +120 (leaving the crust) | 0 | 84 | 49 |
| +110 | 4.6 | 66.8 | 31.8 |
| +102 | 10.8 | 44.8 | 9.8 |
| +98 | 13.1 | 39.4 | 4.4 |
| **+94 and below** | **14** | **37.6** | **2.6** |

The frontier stretch (`DropMath.timeline`, biome 5 is always the stop biome now): 3.0 s x the share of the band
crossed, at least 1.2 s, slowing to 35% of its speed.

| stop | seconds | full offset from | what of the lead is in the frame at the end |
|---|---|---|---|
| I +110 / +98.2 / +86.3 | 1.2 | never | nothing; the frame is 96% dirt |
| II +75.3 / +59.5 / +43.7 | 1.2 / 1.5 / 1.9 | 0.84 / 0.73 / 0.70 s | from the stop up to +79 / +63 / +48 |
| III +32.7 / +16.8 / +1 | 2.2 / 2.6 / 3.0 | 0.69 s | from the stop up to +37 / +21 / +5 |

**The title covers the lead's top.** The DropHud's title is centred (desktop x 0.40 to 0.60, rows 0.06 to 0.14;
phone x 0.35 to 0.65, rows 0.01 to 0.14), and at full offset the lead spans about x 0.39 to 0.61. At camera +94 the
title's bottom row meets the lead (ring 124) at +68.3 and the frame's top meets it at +87.8. So the lead reads, clear
of the HUD, **from the dirt up to about 26 studs under the camera**. The crown's top (+116) and its bath bomb (+118)
are never in a fall frame: at +94 and below they are over the frame's top edge, and above +94 the top edge itself is
4 to 49 degrees down. The climb back up (`riseSeconds` 2.4 for the whole pit) uses the same pose.

The bath bombs in the fall (`v2check.py`, level III stop +16.8; desktop and phone alike):
- the **low bomb** (along -25.2, +49.5) is in the clear from camera +98 to +78 (x 0.41 to 0.43, rows 0.16 to 0.26),
  then under the title from +74 to +66;
- the **mid bomb** (+78) is under the title at +98 and +94 on both, in the desktop's top-bar row at +90 and +86, and
  out of the frame from +82. It is a level II accent only;
- the tub's white rim (+38) is in the clear at every camera height (rows 0.16 to 0.36).

The fall's arc (`fallarcs.py`): the deck's edge from 98 to 253 degrees, wall III from 113 to 227, wall II from 125
to 218.

### 1.3 The stop (`landPose`) and the HUD

The animal comes out 3.2 north of the shovel, facing north. The camera stands max(12, 2.4 x size) north of it, 4 + 0.3
x size above the floor, and looks at the animal's middle.

| animal | camera | eye above the floor | pitch | frame (degrees from level) | world strip (levels II, III) |
|---|---|---|---|---|---|
| 4 studs | 15.2 north of the axis | 5.2 | 14.9 down | -49.9 to +20.1 | about 21% of the height |
| 10 studs | 27.2 north | 7.0 | 4.8 down | -39.8 to +30.2 | about 35% |

The dirt's far edge (the foot of the first wall) lands at row 0.33 (4-stud animal) or 0.47 (10-stud), whatever the
stop. Below it, 54 to 71% of the frame is dirt; ending A's animal card rises over it.

**The DropHud** (`DropHud.layout` with `Device.HudScale`, viewport fractions; the critic's table):

| device | HUD scale | title | luck card | the card's left edge as an angle |
|---|---|---|---|---|
| desktop 1920 x 1080 | 1.12 | x 0.40-0.60, rows 0.06-0.14 | x 0.87-0.99, rows 0.06-0.18 | about 225 degrees |
| laptop 1366 x 768 | 1.12 | x 0.36-0.64, rows 0.08-0.19 | x 0.81-0.99, rows 0.08-0.25 | about 220 |
| phone 844 x 390, insets 47 / 47 / 21 | 0.92 | x 0.35-0.65, rows 0.01-0.14 | **x 0.69-0.93, rows 0.02-0.28** | **about 212** |
| phone 800 x 360 | 0.90 | x 0.35-0.66, rows 0.01-0.16 | x 0.74-0.99, rows 0.02-0.30 | |

So the phone is the binding case: **every right-hand piece above row 0.28 stands left of about 210 degrees**. The tap
moved to 206 with its handles 4 either side; the Towel Shelf moved to 199.5 (8.2). Computed on the phone
(`v2check.txt`): the tap's body and spout at x 0.64 to 0.67, wall II's fall at 0.64 to 0.67, the Towel Shelf at 0.60
to 0.61. The tap's west handle ball has its middle on the card's edge (x 0.69 to 0.70) at the stops +86.3 to +59.5 with
a 4-stud animal, so that ball is the mint one and the violet ball is the east one. The Soap Dish Ledge at 214.5 is a
desktop-only extra: desktops see it (x 0.72 to 0.77), phones have it under the card.

**Level I is mostly the client's brown** (`check4.py`, 16:9, straight ahead):

| stop | animal | crust's far edge | ceiling meets backdrop | dirt's far edge | the band's own slot |
|---|---|---|---|---|---|
| +110 | 4 | 0.263 | 0.288 | 0.332 | **7%** |
| +110 | 10 | 0.417 | 0.429 | 0.467 | **5%** |
| +98.2 | 4 | 0.141 | 0.235 | 0.332 | 19% |
| +98.2 | 10 | 0.323 | 0.383 | 0.467 | 14% |
| +86.3 | 4 | over the HUD | 0.180 | 0.332 | 21% |
| +86.3 | 10 | 0.226 | 0.337 | 0.467 | 24% |

At +110 the frame is about 90% client brown: crust above, dirt below. A 10-stud animal (7 wide, its front 20.5 studs
from the camera) covers x 0.43 to 0.57 from row 0.334 down, so it hides the whole crown at +110 and +98.2 and all but
its bath bomb at +86.3. The level I frames are carried by their sides: the near shower heads (162 and 198, ring 86) and
foam puffs (155 and 205, ring 90) at x 0.34 to 0.40 and 0.60 to 0.66, the teal head (0.27 to 0.30), the bottle caps
and the towel rail (0.12 to 0.18), the tap (0.67 to 0.73). The world session has proposed a raised stop camera to the
game-code chat; this spec does not depend on it.

### 1.4 What each view sees

- **Fall, level III stop** (the longest, 2.2 to 3.0 s; 1.5 to 2.3 s of it at full offset): the heap straight ahead
  under the shovel, from the dirt up to about 26 studs under the camera, white over the violet tub and its white rim;
  the low bath bomb left of the title; the huddle and the plug left; the cascade right; the shelf's white lip and calm
  top as one ring; wall III's soap courses below it; wall II above; dirt below (58% of the frame at camera +94, 72%
  at +70). Frames `v5_fall_stop17_cam94`, `_cam70`.
- **Fall, level II stop:** 88 to 91% dirt; the heap's middle and the huddle at the top edge, partly under the title.
- **Fall, level I stop:** the camera never leaves the ramp; 96% dirt.
- **Pass-through** (later, when biome 6 is built and a throw passes this band, 0.8 s, or 1.28 s as the approach): the
  south half at full offset from +94 to +26: the deck's calm tops, the tub and heap, pools, the plug, and two rings:
  the shelf's and the deck's pit edge. The gallery's lip is only ever at the frame's top edge, under the title.
- **Stops:** section 12.

---

## 2. The cross-section on the level lines

### 2.1 The profile

| level | floor at | rings | its wall (the next cliff out) | what is there |
|---|---|---|---|---|
| III, pool deck | +0 (built +0.4) | 64 to 128 | **III, the soap steps**: ring 128, +0.4 to +38.667, cap to +42.667 | the tub and its spill, the plug and drain, the cascade's deck pool with bubble domes, round pools, stools, a wash bucket, the soap fall's violet puddle |
| II, bath shelf | **+42.667** | 128 to 144 | **II, the tile wall**: ring 144, +42.667 to +81.333, cap to +85.333 | the Bottle Huddle (134 to 158), the cascade's shelf pool (206), a soap dish (198) |
| I, tile gallery | **+85.333** | 144 to 160 | **I, the arcade**: the backdrop on ring 160, +85.333 to the ceiling (+120) | the tap's basin (206), towel stacks (165, 195), bath mats with animal spots, the towel rail (on the arch at 135) |

Framework keys (`BiomeBuild`): `terraces = { { floor = 0.4, inner = 64, outer = 128 }, { floor = 128 / 3, inner =
128, outer = 144 }, { floor = 256 / 3, inner = 144, outer = 160 } }`. The shell builds wall III and wall II as the
cliffs of terraces 2 and 3 (`Sh.cliffThickness` 8, tiled), caps 4 thick with `capOverhang` 1, and the backdrop band
from +85.333 to +120. The upper floors are off the 2-stud grid by 0.667, as the brief allows.

### 2.2 Floor 0 and the bottom cap: build it at +0.4 (kept, the world session agreed)

`Biome.shell` hangs every cap under its floor. With `floor = 0`, terrace 1's cap would run from -4 to 0 and its top
would lie in the plane of the bottom cap's top (`bottomCap`: radius 170, top -656 when `BuiltBiomes` is 5); the whole
deck would z-fight. So **terrace 1's floor is +0.4**. Its cap runs from -3.6 to +0.4: the bottom cap's top (and later
biome 6's slab and trim) lies inside it. The deck is always under the dirt in a stop (the deepest dirt is at +0.97 or
higher), so 0.4 makes no visible difference. Cost: the cap reaches 3.6 studs into the band below, unseen. Once biome 6
is built, terrace 1's cap face at ring 64 (band -3.6 to 0) shares a plane with biome 6's trim: the crust hides it in
every drop, but it is a Studio z-fight (22.2, and noted for Ember Core's v002).

### 2.3 How the bible's cross-section should change (text for the world session)

Replace the cross-section table and the paragraph under it with:

| Level | Floor at | From - to | What is there |
|---|---|---|---|
| Pool deck (level III) | +0 | 64 - 128 | calm deck-mint tiles with a white lip at the pit edge; the Overflowing Tub in the south; the Great Plug and its steaming drain south-east of it; round warm pools with half-sunk bubble domes; bath stools and wash buckets |
| Soap steps (level III's wall) | +0 to +42.667 | at 128 | the cliff to the bath shelf: mint tile with two courses of giant rounded soap bars (pale lilac and deck mint) in the south; the violet soap fall and the tap's cascade run down it |
| Bath shelf (level II) | +42.667 | 128 - 144 | deck-mint top with a white lip: the Bottle Huddle, the cascade's shelf pool, a soap dish |
| Tile wall (level II's wall) | +42.667 to +85.333 | at 144 | mint tile: the Bottle Racks, the Towel Shelf and the Soap Dish Ledge on round-edged ledges, round portholes, two warm pipes, the cascade |
| Tile gallery (level I) | +85.333 | 144 - 160 | deck-mint top with a white lip: the tap's basin, towel stacks, round bath mats |
| Arcade (level I's wall) | +85.333 to the ceiling | at 160 | the backdrop ring: an arcade of round-topped arches whose heads (+86 to +116) are painted with the far halls; the Big Tap in an arch in the south-south-west (206); the heated towel rail in the south-east (135) |

"The terraces sit on the three level lines, so each level has its own floor and its own wall look, and from every
stop in a lower level the floors above read as ledges. The tub, the bottles and the tap stand free in the steam and
are seen from the front; every floor is flat and calm, and everything standing on it is round." The landmark lines
change as section 24 says.

---

## 3. Shape language, the cut rule and the contrast with both neighbours

### 3.1 Against both neighbours

| | Glow Circuit (above) | **Sudsy Springs** | Ember Core (below) |
|---|---|---|---|
| masses | stacked cubes, open square rings, towers | **balls and cylinders**: tub, foam heap, bottles, pools, domes, arches | stepped jagged blocks, an inverted stepped bowl, spires |
| lines | straight, right angles, glow traces | curved pipes, rolled rims, round-topped arches | chains, falls, zig-zag cracks |
| value | dark navy, lit points | **bright**: mint walls, white foam, violet accents | dark rock, lava glow from below |
| light | cool cyan and amber points | cool white ambient, one warm light in the drain | lit from below, orange |

At both borders the read flips: dark grid to bright round, then bright round to dark jagged. The drain's warm light
and its warm steam are the only hint of the lava below.

### 3.2 The cut rule (the client's dirt at a stop)

The brief: "Things standing on lower terraces meet the dirt plane of a stop above them: design them to look right
where the dirt cuts them."

1. **Round where the dirt can cut.** Inside the fill's reach at a stop height, a thing is a ball (cut: a dome), a
   wide cylinder (cut: a sunken tub or pool), a heap of balls (cut: foam rising out of the ground) or chunky (6 or more
   across: a bottle, a stool, a bucket).
2. **Nothing that is not a ball and is thinner than 6 studs stands free across a stop height inside the reach**,
   unless it is wall-mounted: within 3 studs of a cliff that exists at that height (wall III up to +38.667, wall II
   +42.667 to +81.333, the backdrop above +85.333). Balls of any size are domes when cut, so small balls (chain,
   bubbles) are fine. Two listed exceptions, tagged `CutOK`:
   - the tap's stream and its core strip (6 wide, from +97 to the basin's water at +87.5), cut by level I stops
     between those heights: water running into the ground;
   - the soap fall's top: at the deepest level II stops (+43.7 to +46.7) it stands free over the shelf's lip, about
     20 studs in front of wall II. It reads as a pour into the ground.
3. **Hung pieces end at +111 or higher.** The highest stop is +110 (its dirt at +110.6).
4. **No dressing answers queries** (Kit's default: CanQuery off). The dirt runs through the lead and the heroes and
   stops only at the shell, so the ground never ends at the tub's front with a hole behind it.

`B5.cutRisks(root, cfg)` (21.4) lists what breaks rules 2 and 3. The target is an empty list.

### 3.3 Rules for the builder

- Every big thing is round: balls, upright cylinders, discs on the walls (a cylinder with its axis into the wall).
  Boxes only where a bath has flat parts (the tub's long side, a soap bar's middle, ledges, piers, the falls' slabs,
  the towel).
- Sizes on the 2-stud grid (ball and cylinder diameters even), except details of a stud or less and the upper floors'
  0.667.
- No tilt except the plug (15 degrees, beside its drain), the shower heads (15 or 10 degrees toward the pit) and the
  tipped bottle (lying).
- **Every wall piece stays on one flat side** of the 24-gon (Biome04's `fits()` with `wallMargin` 0.5): a side's
  half-width is 16.85 at ring 128, 18.96 at 144 and 21.07 at 160. The generator asserts it for every wall piece.

---

## 4. The places and the angle plan

The **seen arc** is about 110 to 230 degrees: the stop frames see 125 to 235 (phone card from about 212, desktop card
from about 225), the fall frames 113 to 227 at wall III.

| place | arc | level III (deck, wall III) | level II (shelf, wall II) | level I (gallery, arcade) | ceiling |
|---|---|---|---|---|---|
| left edge | 110 to 130 | soap courses (side 105); warm pipe 120; pool corner 116 / r94 | Bottle Racks (124); pipe | arcade | foam puff 124 / r126; white head 132 / r100 |
| **Plug and Huddle** | 130 to 165 | soap courses (side 135, and short bars right of the soap fall on side 150); **drain 134 / r106** (warm light, warm steam); soap fall 146 and its puddle 146 / r118; Great Plug 156 / r104, chained to the drain | Bottle Huddle 134, 140, 152, 158 standing, 146 tipped (ring 136) | the tall bottles' caps (to +100.7); the towel rail (135, +112); towel stack 165 | **teal head 148 / r122**; skylights 140 / r144, 160 / r146; near head 162 / r86; near puff 155 / r90 |
| **The lead** | 165 to 195 | tub 180 / r98 to 122, its spill to ring 82, drips | the heap's middle; bath bombs +78 and +49.5 | crown to +116, bath bomb +118; towel stacks 165, 195 behind it | nothing beyond ring 100 within 12 degrees of 180 (the crown's sky) |
| **Tap and cascade** | 195 to 212 | cascade's fall (206) and deck pool 206 / r119 with bubble domes; short soap bars right of it (side 210); stool 198 / r88; bucket corner 218 / r98 | **Towel Shelf (199.5)**; cascade's fall (206), shelf pool 206 / r137; soap dish 198 / r137 | **Big Tap (206)**, its basin 206 / r150 | near head 198 / r86, near puff 205 / r90 (with a bath bomb); skylight 200 / r146 |
| right edge | 212 to 245 | soap courses (225, 255); pool corner 234 / r86; pipe 240 | **Soap Dish Ledge (214.5, desktop only)**; pipe | arcade | white head 222 / r112; skylight 236 / r104; foam puff 240 / r120 |
| quiet arc | 245 to 110 via N | mint tile; portholes; pool corners 90 and 270 | portholes; Towel Shelf 60, Soap Dish Ledge 300 | arcade; bath mats with spots; the landing at N | 2 heads, 4 skylights, 3 foam puffs |

Keep-clear: nothing of mine at 340 to 20 degrees inside ring 100 from +80 up (the landing), and nothing inside ring 64
anywhere. The nearest dressing to the axis is the pool corner at 234 (its pool reaches ring 78); the tub's front spill reaches ring 82. The elevator notch stays as the
framework cuts it (`SharedBuild.notchBack` closes its back in this band); nothing of mine stands in it or on its line.

---

## 5. Colours

### 5.1 Palette (BiomePalette[5], generated, unchanged; Oklab L, C, hue; luminance)

| role | hex | L | C | hue | lum |
|---|---|---|---|---|---|
| wall (cliff) | `#86E3B8` soft tile | 0.846 | 0.109 | 163 | 0.635 |
| tile's dark square | `#72C19C` | 0.750 | 0.096 | 163 | 0.441 |
| cap | `#F4FAF7` | 0.980 | 0.007 | 165 | 0.943 |
| accent (pop) | `#8F45D8` | 0.558 | 0.215 | 303 | 0.151 |
| glow | `#E6FFF5`; Neon part (0.90, 1.0, 0.96) | 0.979 | 0.029 | 170 | 0.949 |
| backdrop 1 to 5 | `#FAFFFC`, `#E3F8EF`, `#C2EDDC`, `#97DCC4`, `#6CC6AB` | 0.995 / 0.961 / 0.911 / 0.842 / 0.763 | | 160 to 172 | |
| dig base, ore | `#6A8A80`, `#8F45D8` (Fizz Gem; Neon part #8F45D8) | 0.606 | | | |

### 5.2 The lilac conflict, and its fix

The bible's lilac `#D0AAFC` (L 0.801, C 0.120) is **0.017 from Crystal Falls' accent `#C9A6FF`**: the same colour.
Rule 4 of the brief says never use another biome's accent. **foamShade `#D2CCE8`** (L 0.859, C 0.039, hue 295) is
0.114 from it, 0.129 under the foam's white and 0.139 from the wall. Pale lilac `#E5D6F9` stays (0.135). The world
session updates the bible's lilac to `#D2CCE8`. The game's biome 5 debris still throws `#D0AAFC` soap (section 24).

### 5.3 Secondary colours (`B05.colors`, each with a comment in the config)

| key | rgb | L | use |
|---|---|---|---|
| `ceiling` | (134, 227, 184), the wall | 0.846 | the slab's underside, tiled |
| `plate`, `plateText` | softWhite, teal | | name plates (under the crust in every drop) |
| `softWhite` | (224, 236, 231) | 0.94 | **every white that is not foam**: lips, rims, bottles, the tap, the arches' piers and mouldings, ledges, shower heads, the chain, the landing's trim and rail. Its top renders 1.45 under the preset, under the bloom line |
| `paleLilac` | (229, 214, 249), bible | 0.899 | soap bars, two bottles, towels, the tap's flange, bath mats |
| `foamShade` | (210, 204, 232), new | 0.859 | the heap's crease balls only |
| `water` | (212, 245, 231) | 0.943 | the falls and the stream (vertical faces) |
| `poolWater` | (200, 240, 224) | 0.92 | the pools' water tops (1.43 under the preset) |
| `ledgeShade` | (93, 181, 146) | 0.708 | the 1-stud band under every lip; porthole recesses; drain holes |
| `teal` | (63, 146, 120), bible | 0.601 | the big shower head, the drain's grate, plate text, landing posts |
| `glowPlain` | (230, 255, 245) | 0.98 | the glow as a plain part: the falls' and the stream's core strips (vertical), the teal head's holes (under faces). No bloom |
| `warmLight` | (255, 170, 110) | | the drain's light only, never a part |
| `steamWarm` | (255, 214, 180) | | the drain's steam at birth (particles only) |

The palette keys `cap` (foam white), `pop` (violet), `back3` (deck mint), `back4`, `back5`, `cliff`, `glow`,
`glowNeon`, `oreNeon` are used by name; `back1` and `back2` are not used. No colour is in the pink band (hue 330 to 25
at C 0.08 or more). No part colour has luminance under 0.07: the darkest is the violet (0.151).

**Accents:** one family besides the mint wall family and the whites: the violet and its pale tints. Teal is the
wall's hue, darker. No other biome's accent appears (Ember's orange is only the drain's light and the steam's birth
colour, not a part).

### 5.4 The value ladder, under the preset

Model colour (Oklab L): foam white 0.980 > water 0.943 = softWhite 0.94 > pool water 0.92 > deck tops 0.911 > pale
lilac 0.899 > foam shade 0.859 > **wall 0.846** > dark square 0.750 > ledge shade 0.708 > teal 0.601 > violet 0.558.

Rendered, by the light model (the b04 critic's: a vertical face gets Ambient; a top face Ambient + Brightness x
ColorShift_Top; a bottom face Ambient + Brightness x ColorShift_Bottom; linear luminance, no grade; it over-predicts
walls by about 0.03 Oklab L and floor tops by about 0.06):

| colour | top | side | underside | blooms at 1.5 |
|---|---|---|---|---|
| foam (cap) | 1.67 | 0.70 | 0.71 | **yes** |
| water | 1.52 | 0.63 | 0.64 | its tops are slivers (the falls are vertical) |
| softWhite | 1.45 | 0.60 | 0.61 | no |
| pool water | 1.43 | 0.59 | 0.60 | no |
| deck mint (back3) | 1.38 | 0.57 | 0.58 | no |
| pale lilac | 1.27 | 0.53 | 0.53 | no |
| wall mint | 1.14 | 0.48 | 0.48 | no |
| foam shade | 1.11 | 0.46 | 0.47 | no |

- The foam's sides stand about 0.10 over the wall's in Oklab L (rendered about 0.88 against 0.77, so about 0.74
  measured for the wall): it is the biggest light mass in every stop and fall frame.
- **Only the foam's tops bloom** among plain parts. The fall looks 37.6 degrees down, where tops dominate, so the
  shelf's calm top, the lips and the rims stay calm under the bloom line and the white foam glows over them.
- The heroes are a step from the wall by value (the white bottle, the white tap) or by saturation (violet plug and
  bottles, C 0.215 against the wall's 0.109).
- Phones below quality 4 have no shadows. The ladder carries the read; the foamShade creases give the heap its
  shading on the faces the cameras see (6.4), because a bottom light can only lift the undersides.

### 5.5 Neon (only these bloom besides the foam's tops)

- `glowNeon` (near white): the eight skylights' discs. Each is under the slab, seen at grazing angles from level I.
- `oreNeon` (violet, the Fizz Gem's colour, so the reward and the lead share it): the three bath bombs on the lead and
  the small bath bomb in the foam puff at 205. The rail's next-biome marker over Glow Circuit's end uses it too.
  Uncalibrated under this preset: a chart row in the build check (22.6).
- The light bulbs are Neon cubes inside parts (bath bombs, a dome cap, the pools' water, the grate): none shows.
- Not Neon any more (v001 had them Neon): the falls' and the stream's cores, the pools' middles and the teal head's
  holes. They are `glowPlain` or `softWhite`, so they stay under the bloom line.

---

## 6. The lead: the Overflowing Tub in three sections

The lead's frame is `Kit.frame(cfg, 180, 110, L.bottom)`: "along" is +X (clockwise, so west at the south), "in" is +Z
(toward the pit, north), heights are band studs. All of it is one `Atomic` model `OverflowingTub` (about 74 parts),
and every part carries `Element = "lead"` and `Section = "low" | "mid" | "high"`.

### 6.1 Low: the tub, its feet and the spill (level III)

| piece | shape | where (along, up, in) | size | colour |
|---|---|---|---|---|
| feet x4 | balls | (+-20, 5, +-9) | d 10 (sunk 0.4 into the deck) | pop |
| body | box + 2 upright cylinders at along +-16 | +8 to +34 | box 32 x 26 x 24; cylinders d 24 | pop |
| rim top | box + 2 upright cylinders at +-16 | +32 to +38 | 32 x 6 x 26; d 26 | cap |
| rim rolls | 2 cylinders along the long sides (in +-13); each end 4 chord cylinders and 5 joint balls on radius 13 | centre +35 | d 6 | cap |
| spill over the rim | balls | (0, 44, -1, d 34), (19, 41, 2, 26), (-19, 42, -2, 26), (30, 30, 6, 14), (-30, 31, -4, 14), (6, 33, 14, 16), (-11, 31, 15, 12) | | cap |
| drips down the front | balls half sunk in the face (in 11 to 12.5) | (6, 24, d 10), (7, 16, 8), (-11, 23, 8), (-24, 26, 6), (24, 22, 8) | | cap |
| spill on the deck | domes, lowest points at -3 (the deck cap's bottom is -3.6) | (32, 3, 12, d 12), (-20, 3, 18, 12), (-4, 3, 22, 12), (14, 2, 20, 10) | | cap |
| **low bath bomb** | ball, half sunk in the east low lobe's pit-side shoulder | (-25.2, 49.5, 5.5) | d 8 | oreNeon, violet fizz, a cool light inside |

The tub is 56 long, 24 wide and 38 to the rim's top. Its rim shows at every level III stop (the shallowest, +32.667,
is under the rim's top), and its feet at the deepest (+1, a 4-stud animal: x 0.43, row 0.32).

### 6.2 Middle: the widest lobes (level II)

Balls (along, up, in, d), cap white: (0, 66, -9, 38), (19, 60, -6, 28), (-19, 61, -10, 28), (11, 78, -14, 26),
(-13, 79, -16, 24), (25, 51, -12, 18), (-25, 50, -14, 16). The **mid bath bomb** (oreNeon, d 8), half sunk in the
front of the lobe at (11, 78): (11, 78, -1.5), with violet fizz. The heap is 66 wide here (+-33), its widest. It is a
level II accent (+75.3 and +59.5 stops, x 0.53 to 0.54); the fall cannot show it (1.2).

### 6.3 High: the crown (level I)

Balls: (0, 93, -18, 28), (10, 100, -20, 20), (-9, 102, -19, 20), (0, 106, -18, 20): the crown's top at **+116**, 28 to
36 wide, leaning back to ring 128 to 140 over the shelf. The **crown's bath bomb**: (0, 113, -18, d 10) in `oreNeon`,
top at +118 (2 under the ceiling), with violet fizz and a violet light. The crown stays at +116 (the world session
agreed): level I's stops are the only views that can show it, and lowering it gains the fall nothing (its new top
would sit under the title).

### 6.4 Shade, bubbles and lights

- **Crease balls** (`foamShade`) on the pit side, where two lobes meet (critique 5): (0, 58, 6, d 14, mid) between the
  spill and the widest lobe; (-14, 50, 8, d 12, low) and (14, 50, 7, d 12, low) east and west; (0, 86, -6, d 12, high)
  under the crown's front. The four v001 under-balls are dropped: they sat inside the lobes in front of them.
  Computed (`views5.py`, the stop cameras): the lilac is 6 to 14% of the heap's visible area at the level II and III
  stops, and 0 at level I, where the crown's crease faces are under the dirt or behind the animal. At level I the
  crown reads by its top light against the darker ceiling and backdrop.
- Six small bubbles (balls d 4 to 6, cap) on the heap's surface, two per section.
- Lights (`Biome.light`, each bulb inside a bath bomb): a violet light in the crown's bomb (range 16, brightness 1)
  and a cool light in the low bomb (range 24, brightness 0.6), which lights the low lobes' pit faces. v001's heap
  light inside the mid lobe is dropped: the lobes' visible faces turned away from it.

### 6.5 What the cut does to it

The heap's balls overlap into one mass from +27 to +116, so a stop at any height cuts it into domes: foam rising out
of the ground (the critic checked the cuts at +43.7, +75.3, +86.3, +98.2 and +110). At level III the dirt cuts the
tub's body (a violet tub sunk in the ground, its rolled rim above) and the deck spill (small domes). At level II it
cuts the middle lobes; at level I the crown. Nothing thin is cut.

---

## 7. The heroes

### 7.1 Bottle Huddle (left, on the shelf, ring 136)

| bottle | angle | height | colour | cap |
|---|---|---|---|---|
| B1 | 134 | 58 (to +100.7) | softWhite | violet pump head (box 4 x 4 x 6 and a spout d 2) |
| B2 | 140 | 46 | pop violet | white dome (ball d 8); the huddle's light inside it |
| B3 (tipped) | 146 | lying radially on the shelf: base against wall II (ring 143), shoulder at ring 133, neck over the lip from ring 129 to the mouth at 123 | pop violet | |
| B4 | 152 | 52 | pale lilac | white dome |
| B5 | 158 | 38 | pale lilac | violet pump |

One white bottle only, the tallest and farthest from the heap: the white next to the lead stays the foam's. Each
standing bottle: a body cylinder d 14 from the shelf to its shoulder, a shoulder ball d 14, a neck d 6 x 6, its cap,
and a round mint label (a disc d 10, axis into the bottle's front, 0.6 thick, half sunk). The light: range 24,
brightness 0.5, glow colour, its bulb inside B2's dome cap. From level I stops the caps show at x 0.12 to 0.18; from
level II and III the bodies at x 0.18 to 0.24.

**The soap fall:** from B3's mouth (ring 123, its underside at +46.7) down wall III's face at 146: a violet slab 10
wide and 2 thick, its middle 4 out from the face (ring 124), from the deck to +46.6, on a `Biome.onWall` frame. It
pours into a violet puddle on the deck (a disc d 16, 1 thick, at ring 118) with two white soap bubbles (balls d 6 and
4, half sunk). Wall-mounted below +38.667; its top above the shelf's lip is `CutOK` (3.2). One `Atomic` model with the
bottles, `LF_AllowBury` (it spans two floors).

### 7.2 Big Tap and the cascade (right, 206)

All on `Biome.onWall` frames at 206 (side 210, along -11.19 at ring 160, -10.07 at 144, -8.95 at 128); "out" is
studs from that wall's face.

- **The tap** in the arch on side 210: a flange (a pale lilac disc d 14, 2.8 to 3.2 out, in front of the arch's piers
  and opening), the body (a white cylinder d 10 from 3.2 to 12.2 out, its axis at +104), two handles 4 either side on
  the body's top (a white stem d 2, 2 tall, and a ball d 6 at +114: violet east, mint west), the spout (an elbow ball
  d 8 at 13 out, a down pipe d 8 from +104 to the mouth at +97). Handles 3 under the ceiling at their tops.
- **The stream:** water, 6 along x 4 deep, from +97 to the basin's water top (+87.5), with a `glowPlain` core strip 2
  wide, 0.4 in front. Both `CutOK`.
- **The gallery basin** (ring 150): a white rim cylinder d 12, 2 tall; the water cylinder d 10, 2.2 tall (its top
  0.2 over the rim, so it shows inside the white ring); three foam balls d 6 at its back. 1.4 clear of the arch's
  opening face (ring 157.4).
- **Wall II's fall:** a water slab 12 wide and 2 thick on wall II's face, from the shelf to 0.2 under the gallery's
  lip (+85.133), with a `glowPlain` core strip 4 wide, 0.4 in front, and three foam balls (d 8) level with the lip, 2
  out from the face, spilling over it.
- **The shelf pool** (ring 137, its back touching wall II): rim d 14, 2 tall; water 2.2 tall; three foam balls d 8
  at its back where the fall lands. The fall's foot stands behind its rim.
- **Wall III's fall:** the same on wall III's face, from the deck to 0.2 under the shelf's lip (+42.467).
- **The deck pool** (ring 119, its back touching wall III): rim d 18, 2 tall; water 2.2 tall; three bubble domes
  (softWhite balls d 10, 8 and 12, centres 2.4 over the deck), 6.9 clear of the tub's west spill.
- Steam, splash and bubbles at each pool (section 16). Lights: a cool light in the shelf pool's water (range 22,
  brightness 0.7) and one in the basin's (range 18, brightness 0.6).
- One `Atomic` model `BigTap` (about 42 parts), `LF_AllowBury` (it spans all three floors).

The cascade stops on all three level lines, so it is a level ruler too (section 13). Its pale water reads on the mint
wall by its white foam at every step and its core strip, not by its own colour (0.119 from the wall).

### 7.3 Great Plug and its drain (left, low)

- **The plug** (156, ring 104): a violet rubber plug, two stacked cylinders (d 24, 10 tall, under d 20, 8 tall),
  tilted 15 degrees outward as if just pulled and dropped, raised so its lowest rim edge touches the deck; a handle on
  top (a bar d 4, 12 long, on two posts 2 x 4 x 2, 8 apart). Its top at about +25; seen at level III stops at x 0.33
  to 0.39.
- **The drain** (**134, ring 106**, moved out from 136 / r84, critique 6): a white rim cylinder d 26, 1.2 tall; a
  teal grate d 20, 1.6 tall (taller than the rim, so it shows inside the white ring); seven round holes (ledge-shade
  discs d 2, 0.2 proud), one in the middle and six on radius 6. Flat: always under the dirt in a stop; seen in the
  pass-through. Clearances: 5.3 to the puddle, about 5 to the side-135 soap bars' faces, 12.5 to the pool corner at
  116 / r94, about 15 to the plug.
- **The chain:** white balls d 2 every 2.4 studs on the deck from the plug's foot to the drain's rim, in a slack curve
  4 studs to the side (about 7 balls over 15 studs).
- **The warm light**, its bulb inside the grate (+0.6 over the deck): **range 40, brightness 1.8**, colour (255, 170,
  110). The soap steps behind the steam are 22 studs out; at range 40 the warm wash reaches their face up to about
  +34, above the dirt of every level III stop, and the plug's near side (about 28 away). Uncalibrated: the world
  session tunes it in the level III captures. It is the only warm light and no part is warm.
- **The steam plume** rises from the grate to the ceiling: two emitters (a tall fast column and a low dense puff),
  **warm at birth (255, 214, 180) fading to the foam's white**. It comes out of the dirt at every level III stop
  (x 0.12 to 0.25), so the warm note is in every level III frame even where the light is faint.
- One `Atomic` model `GreatPlug` (about 23 parts).

---

## 8. The south wall in three sections, alcoves and animal spots

### 8.1 Wall III, the soap steps (ring 128, level III)

- The framework's cliff: mint, soft tile.
- **Soap courses** (two per side, bottoms at +16 and +28, 10 tall: +16 to +26 and +28 to +38), on `Biome.onWall`
  frames, one model per side (not Atomic):
  - full sides 105, 135, 225 and 255: one bar per course, 24 long (a box 14 x 10 x 4 and two cylinders d 10, 4 deep,
    axis into the wall, at its ends), the two courses staggered 4 along each way (they span +-16 of the side's
    +-16.35 inside the margin);
  - short bars (12 long: a box 2 x 10 x 4 between the two cylinders) right of each fall: side 150 at along +6 (right
    of the soap fall) and side 210 at along +10 (right of the cascade);
  - none on 120 and 240 (the pipes), 165 to 195 (behind the lead) or under the plug.
  - Colours alternate pale lilac and deck mint (back3); no white, so the foam stays the lightest thing. No suds: the
    top course ends 0.67 under cap 2's overhang, so there is no room for them (critique 14).
- Courses are 12 studs apart: at the frontier's speeds the camera moves 1 stud a frame or less, and at a later
  pass-through (150 studs a second) 2.5, under a quarter of the period, so they do not strobe.

### 8.2 Wall II, the tile wall (ring 144, level II)

- Mint, soft tile. The cascade's fall at 206.
- **Story groups** (FIX3 Rule 2: one big piece, two middle, a few small, on a round-edged white ledge: a box 2 tall,
  8 deep, with upright cylinder ends d 8), ledges' tops at +56, each on one flat side (`fits()`):

| group | angle (side, along) | ledge | pieces | seen |
|---|---|---|---|---|
| **Towel Shelf** | **199.5** (side 195, +5.3 to +17.3) | 12 long | three rolled towels end-on in a pyramid (d 6: violet, pale lilac, white) and two small rolls (d 4) | the bare field left of the fall, about 4 studs clear of it; x 0.62 to 0.64 desktop, 0.60 to 0.61 phone, at every level II and III stop |
| **Bottle Racks** | 124 (side 120, +2.1 to +18.1) | 16 long | one big dome bottle (d 8, 19 tall to its cap, violet), two middle bottles (d 6, 11 and 9 tall: white, pale lilac), one small (d 4, 6 tall) | the left edge with 10-stud animals |
| **Soap Dish Ledge** | **214.5** (side 210, +4.3 to +18.3) | 14 long | a big soap dish (d 12) with a pale lilac bar with rounded ends, a small dish with a bubble | desktop only (x 0.72 to 0.77); under the phone's card |
| Towel Shelf | 60 (quiet arc) | 12 long | as above | players at the rim |
| Soap Dish Ledge | 300 (quiet arc) | 14 long | as above | players at the rim |

- **Warm pipes** at 120 and 240, the sides' middles (section 9).
- **Portholes** with animal spots at 30, 90, 270 and 330 (8.4).

### 8.3 Wall I, the arcade (backdrop, ring 160, level I)

One arch per side, 24 in all (the backdrop runs all round). On `Biome.onWall` frames at each side's middle, from the
gallery floor:

| part | shape | where | size | colour |
|---|---|---|---|---|
| piers x2 | box | along +-14, +85.333 to +101 | 4 x 15.667, 2.8 proud | softWhite |
| moulding | disc (cylinder, axis into the wall) | centre +101 | d 30, 1.5 proud | softWhite |
| the head's sky | disc | centre +101 | d 26, 2 proud | back3 (pale steam) |
| far dome | disc | centre +101 | d 14, 2.3 proud | back4 |
| two small far domes | discs | along +-7.5, centre +101 | d 6, **2.2 proud** (behind the far dome: no shared plane) | back5 |
| the opening | box | along 0, +85.333 to +101 | 24 x 15.667, 2.6 proud | back5 (deep mint) |

The opening stands prouder than every disc, so the discs' lower halves hide behind it and the domes rise from its top
edge as half-discs; the piers, prouder still, hide the moulding's lower ends. Read: a white round-topped arch, a pale
steamy sky in its head, far domes rising from a deep mint hall, from +86 to +116. The sky is back3 (L 0.911), not
back1 or back2: the arches flank the crown in every level I stop, and the foam must stay the lightest thing there.
Eight parts an arch; each arch one plain model.

**The heated towel rail** on the arch at 135: a white rail d 2, 28 long, 4 out from the backdrop at +112; holders
(2 x 2 x 1.2) on the piers' faces; a violet towel (24 x 16 x 2) hanging from the rail, its back 3 proud (in front of
the piers and the opening), and its front fold (24 x 4 x 1).

### 8.4 Alcoves and animal spots (12)

Levels III and II: round portholes at a side's middle, each a softWhite ring disc d 14 (0.6 proud), a ledge-shade
recess disc d 10 (0.8 proud) and a round-edged softWhite ledge under it (a box 10 x 2 x 4 with upright cylinder ends
d 4) holding the `AnimalSpot` marker (tagged and attributed as `Biome.alcove` does: `Biome`, `Where = "alcove"`,
`LF_AllowFloat`). Level I: the arcade has no wall between its arches, so its spots lie on round bath mats on the gallery
floor (a pale lilac disc d 8, 0.4 thick; `Where = "gallery"`). All in the quiet arc:

| level | where | height | angles |
|---|---|---|---|
| III | wall III (ring 128), porthole | ledge top +12 | 45, 75, 285, 315 |
| II | wall II (ring 144), porthole | ledge top +56 | 30, 90, 270, 330 |
| I | gallery floor, bath mat, ring 150 | +85.333 | 75, 105, 255, 285 |

12 spots, inside the 8 to 12 the checks want.

---

## 9. Flow features

1. **The cascade** (7.2): tap, stream, gallery basin, wall II's fall, shelf pool, wall III's fall, deck pool, at 206.
2. **The violet soap fall** (7.1) at 146, from the tipped bottle to its puddle.
3. **The drain's warm steam plume** (7.3): particles from the grate to the ceiling; no part.
4. **Two warm pipes** at 120 and 240, softWhite (d 2) with mint joint balls (d 4) at every bend: up wall III (2 out,
   ring 126), along the shelf 1 over its floor, up wall II (2 out, ring 142), along the gallery 1 over its floor out to
   ring 154, then **along the gallery 18 studs** (counterclockwise at 120, clockwise at 240) in front of the arch's
   piers, back to the backdrop and up it 1 out (ring 159) **between two arches** (1 stud from the pier, 2 from the
   corner) into the ceiling (critique 7). Wall-mounted. Steam puffs at the gallery bend and the backdrop bend of each.
   They mark the seen arc's ends.

---

## 10. The ceiling, floating and hanging

- **Ceiling:** the slab's underside in the wall's mint with the soft tile (`ceilingTile`). From the stops it is seen
  only beyond the pit's edge at grazing angles (level I, and level II with a 10-stud animal); over the pit the client's
  crust covers it.
- **Skylights (8):** a softWhite rim disc d 14 (0.6 thick) flush under the slab, a `glowNeon` disc d 10 (0.4 thick)
  under it. Seen arc 140 / r144, 160 / r146, 200 / r146, 236 / r104; quiet 30 / r120, 90 / r140, 270 / r140, 315 /
  r110. At level I the two at 160 and 200 flank the crown (x 0.36 and 0.64).
- **Shower heads (7):** a head (an upright disc 3 thick, tilted toward the pit), a softWhite pipe d 2 from the head's
  middle up to the slab, a joint ball d 3 on the head's top. White heads d 14 at 15 degrees (6.5 studs tall, plain
  faces); **the teal head d 18 at 10 degrees** (6.1 studs) with seven `glowPlain` holes (d 2, 0.2 proud; one in the
  middle, six on radius 5). Each head's lowest point is at +111. Seen arc: teal 148 / r122, white 132 / r100, **162 /
  r86 and 198 / r86** (the near pair that flank the crown at level I), 222 / r112; quiet 60 / r110 and 300 / r110.
  Droplets fall from each.
- **Foam puffs (7):** clusters of three white balls d 8, 5 apart, sunk 0.2 into the slab, lowest point +112.2. Seen
  124 / r126, **155 / r90 and 205 / r90** (the near pair; the one at 205 holds a small violet Neon bath bomb d 4 that
  fizzes), 240 / r120; quiet 45 / r120, 300 / r120 and 330 / r110.
- **The crown's sky:** nothing hangs beyond ring 100 within 12 degrees of 180, so the crown stands against plain
  tiled ceiling and backdrop.
- **Nothing floats loose.** Every hung piece carries `LF_AllowFloat` and touches the slab. Big bubbles are half-sunk
  domes in the pools; rising bubbles are particles.

---

## 11. The fall view: what reads at 0.5 to 3 s

From 10 above the shovel, 14 north of the axis, 37.6 degrees down, 0.5 to 3 s per biome (computed; frames `v5_fall_*`):

1. **"Mint bathhouse" in a glance.** Outside the dirt, the shovel and the HUD, the level III fall frame at camera +94
   is about half mint family (walls, the shelf's top, soap courses, the cascade), a quarter white (the heap, the lips)
   and a quarter violet pieces (bottles, plug, tub, soap fall). Round shapes everywhere; water falling down tiled
   steps on the right.
2. **The white foam from above.** What reads is the heap straight ahead under the shovel, from the dirt up to about
   26 studs under the camera (the title covers the column above that). The low lobes' tops (+54 to +61) are seen from
   above from camera +82 to +61. Their tops face the camera's top light and are the only plain tops that bloom. In it:
   the tub's violet body under its white rim (the rim is in the clear at every camera height), and **the low violet
   bath bomb left of the title from camera +98 to +78**. The mid bomb is not a fall accent.
3. **One level ring.** At a level III stop's fall the shelf's white lip and calm deck-mint top make one ring across
   the frame (rows 0.14 to 0.28 from camera +105 to +70), wall II above it, wall III's soap courses below it, and the
   dirt (the current level) under that. In a pass-through the deck's pit edge is a second ring. The gallery's lip is
   only at the frame's top edge, under the title.
4. **The south wall's lower section ahead:** wall III with its soap courses and the two falls (violet left, pale
   right), the huddle's bodies on the shelf.
5. **Fine clutter:** nothing in the seen arc's walls is under 4 studs except the plug's chain and the labels. Courses
   and lips are horizontal and 12 or more studs apart.

**What does not read:** in a level I stop's fall the frame is dirt (96%), and in a level II stop's fall 88 to 91%.
That is the client's ground under a camera that never reaches full offset (level I) or sees the band only above the
stop (level II). The world cannot change it.

---

## 12. The stop poses (one per level; animals of 4 and 10)

Columns are screen x, rows screen y in parentheses (0,0 top left), 1080p desktop; `v2check.txt` has every stop on the
desktop and the 844 x 390 phone with the HUD rects of 1.3. On the phone the same pieces sit nearer the middle: left
pieces 0.03 to 0.07 to the right, right pieces 0.03 to 0.04 to the left.

### Level I (+110, +98.2, +86.3; dirt to ring 160)

| stop | the band's slot | left | centre (behind the animal) | right |
|---|---|---|---|---|
| +110, animal 4 | 7% | teal head (0.27), puff 155 (0.34), head 162 (0.39), skylight 160 (0.36) | **crown's top and bath bomb** (0.50, rows 0.29 to 0.31) | head 198 (0.61), skylight 200 (0.64), puff 205 (0.66), tap handle (0.72) |
| +110, animal 10 | 5% | teal head (0.30), puff (0.36), head (0.40) | the crown is behind the animal | head (0.60), puff (0.64), tap handle (0.69) |
| +98.2, animal 4 | 19% | towel rail, bottle caps (0.13), teal head (0.27), puff (0.33) | **crown** (0.50, 0.23 to 0.24), arch head 165 (0.40) | puff (0.67), tap body (0.69), handle (0.72) |
| +98.2, animal 10 | 14% | caps, rail (0.18), teal head (0.30), puff (0.36) | the crown is behind the animal; arch head 165 (0.41) | puff (0.64), tap body (0.67), handle (0.69) |
| +86.3, animal 4 | 21% | caps, rail (0.12), teal head (0.26) | **crown** (0.16 to 0.17), arch head (0.40) | tap body and spout (0.69), handle (0.73) |
| +86.3, animal 10 | 24% | caps (0.17), teal head (0.30), near heads and puffs | the crown's bath bomb only (0.50, 0.32) | tap (0.67 to 0.70) |

At +110 the band is a 10-stud slot under the ceiling. With a 4-stud animal it holds the crown's top with its glowing
violet bath bomb, flanked by the two near heads, the two near puffs (one with its own bath bomb) and two skylights,
with the teal head and the tap's handles outside them. With a 10-stud animal the flanking pieces carry the frame.

### Level II (+75.3, +59.5, +43.7; dirt to ring 144)

| stop | left | centre | right |
|---|---|---|---|
| +75.3, animal 4 | bottle caps (0.11), towel rail (0.12), teal head (0.26) | **crown's base (0.28), mid bath bomb (0.54, 0.33)**, gallery lip (0.29) | tap (0.70 to 0.73) |
| +75.3, animal 10 | caps, rail (0.17), teal head (0.30), near heads and puffs | crown's top and bomb (0.50, 0.27 to 0.28) over the animal | tap (0.67 to 0.70) |
| +59.5, animal 4 | bottle bodies (0.20) | **crown's base (0.19), mid bath bomb (0.22), widest lobe (0.30)**, gallery lip (0.21) | Towel Shelf (0.63), fall II (0.69), tap (0.70); Soap Dish Ledge (0.75) |
| +59.5, animal 10 | bodies (0.24), caps (0.17), teal head (0.29) | crown (0.20) over the animal | Towel Shelf (0.62), fall II (0.67), tap (0.67 to 0.70) |
| +43.7, animal 4 | bottle bodies (0.19) | **widest lobe (0.19), low bath bomb (0.41, 0.28), heap's base (0.34)** | Towel Shelf (0.64), fall II (0.69) |
| +43.7, animal 10 | bodies (0.23), caps (0.16) | crown's base (0.27), mid bomb (0.53), low bomb (0.42) | Towel Shelf (0.62), fall II (0.67), tap (0.67 to 0.70) |

### Level III (+32.7, +16.8, +1; dirt to ring 128)

| stop | left | centre | right |
|---|---|---|---|
| +32.7, animal 4 | bottle bodies (0.18) | **heap's base (0.27), tub rim (0.31), low bath bomb (0.41, 0.21)**, shelf lip (0.28) | Towel Shelf (0.64), fall II (0.70) |
| +32.7, animal 10 | bodies (0.23), caps (0.16) | crown's base (0.21), mid and low bombs, widest lobe (0.29) | Towel Shelf (0.62), fall II (0.67), tap (0.68 to 0.70) |
| +16.8, animal 4 | warm steam (0.13), soap fall (0.26), plug (0.34) | **heap's base (0.15), tub rim (0.20), tub body (0.32)**, shelf lip (0.19) | Towel Shelf (0.64), fall III (0.69), fall II (0.71) |
| +16.8, animal 10 | steam (0.19), soap fall (0.29), plug (0.36), bodies (0.23) | widest lobe (0.20), low bomb (0.42), heap's base (0.32) | Towel Shelf (0.62), both falls (0.67) |
| +1, animal 4 | steam (0.12), soap fall (0.25), plug (0.33) | **tub body (0.21), feet (0.43, 0.32)** | fall III (0.69), deck pool's bubble domes (0.68, 0.31) |
| +1, animal 10 | steam (0.19), soap fall (0.28), plug (0.36) | low bomb (0.42), heap's base (0.22), tub rim (0.26) | falls (0.67), domes (0.66), Towel Shelf (0.62) |

**Every stop has the lead's own section or its bath bomb at the centre, a left hero and a right hero inside the
strip,** on the desktop and on the phone, with today's `landPose`. Where a 10-stud animal hides the lead's middle, the
lead shows either side of it, except at level I, where the crown is narrower than the animal (1.3). The deck pool's
numbers are from the v002 plan before the pool moved 3 studs out to touch wall III; the shift is under 0.01 of the
frame.

---

## 13. Level marks

1. **Three lips**, rings round the whole band: each cap's pit edge is a 2-stud softWhite lip over a 1-stud
   ledge-shade band (`capTop`, `capLip`, `capLipColor`, `ledgeShade`), so each reads as a step with a shaded front.
   From a level III stop the shelf's lip is in the strip at rows 0.19 to 0.28; from level II the gallery's at 0.21 to
   0.29. In the fall the shelf's lip is the ring that shows (11.3).
2. **Three walls, three looks:** soap courses (III), tile with groups and portholes (II), arches (I). Where the wall
   changes, the level changes.
3. **The cascade's pools sit on the three lines** (deck, shelf, gallery), so the water steps once per level.
4. The pipes' mint joint balls sit at the lips.

---

## 14. The kit and the props

`Art.blocks` builds boxes only, so this biome builds its kit with its own round rows: `{ name, shape, a, b, c, x, y,
z, colour key, options }`. `shape` "box": a x b x c, (x, z) its centre, y its bottom; "ball": diameter a; "cyl":
length a along its axis, diameter b, `options.axis` "y" (upright, the default), "x" or "z". The generator fills
`Art.kitFolder("SudsySprings")` itself; `Biome.groups` and `Art.place` then work unchanged. The same rows build wall
II's story groups.

| kit model | rows | size |
|---|---|---|
| `RolledTowelWhite`, `RolledTowelLilac` | a cylinder d 6, 8 long (axis x), and an end disc d 4 in the other colour (the roll's spiral) | 8.4 x 6 |
| `TowelStack` | three rolled towels in a pyramid: violet, pale lilac, white | 8 x 12 x 11 |
| `SoapDish` | a softWhite cylinder d 12, 2 tall, and a pale lilac bar (a box 6 x 4 x 6 with rounded ends d 4) | 12 x 6 |
| `BathStool`, `BathStoolViolet` | a seat cylinder d 8, 2 tall, on a cylinder d 6, 6 tall (pale lilac or violet) | 8 x 8 |
| `WashBucket` | a softWhite cylinder d 12, 10 tall, a mint band d 12.4, 2 tall | 12 x 10 |
| `PoolSmall` | a softWhite rim d 16, 2 tall; water d 14, 2.2 tall; a softWhite middle d 6, 2.4 tall; a half-sunk dome d 6 | 16 x 5 |

Groups (`B.groups`, `B.placements`, terrace 1 = deck, 2 = shelf, 3 = gallery):
- deck: `PoolCorner` (a pool, two stools, a rolled towel) at 116 / r94 and 234 / r86; `BucketCorner` (a bucket, a
  stool) at 218 / r98; a violet stool at 198 / r88 (5.1 clear of the tub's west spill); quiet `PoolCorner` at 90 / r96
  and 270 / r96;
- shelf: a `SoapDish` at 198 / r137 (5.6 clear of the shelf pool);
- gallery: `TowelStack` at 165 / r150 and 195 / r150 (behind the crown's sides).

---

## 15. The backdrop

`backdrop = { ring = 160, bands = { { 104 / 3, "cliff", tile = true } } }`: one tiled mint band from the ceiling down
to the gallery (34.667, which meets `BiomeBuild`'s check that the bands reach the last terrace). The arcade (8.3) is
its relief. The bible's backdrop colours appear only in the arch heads (back3 to back5); back1 and back2, the two
lightest, are not used, so the foam keeps the top of the value ladder.

---

## 16. Particles and lights

**Particles (28, cap 40; `Biome.emitter`; built-in textures only: `rbxasset://textures/particles/smoke_main.dds` and
`sparkles_main.dds`, no new asset ids; the world session agreed):**

| what | emitters | host | colours (birth, death) |
|---|---|---|---|
| bubbles rising off the heap | 3 (low, mid, high) | unseen hosts on the pit-side faces | cap, glow |
| violet fizz | 4 | the three bath bombs and the puff's bomb | pale lilac, cap |
| the drain's steam plume | 2 | unseen hosts on the grate (a tall fast column: speed 22 to 30, lifetime 3 to 4, fills 100 studs in 4 s; a low dense puff) | **steamWarm, cap** |
| pool steam | 3 | the basin, the shelf pool, the deck pool | cap |
| pipe steam | 4 | the pipes' gallery and backdrop bends | cap |
| foam steam | 1 | on top of the crown | cap |
| droplets | 7 | under each shower head | water, cap |
| splash | 2 | the feet of the two falls | cap, water |
| pool bubbles | 2 | the shelf pool and the deck pool | cap |

Rising bubbles read as small sparkles (no round bubble sprite without a new asset). Every host is an unseen 1-stud
cube (`LF_AllowFloat`, `LF_AllowOverlap`) or a bath bomb.

**Lights (6 mine + the landing's 1 = 7 of 12; shadows off; every bulb inside a part):**

| light | where | range | brightness | colour |
|---|---|---|---|---|
| crown | in the crown's bath bomb | 16 | 1.0 | violet (pop) |
| low lobes | in the low bath bomb | 24 | 0.6 | glow |
| huddle | in B2's dome cap | 24 | 0.5 | glow |
| shelf pool | in its water | 22 | 0.7 | glow |
| basin | in its water | 18 | 0.6 | glow |
| drain | in the grate | 40 | 1.8 | warm (255, 170, 110) |

---

## 17. The ambience preset (snippet `research/phase3/impl/b05_ambience.luau`)

Written against `gen/BiomeAmbience.luau` as retuned on 2026-12-05 (the lighting session's five presets, Max's pick).
"SudsySprings", from the vault's "Bright cartoon" under the underground rule, tuned into a steam bath, with every key
of the retuned family. It goes after "GlowCircuit" in `Ambience.order`; "EmberCore" follows it later.

```lua
SudsySprings = {
	lighting = {
		ClockTime = 12,
		GeographicLatitude = 23.5,
		Brightness = 1.1,
		Ambient = Color3.fromRGB(212, 226, 222),
		OutdoorAmbient = Color3.fromRGB(212, 226, 222),
		ColorShift_Top = Color3.fromRGB(240, 250, 255),
		ColorShift_Bottom = Color3.fromRGB(20, 28, 26),
		EnvironmentDiffuseScale = 0,
		EnvironmentSpecularScale = 0,
		ExposureCompensation = 0,
		GlobalShadows = false,
	},
	atmosphere = { Density = 0.18, Offset = 0.05, Color = Color3.fromRGB(226, 246, 238), Decay = Color3.fromRGB(160, 214, 196), Glare = 0, Haze = 0.5 },
	grade = { Brightness = 0, Contrast = 0.12, Saturation = 0.15, TintColor = Color3.fromRGB(248, 255, 252) },
	bloom = { Intensity = 0.5, Size = 24, Threshold = 1.5 },
},
```

How it sits between Glow Circuit above (retuned) and Ember Core below (its spec v001), across the transition bands:

| key | Glow Circuit | **Sudsy Springs** | Ember Core | why |
|---|---|---|---|---|
| Brightness | 0.35 | **1.1** | 0.3 | the bright interlude, under Blossom's 1.3 and Wafer's 1.4; the top light is what lifts the foam's tops over the bloom line |
| Ambient | (138, 152, 204) | **(212, 226, 222)** | (234, 224, 218) | cool white; vertical faces see only it, and the mint walls keep their colour |
| ColorShift_Bottom | (70, 40, 130) | **(20, 28, 26)** | (255, 140, 60) | near black: the heap's undersides stay level with its sides (0.71 against 0.70; v001's (64, 86, 80) lifted them 0.04 over) |
| ExposureCompensation | 0.1 | **0** | 0 | the Neon chart's condition |
| grade contrast, saturation | 0.16, 0.25 | **0.12, 0.15** | 0.12, 0.08 | inside the family; lower than the bright biomes' 0.18 to 0.22, so mint and white stay calm and the violet carries the colour |
| atmosphere density, haze | 0.32, 1 | **0.18, 0.5** | 0.26, 1 | a thin pale-mint steam: the far walls (140 to 175 studs from a stop) stay mint, never white |
| bloom | 1.0 / 18 / 0.9 | **0.5 / 24 / 1.5** | 0.7 / 24 / 1 | the threshold sits between the deck mint tops (1.38) and the foam's (1.67), so only the foam's tops and the Neon bloom (5.4). At the family's 0.9 to 1.4 every light top here would bloom (critique 4) |

- Steam is particles, not fog.
- Tuning order in Studio: 1. Ambient (the wall's light squares about L 0.74 to 0.78 on vertical faces), 2. Brightness
  (the foam's tops over the threshold, the deck's under it), 3. Threshold, 4. ExposureCompensation last, and only
  with a new Neon chart run.

---

## 18. Streaming

- **The server streams the band in at the throw** (`DiveService.streamDrop`). Round biome 5's ceiling point, the
  farthest part of this band is sqrt(168^2 + 120^2) = 206 studs away, and from a stop point on the axis at most 211.
  The place streams at **320 minimum, 1024 target** (the world session), so one request brings the whole band.
- **Atomic models** (`ModelStreamingMode = Atomic`, set by the generator from `B.atomic`): **`OverflowingTub`,
  `BottleHuddle`, `BigTap` (with the cascade), `GreatPlug` (with drain and chain), and nothing else**. A fast fall then
  shows each whole or not at all, never a tub without its foam. The shell, the arches, the soap courses and the
  ceiling pieces stream part by part (the world session's decision).
- **Particles** start when their host streams in. The plume and the pool steam use short lifetimes and fast speeds, so
  they fill within about 4 s.
- **GroundFill** fits to whatever has streamed in when the show starts; a wall that arrives late only means more dirt
  behind it (hidden).

---

## 19. The budget (counted from the generator)

| | parts |
|---|---|
| shell: slab 76, trim 117, terrace 1 225, terraces 2 and 3 240 each, backdrop 24, landing 22, markers 28 (v001's count, re-checked by the critic) | 972 |
| lead: tub 30, foam, creases, bubbles and emitter hosts 41, bath bombs 3 | 74 |
| Bottle Huddle and soap fall | 29 |
| Big Tap and cascade | 42 |
| Great Plug, drain, chain | 23 |
| wall III soap courses (4 full sides and 2 short x 2 courses x 3) | 36 |
| wall II story groups (5) | 45 |
| the arcade (24 x 8) and the towel rail | 197 |
| portholes, bath mats and spots | 56 |
| the pipes | 30 |
| ceiling: 8 skylights, 7 shower heads, 7 foam puffs | 73 |
| deck, shelf and gallery props (from the kit) | 56 |
| light bulbs | 6 |
| **total** | **about 1,640** |

Instances: about **2,100** (21% of 10,000): the parts, about 270 textures (the shell's tiles), about 90 models, about
20 folders, 28 emitters, 7 lights, 10 name-plate GUIs. The kit in `ReplicatedStorage.WorldKit.SudsySprings` adds 8
models and 21 parts outside the biome. Lights 7 (of 12). Emitters 28 (of 40). See-through parts: the 24 unseen
emitter hosts only. Scripts: 0.

---

## 20. Config and splices

The whole config is `gen/ConfigB05.luau` (written, compiles; every key Biome05 reads is present, checked in Studio).
Its framework keys: `index`, `key`, `name`, `folder`, `seed`, `strongTile`, `ceilingTile`, `terraces`, `capTop`,
`capLip`, `capTopTile`, `capLipColor`, `ledgeShade`, `landingColors`, `backdrop`, `trim`, `nameSides`, `colors`,
`lead.angle`; its own keys: `wallMargin`, `drop`, `hangFloor`, `atomic`, `lead`, `huddle`, `tap`, `plug`, `drain`,
`soapWall`, `arcade`, `towelRail`, `wallGroups`, `ledgeY`, `wallSets`, `alcoves`, `alcoveLedge`, `porthole`, `mats`,
`matRing`, `mat`, `spot`, `spotColor`, `pipes`, `pipe`, `skylights`, `skylight`, `showerHeads`, `showerHead`,
`foamPuffs`, `foamPuff`, `kit`, `groups`, `placements`, `texture`, `host`, `particles`. `heroesOnly = true` (not
set) builds the shell, the landing, the lead and the heroes only.

The world session's splices (exact old and new text in the snippets, each compiled in Studio):
- `research/phase3/impl/b05_loaders.luau`: "ConfigB05" and "Biome05" into `Dev.MODULES` and `_load.luau`'s list.
  First, with the two modules themselves.
- `research/phase3/impl/b05_worldconfig.luau`: `Shared.nextMarker.neon[5] = { "orePart", 1 }` (uncalibrated);
  `Config.BuiltBiomes = 5`; the banner and `Config.B05 = require(script.Parent.ConfigB05)` after B04's require.
- `research/phase3/impl/b05_ambience.luau`: "SudsySprings" appended to `Ambience.order` and the preset after
  GlowCircuit's.

---

## 21. The generator (`gen/Biome05.luau`, written, compiles; status "reviewed, not run (2026-12-02): CP3b")

### 21.1 Outline

```
B5.build(cfg) -> (root, markers)
  ctx = Biome.shell(cfg, B, root); Biome.landing(cfg, B, root, ctx)
  kit = roundKit(B, ctx.colors)                  -- Art.kitFolder("SudsySprings") from round rows
  folders Heroes, Props, Flow, Floating, Markers, Lights
  lead(...)                                      -- Atomic OverflowingTub, Element and Section attributes
  huddle(...)                                    -- Atomic BottleHuddle, LF_AllowBury
  tapAndCascade(...)                             -- Atomic BigTap, LF_AllowBury
  plugAndDrain(...)                              -- Atomic GreatPlug
  if not B.heroesOnly:
    soapWall; wallGroups; arcade; towelRail       -- Props
    Biome.groups(cfg, B, ctx, kit, props)        -- deck, shelf, gallery props
    animalSpots(..., markers)                    -- 8 portholes and 4 bath mats with AnimalSpots
    pipes(...)                                   -- Flow
    ceiling(...)                                 -- skylights, shower heads, foam puffs (Floating)
  every bulb LF_AllowFloat, LF_AllowOverlap
  return root, Biome.markers(cfg, B, ctx)
```

Every unit gets `Art.pivotBottom`. Wall-mounted and hung models carry `LF_AllowFloat`. Every wall piece calls
`fits()`. Helpers: `ball`, `rod` (a cylinder along a frame's X), `post` (upright), `disc` (on a wall face, axis into
it), `between` (a cylinder between two points), `rows` (round rows), `look` (asserts each colour key).

### 21.2 The cut check (`B5.cutRisks(root, cfg)`, dev, returns a list, changes nothing)

For every BasePart in Heroes, Props and Flow that is not see-through, not a ball and not tagged `CutOK`, and whose
own smaller horizontal size (its two axes other than the one nearest to vertical) is under `drop.thin` (6): for each
level, if it spans a height in that level's stop range and its nearest point is inside that level's dirt reach, it
is reported unless it is wall-mounted there (its far side within `drop.wallGap` of a cliff in `drop.walls` that
stands over the whole spanned height). Every part in Floating whose lowest point is under `hangFloor` is reported.
Target: an empty list (the stream, its core and the soap fall carry `CutOK`).

### 21.3 Overlaps and clearances (computed)

Inside one model parts may overlap (the heap, the tub, the pools and their falls). Between models the plan keeps 2
studs or more: plug to the tub's east spill 4.5, plug to the puddle 3.9, drain to the puddle 5.3, drain to the
side-135 soap bars about 5, deck pool to the tub's west spill 6.9, stool 198 to the west spill 5.1, shelf pool to the
soap dish 5.6, Towel Shelf to wall II's fall about 4, the basin to the arch's opening 1.4, the tap's flange in front of
the piers (2.8 to 3.2 proud), the pipes' backdrop legs 1 from the piers, the towel rail's back 0.2 in front of the
piers. The tilted plug's back reaches about ring 118.4, 5.6 clear of the soap bars' faces at ring 124. Bulbs and hosts carry
`LF_AllowOverlap`.

---

## 22. Checks and acceptance

1. **World checks** (`WorldChecks.run` with `BuiltBiomes = 5`): dig cylinder 0 (nearest dressing about ring 78), prop
   overlaps 0, unanchored 0, **audit 0 in every kind** (floating, buried, pivots), markers: `BiomeNameplate` 5,
   `ElevatorStop` 1, `BiomeLanding` 1, `AnimalSpot` 12, `DigVolume` 1, pit boundary panels. The self-test still finds
   8 of 8.
2. **Bottom cap:** no z-fighting on the deck at -656 (a capture from the pit's rim straight down with the dirt off).
   Once biome 6 exists, the ring-64 cap face shares a plane with its trim in Studio (2.2); the crust hides it in play.
3. **Cut check:** `B5.cutRisks` returns an empty list.
4. **Budget:** `budgetReport(root, "mobile")` under 10,000 instances (estimate 2,100), lights 7, emitters 28.
5. **The views,** captured by the world session from the game's poses (`cam.py` gives the CFrames), with GroundFill
   on and the HUD rects of 1.3 drawn:
   - first, one fall frame at camera +94 for a level III stop (+16.8), the shelf ring behind the heap, to confirm the
     bloom line (critique 4) before the rest;
   - fall frames at +80 and +60 for the same stop, and at +90 for a level II stop (+59.5);
   - a stop in each level at the shallowest, middle and deepest stop with animals of 4 and 10, on a 1080p desktop and
     an 844 x 390 phone;
   - acceptance: the stop frames show the lead's section (or, at level I with a 10-stud animal, its flanking pieces)
     at the centre and a hero each side inside the strip as in section 12, with no right-hand hero under the phone's
     card except the Soap Dish Ledge and the tap's mint handle ball; the fall frame at +94 shows the heap straight
     ahead, the low bath bomb left of the title, and the shelf's ring.
6. **Neon:** chart rows for `oreNeon` (the bath bombs and the next-biome marker) and `glowNeon` (the skylights) under
   the preset: the bath bombs must read violet, not white or pink.
7. **Rendered values** (desktop, then a phone at quality 1), re-based on the light model: the wall's light squares
   about L 0.74 to 0.78 on vertical faces; the foam's lit side at least 0.10 over the wall behind it; floor, lip and
   rim tops under the bloom line, the foam's tops over it; the drain's warm wash visible on the side-135 soap bars at
   a level III stop.
8. **BandTests.views:** for information only (its top, middle and bottom floors are not v2 views).
9. **Review:** an adversarial code review of `Biome05` before it runs.

---

## 23. Open questions

Answered by the world session (section 26): floor 0, the crown, the lilac, the compass pieces, the quiet arc,
`nextMarker.neon[5]`, streaming, bubbles, Ember's band top. Still open:

1. **The stop camera** (with the game-code chat, proposed by the world session): aiming the land pose at the animal's
   top, or lifting it about 10 degrees, and hiding the crust in the land pose, would give level I a real strip. v002
   does not depend on it.
2. **The biome 5 debris** (for the game-code chat): `GameConfig.Drop.debris.byBiome[5]` throws soap in (244, 250, 247)
   and (208, 170, 252) = `#D0AAFC`, Crystal Falls' accent, in every biome 5 fall (crust burst, trail, stop bursts).
   Suggested: cap white (244, 250, 247) and pale lilac (229, 214, 249), or foamShade (210, 204, 232).
3. **The phone's luck card** (for the GUI chat, optional): fading the card while the animal card shows would free the
   right fifth on phones (the card repeats the luck). v002 does not depend on it.
4. **The drain's light** is uncalibrated (range 40, brightness 1.8): tune it in the level III captures (22.7).

---

## 24. What changed against the bible (for the record and the bible's rebuild)

- **Cross-section:** as 2.3 (three terraces on the level lines, three walls).
- **The lead:** the tub's rim at +38 (feet 10, body +8 to +34), so it shows at every level III stop; three violet Neon
  bath bombs (the crown's at +118, a mid one at +78, a low one at +49.5 for the fall); the crown unchanged at +116, so
  the lead is 116 studs from the deck (which moved down from +8 to +0) to the crown's top; the shade in `foamShade`
  crease balls on the pit side.
- **Bottle Huddle:** on the shelf at 134 to 158 (left of the lead in every stop frame); the tipped bottle at 146 pours
  the violet soap fall down the soap steps.
- **Big Tap:** at 206 in an arch of the arcade (handles +114), pouring into a gallery basin; the bible's "stream into
  a pool on the bath shelf, then over the soap steps" becomes a three-step cascade down both lower walls.
- **Great Plug:** from the east of the deck to 156 (left of the lead, low), its drain at 134 / r106 with the warm
  light and warm steam; it lies tilted beside the drain on its chain instead of leaning on the soap steps.
- **Compass pieces retired:** the teal shower head to 148 (ring 122), the towel rail to the arch at 135; the
  thermometer dropped.
- **Shower heads and foam puffs:** lowest point +111 or higher; the teal head d 18 at 10 degrees; puff balls d 8; a
  near pair of each flanks the crown.
- **Story groups:** on wall II (199.5, 124, 214.5, and 60 and 300 in the quiet arc) instead of the old ring-160 wall.
- **Animal spots:** 12, four per level, in the quiet arc: portholes on walls III and II, bath mats on the gallery. The
  four deck spots are dropped (the deck is always under the dirt).
- **Lilac:** `#D0AAFC` becomes `foamShade #D2CCE8` (5.2).
- **Kept:** the palette, the names, the round shape language, the steam, the one warm light, every "Not this" line
  (no toilet shape, no duck, the chain on the deck, nothing floating loose).

---

## 25. The critique's findings and what v002 did

| # | finding | v002 |
|---|---|---|
| 1 | Major. On phones the luck card covers the right-hand hero | **Applied.** 1.3 and 12 are re-based on DropHud's real rects per device; "the HUD covers less of the right side" is dropped. The tap and cascade moved from 209 to 206, the handles in to 4 either side; the Towel Shelf moved to 199.5, in the bare field left of wall II's fall; the Soap Dish Ledge took the Towel Shelf's old place (214.5), a desktop-only extra. The tub's west deck spill moved in (32, 3, 12). Remaining on the phone: the tap's west handle ball has its middle on the card's edge at +86.3 to +59.5 with a 4-stud animal, so that ball is the mint one. The card fade is an optional question for the GUI chat (23.3) |
| 2 | Major. In the fall the title covers the lead's top and the mid bomb; only one lip shows | **Applied.** 1.2, 1.4, 11 and 13 rewritten: the heap from the dirt up to about 26 studs under the camera, the tub's body and rim, one ring (the shelf's). The mid bomb is a level II accent only. The crown stays at +116. **Deviation in place:** the added low bomb sits on the east low lobe's pit-side shoulder at along -25.2, +49.5, not on a lobe's top at along -12 to -18 and +55 to +60, so the stops see it as well as the fall: computed, it is clear of the title from camera +98 to +78 on desktop and phone, and in the strip at the level II and III stops (x 0.41 to 0.44) |
| 3 | Major. Level I is mostly crust; a big animal hides the crown | **Applied, with one change by the world session.** 0, 1.3 and 12 state the level I bands and the occlusion. The land-pose change is **not** a precondition of Max's review: the world session proposed it to the game-code chat and asked that v002 work with today's `landPose`. So the level I sides carry the frame: a near pair of shower heads (162, 198 at ring 86) and foam puffs (155, 205 at ring 90, one with a bath bomb) at x 0.34 to 0.40 and 0.60 to 0.66, beside the crown at the shallowest stops and visible with a 10-stud animal |
| 4 | Major. Every light top blooms; 22.7's wall band is out of reach | **Applied.** Bloom Threshold 1.5 (between the deck tops' 1.38 and the foam's 1.67); every non-foam white is softWhite (1.45); the falls' cores, the pools' middles and the shower holes are no longer Neon; ColorShift_Bottom lowered to (20, 28, 26). 22.7 is re-based (wall light squares about 0.74 to 0.78; floor tops under the line); a +94 fall capture comes first (22.5). The preset is re-fitted to the 2026-12-05 retune (17) |
| 5 | Major. The shade balls face away from every camera | **Applied.** Four pit-side crease balls in foamShade (6.4); the four under-balls dropped. Exposure from the stop cameras: 6 to 14% of the heap at levels II and III, 0 at level I |
| 6 | Major. The drain's warm light lights nothing the cameras see | **Applied, range raised further.** The plume's two emitters are warm at birth fading to white; the drain moved to 134 / r106 (clearances re-checked: puddle 5.3, soap bars about 5, pool corner 12.5, chain about 15 studs). **Deviations:** range 40 and brightness 1.8, not 30: at 30 the wash reaches wall III's face only up to about +20, under the dirt of the upper level III stops; at 40 it reaches about +34. The bulb sits inside the grate (+0.6), not 2 over it: a bulb in the air would be a visible Neon cube that blooms. The light passes the client's dirt (no shadows) |
| 7 | Minor. The arcade collides with the pipes, the basin and the towel rail | **Applied.** The pipes jog 18 along the gallery and climb the backdrop between arches; the basin is d 12 at ring 150 (1.4 clear); the towel rail has rows on the 135 arch, in front of the piers |
| 8 | Minor. The teal head and the big puffs cannot meet +111 | **Applied.** Teal head d 18 at 10 degrees (6.1 studs); puff balls d 8 (lowest point +112.2) |
| 9 | Minor. Shared planes | **Applied.** Each fall ends 0.2 under its lip's top; the small domes are 2.2 proud, behind the far dome; the ring-64 face is noted (2.2, 22.2, for Ember's v002) |
| 10 | Minor. The audit flags the tap as buried; 22.1's pass line | **Applied.** `LF_AllowBury` on BigTap and BottleHuddle; `Art.pivotBottom` on every unit; 22.1 says audit 0 in every kind |
| 11 | Minor. Loader lists and wallMargin | **Applied.** `b05_loaders.luau` (exact old and new text); `wallMargin = 0.5` in the config |
| 12 | Minor. The cut check | **Applied.** Rule 2 for non-balls only; the check skips balls, takes a part's own smaller horizontal size, and counts a cliff only where it stands; the stream's core and the soap fall's top carry `CutOK` (3.2, 21.2) |
| 13 | Minor. The borrowed lilac in the game's debris | **Applied** as a question for the game-code chat (23.2, 24) |
| 14 | Minor. Sizes off the grid; three slips | **Applied.** Rim 6; opening 24 with piers 4; soap fall 10 x 2; pool rims 2; bombs d 8 and 10; small domes and cascade foam d 6 and 8; stool leg 6; rolled towel 8; drips even. The suds are dropped. The Towel Shelf moved (its clearance is now about 4); the pass-through moves 2.5 studs a frame |

---

## 26. The world session's answers (2026-12-02 and 2026-12-05)

1. Deck at +0.4: kept; no BiomeBuild change.
2. Crown at +116: kept.
3. The stop-camera tilt: proposed to the game-code chat; v002 works with today's `landPose`.
4. The bible's lilac becomes `#D2CCE8` after v002 (the world session updates the bible).
5. Compass pieces retired: agreed.
6. No game camera looks north, but players at the rim look into the pit from every side: dress the quiet arc lightly
   (the wall's tile, one or two cheap groups on ledges). Done: Towel Shelf at 60, Soap Dish Ledge at 300, plus the
   portholes, mats, two pool corners and the ceiling pieces.
7. `nextMarker.neon[5] = { "orePart", 1 }`: yes, as an exact old/new edit, marked uncalibrated
   (`b05_worldconfig.luau` edit 1).
8. Atomic: the lead and the three heroes only. The place streams at 320 minimum, 1024 target.
9. Bubbles: built-in sprites only. No new assets.
10. The deck's cap reaching 3.6 studs into Ember's top band is noted for Ember's v002.
11. (2026-12-05) BiomeAmbience was retuned by the lighting session; the preset sits between the new Glow Circuit and
    Ember Core with the same keys and the underground rule (17).
12. (2026-12-05) The game's dev place is `build/DigForAnimalsDev-World.rbxl`, written only by the game-code chat.
    This work touched neither it nor the world place: the files were compiled only.

---

## 27. Changes since v001 not asked by the critique, and why

- **Pools show their water.** A pool was a solid rim cylinder with a lower water disc inside it, so the rim's top hid
  the water. Now every pool's water (and `PoolSmall`'s) is 0.2 taller than its rim and shows inside a white ring.
- **The drain's grate is taller than its rim** (1.6 over 1.2), for the same reason.
- **The cascade's falls run from their floors** behind pools whose backs touch the walls (shelf pool ring 137, deck
  pool ring 119). In v001's plan each fall ended 2 over the floor beside a pool that did not reach the wall, so its
  foot hung in the air.
- **Every non-foam white is softWhite** and the falls' cores, pools' middles and shower holes are plain: the
  coordinator's bloom rule (only the foam, the skylights and the bath bombs bloom).
- **The heap light moved into the low bath bomb** (6.4), and the huddle's light into B2's dome cap: every bulb is
  hidden in a part.
- **Seven shower heads and seven foam puffs** (v001: six and five): the near pairs at rings 86 and 90 give the
  shallowest level I stops their sides (finding 3).
- **The tap's violet handle is the east one** (1.3).
- **The streaming list is four models** (the world session), not every arch, head, puff and course.
