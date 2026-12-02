# Biome 4, Glow Circuit: critique of build spec v001

Date: 2026-12-01. Critic for phase 3, stage 4. Target: `research/phase3/b04_glow_circuit_spec_v001.md` (1,548 lines). Nothing else in the repo was changed.

## How I checked

- I read the spec in full, the six phase-3 maps, and the real files it leans on: `gen/BiomeBuild.luau`, `Kit.luau`, `Art.luau`, `Biome02.luau`, `BiomeAmbience.luau`, `Shots.luau`, `BandTests.luau`, `View.luau`, `WorldConfig.luau` (Shared, B01, B02), `BIOME_BIBLE.md` entry 4, `research/render_check_v001.md` and the CP1 Neon chart (`research/render/neon_rendered_v001.csv`, `neon_chart_points.txt`). I looked at the CP2 pictures `b02_top_level_S`, `b02_middle_raised_W`, `b02_middle_level_S` and `b02_bottom_level_E`.
- My scripts are in `C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4a21aa32-ca9e-4c5c-baa6-4e51e08fd4f9\scratchpad\b04crit\`:
  - `cols.py`: Oklab, luminance, the spec's Neon fit, amber options.
  - `geo.py`: what the shot camera sees from each test floor (eye 7.74 above the floor, 12.07 behind the axis, floor disc of radius 63.75 as the occluder).
  - `corners.py`: wall pieces against the 24-gon's flat sides.
  - `fronts.py`: a worked list of wall fronts (MUST FIX 4).
- **Light model** (used in M1, M3 and S3). A vertical face gets Ambient only; a top face gets Ambient plus Brightness × ColorShift_Top. Rendered = part colour × light × 2^exposure, in linear light, with no grade. I calibrated it on the spec author's own CP2 samples of Crystal Falls (`scratchpad\b04\cf_wall.csv`, `cf_floor.csv`). It over-predicts CF's floor top by 0.06 and CF's wall by 0.03 in Oklab L, and under-predicts CF's floor-to-wall distance (model 0.035, measured 0.067). Read its numbers as first-order estimates. Each M-item that uses it also says what to measure.

## Verdict

The spec is careful and mostly buildable. The Ring Reactor's geometry is right: from the top floor R3 is a peak with a cable each side, 21.5° × 8.2° (cables 22.2° × 10.2°), and no horizontal edge lies near the eye line. Budget, lights, emitters, the pink rule and radius 64 all pass. The config keys match the framework.

It breaks in four areas:
1. **Glow.** The hero's rims cannot read as glow on pale rings under this light. The amber windows are as bright as the rims.
2. **Light.** The preset's strong top light lifts the dig floor into the walls.
3. **Walls and rooftops.** The walls carry almost none of the city. The rooftop props are hidden from every test floor.
4. **Fit.** Several smaller rule and fit errors.

---

## MUST FIX

### M1. The Reactor's rims cannot glow on pale rings: the hero is not the brightest glow

**What is wrong**
- The rings are `reactor` (206, 220, 240): Oklab L 0.890, C 0.031 (spec L810).
- Their only glow is the 1-stud `glowNeon` rim, measured #00CBEB, L 0.775. At the preset's ExposureCompensation 0.2 it models at #00D8FA, L 0.81.
- The ring faces are vertical, so they see Ambient only (the spec's own section 16). Under Ambient (186, 200, 240) the ring face models at #9FB7F0, L 0.78. So a rim is at most 0.03 lighter than the ring it sits on.
- CP2 shows the effect. In Crystal Falls the pale parts (ice pillar, crownRim) render nearly as bright as the Neon (`b02_middle_raised_W`, `b02_middle_level_S`). Neon reads only where it sits on darker stone: the arch's trims on stone of L 0.6.
- So the bible's "three giant glowing square rings" will read as pale frames with cyan pinstripes. Lesson 5 says the hero must be the brightest glow in a dark biome.
- The rims cannot get wider. One stud already gives 14.2% on R2 (116 of 816 studs²), and 1.17 studs would reach a sixth.

**Change**
- WorldConfig B04.colors: `reactor = Color3.fromRGB(128, 146, 182), -- the rings: mid blue-grey (L 0.66), so the 1-stud rims glow against them`.
  - The ring face then models at L 0.58 (spec preset) or 0.62 (M3 preset), with the rims at 0.81. That is +0.2.
  - R3 stays 0.2-0.25 above sky1/sky2 (they model at 0.33-0.38), so its peak still reads from the top floor.
  - Clamps stay metalDark; the core cap and cables stay metalLight.
- Section 4.2: drop "lightest plain colour: reactor". In a dark biome the hero's claim is the glow: core, then rims.
- Alternative, if Max wants pale rings: keep `reactor` and add a 1-stud metalDark liner just outside each rim (4 per ring, +12 parts). Each rim then sits between the dark opening and a dark band.
  - Sketch for `squareRing` (spec L1170-1177), after the rim box: `Kit.box(m, name .. "Liner", Vector3.new(inner + rim.width * 4, rim.width, rim.thick), side * CFrame.new(0, inner / 2 + rim.width * 1.5, depth / 2 + rim.thick / 2), { color = C.metalDark })`.

**Acceptance** (add to 21.5): rendered rim L minus the ring face beside it ≥ 0.15. Measure on R2 (middle level S) and R3 (top level S), on desktop and at quality 1.

### M2. The amber windows out-glow the hero, against the spec's own ladder

**What is wrong**
- `windowNeon` (168, 106, 22) is predicted to render #FFA300: L 0.789, C 0.171.
- That is lighter and more saturated than the rims (#00CBEB, L 0.775, C 0.136). At exposure +0.2 they tie: 0.809 against 0.812.
- G4 (spec L216) says "coreNeon > glowNeon > everything else", while 4.2 lists amber at 0.79, above the rims at 0.78.
- Amber is also everywhere: about 170 Neon parts. These are tower windows (~65), far-city windows (~33), kit lamps, signs, beacons and plug tips (~38), alcove lamps (8), and the Reactor's ports and status lights (6).
- The Screen Gate's chevron alone is 10 × 3.6² = 130 studs² of amber. That is more than R2's whole rim (~116 studs²).
- This breaks lessons 5 and 6: the brightest glow is the hero; saturation goes only on the hero, interactables and rewards.

**Change**
- B04.colors (spec L830): `windowNeon = Color3.fromRGB(122, 103, 8), -- predicted #DA9900 (L 0.73, hue 78): under the rims, 32 degrees from Ember Core's glow`.
  - Fit: #DA9900, L 0.728, C 0.152, hue 78.3°. That is 0.047 under the rims.
  - Its hue is 32.5° from Ember Core's rendered glow (#FF6D00, 45.8°), so palette_check rule 10 passes on hue. Today's #FFA300 is 23.8° away, the flag in the spec's 22.3.
  - A measured anchor exists: the CP1 chart's #7F632D renders #E68F00 (L 0.724). So a dim amber of this lightness is real. At 67.6°, though, it is only 22° from Ember Core, so do not use it.
