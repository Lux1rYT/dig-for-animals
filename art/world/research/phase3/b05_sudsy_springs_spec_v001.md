# Biome 5, Sudsy Springs: build spec v001

Date: 2026-12-02. CP3b, stage 1 (`research/phase3/impl/CP3B_BRIEF.md`, its top section "v2, Shovel Drop" first).
Status: the design spec for the build, before the adversarial critic. Nothing is built. No repo file was changed except
this one.

- **Scope:** biome 5 only, the sample Max reviews before biomes 6 to 10. Bible entry `BIOME_BIBLE.md` section 2,
  "### 5. Sudsy Springs" (v003), the drafter's notes (`scratchpad/swap/notes_b05.md`) and the critique decisions
  (`research/phase3/swap_entries_critique_v001.md`, section 5 and "Decisions and fixes"). Folder `B05_SudsySprings`,
  key `SudsySprings`, seed 505, soft tile.
- **Band:** top y -528, ceiling y -536, bottom y -656 (DigVolume -528 to -656). Heights below are **band studs** above
  the band's bottom: world y = -656 + band. A game depth (studs below the resting floor, y -8) is depth = 648 - band.
- **Conventions:** angles 0 = north, clockwise (90 E, 180 S, 270 W). A ring is studs from the pit's axis. In a
  `Kit.frame`, +X runs clockwise along the ring and +Z points at the pit. "Along" is studs clockwise.
- **Neighbours:** above, biome 4 Glow Circuit (built: dark navy blocks on a grid, cyan edge glow, amber windows);
  below, biome 6 Ember Core (spec v001: dark rock, jagged steps, lava). Biome 6 is not built: with `BuiltBiomes = 5`
  every throw that reaches this band stops in it.
- **"Computed"** marks numbers from my scripts in
  `C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4a21aa32-ca9e-4c5c-baa6-4e51e08fd4f9\scratchpad\b05\`:
  - `cam.py`: the drop's camera, copied line by line from `DropController.fallPose` / `landPose`, `DropMath.timeline`
    and `GameConfig.Drop` (read only);
  - `rt.py`, `scene4.py`, `views4.py`: a small ray tracer of this plan (flat colours, simple shading, the client's dirt
    and crust drawn as the code draws them, the HUD's top band and right fifth greyed). Its frames are in `frames\`
    (`v4_*.png`, the plan; v1 to v3 are earlier drafts). They are schematic, not renders;
  - `stops.py` (`stops_v4.txt`): where every focal point lands in each stop pose, 16:9 and a 2.17:1 phone;
  - `falltime.py`, `arcs.py`, `fallarcs.py`: the fall's timing and the arcs each view sees;
  - `colours.py`, `colours2.py`: Oklab with `palette_check.py`'s formulas; `budget.py`: the part count.

---

## 0. Decisions on one screen

1. **The cross-section on the level lines.** Pool deck at +0 (built at +0.4, section 2.2), rings 64 to 128; bath
   shelf at **+42.667**, rings 128 to 144; tile gallery at **+85.333**, rings 144 to 160; the backdrop at ring 160 up
   to the ceiling (+120). Three walls step back, one per level, each with its own look: **III the soap steps** (ring
   128, soap bars), **II the tile wall** (ring 144, story groups, portholes, the cascade), **I the arcade** (ring 160,
   round-topped arches with the far halls painted in their heads).
2. **The lead, the Overflowing Tub, at 180 on ring 110**, in three sections: low the violet tub on four ball feet
   (rim +33 to +38, deeper than the bible's so the rim shows at every level III stop) with foam spilling and dripping;
   middle the widest foam lobes with a violet bath bomb at +78; high the crown to +116 with the bath bomb on top
   (+118). The foam is balls, so wherever the client's dirt cuts it, it reads as foam rising out of the ground.
3. **Heroes on the two sides of every stop frame:** left the **Bottle Huddle** on the shelf (134 to 158) with a tipped
   bottle pouring a violet soap fall down the soap steps, and the **Great Plug** on the deck (156) chained to its drain
   (136), steaming; right the **Big Tap** (209, in an arch of the arcade) whose stream feeds a **three-step cascade**
   down all three levels (a basin on the gallery, a fall down wall II, a pool on the shelf, a fall down wall III, a
   pool on the deck). The right side stops at about 218 degrees, where the DropHud's right fifth begins.
4. **The views, computed from the game's code** (section 1):
   - the fall at full offset looks **37.6 degrees down** (the coordinator's correction, confirmed); its frame runs from
     2.6 to 72.6 degrees below the horizontal;
   - **the crown's top is never in the fall frame:** the camera reaches full offset 26 studs under the ceiling (+94),
     and from there it only sees from 6.3 studs below itself at the crown's distance. The fall reads the heap's middle
     and low lobes from slightly above, the tub's white rim, the violet bath bomb at +78, the shelf ring and the walls;
   - every stop frame is 54 to 71% client dirt; the world gets a strip of **21% of the frame's height (a 4-stud
     animal) or 35% (a 10-stud animal)** between the dirt's far edge and the HUD. Each level's section of the lead,
     a left hero and a right hero sit in that strip at every stop (section 12).
5. **The cut rule** (section 3.2): round where the dirt can cut; nothing thinner than 6 studs stands free across a
   stop height; hung pieces end at +111 or higher; no dressing answers queries, so the dirt runs through the dressing
   and stops only at the shell.
6. **Colours:** the bible's lilac `#D0AAFC` is **Crystal Falls' accent** (`#C9A6FF`, Oklab 0.017 apart). The foam's
   shaded undersides take `foamShade #D2CCE8` (0.114 from it). One accent family (violet and its pale tints) besides
   the mint wall family and the cap white. The value ladder puts the white foam (L 0.980) over every wall (0.846).
7. **The compass pieces are retired** (the brief's v2): the teal shower head moves to 148 and the violet towel rail to
   132, both in the seen arc; the north thermometer is dropped (north is behind every camera).
8. **The quiet arc** (about 230 round through north to 110 degrees) is in no v2 view: tiled walls, the arcade,
   alcoves for the animal spots, the landing. The budget goes to the seen arc.
9. **Budget (computed):** about 1,680 parts and 2,100 instances (21% of 10,000), 27 emitters, 6 PointLights plus the
   landing's (shadows off), no see-through parts, no scripts.
10. **Streaming:** the lead, the huddle, the tap with its cascade, the plug with its drain, every arch, every shower
    head and foam puff, and every soap course are `Atomic` models (section 18).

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

At full offset the lead (ring 124) is in the frame from the dirt up to 6.3 studs under the camera, in the frame's
upper half. **The crown's top (+116) and its bath bomb (+118) are never in a fall frame**: at +94 and below they are
over the frame's top edge, and above +94 the top edge itself is 4 to 49 degrees down. At most the crown's base (+80
to +88) touches the top edge for an instant at camera +94 to +98 (the lead is seen up to +88.5 there). The climb back
up (`riseSeconds` 2.4 for the whole pit) uses the same pose.

The fall's arc (`fallarcs.py`, HUD-free part of the frame): the deck's edge from 98 to 253 degrees, wall III from 113
to 227, wall II from 125 to 218.

### 1.3 The stop (`landPose`)

The animal comes out 3.2 north of the shovel, facing north. The camera stands max(12, 2.4 x size) north of it, 4 + 0.3
x size above the floor, and looks at the animal's middle.

| animal | camera | eye above the floor | pitch | frame (degrees from level) | world strip |
|---|---|---|---|---|---|
| 4 studs | 15.2 north of the axis | 5.2 | 14.9 down | -49.9 to +20.1 | **21% of the height** |
| 10 studs | 27.2 north | 7.0 | 4.8 down | -39.8 to +30.2 | **35%** |

- The dirt's far edge (the foot of the first wall) lands at row 0.33 to 0.34 (4-stud animal) or 0.47 (10-stud),
  whatever the stop. Below it, 54 to 71% of the frame is dirt; ending A's animal card rises over it.
- The DropHud covers the top band (I take rows 0 to 0.12) and the right fifth (x over 0.8).
- The stop frame sees the walls from 125 to 235 degrees (4-stud, 16:9) or 114 to 246 (10-stud, phone). The HUD's
  right fifth starts at about **218 degrees** (16:9) or 225 to 230 (phone), so the right-hand hero stands at 209.
- **The crust's underside** (client, over the pit at +120) fills the frame's top at level I: 15% of the frame for a
  4-stud animal and 31% for a 10-stud animal at the shallowest stop (+110), 1 to 20% at +98. It is brown, not mine.

### 1.4 What each view sees

- **Fall, level III stop** (the longest, 2.2 to 3.0 s; 1.5 to 2.3 s of it at full offset): the lead straight ahead
  under the shovel, white heap over the violet tub; the huddle and the plug left; the cascade right; the shelf's lip
  and top as a ring; wall III's soap courses as a lilac-and-mint ring; wall II above; dirt below (58% of the frame at
  camera +94, 72% at +70). Frames `v4_fall_stop17_cam94`, `_cam70`.