- Section 21.4: replace the amber rows with (118, 100, 8), (122, 103, 8) and (126, 106, 8). Pick the brightest whose rendered L ≤ rim L − 0.05 and whose hue is 72-82°.
- Keep the accent `pop` (#FFA022) for the animal-spot markers only.

**Acceptance** (21.4): under the final preset, rendered L ranks core > rims ≥ window + 0.05. The Gate's chevron is measured too.

### M3. The preset's top light lifts the floor into the walls (rule 3) and makes the deck the brightest band

**What is wrong**
- The preset has Brightness 1 and ColorShift_Top (170, 200, 255) (spec L695-698). This is a strong top light. It lights the dig floor's top and every cap top, but not the walls, which get Ambient only.
- Floor against wall (model):
  - The decided floor #1D2434 models at L 0.29 (top face) and the palette wall at L 0.32 (vertical face): a floor-to-wall distance of 0.05.
  - The same model gives 0.035 for Crystal Falls, where CP2 measured 0.067. So expect about 0.085 here. That is below rule 3's 0.10, which is the spec's own target in 21.5.
  - CF at 0.067 is the floor the council called murky and low-contrast (AD line 10, W4).
  - From the middle floor the floor's far edge is seen against the ring-128 wall: there the two would merge.
- The deck (not a hero):
  - The skyline deck's cap top (#9FB8D8, rings 127-160, band 100) models at #A1D1FF, L 0.84.
  - From the top floor it is a pale band about 2° tall under the skyline, in every look and all the way round.
  - It is lighter than the rims (0.81). Lesson 5 says caps are not lighter than the hero.

**Change** (BiomeAmbience GlowCircuit `lighting`, spec L692-704): move the lift from the top light into Ambient, which lights walls and floor alike.
```lua
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 0.3, -- low: a top light lifts the floor and the caps but not the walls (rule 3: floor 0.10 from the wall)
			Ambient = Color3.fromRGB(200, 214, 255), -- the lift for walls and floor alike
			OutdoorAmbient = Color3.fromRGB(200, 214, 255),
			ColorShift_Top = Color3.fromRGB(110, 130, 180),
			ColorShift_Bottom = Color3.fromRGB(36, 54, 110),
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0,
			ExposureCompensation = 0.2, -- see S6
			GlobalShadows = false,
		},
```
- Model under this preset:
  - Floor top L 0.25, wall 0.33: a distance of 0.10, about 0.13 after the CF calibration.
  - The wall's dark squares come to 0.27 and the deck top to 0.75, under the rims.
- Re-word the preset comment: drop "A cool top light lifts the dig floor".

**Acceptance** (21.5): floor-to-wall ≥ 0.10 as written. Add: the deck top's rendered L ≤ rim L − 0.03 in top level S.

### M4. The walls carry almost none of the machine city

**What is wrong**
- Ring 96 (the street wall, band 4-48) is 607 studs round. The spec dresses about 105 of them: 5 tower fronts (66), 2 alcoves (19), the fall's strip (10) and 4 strips (8). That is 17%.
- Ring 128 (the bible's main wall, band 52-96) is 809 studs round. About 122 are dressed: 15%.
- So 83-85% of both city walls is the bare palette wall (luminance 0.040) under the strong tile. In middle and bottom views that wall fills 30-40% of the frame.
- The bible says otherwise, in two places:
  - "Wall motif (the wall is too dark for the tile alone): cyan glow lines along edges every two tiles, amber lit windows."
  - "A buried toy machine city of chunky dark blocks."
- This repeats CP2's R5:119 ("about three-quarters bare wall") and Sk line 53 ("sparse in its wall bands").
- Empty ground between places is right. Empty walls are not.

**Change**: add low fronts with no tops, between the towers and inside the places.
- Lit fronts go in places and dark fronts in the gaps. Nothing goes at 160-200, where the Reactor needs a quiet background.
- Each front stays on one flat side of the 24-gon, at least 1 stud from every spec wall piece at M6's angles.
- `fronts.py` built and checked this list:
  - 20 fronts on ring 96 and 28 on ring 128.
  - With the spec's pieces, that covers 48% and 51% of the two walls.
  - Cost: +~190 parts and +48 Textures, for a total of about 1,900 parts and 2,350 instances (24% of the mobile cap).
```lua
	-- Low fronts between the towers: the city on the walls (same look as a tower front, no top). { angle, wall (1 = ring 96,
	-- 2 = ring 128), width, height above the wall's foot, lit windows }. Every front lies on one flat side of the 24-gon.
	-- Lit only inside the five places; dark in the gaps; none behind the Ring Reactor (160 to 200).
	fronts = {
		{ -3.1, 1, 12, 28, 2 }, { 4.1, 1, 8, 16, 1 }, { 12.8, 1, 16, 36, 2 }, { 72.2, 1, 12, 20, 2 }, { 85.7, 1, 8, 12, 1 }, { 92.9, 1, 12, 32, 2 },
		{ 115.5, 1, 8, 24, 1 }, { 122.6, 1, 8, 40, 1 }, { 130.7, 1, 8, 28, 0 }, { 146.3, 1, 8, 16, 0 }, { 205.5, 1, 8, 36, 0 }, { 251, 1, 8, 20, 1 },
		{ 258.2, 1, 8, 12, 1 }, { 274.7, 1, 8, 32, 1 }, { 283.9, 1, 8, 24, 1 }, { 289.8, 1, 8, 40, 1 }, { 295.7, 1, 8, 28, 1 }, { 302.9, 1, 8, 16, 1 },
		{ 311.6, 1, 12, 36, 2 }, { 327.2, 1, 12, 20, 0 },
		{ -4.2, 2, 12, 40, 2 }, { 1.2, 2, 8, 12, 1 }, { 11.5, 2, 16, 32, 2 }, { 19.1, 2, 12, 20, 2 }, { 24.9, 2, 8, 24, 1 }, { 35.4, 2, 8, 36, 1 },
		{ 54.7, 2, 8, 16, 1 }, { 71.9, 2, 16, 28, 2 }, { 79.5, 2, 12, 40, 2 }, { 85.4, 2, 8, 12, 1 }, { 90.7, 2, 12, 32, 2 }, { 109.6, 2, 8, 20, 1 },
		{ 114.9, 2, 8, 24, 1 }, { 130.4, 2, 8, 36, 0 }, { 145.6, 2, 12, 16, 0 }, { 205.2, 2, 8, 28, 0 }, { 219.9, 2, 8, 40, 1 }, { 244.3, 2, 8, 12, 1 },
		{ 250.6, 2, 12, 32, 2 }, { 257.8, 2, 8, 20, 1 }, { 273.3, 2, 12, 24, 2 }, { 283.6, 2, 8, 36, 1 }, { 296.5, 2, 16, 16, 2 }, { 304.1, 2, 12, 28, 2 },
		{ 309.9, 2, 8, 40, 1 }, { 315.3, 2, 12, 12, 2 }, { 325.6, 2, 12, 32, 0 }, { 348.6, 2, 8, 20, 1 },
	},
```
```lua
-- The city on the walls: low fronts between the towers (facade with our tile, a cornice, a few lit windows inside the places).
local function fronts(cfg: any, B: any, ctx: any, parent: Instance)
	local F, C = B.facade, ctx.colors
	local m = Art.model("WallFronts", "wall_front", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- they stand on two floors and lean on two walls
	for _, f in B.fronts do
		local ring, foot = wallOf(B, ctx, f[2])
		local face = Biome.onWall(cfg, f[1], ring, 0, foot)
		local slab = Kit.box(m, "Front", Vector3.new(f[3], f[4], F.proud), face * CFrame.new(0, f[4] / 2, F.proud / 2), { color = C.facade })
		Art.tileWall(cfg, slab, "Back", true)
		Kit.box(m, "Cornice", Vector3.new(f[3] + F.cornice.X, F.cornice.Y, F.cornice.Z), face * CFrame.new(0, f[4] + F.cornice.Y / 2, F.cornice.Z / 2), { color = C.metalDark })
		-- f[5] lit windows (windowNeon) on F.cell squares in rows every F.rowEvery from F.firstRow, never side by side;
		-- a lit front also gets one edge line (traceNeon) on the side away from its nearest neighbour (G3: 16 apart)
	end
	Art.pivotBottom(m, Kit.frame(cfg, 0, ctx.L.terraces[2].inner, ctx.L.terraces[1].floor))
	m.Parent = parent
end
```
- Call it in `B4.build` after `towers` (spec L1356).
- Add "wall fronts ~190" to the budget in section 17.

### M5. The rooftop props are hidden from every test floor

**What is wrong**
- From the middle floor, the floor's edge hides the rooftops (band 52) up to band 55.9 at ring 104, 54.7 at ring 116 and 53.6 at ring 126. That is 1.6-3.9 studs above the roof.
- The bottom floor sees nothing on the rooftop below about band 59 at ring 114: the rooftop's lip hides it.
- The top floor's sightline is at band ~99.
- Consequences:

  | Prop | How much the middle floor sees |
  |---|---|
  | The two PadDrones (4.4 tall, 238/116 and 266/114), the bible's "parked drones" | 1.0-1.2 studs: 0.5-0.6°, or 2-3 px on a phone |
  | VentBlock × 1.2 | 3.6 of its 6.5 studs |
  | CrateStack × 0.8 | 4.0 of 6.4 |
  | The square fall's trough (band 52-53.4) | nothing, from all three floors |

- This repeats CP2's R4:103 (hidden behind the floor edge) and R5:119 (the ledge hides everything behind it).

**Change**
- `Biome.groups` has no height offset (BiomeBuild L332-344). Put the plinth in the kit rows instead: two new kit models in B04.kit.
  - `RoofPad`: a 10 × 6 × 10 metalDark block, with the PadDrone's 19 rows on top (each row's y + 6). The drone then sits at band 59-63.4. 20 parts.
  - `VentTall`: a 6 × 4 × 6 metalDark base, with the VentBlock's 5 rows on top (y + 4). 6 parts.
- Groups (spec L1072-1073):
  - `Pad = { { "RoofPad", 0, 2, 30, 1 }, { "CrateStack", -10, 5, 180, 1 }, { "Antenna", 9, 4, 0, 1.2 } }`
  - `RoofVents = { { "VentTall", -7, 3, 0, 1.2 }, { "VentTall", 5, 4, 90, 1 }, { "ScreenSign", 0, -2, 180, 1.2 }, { "Antenna", 11, 0, 0, 1.2 }, { "BatteryCube", -12, 0, 180, 1.4 } }`
- Placements: move the rooftop groups out to ring 118-120, where the middle floor's sightline is 2.3-2.7 above the roof.
  - `{ "RoofVents", 66, 118, 2 }`, `{ "Pad", 238, 118, 2 }`, `{ "Pad", 266, 118, 2 }`, `{ "RoofVents", 290, 118, 2 }`.
  - Keep every item at ring 125 or less, clear of the tower fronts at 126-128.
- Drop the FallSlide emitter (S4): its trough cannot be seen.

**Acceptance**: tag the rooftop props' bodies `Element = "roofProp"`. `BandTests.views(cfg, 4)` must show at least 60% of them from the middle floor.

### M6. Wall pieces cross the 24-gon's corners

`Biome.onWall` (BiomeBuild L367-371) puts a piece on the nearest flat side, at along = ring × tan(angle − side). It does not check the piece's width. Past a corner, the piece's end runs into the next side's face, up to 0.27 studs per stud of overhang, so it shows as a slanted cut.

Computed (`corners.py`; half-side 12.64 at ring 96, 16.85 at ring 128 and 21.06 at ring 160):

| Piece | Spec angle | Past the corner | New angle | Fit (along) |
|---|---|---|---|---|
| Alcove 3 (ring 128, 9.4 wide) | 52 | 3.56 | **44** | −6.9…2.5 |
| Alcove 6 (ring 128) | 292 | 3.56 | **289** | 4.3…13.7 |
| Alcove 7 (ring 160) | 142 | 3.28 | **139** | 6.5…15.9 |
| Alcove 1 (ring 96) | 40 | 0.46 | **41** | −11.4…−2.0 |
| Far tower (ring 160, 10 wide) | 8 | 3.58 | **12** | −13.4…−3.4 |
| T1 street / roof (16 wide) | 64 | 2.07 / 0.10 | **62** | −4.7…11.4 / −3.5…12.5 |
| T5 street / roof (12 wide) | 340 | 1.76 / 0.35 | **343** | −9.4…2.7 / −10.5…1.5 |
| T4 street (12 wide) | 266 | 0.07 | **267** | −11.0…1.0 |

- The new angles are clear of every strip, alcove, tower and the fall on the same wall. For example, alcove 3 at 41.9-46.1° against S1 at 47.5-48.5°.
- Config, spec L1019-1030 and L1088:
  - towers: `{ 62, 16, ... }` and `{ 267, 12, ... }` and `{ 343, 12, ... }`
  - alcoves: `{ 41, 1, 6 }, { 224, 1, 30 }, { 44, 2, 6 }, { 122, 2, 30 }, { 226, 2, 18 }, { 289, 2, 18 }, { 139, 3, 8 }, { 326, 3, 8 }`
  - far: `{ 12, 10, 12 }` (see M8 for the heights)
- Add a guard in Biome04 that every wall piece calls:
```lua
-- A piece of this width on the wall at `ring` must stay on one flat side (onWall does not check: past a corner it runs
-- into the next side's face).
local function fits(cfg: any, angle: number, ring: number, width: number, what: string)
	local step = 360 / cfg.PIT_SIDES
	local along = ring * math.tan(math.rad(angle - math.round(angle / step) * step))
	assert(math.abs(along) + width / 2 <= Kit.halfSide(cfg, ring) - 0.5, `{what} at {angle} crosses a corner of the ring {ring}`)
end
```

### M7. Light strip S4's fork puts two glow lines 6 studs apart on one surface

**What is wrong**
- `{ angle = 280, ..., fork = 6 }` (spec L1014) sends two parallel 2-wide traces down the ring-96 wall and across the street, 6 studs apart.
- That breaks the spec's own G3 (L212): parallel glow lines on one surface at least 16 apart. G3 is its reading of the bible's "every two tiles".
- A 16-stud fork does not fit at 280 either: along −17.4…0.6 on a side whose half is 12.64.

**Change**: one line down both walls, and a T on the street.
```lua
		{ angle = 280, deck = 0, roof = 0, street = 0, tee = 12 }, -- one line down both walls; on the street it ends in a T (a bar 12 along the ring), the spot in front of its middle
```
- In `strips()` (spec L1266-1286), replace the fork step 5 with:
  - `if s.tee then` a run of `Vector3.new(s.tee, S.proud, S.width)` along the ring at `S.endRing`, with a pad at each end.
  - The animal spot at 280 stays in front of the bar's middle.
- The two arms of the T are in line, so G3 holds.

### M8. Two backdrop colours are below the brief's near-black line

**What is wrong**
- `sky1` (40, 60, 102) has luminance 0.046 and `farTower` (40, 60, 104) has 0.047 (spec L801-804). The brief's hard rule is about 0.07.
- In Crystal Falls, parts at 0.028-0.040 rendered near-black and were fixed only at 0.07 or more (the trunkA and rockDark notes at WorldConfig B02).
- Both colours sit in the top floor's first-sight strip.
- The far towers cannot simply be lifted. At 0.07 they would match sky2 behind their upper steps: Oklab L 0.42 against 0.42-0.47.

**Change**: make the far towers stand only on the horizon band.
```lua
	backdrop = { ring = 160, bands = { { 4, "sky1" }, { 4, "sky2" }, { 12, "sky3", tile = true } } }, -- far towers stand only on sky3
		sky1 = Color3.fromRGB(52, 76, 124), -- luminance 0.074 (was 0.046)
		sky2 = Color3.fromRGB(60, 88, 146), -- 0.100
		sky3 = Color3.fromRGB(74, 110, 180), -- 0.159; its tiled dark squares 0.084
		farTower = Color3.fromRGB(52, 76, 124), -- 0.074; 0.124 darker than sky3 in Oklab L
```
- In `far.towers` (spec L1088), cap the heights at 12 above the deck, so every tower stands on sky3: `{ 56, 12, 12 }`, `{ 124, 10, 12 }` and `{ 284, 10, 12 }`, with the far tower at 8 moved to 12 (M6).
- The band edges move to band 112 and 116 above the band's bottom.

---

## SHOULD FIX

### S1. Drones fly flat through the eye line
- D1, D2 and D3 occupy band 110-114.2, 112-115.9 and 108-112.2, at scales 1.3-1.4 (12 × 4.2 × 12).
- From the top floor they are seen edge-on: 7.6-8.4° × 2.7-2.9°, centred on the eye (elevation −2.6…+1.6). That is a 40 × 14 px dash on a phone.
- These are the bible's first-sight drones.
- **Change**: bank the three flying drones 24° and pitch them 8° along the flight. Add `roll` and `pitch` to each `drones` entry (spec L1056) and append `* CFrame.Angles(math.rad(pitch), 0, math.rad(roll))` in `floating()`. The rotor plane then shows about 5 studs tall.

### S2. The Screen Gate's lintel is a flat bar on the top floor's horizon
- The top floor sees the lintel's top 4.5 studs (band 99.5-104) as a 22.6° × 2.1° bar at elevation −5.7…−3.6, just above the floor's edge. Two 2.8°-wide caps stand on its ends.
- It sits outside the 5-11 zone, but it gives the same "band on the horizon" read as CP2's R3:63.
- **Change**: `lintelAt = 28` (spec L974).
  - The lintel moves to band 80-96, out of the top floor's sight.
  - The top floor then sees two capped towers with sky between them.
  - The middle floor still sees the whole screen, at band 82-94 and 6.8-12.4° up.
  - The arch opening is 32 × 28.
- Set `edgeTo = 28` to match.

### S3. The square fall reads as a dark ribbon
- Each strip is 13% lit, in 2-stud squares. From the middle and bottom floors, 1° is about 5.4 px on a phone, so a square is 4-5 px and a 1.4-stud drop particle is about 3 px.
- The `screenDim` trail is ambient-lit and models at L 0.49, the same as `fallC` Neon (0.47-0.49). So the lower band's lit squares and their trail look alike.
- **Change**:
  - Treat the fall as a flow and exempt it from G1, as the light columns are.
  - Use drops of 2 × 6 (three squares), three per column per strip: about 30% lit, banded A/B/C.
  - Drop particles: size 2.2 → 1.6.
  - Trail colour (52, 88, 108) (luminance 0.088, models at L 0.42).
  - Add the keys B02's `drops()` needs (Biome02 L58-65) to `squareFall`: `dropInset = 2, dropPlate = 0.4, sheet = 1`.

### S4. Particles: small, jumpy, and wasted where nobody looks
- **Size.** On a phone, 1° is about 5.4 px. These are 2-3 px at 90-140 studs:
  - motes 0.8 → 0.3;
  - drone blinks 0.8;
  - tower beacons 1.4;
  - sparks 0.5.

  Raise them to: motes 1.6 → 0.8; blinks at least 2.0; sparks 1.0 → 0.4.
- **Blink hosts.** An emitter spawns over its host's whole box. A 2.2 particle on a 2 × 2 × 0.4 window jumps up to ±1 stud. Host each blink on its own 0.2-stud cube at the window's centre (Transparency 1, LF_AllowOverlap).
- **ReactorRise.** Lifetime 11-15 s at 6-9 studs/s is 66-135 studs of travel. Most particles pass through R2's top bar and die inside the slab, 86 studs above the cap. Use lifetime 5.5-8.
- **FallSlide.**
  - Its trough is hidden from all three floors (M5).
  - Its particles travel 24.75-35.75 studs along a 31.6-stud trough, so they would fly off the rooftop's lip.
  - Delete it: 23 emitters.

### S5. Four colours sit just under the near-black line
- glass (0.065), trimDark (0.066), cableA (0.067) and screenOff (0.069) are under about 0.07.
- **Change**:
  - `glass = (56, 76, 118)` (0.073)
  - `trimDark = (52, 76, 122)` (0.073)
  - `cableA = (66, 78, 110)` (0.077)
  - `screenOff = (48, 84, 104)` (0.080)

### S6. Exposure: the Neon predictions are for other conditions
- The CP1 chart was taken at exposure 0 under the surface preset, with no bloom (render_check L103). Both CF's preset and this one use +0.2, which is ×1.15 in linear light.
- Modelled at +0.2:
  - The core goes to #8AEBFD, with B at 253: near clipping, which G4 forbids.
  - The rims go to #00D8FA.
  - Amber goes to #FFAE00.
- The sentence "so the Neon chart stays close to CF's conditions" (16) is wrong for the same reason.
- **Change**:
  - Either set ExposureCompensation 0 and take the lift from Ambient (M3), or run 21.4 at the final exposure.
  - Add coreNeon × 0.45 to the rows as the fallback.

### S7. Alcoves 7 and 8 hang in the sky
- They sit on the backdrop at ledge band 108, in the sky2/sky1 bands, among the far-city outlines. A niche with a pale arch and ledge says "near wall" where the far city says "far away".
- **Change**: wrap each in a deck building front: facade, 14 × 16 × 2, standing on the deck at ring 158, band 100-116, with the alcove in its face. Allow 3 parts each.

### S8. The three side places are built from the same groups
- Skyline appears three times (118, 226, 316), and all three show from the top floor in the E, W and N looks. Corner, Pylons and RoofVents each appear twice.
- The three ceiling clusters are the same 20/24/20 triplet, with traces 1/2/1.
- This echoes CP2's R3:65 and R4:99 ("top views are copies").
- **Change**: give each place its own deck group:
  - E: a box with a dish.
  - W: a RoofPad with a parked drone (it also shows the bible's parked drones from the top floor).
  - NW: a box with a ScreenSign.

  Vary the clusters too:
  - E: five boards, including one 28 × 16.
  - W: three boards of 16 × 12, 20 × 20 and 24 × 12.
  - NW: three boards and one bundle of five cables.

### S9. The 21.2 BandTests targets look out of reach as written
- View samples each part's local +Z face only (View L38-60), on the X × Y of that part.
- Lead from the middle floor: R2's visible bars over all the "lead" faces come to about 34% (head eye), against the target of 35% or more.
- Heroes from the top floor: the dish slabs tilted 40° count only by their 12 × 1 edge, and the cubes and lintel are below the sightline. Estimated:

  | Landmark | Seen from the top floor |
  |---|---|
  | Signal Stack | 5-22% |
  | Drone Dock | ~17% |
  | Screen Gate | ~16% |
  | Together | about 10-19%, against the target of 20% or more |

- **Change**:
  - Tag what is meant to be seen first as `Element = "heroTop"`: caps, antennas, mast, beacon and dish.
  - Set the targets per element.
  - Run BandTests on a greybox of the heroes before dressing.

### S10. The "circuit-board ceiling" is 4% board
- The nine boards cover about 3,000 of the ceiling's ~75,000 studs². The rest is the plain tiled slab.
- The bible's first first-sight item is "a circuit-board ceiling with glowing traces".
- **Change**: add 6-10 right-angled traceNeon traces on the slab's underside.
  - 1 wide, 0.4 proud, at least 16 apart.
  - Each runs from a cluster or the Reactor's board out to the trim, in 2-3 segments with metalLight pads at the turns. About 40 parts.
  - Radial runs read from the top floor as lines leading to the places.

### S11. The light strips float 1 stud off the walls
- The vertical runs sit 0.4 proud of the cap lips (ring 126.6 and 94.6), but the lips overhang the cliffs by 1. So 44 studs of each run stand 1.4 studs in front of the cliff face.
- **Change**: run them on the cliff face (ring 127.6 and 95.6), and step out round each lip with a right-angle jog and a pad. This uses the spec's own routed-line language.

### S12. Three clashes inside the heroes
- **R2's top clamps against R3's side clamps.** From the middle floor they overlap: about 10-12.8° across and 14.3-17.1° up. The square's corners and the diamond's corners merge into one dark lump. Drop R2's two top clamps (R2 keeps the bottom two with their status lights). −2 parts.
- **Signal Stack rack.** The posts are "on cube 1's top corners", but cube 2 (along −10…4) sits to the left of cube 1 (−6…10). Two posts carry nothing, and cube 2 overhangs by 4. Put the posts at along −5 and 3 (1 in from the overlap −6…4), with the plate 10 × 1 × 12.
- **Hoop 1** (band 98-110) touches the lifting drone's rotors (top at band 98). Raise hoop 1's middle to 106.

### S13. Details too thin for a phone and for the chunky style
- Kit bodies of 1 stud or less: LightPost pole, Antenna mast, CablePylon insulators, drone skids (0.6). A 1-stud pole at 100 studs is about 3 px on a phone. Make poles and masts 2.
- Far-city windows 1 × 1 at 172 studs are 0.33°, under 2 px. Make them 2 × 2, one every 6 studs.

### S14. "The only diagonal shape is the hero's top ring" is not true
- Rule 5 of section 2 says it, but the cubes stand on a corner (35°/45°), the dish slabs tilt 40° and the drone arms sit at 45°.
- The three cubes (rings 74-82, band 100-110) sit in the E look's first-sight strip as small diamonds that echo R3.
- **Change**: turn the cubes about Y only, as upright cubes with a lit belt, or drop the claim.

### S15. Ask Max now about the wall fallback, not after the build
- The palette wall (0.040, dark squares 0.023) models at L 0.29-0.33 under M3's preset. That is near the 0.28-0.34 target.
- If it fails, the spec's plan stops and waits for Max.
- **Change**: pre-check a fallback, #30487E (luminance 0.068, L 0.410, 0.16 from the decided floor), with `palette_check.py`, and put it to Max with the spec.

### S16. The plaza outline cannot be seen
- The 0.2-tall traces on the street are 0.15° from the bottom floor and hidden from the other two floors.
- **Change**: make it a 1-stud metalDark kerb with a 0.4 traceNeon top, or drop its 4 parts.

### S17. Text and anchors
- WorldConfig was saved again at 16:52. `Config.BuiltBiomes` is now L963 and `function Config.square` is L1563.
- `neon(C, key)` is not a Biome02 helper. Biome02 L24-35 has `yaw`, `polar` and `cube`, and `water` is at L53-55. Define it in Biome04.
- The Signal Stack from the top floor is about 5.8° wide: the 12-stud dish, since the 20-stud base is hidden. It is not 9.2° (section 6).
- The core slot, the "brightest glow", is 1.3° tall from the bottom floor: 7 px on a phone. Consider 8 × 3 (16.7% of the core's face).

---

## What holds (checked, no change needed)

- **Nothing inside radius 64.** The nearest parts are at 66.5: the column base's inner corner, the plaza's front trace and the street spots.
- **Headroom.** R3's top clamp pokes 0.24 into the slab. That is hidden and harmless.
- **Budget.** Shell 507, landing 25, Reactor 82 and groups 294 match my counts. After M4 and M5 it is about 1,900 parts and 2,350 instances. Lights 6 (Shadows off), emitters 24 (23 after S4).
- **Pink rule.** Clean. crateA is at hue 62 with C 0.047.
- **Config keys.**
  - Trim stripes sum to 8 and the backdrop bands to 20.
  - ceiling, plate, plateText and every trim and backdrop key exist.
  - The alcove table has archColor and spotColor, and C.recess exists.
  - Every kit colour key exists.
- **The Reactor sketch's arithmetic is right.** Plinth band 4-12, R1 12-44, core 18-30, slot 23-25, R2 52-92, R3 centre 97.6, cables 101.86-120.
- **R3 from the top floor.** It is a peak and the eye-line trap is avoided. leadTop shows 33-36% with the head eye.
- **Places and ceiling.** Five places with irregular gaps. Ceiling clusters in 3s, and the nearest other ceiling piece is 49 studs from R3.
- **Fall checklist.** Lip, foam, three unclipped bands and a basin, and it never reaches the dig floor (collector front at ring 83.6).
- **The P9 joint sketch.** The block's face sits 0.04 behind both side faces and fills the 0.53-stud wedge.