- **Fall, level II stop:** 88 to 91% dirt; the heap's middle and the huddle at the top edge (`v4_fall_stop60_cam90`).
- **Fall, level I stop:** the camera never leaves the ramp; 96% dirt.
- **Pass-through** (later, when biome 6 is built and a throw passes this band, 0.8 s, or 1.28 s as the approach): the
  whole south half at full offset from +94 to +26: the deck's calm tops (23% of the frame), the tub and heap, pools,
  the plug, all three rings (`v4_pass_cam80`).
- **Stops:** section 12.

---

## 2. The cross-section on the level lines

### 2.1 The profile

| level | floor at | rings | its wall (the next cliff out) | what is there |
|---|---|---|---|---|
| III, pool deck | +0 (built +0.4) | 64 to 128 | **III, the soap steps**: ring 128, +0.4 to +38.667, cap to +42.667 | the tub and its spill, the plug and drain, the cascade's deck pool with bubble domes, round pools, stools, a wash bucket, the soap fall's violet puddle |
| II, bath shelf | **+42.667** | 128 to 144 | **II, the tile wall**: ring 144, +42.667 to +81.333, cap to +85.333 | the Bottle Huddle (134 to 158), the cascade's shelf pool (209), a soap dish (198) |
| I, tile gallery | **+85.333** | 144 to 160 | **I, the arcade**: the backdrop on ring 160, +85.333 to the ceiling (+120) | the tap's basin (209), towel stacks (165, 195), bath mats with animal spots, the towel rail (on the backdrop at 132) |

Framework keys (`BiomeBuild`): `terraces = { { floor = 0.4, inner = 64, outer = 128 }, { floor = 128 / 3, inner =
128, outer = 144 }, { floor = 256 / 3, inner = 144, outer = 160 } }`. The shell then builds wall III and wall II as
the cliffs of terraces 2 and 3 (`Sh.cliffThickness` 8, tiled), caps 4 thick with `capOverhang` 1, and the backdrop
band from +85.333 to +120. The upper floors are off the 2-stud grid by 0.667, as the brief allows.

Seen from a stop in a lower level, each upper floor's lip is a ledge (section 13). A stop 1 over a line has the dirt
0.97 over that floor: flush.

### 2.2 Floor 0 and the bottom cap: build it at +0.4

`Biome.shell` hangs every cap under its floor (`capTop - capThickness` to `capTop`). With `floor = 0`, terrace 1's cap
would run from -4 to 0, below the band, and its top would lie in the plane of the bottom cap's top (`bottomCap`: radius
170, top -656 when `BuiltBiomes` is 5). The whole deck would z-fight. Once biome 6 is built, the same plane is biome 6's
ceiling slab's top.

So **terrace 1's floor is +0.4**. Its cap runs from -3.6 to +0.4: the bottom cap's top (and later biome 6's slab and
trim) lies inside it, and no two visible faces share a plane. The deck is always under the dirt in a stop (the deepest
dirt is at +0.97), so 0.4 makes no visible difference; the GroundFill rays at the deepest stop (+1.6) pass over it.
Cost: the cap reaches 3.6 studs into the band below, unseen (inside the bottom cap now, inside biome 6's trim and slab
later). The alternative is a framework option for a thin cap on a band-bottom terrace (open question 1).

### 2.3 How the bible's cross-section should change (text for the world session)

Replace the cross-section table and the paragraph under it with:

| Level | Floor at | From - to | What is there |
|---|---|---|---|
| Pool deck (level III) | +0 | 64 - 128 | calm deck-mint tiles with a white lip at the pit edge; the Overflowing Tub in the south; the Great Plug and its drain south-east of it; round warm pools with glowing middles and half-sunk bubble domes; bath stools and wash buckets |
| Soap steps (level III's wall) | +0 to +42.667 | at 128 | the cliff to the bath shelf: mint tile with two courses of giant rounded soap bars (pale lilac and deck mint) in the south; the violet soap fall and the tap's cascade run down it |
| Bath shelf (level II) | +42.667 | 128 - 144 | deck-mint top with a white lip: the Bottle Huddle, the cascade's shelf pool, a soap dish |
| Tile wall (level II's wall) | +42.667 to +85.333 | at 144 | mint tile: the Bottle Racks, the Towel Shelf and the Soap Dish Ledge on round-edged ledges, round portholes, two warm pipes, the cascade |
| Tile gallery (level I) | +85.333 | 144 - 160 | deck-mint top with a white lip: the tap's basin, towel stacks, round bath mats |
| Arcade (level I's wall) | +85.333 to the ceiling | at 160 | the backdrop ring: an arcade of round-topped arches whose heads (+86 to +116) are painted with the far halls; the Big Tap in an arch in the south-south-west; the heated towel rail in the south-east |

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
and its steam are the only hint of the lava below.

### 3.2 The cut rule (the client's dirt at a stop)

The brief: "Things standing on lower terraces meet the dirt plane of a stop above them: design them to look right
where the dirt cuts them."

1. **Round where the dirt can cut.** Inside the fill's reach at a stop height, a thing is a ball (cut: a dome), a
   wide cylinder (cut: a sunken tub or pool), a heap of balls (cut: foam rising out of the ground) or chunky (6 or more
   across: a bottle, a stool, a bucket).
2. **Nothing thinner than 6 studs stands free across a stop height inside the reach,** unless it is wall-mounted
   (within 3 studs of a cliff face: the pipes, the falls, the towel), which reads as coming out of the ground at the
   wall's foot. One exception, listed: the tap's 8-wide stream from +97 to the gallery basin (+89.3), cut by level I
   stops between those heights: water running into the ground.
3. **Hung pieces end at +111 or higher.** The highest stop is +110; nothing hung is ever buried with its cord
   sticking out of the dirt.
4. **No dressing answers queries** (Kit's default: CanQuery off). The dirt runs through the lead and the heroes and
   stops only at the shell, so the ground never ends at the tub's front with a hole behind it.

Generator check `B5.cutRisks(root)` (section 21.4) lists what breaks rules 2 and 3.

### 3.3 Rules for the builder

- Every big thing is round: balls, upright cylinders, discs on the walls (a cylinder with its axis into the wall).
  Boxes only where a bath has flat parts (the tub's long side, a soap bar's middle, ledges, piers, the falls' slabs).
- Sizes on the 2-stud grid (ball and cylinder diameters even), except details of a stud or less.
- No tilt except the plug (15 degrees, beside its drain), the shower heads (15 degrees toward the pit) and the tipped
  bottle (lying).
- **Every wall piece stays on one flat side** of the 24-gon (Biome04's `fits()`): a side's half-width is 16.85 at ring
  128, 18.96 at 144 and 21.07 at 160. The positions below are chosen to pass it.

---

## 4. The places and the angle plan

The **seen arc** is about 110 to 230 degrees: the stop frames see 125 to 235 (HUD free to about 218), the fall frames
113 to 227 at wall III. Left in a south-facing frame is east (lower angles).

| place | arc | level III (deck, wall III) | level II (shelf, wall II) | level I (gallery, arcade) | ceiling |
|---|---|---|---|---|---|
| left edge | 110 to 130 | soap courses (side 105); warm pipe 120; pool corner 120 / r100 | Bottle Racks (124); pipe | arcade; towel rail (132) | foam puff 124 / r126; white head 132 / r100 |
| **Plug and Huddle** | 130 to 165 | soap courses (side 135, and short bars right of the fall on side 150); drain 136 / r84 (steam, warm light); soap fall 146 and its puddle 146 / r118; Great Plug 156 / r104, chained to the drain | Bottle Huddle 134, 140, 152, 158 standing, 146 tipped (ring 136) | the tall bottles' caps (to +101.7); towel stack 165 | **teal head 148 / r122**; skylight 140 / r144 |
| **The lead** | 165 to 195 | tub 180 / r98 to 122, its spill to r82, drips | the heap's middle; bath bomb +78 | crown to +116, bath bomb +118; towel stacks 165, 195 behind it | plain mint tile 150 to 210 (no skylight or foam puff) |
| **Tap and cascade** | 195 to 218 | cascade's fall (209) and deck pool 209 / r116 with bubble domes; short soap bars right of it (side 210); stools 200 / r92, 226 / r112; bucket 218 / r98 | cascade's fall (209), shelf pool 209 / r136; soap dish 198 / r137; **Towel Shelf (214.5)** | **Big Tap (209)**, its basin 209 / r152 | white heads 214 / r112, 228 / r136; skylight 220 / r146 |
| right edge | 218 to 245 | soap courses (225, 255); pool corner 234 / r86; pipe 240 | Soap Dish Ledge (244); pipe | arcade | foam puff 240 / r120; skylight 236 / r104 |
| quiet arc | 245 to 110 via N | mint tile; alcoves; pool corners 90 and 270 | alcoves | arcade; bath mats with spots; the landing at N | 2 heads, 5 skylights, 3 foam puffs |

Keep-clear: nothing of mine at 340 to 20 degrees inside ring 100 from +80 up (the landing: deck +104, rings 64 to 84,
30 wide), and nothing inside ring 64 anywhere. The nearest dressing to the axis is the tub's front spill (ring 82).
The elevator notch (8 wide, 6 deep, at north, the band's full height) stays as the framework cuts it: terrace 1's cap
keeps it open and `SharedBuild.notchBack` already closes its back in this band (low piece from the band's bottom to the
landing deck, high piece from the door's top to the ceiling). Nothing of mine stands in it or on its line.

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
| dig base, ore | `#6A8A80`, `#8F45D8` (Fizz Gem) | 0.606 | | | |

### 5.2 The lilac conflict, and its fix

The bible's lilac `#D0AAFC` (L 0.801, C 0.120) is **0.017 from Crystal Falls' accent `#C9A6FF`**: the same colour.
Rule 4 of the brief says never use another biome's accent. Candidates (`colours2.py`): any violet-grey at L 0.80 is
0.06 to 0.09 from it; it takes L about 0.86 and C under 0.045 to clear 0.10. **foamShade `#D2CCE8`** (L 0.859, C 0.039,
hue 295) is 0.114 from it, 0.129 under the foam's white and 0.139 from the wall. Pale lilac `#E5D6F9` stays (0.135).

### 5.3 Secondary colours (`B05.colors`, each with a comment in the config)

| key | hex | L | C | hue | nearest other accent or glow | use |
|---|---|---|---|---|---|---|
| `ceiling` | `#86E3B8` (the wall) | 0.846 | 0.109 | 163 | | the slab's underside, tiled |
| `paleLilac` | `#E5D6F9` (bible) | 0.899 | 0.050 | 305 | Crystal accent 0.135 | soap bars, a bottle, towels, the tap's flange |
| `foamShade` | `#D2CCE8` (new) | 0.859 | 0.039 | 295 | Crystal accent 0.114 | the foam's under-balls only |
| `water` | `#D4F5E7` | 0.943 | 0.039 | 168 | Star Side accent 0.136 | the falls, the stream, pools' water |
| `ledgeShade` | `#5DB592` | 0.708 | 0.101 | 166 | Outback accent 0.117 | the 1-stud band under every lip; porthole recesses |
| `teal` | `#3F9278` (bible's deep teal) | 0.601 | 0.091 | 170 | Outback accent 0.141 | the big shower head, the drain's grate, plate text, landing posts |
| `plate`, `plateText` | cap, teal | | | | | name plates |

The palette keys `cap` (white), `pop` (violet), `back2`, `back3` (deck mint), `back4`, `back5`, `glowNeon`, `oreNeon`
are used by name. No colour is in the pink band (hue 330 to 25 at C 0.08 or more). No part colour is near black: the
darkest is the violet (luminance 0.151). The dig colours are the palette's (the scripting session's dirt uses them).

**Accents:** one family besides the mint wall family and the cap white: the violet and its pale tints (pale lilac,
foam shade). Teal is the wall's hue, darker. No other biome's accent appears (Ember's orange is only the drain's light,
not a part).

### 5.4 The value ladder (bright biome: the lead is the lightest mass)

Oklab L, model (no lighting): foam white **0.980** (the lead) > water 0.943 > deck tops 0.911 (calm: C 0.050) > pale
lilac 0.899 > foam shade 0.859 > **wall 0.846** > dark square 0.750 > ledge shade 0.708 > teal 0.601 > violet 0.558
(tub, plug, two bottles, bath bombs: the saturation). Client: dirt about `#6C6051` (0.496), the crust's underside about
`#5F5045` (0.443).

- The foam stands 0.134 over the wall it is seen against, and it is the biggest light mass in every stop and fall frame.
- The heroes are a step from the wall by value (white bottles, the white tap) or by saturation (violet plug and
  bottles, C 0.215 against the wall's 0.109).
- Floors are the calmest colour (C 0.050). Calm is not pale here because the floors are never the background of the
  lead in a stop: they are edge-on or under the dirt.
- Phones below quality 4: no shadows. The ladder above carries the read; the lilac under-balls give the heap its
  shading without them.

### 5.5 Neon

- `glowNeon` (near white): the skylights' discs, the falls' and the stream's core strips (3 wide), the pools' glowing
  middles, the teal head's seven holes. It renders blown white; each piece is small or a thin strip.
- `oreNeon` (violet): the crown's bath bomb only, the one violet glow (the Fizz Gem's colour, so the reward and the
  lead share it). Uncalibrated under this preset: a chart row in the build check (section 22).

---

## 6. The lead: the Overflowing Tub in three sections

The lead's frame is `Kit.frame(cfg, 180, 110, L.bottom)`: "along" is +X (clockwise, so west at the south), "in" is +Z
(toward the pit, north), heights are band studs. All of it is one `Atomic` model `OverflowingTub` (about 70 parts),
`Element = "lead"`, and every part carries `Section = "low" | "mid" | "high"`.

### 6.1 Low: the tub, its feet and the spill (level III)

| piece | shape | where (along, up, in) | size | colour |
|---|---|---|---|---|
| feet x4 | balls | (+-20, 5, +-9) | d 10 | pop |
| body | box + 2 upright cylinders at along +-16 | +8 to +34 | box 32 x 26 x 24; cylinders d 24 | pop |
| rim top | box + 2 discs at +-16 | +33 to +38 | 32 x 5 x 26; d 26 | cap |
| rim rolls | 2 cylinders along the long sides; each end 4 chord cylinders and 5 joint balls on radius 13 | centre +35.5, in +-13 | d 6 | cap |
| spill over the rim | balls | (0, 44, -1, d 34), (19, 41, 2, 26), (-19, 42, -2, 26), (30, 30, 6, 14), (-30, 31, -4, 14), (6, 33, 14, 16), (-11, 31, 15, 12) | | cap |
| drips down the front | balls half sunk in the face (in 11 to 12.5) | (6, 24, d 9), (7, 16, 7), (-11, 23, 8), (-24, 26, 7), (24, 22, 8) | | cap |
| spill on the deck | balls with centres at +1 to +3 (domes) | (36, 3, 10, d 14), (-20, 2, 18, 12), (-4, 2, 22, 12), (14, 1, 20, 10) | | cap |

The tub is 56 long, 24 wide and 38 to the rim's top: a deep giant's soaking tub. Its rim shows at every level III stop
(the shallowest, +32.667, is under the rim's top), and its feet at the deepest (`stops_v4.txt`: "tub feet (0.43,
0.32)" at +1). The bible's tub stood on a deck at +8 with no height given; the rim at +38 is the change.

### 6.2 Middle: the widest lobes (level II)

Balls (along, up, in, d), cap white: (0, 66, -9, 38), (19, 60, -6, 28), (-19, 61, -10, 28), (11, 78, -14, 26),
(-13, 79, -16, 24), (25, 51, -12, 18), (-25, 50, -14, 16). The **mid bath bomb**, violet (pop, not Neon), half sunk in
the front of the lobe at (11, 78): (11, 78, -1.5, d 9), with violet fizz. The heap is 66 wide here (+-33), its
widest.

### 6.3 High: the crown (level I)

Balls: (0, 93, -18, 28), (10, 100, -20, 20), (-9, 102, -19, 20), (0, 106, -18, 20): the crown's top at **+116**, 28 to
36 wide, leaning back to ring 128 to 140 over the shelf. The **crown's bath bomb**: (0, 113, -18, d 10) in `oreNeon`,
top at +118 (2 under the ceiling), with violet fizz and a violet light.

### 6.4 Shade, bubbles and lights

- Four `foamShade` under-balls, each 0.8 of its lobe and 0.22 of its diameter lower, so only a crescent shows under
  the lobe: (0, 58, -9, 30), (0, 87, -18, 22), (19, 54, -6, 22), (-19, 55, -10, 22).
- Six small bubbles (balls d 3 to 5, cap) on the heap's surface.
- Lights (`Biome.light`, bulbs seated inside a lobe or the bath bomb): a cool white light in the mid lobe (range 32,
  brightness 0.6, glow colour) and a violet light at the crown's bath bomb (range 16, brightness 1).

### 6.5 What the cut does to it

The heap's balls overlap into one mass from +27 to +116, so a stop at any height cuts it into domes: foam rising out
of the ground. At level III the dirt cuts the tub's body (a violet tub sunk in the ground, its rolled rim above) and
the deck spill (small domes). At level II it cuts the middle lobes; at level I the crown. Nothing thin is cut.

---

## 7. The heroes

### 7.1 Bottle Huddle (left, on the shelf, ring 136)

| bottle | angle | height | colour | cap |
|---|---|---|---|---|
| B1 | 134 | 58 (to +100.7, pump to +101.7) | cap white | violet pump head (box 4 x 3 x 8 and a spout) |
| B2 | 140 | 46 | pop violet | white dome (ball d 8) |
| B3 (tipped) | 146 | lying radially on the shelf: base against wall II (ring 143), shoulder at the lip (ring 129), neck over the lip to ring 124 | pop violet | |
| B4 | 152 | 52 | pale lilac | white dome |
| B5 | 158 | 38 | pale lilac | violet pump |

One white bottle only, the tallest and farthest from the heap: the white next to the lead stays the foam's.

Each standing bottle: a body cylinder d 14 from the shelf, a shoulder ball d 14, a neck d 6 x 6, its cap, and a round
mint label (a disc d 9, axis into the bottle's front, 0.6 proud; no words). One `Atomic` model with the soap fall.
A white light on B2's shoulder (range 24, brightness 0.5). From level I stops the caps show at x 0.12 to 0.18; from
level II the bodies at x 0.19 to 0.24.

**The soap fall:** from B3's mouth (ring 124, +49.7) down wall III's face at 146 (a violet slab 9 wide, 3 thick, its
back 0.5 off the face, from +0.4 to +46.7, `Biome.onWall`), into a violet puddle on the deck (a disc d 16, 1 thick, at
ring 118) with two white soap bubbles (balls d 5). Wall-mounted: the dirt cuts it at the wall's foot.

### 7.2 Big Tap and the cascade (right, 209)

- **The tap** in the arcade's arch on side 210, at 209 (along -2.8, inside the arch's opening, which is 25 wide): a
  flange (a pale lilac disc d 14) on the opening's panel, the body (a white cylinder d 12 from the panel's face, 2.6
  out from the wall, to ring 148 at +104), two cross handles at along +-8 from the tap, +112 (a white stem d 3 and a
  ball d 8: one mint, one violet), the spout (an elbow ball d 8 at ring 147, a down pipe d 8 to +97). Handles 8 under
  the ceiling. The tap starts on the panel's face, so it does not sink into the arch's model.
- **The stream:** water, 8 along x 6 (rings 144 to 150), from +97 to the basin's water at +89.3, with a `glowNeon`
  core strip.
- **The gallery basin** (209, ring 151): a white rim cylinder d 14 (rings 144 to 158), 4 tall on the gallery floor, a
  water disc, three foam balls.
- **Wall II's fall:** on wall II's face at 209 (along -2.5 on side 210): a water slab 12 wide, 1.5 thick, from +44.667
  to +85.333, a core strip 3 wide, three foam balls (d 7) at its top under the gallery's lip.
- **The shelf pool** (209, ring 136): a white rim d 14, 3 tall; three foam balls (d 8).
- **Wall III's fall:** on wall III's face at 209 (along -2.2): 12 wide, from +0.4 to +42.667, a core strip, three
  foam balls at its top.
- **The deck pool** (209, ring 116): a white rim d 18, 3 tall; three bubble domes (back2 balls d 8 to 12, centres +1).
- One `Atomic` model `BigTap` (about 45 parts). Lights: a cool light at the shelf pool (range 22, brightness 0.7) and
  one at the basin (range 18, brightness 0.6).

The cascade stops on all three level lines, so it is a level ruler too (section 13). Its pale water reads on the
mint wall by its white foam at every step and its glowing core, not by its own colour (0.119 from the wall).

### 7.3 Great Plug and its drain (left, low)

- **The plug** (156, ring 104): a violet rubber plug, two stacked cylinders (d 24 under d 20, 18 tall together),
  tilted 15 degrees outward as if just pulled and dropped, its lowest rim edge on the deck (`Biome.leaning`'s rule)
  and its back (ring 118.4) clear of the soap bars; a handle on top (a bar cylinder d 4 on two short posts). Its top
  at about +26: seen at level III stops at x 0.33 to 0.36.
- **The drain** (136, ring 84): a white rim ring (cylinder d 26, 1.2 tall), a teal grate disc d 20, seven round holes
  (ledge-shade discs d 3, 0.2 proud). Flat: always under the dirt in a stop; seen in the pass-through. It stands east
  of the soap fall, so in the stop frames its steam, the violet fall and the plug are three separate columns (x 0.17
  to 0.23, 0.25 to 0.28 and 0.33 to 0.36).
- **The chain:** fourteen white balls d 2.4 from the handle to the drain's rim, lying on the deck in a slack curve.
- **The warm light** 2 studs under the grate: range 18, brightness 1.6, colour (255, 170, 110). The only warm note,
  and no warm part. It lights the plug's underside and the soap steps beside it.
- **The steam plume** rises from the grate to the ceiling (section 16): out of the dirt at every level III stop.
- One `Atomic` model `GreatPlug` (about 25 parts).

---

## 8. The south wall in three sections, alcoves and animal spots

### 8.1 Wall III, the soap steps (ring 128, level III)

- The framework's cliff: mint, soft tile.
- **Soap courses** (two per side, +16 to +26 and +28 to +38, on `Biome.onWall` frames):
  - full sides 105, 135, 225 and 255: one bar per course, 24 long (a box 14 x 10 x 4 and two cylinders d 10, axis into
    the wall, 4 long, at its ends), the two courses staggered 4 along (they span +-16 of the side's +-16.85);
  - short bars (12 long: a box 2 x 10 x 4 between the two cylinders) right of each fall: side 150 at along +6 (right
    of the soap fall) and side 210 at along +10.5 (right of the cascade);
  - none on 120 and 240 (the pipes), 165 to 195 (behind the lead; the heap's side lobes reach ring 124.9 there) or
    under the plug.
  - Colours alternate pale lilac and deck mint (back3); no white, so the foam stays the lightest thing. Two suds balls
    (d 6, cap) on each top bar. One `Atomic` model per side.
- Courses are 12 studs apart: at the frontier's speeds (59 to 21 studs a second) the camera moves 1 stud a frame or
  less, and at a later pass-through (160 studs a second) 2.7, under a quarter of the period, so they do not strobe.

### 8.2 Wall II, the tile wall (ring 144, level II)

- Mint, soft tile. The cascade's fall at 209.
- **Story groups** (FIX3 Rule 2: one big piece, two middle, a few small, on a round-edged white ledge: a box 2 tall,
  8 deep, with cylinder ends d 8), on `Biome.onWall` frames, ledges at +56, each on one flat side:
  - **Bottle Racks** (124, side 120 along +2 to +18, ledge 16 long): one big dome bottle (d 8, 18 tall, violet), two
    middle pump bottles (d 6, 12 tall, white and pale lilac), three small (d 4, 6 tall);
  - **Towel Shelf** (214.5, side 210 along +4.3 to +18.3, ledge 14 long, 1.8 clear of the fall): one stack of three
    rolled towels (d 6: violet, pale lilac, white), two small rolls (d 4), a soap dish with a bar;
  - **Soap Dish Ledge** (244, side 240 along +2 to +18, ledge 16 long): one big soap dish (d 12) with a pale lilac bar,
    two middle dishes, a few bubbles.
- **Warm pipes** at 120 and 240, the sides' middles (section 9).
- From level II stops the Towel Shelf sits at x 0.72 to 0.76 (16:9) and the Bottle Racks at x 0.05 (10-stud animals).

### 8.3 Wall I, the arcade (backdrop, ring 160, level I)

One arch per side, 24 in all (the backdrop runs all round). On `Biome.onWall` frames at each side's middle:

| part | shape | where | size | colour |
|---|---|---|---|---|
| piers x2 | box | along +-14, +85.333 to +101 | 3 x 15.667, 2.8 proud | cap |
| moulding | disc (cylinder, axis into the wall) | centre +101 | d 30, 1.5 proud | cap |
| the head's sky | disc | centre +101 | d 26, 2 proud | back3 (pale steam) |
| far dome | disc | centre +101 | d 14, 2.3 proud | back4 |
| two small far domes | discs | along +-7.5, centre +101 | d 7, 2.3 proud | back5 |
| the opening | box | along 0, +85.333 to +101 | 25 x 15.667, 2.6 proud | back5 (deep mint) |

The opening stands prouder than every disc, so the discs' lower halves hide behind it and the domes rise from its top
edge as half-discs; the piers, prouder still, hide the moulding's lower ends. Read: a white round-topped arch, a pale
steamy sky in its head, far domes rising from a deep mint hall: "the far halls painted in the arch heads" (bible), from
+86 to +116. The sky is back3 (L 0.911), not back1 or back2 (0.995, 0.961): the arches flank the crown in every level
I stop, and the foam must stay the lightest thing there. The tap sits in the arch on side 210. Eight parts an arch;
each arch one `Atomic` model.

### 8.4 Alcoves and animal spots (12)

Levels III and II: round portholes at a side's middle, each a white ring disc d 14 (0.6 proud), a ledge-shade recess
disc d 11 (0.8 proud) and a round-edged white ledge (a box 10 x 1.6 x 4 with cylinder ends d 1.6) under it holding the
`AnimalSpot` marker (tagged and attributed as `Biome.alcove` does: `Biome`, `Where = "alcove"`, `LF_AllowFloat`).
Level I: the arcade has no wall between its arches, so its spots lie on round bath mats on the gallery floor (a
pale lilac disc d 8, 0.4 thick; `Where = "gallery"`, as the other biomes mark theirs `"lower terrace"`). All in the
quiet arc:

| level | where | height | angles |
|---|---|---|---|
| III | wall III (ring 128), porthole | ledge top +12 | 45, 75, 285, 315 |
| II | wall II (ring 144), porthole | ledge top +56 | 30, 90, 270, 330 |
| I | gallery floor, bath mat, ring 152 | +85.333 | 75, 105, 255, 285 |

12 spots, inside the 8 to 12 the checks want. The bible's "four spots by the pools" are dropped: the deck is always
under the dirt.

---

## 9. Flow features

1. **The cascade** (7.2): tap, stream, gallery basin, wall II's fall, shelf pool, wall III's fall, deck pool, at 209.
2. **The violet soap fall** (7.1) at 146, from the tipped bottle to its puddle.
3. **The drain's steam plume** (7.3): particles from the grate to the ceiling; no part.
4. **Two warm pipes** at 120 and 240, white (d 3) with mint joint balls (d 4) at every bend: up wall III, along the
   shelf, up wall II, along the gallery, up the backdrop into the ceiling. Wall-mounted (1.5 off the faces). Steam
   puffs at the two upper bends of each. They mark the seen arc's ends: the fall frame shows the one at 120 on its
   left edge; the stop frames have both at or just past their edges (the 240 one under the HUD on 16:9).

---

## 10. The ceiling, floating and hanging

- **Ceiling:** the slab's underside in the wall's mint with the soft tile (`ceilingTile`). From the stops it is seen
  only beyond the pit's edge at grazing angles (level I, and level II with a 10-stud animal); over the pit the client's
  crust covers it.
- **Skylights (8):** a white rim disc d 14 (0.6 thick) flush under the slab, a `glowNeon` disc d 11 under it. Seen arc
  140 / r144, 220 / r146, 236 / r104; quiet 30, 90, 270, 315 and 345 (r 100 to 140, none over the landing). None from
  150 to 210: the crown's sky stays plain mint.
- **Shower heads (6):** a head (an upright disc 3 thick, turned 15 degrees toward the pit) on a curved white pipe d 1.5
  (a vertical run from the slab, an elbow ball d 2.5, a short run to the head). White heads d 14, faces plain;
  **the teal head d 24** with seven `glowNeon` holes (d 2). Lowest point +111 or higher. Seen arc: teal 148 / r122,
  white 132 / r100, 214 / r112, 228 / r136; quiet 60 / r110 and 300 / r110. Droplets under each.
- **Foam puffs (5):** clusters of three white balls (d 8 to 12) whose tops sink 1 stud into the slab, lowest point
  +111 or higher. Seen 124 / r126 and 240 / r120 (with a small violet bath bomb d 5); quiet 45 / r120, 300 / r120 and
  330 / r110. None from 150 to 210.
- **Nothing floats loose.** Every hung piece carries `LF_AllowFloat` and touches the slab. Big bubbles are half-sunk
  domes in the pools; rising bubbles are particles.
- **The +111 rule** (3.2, rule 3): the highest stop's dirt is at +109.97.

---

## 11. The fall view: what reads at 0.5 to 3 s

From 10 above the shovel, 14 north of the axis, 37.6 degrees down, 0.5 to 3 s per biome (all numbers computed, frames
`v4_fall_*`, `v4_pass_cam80`):

1. **"Mint bathhouse" in a glance.** Outside the dirt and the shovel, the level III fall frame at camera +94 is about
   half mint family (walls, shelf top, soap courses, the cascade), a quarter white (the heap, the lips) and a quarter
   the huddle and the violet pieces (bottles, plug, tub, soap fall). Round shapes everywhere; a tub under a heap of
   foam in the middle; water falling down tiled steps on the right. Nothing else in the pit is mint and white.
2. **The white foam from above.** The crown's top cannot be seen (section 1.2). What reads from above is the heap itself,
   straight ahead under the shovel: at camera +94 the frame holds the lead from the dirt up to +88 (7.3% of the frame,
   the biggest single light mass), and it shrinks from the top as the camera falls. Its white tops face the camera's
   top light. The violet bath bomb at +78 and the tub's violet body under the white rim are the accents in it. I
   recommend keeping the crown at +116 for the level I stops (the only view that can show it), rather than lowering
   the lead to about +84 (open question 2).
3. **The terrace rings as the three levels.** At a level III stop's fall: the shelf's white lip and deck-mint top as a
   ring across the frame's top third, wall II above it, wall III's soap courses below it, and the dirt (the current
   level) under that. At a level II stop the gallery's lip is at the top edge. In a pass-through all three lips show
   as nested rings (the deck's pit edge, the shelf, the gallery).
4. **The south wall's lower section ahead:** wall III with its soap courses and the two falls (violet left, pale
   right), the huddle's bodies on the shelf.
5. **Fine clutter:** nothing in the seen arc's walls is under 4 studs except the plug's chain, the suds and the label
   discs. Courses and lips are horizontal and 12 or more studs apart.

**What does not read:** in a level I stop's fall the frame is dirt (96%), and in a level II stop's fall 88 to 91%.
That is the client's ground at the stop, under a camera that never reaches full offset (level I) or sees the band only
above the stop (level II). The world cannot change it.

---

## 12. The stop poses (one per level; animals of 4 and 10)

Rows and columns in screen fractions (0,0 top left), 16:9; `stops_v4.txt` has every stop and the phone. "Strip" is
the world between the HUD's top band (0.12) and the dirt's far edge.

### Level I (+110, +98.2, +86.3; dirt to ring 160)

| stop | strip | left | centre (behind the animal) | right |
|---|---|---|---|---|
| +110, animal 4 | 0.12 to 0.33 | teal head (0.28) | **crown and bath bomb** (0.50, 0.29 to 0.31) | tap handles (0.71) |
| +98.2, animal 4 | 0.12 to 0.33 | towel (0.09), bottle caps (0.13), teal head (0.27) | **crown** (0.24), arch heads (0.40) | tap (0.71) |
| +86.3, animal 4 | 0.12 to 0.33 | towel, caps, teal head | **crown** (0.16 to 0.17), arch heads | tap handles and spout (0.71) |
| +98.2, animal 10 | 0.12 to 0.47 | towel (0.14), caps (0.18), teal head (0.30) | **crown** (0.38 to 0.39), arches | tap (0.69) |

At +110 the world is a 10-stud slot under the ceiling: the crown's top with its glowing violet bath bomb, two shower
heads, the tap's handles. The crust's underside fills the frame's top (15% for a 4-stud animal, 31% for a 10-stud).

### Level II (+75.3, +59.5, +43.7; dirt to ring 144)

| stop | left | centre | right |
|---|---|---|---|
| +75.3, animal 4 | bottle caps (0.11), towel (0.07) | **crown's base (0.28), mid bath bomb (0.54, 0.32)**, gallery lip (0.29) | tap (0.71, 0.14 to 0.22) |
| +59.5, animal 4 | bottle bodies (0.20) | **crown's base (0.19), mid bath bomb (0.23), widest lobe (0.30)**, gallery lip (0.21) | cascade (0.71), Towel Shelf (0.75) |
| +43.7, animal 4 | bottle bodies (0.19) | **widest lobe (0.19), heap's base (0.34)** | cascade (0.71), Towel Shelf (0.76) |
| +59.5, animal 10 | Bottle Racks, bodies, caps, towel, teal head | crown (0.20) to widest lobe (0.44), gallery lip | tap (0.69), cascade (0.68), Towel Shelf (0.72) |

### Level III (+32.7, +16.8, +1; dirt to ring 128)

| stop | left | centre | right |
|---|---|---|---|
| +32.7, animal 4 | bottle bodies (0.18) | **heap's base (0.27), tub rim (0.31)**, shelf lip (0.28) | cascade (0.72), Towel Shelf (0.77) |
| +16.8, animal 4 | steam (0.17), soap fall (0.26), plug (0.34) | **heap's base (0.15), tub rim (0.20), tub body (0.32)**, shelf lip (0.19) | cascade's lower fall (0.70) |
| +1, animal 4 | soap fall (0.25), plug top and foot (0.35) | **tub body (0.21), feet (0.43, 0.32)** | cascade, deck pool's bubble domes (0.70, 0.31) |
| +16.8, animal 10 | bottle bodies, soap fall, steam, plug | crown's base (0.14) down to the tub body (0.46) | both falls (0.68), Towel Shelf (0.73) |

**Every stop has the lead's own section at the centre, a left hero and a right hero inside the strip.** The 10-stud
animal hides the lead's middle (it is 7 wide at 24 studs) and the lead shows either side of it. On a 2.17:1 phone the
same pieces sit nearer the middle (the right hero at x 0.65 to 0.72) and the HUD covers less of the right side.

The two heroes stand at 134 to 158 and 209, not the brief's 140 and 220: at 220 the right one would sit under the
HUD's right fifth (from about 218 degrees on 16:9).

---

## 13. Level marks

1. **Three lips**, rings round the whole band: each cap's pit edge is a 2-stud white lip with a 3-stud white front over
   a 1-stud ledge-shade band (`capTop`, `capLip`, `ledgeShade`), so each reads as a step with a shaded front. From a
   level III stop the shelf's lip (+42.667) is in the strip at rows 0.19 to 0.43; from level II the gallery's
   (+85.333) at 0.12 to 0.43. In the fall they are rings; in a pass-through all three nest.
2. **Three walls, three looks:** soap courses (III), tile with groups and portholes (II), arches (I). Where the wall
   changes, the level changes.
3. **The cascade's pools sit on the three lines** (deck, shelf, gallery), so the water steps once per level.
4. The pipes' mint joint balls sit on the lips.

---

## 14. The kit and the props

`Art.blocks` builds boxes only, so this biome builds its kit with its own rows: `{ name, shape, sx, sy, sz, x, y,
z, colour key, options }`, `shape` one of `"box"`, `"ball"` (sx is the diameter), `"cyl"` (sx the length along the
axis, sy the diameter; `axis = "x" | "y" | "z"`). `y` is the bottom, as in WorldConfig's rows. The generator fills
`Art.kitFolder("SudsySprings")` itself; `Biome.groups` and `Art.place` then work unchanged.

| kit model | rows (summary) | size |
|---|---|---|
| `RolledTowel` | a cylinder d 8, 7 long (axis x) and an end disc d 6 in white (the roll's spiral) | 7 x 8 |
| `TowelStack` | three rolled towels in a pyramid, violet, pale lilac, white | 14 x 15 |
| `SoapBar` | a box 8 x 4 x 6 and two cylinders d 4 (rounded ends) | 12 x 4 |
| `SoapDish` | a white cylinder d 12, 2 tall, and a pale lilac SoapBar | 12 x 6 |
| `BathStool` | a seat cylinder d 8, 2 tall, on a cylinder d 6, 5 tall (pale lilac or violet) | 8 x 7 |
| `WashBucket` | a white cylinder d 14, 12 tall, a mint band d 14.4, 2 tall | 14 x 12 |
| `PoolSmall`, `PoolBig` | built in code: a white rim cylinder, a water disc, a `glowNeon` middle disc, 1 or 2 bubble domes | d 16 / 18 |

Groups (`B.groups`, `B.placements`, terrace 1 = deck, 2 = shelf, 3 = gallery):
- deck: `PoolCorner` (a pool, two stools, a towel) at 120 / r100 and 234 / r86; `BucketCorner` (a bucket, a stool)
  at 218 / r98, a stool at 200 / r92; quiet `PoolCorner` at 90 / r96 and 270 / r96;
- shelf: a `SoapDish` at 198 / r137;
- gallery: `TowelStack` at 165 / r152 and 195 / r152 (behind the crown's sides).

---

## 15. The backdrop

`backdrop = { ring = 160, bands = { { 104 / 3, "cliff", tile = true } } }`: one tiled mint band from the ceiling down
to the gallery (34.667, which meets `BiomeBuild`'s check that the bands reach the last terrace). The arcade (8.3) is
its relief. The bible's backdrop bands appear only in the arch heads (back3 to back5); back1 and back2, the two
lightest, are not used, so the foam keeps the top of the value ladder.

---

## 16. Particles and lights

**Particles (27, cap 40; `Biome.emitter`; built-in textures only: `rbxasset://textures/particles/smoke_main.dds` and
`sparkles_main.dds`, no new asset ids):**

| what | emitters | host | notes |
|---|---|---|---|
| bubbles rising off the heap | 3 (low, mid, high) | a lobe each | white, small (0.6 to 1.2), slow (3 to 6), lifetime 2 to 3 |
| violet fizz | 2 | the two bath bombs | sparkles, pop, short (0.5 to 1 s) |
| the drain's steam plume | 2 | the grate (a dense low puff; a tall thin column) | speed 22 to 30, lifetime 3 to 4: fills 100 studs in 4 s, so a fresh stream-in does not show a half plume for long |
| pool steam | 3 | the cascade's three pools | soft, low |
| pipe steam | 4 | the pipes' upper bends | puffs |
| foam steam | 1 | the crown | thin, white |
| droplets | 6 | under each shower head | small, falling, short |
| splash | 2 | the feet of the two falls | white, short |
| deck pools' bubbles | 2 | the two seen pools | |
| fizz at the ceiling puff | 2 | the puff with a bath bomb, the teal head's face | sparkles |

**Lights (6 mine + the landing's 1 = 7; shadows off; every bulb seated on a part; all on the lead and heroes):**

| light | where | range | brightness | colour |
|---|---|---|---|---|
| crown | in the crown's bath bomb | 16 | 1.0 | violet (pop) |
| heap | inside the mid lobe (0, 66, -9) | 32 | 0.6 | glow |
| huddle | on B2's shoulder | 24 | 0.5 | glow |
| shelf pool | at the cascade's shelf pool | 22 | 0.7 | glow |
| basin | at the gallery basin | 18 | 0.6 | glow |
| drain | 2 under the grate | 18 | 1.6 | warm (255, 170, 110) |

---

## 17. The ambience preset (snippet `research/phase3/impl/b05_ambience.luau` in stage 2)

"SudsySprings", from the vault's "Bright cartoon" under the underground rule (no global shadows, sun overhead,
ambient carries the walls), tuned into a steam bath. Appended after "GlowCircuit" in `Ambience.order`.

```lua
SudsySprings = {
	lighting = {
		ClockTime = 12, GeographicLatitude = 23.5,
		Brightness = 1.1, -- Wafer Cliffs' level (1.15), a touch lower: the foam is whiter than the cake
		Ambient = Color3.fromRGB(212, 226, 222), OutdoorAmbient = Color3.fromRGB(212, 226, 222), -- cool white
		ColorShift_Top = Color3.fromRGB(240, 250, 255),
		ColorShift_Bottom = Color3.fromRGB(64, 86, 80), -- the ceiling's underside stays mint, not grey
		EnvironmentDiffuseScale = 0, EnvironmentSpecularScale = 0, ExposureCompensation = 0, GlobalShadows = false,
	},
	atmosphere = { Density = 0.18, Offset = 0.05, Color = Color3.fromRGB(226, 246, 238), Decay = Color3.fromRGB(160, 214, 196), Glare = 0, Haze = 0.5 },
	grade = { Brightness = 0, Contrast = 0.06, Saturation = 0.05, TintColor = Color3.fromRGB(248, 255, 252) },
	bloom = { Intensity = 0.45, Size = 24, Threshold = 1.1 },
},
```

- The haze is thin: the far walls are at 140 to 175 studs from the stop camera and must stay mint, never wash to
  white or cream (bible).
- The bloom threshold is over 1, so only Neon and the foam's sunlit tops glow, not every white face.
- The grade's contrast is low (0.06): the mint stays calm and the violet carries the saturation.
- Steam is particles, not fog.

---

## 18. Streaming

- **The server streams the band in at the throw** (`DiveService.streamDrop`: `RequestStreamAroundAsync` round each
  crust's bottom on the axis and round the stop). Round biome 5's ceiling point, the farthest part of this band is
  sqrt(168^2 + 120^2) = 206 studs away (the slab's outer ring at the bottom), and from a stop point on the axis at most
  211. So a `StreamingMinRadius` of 211 or more brings the whole band in with one request; the CP2 setting (320) does.
  At `Dev.streaming`'s default of 64 only the pit's middle would come.
- **Atomic models** (`ModelStreamingMode = Atomic`, set by the generator): `OverflowingTub`, `BottleHuddle`, `BigTap`
  (with the cascade), `GreatPlug` (with drain and chain), every `Arch`, every `ShowerHead`, every `FoamPuff`, every
  `SoapCourse` side, every story group. A fast fall then shows each whole or not at all, never a tub without its foam.
- **The shell** is `BiomeBuild`'s folders (parts stream one by one). A late wall leaves a hole in a ring for a frame;
  the world session may wrap the biome's shell folders in Atomic models (open question 8).
- **Particles** start when their host streams in. The plume and the pool steam use short lifetimes and fast speeds, so
  they fill within about 4 s.
- **GroundFill** fits to whatever has streamed in when the show starts; a wall that arrives late only means more dirt
  behind it (hidden). Nothing to do.

---

## 19. The budget estimate (computed, `budget.py`)

| | parts |
|---|---|
| shell: slab 76, trim 117, terrace 1 225 (lip, calm top, shade), terraces 2 and 3 240 each (cliff, lip, top, shade), backdrop 24, landing 22, markers 28 | 972 |
| lead: tub 30, foam 39 | 69 |
| Bottle Huddle and soap fall | 35 |
| Big Tap and cascade | 41 |
| Great Plug, drain, chain | 27 |
| wall III soap courses (4 full sides and 2 short x 2 courses x 3) and suds | 48 |
| wall II groups and the pipes | 60 |
| the arcade (24 arches x 8) | 192 |
| alcoves and spots (8 portholes x 5, 4 bath mats x 2) | 48 |
| ceiling: skylights, shower heads, foam puffs | 79 |
| shelf and gallery props; deck props | 39 + 50 |
| light bulbs, particle hosts | 18 |
| **total** | **about 1,680** |

Instances: about **2,100** (21% of 10,000): parts, about 270 textures (the shell's tiles), about 90 models, 12
folders, 27 emitters, 7 lights, 10 name-plate GUIs. CP3a's biomes measured 2,649 to 3,478; this one is lighter
because the quiet arc is plain. Lights 7 (of 12). See-through parts: 0. Scripts: 0.

---

## 20. Config: the keys and structure (representative; the full `gen/ConfigB05.luau` comes in stage 2)

```lua
return {
	index = 5, key = "SudsySprings", name = "Sudsy Springs", folder = "B05_SudsySprings", seed = 505,
	strongTile = false, ceilingTile = true,
	terraces = {
		{ floor = 0.4, inner = 64, outer = 128 }, -- pool deck, level III's floor: 0.4, not 0 (the bottom cap's top plane)
		{ floor = 128 / 3, inner = 128, outer = 144 }, -- bath shelf, on line II/III
		{ floor = 256 / 3, inner = 144, outer = 160 }, -- tile gallery, on line I/II
	},
	capTop = "back3", capLip = 2, capTopTile = { 1, 2, 3 }, ledgeShade = { height = 1, color = "ledgeShade" },
	landingColors = { deck = "back3", trim = "cap", post = "teal", rail = "cap" },
	backdrop = { ring = 160, bands = { { 104 / 3, "cliff", tile = true } } },
	trim = { { 2, "cap" }, { 4, "cliff", tile = true }, { 2, "back3" } }, -- under the client's crust in the drop
	nameSides = { 6, 12, 18 },
	lead = { angle = 180, ring = 110 }, -- BiomeReveal reads lead.angle
	-- the drop's numbers this biome is designed for (GameConfig.Drop, Levels, Dive.denMargin; GroundFill): for the cut check
	drop = { stops = { { 1, 32.667 }, { 43.667, 75.333 }, { 86.333, 110 } }, reach = { 128, 144, 160 }, thin = 6, wallGap = 3 },
	hangFloor = 111, -- the lowest point of anything hung
	colors = {
		ceiling = Color3.fromRGB(134, 227, 184), -- the wall's mint, tiled
		plate = Color3.fromRGB(244, 250, 247), plateText = Color3.fromRGB(63, 146, 120),
		paleLilac = Color3.fromRGB(229, 214, 249), -- bible: the accent's hue, L 0.899; 0.135 from Crystal Falls' accent
		foamShade = Color3.fromRGB(210, 204, 232), -- replaces the bible's lilac #D0AAFC (Crystal Falls' accent); L 0.859
		water = Color3.fromRGB(212, 245, 231), -- L 0.943
		ledgeShade = Color3.fromRGB(93, 181, 146), -- L 0.708, under every lip; porthole recesses
		teal = Color3.fromRGB(63, 146, 120), -- bible's deep teal, L 0.601
		warmLight = Color3.fromRGB(255, 170, 110), -- the drain's light only, never a part
	},
	tub = { feet = { { -20, 5, -9 }, ... }, foot = 10, body = { 8, 34 }, size = Vector3.new(56, 0, 24), rim = { 33, 38 }, roll = 6 },
	heap = { low = { { 0, 44, -1, 34 }, ... }, drips = { ... }, spill = { ... }, mid = { ... }, high = { ... }, shade = { ... }, bubbles = { ... } },
	bombs = { { 0, 113, -18, 10, neon = true }, { 11, 78, -1.5, 9 } },
	huddle = { ring = 136, bottles = { { angle = 134, height = 58, color = "cap", cap = "pump" }, ... }, tipped = { angle = 146, ... } },
	soapFall = { angle = 146, width = 9, puddle = { ring = 118, d = 16 } },
	tap = { angle = 209, at = 104, off = 2.6, body = { 12, 10 }, handles = { y = 112, along = 8, d = 8, colors = { "cliff", "pop" } }, spout = 97 },
	cascade = { angle = 209, basin = { ring = 151, d = 14 }, shelfPool = { ring = 136, d = 14 }, deckPool = { ring = 116, d = 18 }, fallWidth = 12, core = 3, foam = 7 },
	plug = { angle = 156, ring = 104, tilt = 15, d = { 24, 20 }, height = 18, chain = 14 },
	drain = { angle = 136, ring = 84, d = 26, grate = 20, holes = 7, light = { range = 18, brightness = 1.6 } },
	soapWall = { sides = { 105, 135, 225, 255 }, short = { { 150, 6 }, { 210, 10.5 } }, courses = { 16, 28 }, bar = { 14, 10, 4 }, shortBar = 2, stagger = 4 },
	arcade = { spring = 101, moulding = { 30, 1.5 }, sky = { 26, 2 }, dome = { 14, 2.3 }, smallDome = { 7, 2.3, 7.5 }, opening = { 25, 2.6 }, pier = { 3, 2.8, 14 } }, -- { diameter or width, proud, along }
	wallGroups = { { "BottleRacks", 124, 16 }, { "TowelShelf", 214.5, 14 }, { "SoapDishLedge", 244, 16 } }, ledgeY = 56, -- name, angle, ledge length
	alcoves = { { 3, 45 }, { 3, 75 }, ... }, alcove = { ring = 14, recess = 11, ledge = Vector3.new(10, 1.6, 4), spot = Vector3.new(4, 0.4, 4) },
	pipes = { 120, 240 }, pipe = { d = 3, joint = 4, out = 1.5 },
	skylights = { { 140, 144 }, ... }, showerHeads = { { 148, 122, 24, "teal" }, ... }, foamPuffs = { { 124, 126 }, ... },
	kit = { RolledTowel = { { "Roll", "cyl", 7, 8, 0, 0, 0, 0, "paleLilac", { axis = "x" } }, ... }, ... },
	groups = { ... }, placements = { ... },
	particles = { bubbles = { rate = 6, lifetime = { 2, 3 }, speed = { 3, 6 }, size = { 0.6, 1.2 }, ... }, ... },
	lights = { crown = { range = 16, brightness = 1 }, ... },
	texture = { smoke = "rbxasset://textures/particles/smoke_main.dds", sparkle = "rbxasset://textures/particles/sparkles_main.dds" },
	atomic = true, -- set ModelStreamingMode = Atomic on the listed models
}
```

Outside my files (stage 2 snippets, exact old and new text for the world session):
- `WorldConfig.luau`: `Config.BuiltBiomes = 5`; `Config.B05 = require(script.Parent.ConfigB05)` with a banner comment;
  `Shared.nextMarker.neon[5] = { "orePart", 1 }` (a violet panel over Glow Circuit's last 12 studs).
- `BiomeAmbience.luau`: the preset and "SudsySprings" appended to `Ambience.order`.

---

## 21. The generator: outline and the hard parts

### 21.1 Outline (`gen/Biome05.luau`, `--!strict`, `-- Status: reviewed, not run (2026-12-02): CP3b.`)

```
B5.build(cfg) -> (root, markers)
  ctx = Biome.shell(cfg, B, root); Biome.landing(cfg, B, root, ctx)
  kit = roundKit(cfg, B, ctx.colors)            -- Art.kitFolder("SudsySprings") filled with ball / cyl / box rows
  folders Heroes, Props, Flow, Floating, Markers, Lights
  tub(...); heap(...)                           -- one Atomic model OverflowingTub, Section attributes
  huddle(...); soapFall(...)                    -- Atomic BottleHuddle
  tap(...); cascade(...)                        -- Atomic BigTap
  plug(...); drain(...)                         -- Atomic GreatPlug
  if not B.heroesOnly:
    soapWall(...); wallGroups(...); portholes(...); arcade(...); pipes(...)
    Biome.groups(cfg, B, ctx, kit, props)       -- deck, shelf, gallery groups
    alcoves(..., markers)                       -- 8 round portholes and 4 bath mats with AnimalSpots
    ceiling(...)                                -- skylights, shower heads, foam puffs (Floating)
    effects(...)                                -- emitters and lights
  every bulb LF_AllowFloat, LF_AllowOverlap (as Biome04)
  return root, Biome.markers(cfg, B, ctx)
```

### 21.2 Round parts

```lua
local function ball(parent: Instance, name: string, at: Vector3, d: number, look: any): Part
	local p = Kit.box(parent, name, Vector3.new(d, d, d), CFrame.new(at), look)
	p.Shape = Enum.PartType.Ball
	return p
end
-- A cylinder along `cf`'s X axis (Roblox cylinders run along X).
local function rod(parent: Instance, name: string, cf: CFrame, length: number, d: number, look: any): Part
	local p = Kit.box(parent, name, Vector3.new(length, d, d), cf, look)
	p.Shape = Enum.PartType.Cylinder
	return p
end
local UPRIGHT = CFrame.Angles(0, 0, math.rad(90)) -- X up: an upright cylinder
local INTO = CFrame.Angles(0, math.rad(90), 0) -- X along -Z of a Kit.frame: a disc on a wall facing the pit
```

A disc on a wall: `rod(m, name, Biome.onWall(cfg, angle, ring, proud / 2, y, along) * INTO, proud, d, look)` (the
disc's axis points out of the wall; its back face lies on the wall's face).

### 21.3 The rolled rim's ends

Each end is a half ring of radius 13 round the end cylinder's axis (along +-16): 4 chord cylinders d 6 between the 5
points at angles 0, 45, 90, 135 and 180 degrees on it, and a joint ball d 6 at each point. Chord k runs from P(k) to
P(k + 1); its frame is `CFrame.lookAt(mid, P(k + 1)) * CFrame.Angles(0, math.rad(90), 0)` (X along the chord), length
2 x 13 x sin(22.5 degrees) = 9.95.

### 21.4 The cut check (dev, prints a list, changes nothing)

```
B5.cutRisks(root, cfg): for every BasePart in Heroes, Props, Flow (not Floating):
  box = world-axis bounds; horiz = min(x extent, z extent)
  for each level k: (lo, hi) = B.drop.stops[k]; reach = B.drop.reach[k]
    if box spans a height in [lo, hi] (bottom < hi and top > lo) and its nearest point to the axis < reach
       and horiz < B.drop.thin and not wallMounted(part) and not part:GetAttribute("CutOK"):  report it
  wallMounted: the part's farthest face from the axis within B.drop.wallGap of ring 128, 144 or 160
for every BasePart in Floating: report it if its lowest point < B.hangFloor
```
Target: empty, except the tap's stream (tagged `CutOK`, listed in 3.2).

### 21.5 Others

- **The cascade's slabs** are boxes on `Biome.onWall(cfg, 209, ring, proud, y)` at rings 144 and 128; their core
  strips are 0.2 prouder; `fits()` (as Biome04's) asserts each stays on one flat side.
- **Atomic:** `model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic` on each listed model before parenting.
- **Overlaps:** the heap's balls overlap each other and the tub inside one model (allowed). Between models, the plan
  keeps 2 studs or more in plan (plug to the tub's east spill 4.5, plug's top to the heap's low east lobe 3.4, plug
  to the puddle 3.9, drain to the pool corner 4.1, deck pool to the bucket 8.6; the tilted plug's back reaches ring
  118.4, about 5.6 clear of the soap bars' faces at ring 124; the Towel Shelf is 1.8 clear of the fall); the bulbs
  carry `LF_AllowOverlap`.

---

## 22. Checks and acceptance

1. **World checks** (`WorldChecks.run` with `BuiltBiomes = 5`): dig cylinder 0 (nearest dressing ring 82), prop
   overlaps 0, unanchored 0, audit 0 floating (every hung piece `LF_AllowFloat`, touching the slab), markers:
   `BiomeNameplate` 5, `ElevatorStop` 1, `BiomeLanding` 1, `AnimalSpot` 12, `DigVolume` 1, pit boundary panels.
   The self-test still finds 8 of 8.
2. **Bottom cap:** no z-fighting on the deck at -656 (a capture from the pit's rim straight down at the deck with the
   dirt off), and none once biome 6 exists.
3. **Cut check:** `B5.cutRisks` empty except the tap's stream.
4. **Budget:** `budgetReport(root, "mobile")` under 10,000 instances (estimate 2,100), lights 7, emitters 27.
5. **The views,** captured by the world session from the game's poses (`cam.py` gives the CFrames):
   - fall frames for a level III stop (+16.8) at camera +94, +80 and +60, and for a level II stop (+59.5) at +90;
   - a stop in each level at the shallowest, middle and deepest stop with animals of 4 and 10, 16:9 and one phone
     frame per level, with GroundFill on;
   - acceptance: the stop frames show the lead's section at the centre and a hero each side inside the strip as in
     section 12; the fall frame at +94 shows the heap straight ahead and the shelf's ring.
6. **Neon:** a chart row for `glowNeon` and `oreNeon` under the preset (the crown's bath bomb must read violet, not
   white or pink).
7. **Rendered values** (desktop, then phone at quality 1): the wall's light squares about L 0.85 to 0.88 on vertical
   faces, the foam's lit side at least 0.10 over the wall behind it, the deck tops not lighter than the foam.
8. **BandTests.views:** for information only (its top, middle and bottom floors are not v2 views).
9. **Review:** an adversarial code review of `Biome05` before it runs.

---

## 23. Open questions for the world session or Max

1. **Floor 0:** terrace 1 at +0.4 with the shared cap (my default), or a `BiomeBuild` option for a thin cap on a
   band-bottom terrace so the deck is exactly +0? Either way nothing visible changes.
2. **The crown and the fall:** the crown's top (+116) and its bath bomb can never be in a fall frame (1.2). Keep them
   for the level I stops (recommended), or lower the whole lead to about +84 and lose level I's focal point?
3. **The stop camera (for the game-code chat):** 54 to 71% of every stop frame is the client's dirt, the HUD takes the
   top 12%, and the world gets 21% (4-stud animal) to 35%. Aiming the land pose at the animal's top instead of its
   middle, or tilting it about 10 degrees up, would roughly double the world's strip. At the shallowest level I stops
   the crust's underside also fills 15 to 31% of the frame; the land pose could hide the crust above it.
4. **The lilac:** the bible's `#D0AAFC` becomes `foamShade #D2CCE8` (5.2). The bible line should change.
5. **The compass pieces** (thermometer N, towel W, teal head E): retired as the brief says; the towel and the teal head
   move into the seen arc, the thermometer is dropped. Agreed?
6. **The quiet arc** (about 230 to 110 through north) is plain on purpose. Is any other camera (an elevator ride, a
   later menu shot) going to look north, so it needs dressing?
7. **`nextMarker.neon[5] = { "orePart", 1 }`:** a violet panel over Glow Circuit's last 12 studs (the other entries
   use `glowPart`; this biome's glow Neon is near white and would read as a light, not a biome).
8. **Streaming:** wrap each biome's shell folders in an Atomic model in `BiomeBuild`? And confirm the place's
   `StreamingMinRadius` is 211 or more.
9. **Bubbles:** only the built-in `sparkles_main` and `smoke_main` sprites are available without a new asset id, so
   rising bubbles read as small sparkles. A round bubble sprite would need a SlopLab asset.
10. **Ember Core's spec v002:** its band's top 3.6 studs under rings 64 to 128 hold my deck's cap (hidden inside its
    trim and slab). Nothing there should be seen from inside biome 6 either.

---

## 24. What changed against the bible (for the record and the bible's rebuild)

- **Cross-section:** as 2.3 (three terraces on the level lines, three walls).
- **The lead:** the tub's rim at +38 (feet 10, body +8 to +34), so it shows at every level III stop; a second, plain
  violet bath bomb at +78 in the heap's middle; the crown and its bath bomb (now Neon) unchanged at +116 / +118, so
  the lead is 116 studs from the deck (which moved down from +8 to +0) to the crown's top; the undersides in
  `foamShade`.
- **Bottle Huddle:** on the shelf at 134 to 158 (left of the lead in every stop frame); the tipped bottle at 146 pours
  the violet soap fall down the soap steps.
- **Big Tap:** at 209 in an arch of the arcade (handles +112), pouring into a gallery basin; the bible's "stream into
  a pool on the bath shelf, then over the soap steps" becomes a three-step cascade down both lower walls.
- **Great Plug:** from the east of the deck to 156 (left of the lead, low), its drain at 136; it lies tilted beside
  the drain on its chain instead of leaning on the soap steps (the soap courses are on that wall now).
- **Compass pieces retired:** the teal shower head to 148 (ring 122), the towel rail to 132 on the arcade; the
  thermometer dropped.
- **Shower heads and foam puffs:** lowest point +111 or higher (no level I stop buries one).
- **Story groups:** on wall II (124, 214.5, 244) instead of the old ring-160 wall's W, NW and NE.
- **Animal spots:** 12, four per level, in the quiet arc: round portholes on walls III and II, round bath mats on the
  gallery (the arcade has no wall between its arches). The four deck spots are dropped (the deck is always under the
  dirt).
- **Kept:** the palette, the names, the round shape language, the steam, the one warm light, every "Not this" line.
