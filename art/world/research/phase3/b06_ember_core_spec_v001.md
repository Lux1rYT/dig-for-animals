# Biome 6, Ember Core: build spec v001

Date: 2026-12-02. CP3b, stage 1 (`research/phase3/impl/CP3B_BRIEF.md`). Status: the design spec for the build, before
the adversarial critic. Nothing is built. No repo file was changed except this one.

- **Scope:** biome 6 only (bible entry 6, `BIOME_BIBLE.md` section 2, "### 6. Ember Core", final). Folder
  `B06_EmberCore`, key `EmberCore`, seed 606, strong tile. Band top y -656, ceiling y -664, bottom y -784 (the
  DigVolume of the CP3a contract, -656 to -784).
- **Names** (Ember Core, Great Crucible, Lavafall Dam, Ember Bridge, Obsidian Crown, and the new Lantern Spire, Twin
  Stacks and Ember Stone) are working names. Nothing was compared with the reference game (frames 3 to 5 never came).
- **Conventions:** heights are studs above the band's bottom ("band": world y = -784 + band). Angles: 0 = north,
  clockwise. A ring is studs from the pit's axis. "Along" is studs clockwise from a frame's middle (Kit.frame +X).
  "Out" is studs away from the pit; +Z of a Kit.frame points at the pit.
- **Neighbours** (shape language changes at both borders): above, biome 5 Sudsy Springs (draft
  `scratchpad/swap/entry_b05.json`, not final: a mint-tiled bathhouse, round forms, main wall 160, lead an
  Overflowing Tub at 180); below, biome 7 Upside Outback (no draft yet: sunny sandstone land hanging upside down,
  white cloud terraces in a blue sky). Palettes of 5, 7 and 9 as in `swap/merge_v003.py` (FIXED).
- **"Computed"** marks numbers from my scripts in
  `C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4a21aa32-ca9e-4c5c-baa6-4e51e08fd4f9\scratchpad\b06\`:
  `frame.py` + `reveal.py` / `reveal2.py` (the reveal frames, projected into the 1358 x 753 capture),
  `solid.py` + `compass.py` / `compass2.py` / `compass3.py` (the compass pieces as compass_measure_v2 samples them:
  every face every 1.5 studs, the floor edge at radius 64, the landing's deck, posts, signs and rails as blockers),
  `views.py` (sightlines and sizes from each floor, on the b04 critic's `geoc.py`), `colours.py` / `colours2.py` /
  `ladder.py` (Oklab, luminance, the CP1 Neon fit, the light model), `make_pal.py` + `palette_check.py` on copies
  (`pal_*.json`), `accent.py`, `budget.py`.
- **Light model** (the b04 critic's, unchanged): a vertical face gets Ambient only; a top face Ambient + Brightness x
  ColorShift_Top; a bottom face Ambient + Brightness x ColorShift_Bottom; rendered = part colour x light in linear
  light, exposure 0, no grade, no haze. On Crystal Falls it over-predicted walls by about 0.03 Oklab L. Neon: the CP1
  chart fit, out = 255 x clamp((in - 58) / 75) per channel; it reproduces both measured Ember renders (glow #FF6D00
  exactly, ore #FF3600 against the measured #FF3300). First estimates; section 21 says what to measure.

---

## 0. The decisions in one screen

1. **Profile as the bible:** the crust at +12 (rings 64-96), the black wall on ring 96 (the main wall, +12 to +60),
   the lava ring at +60 (96-128), the spire field at +76 (128-160), the backdrop on ring 160 (+76 to the ceiling at
   +120). The middle test floor is +60: the player digs through the band at lava level.
2. **Lead: the Great Crucible at 180.** A stepped iron bowl 32 across (rim) on four chains, hung over the pit side of
   the lava ring (plan centre ring 108), **tilted 12 degrees toward the pit** as if pouring: the far rim 8 under the
   ceiling (+112), the near rim at +105.3. A white-hot fall leaves its spout at ring 88, +103.6 and drops straight to
   the crust (+12) in front of the black wall: about 100 studs of glow from the molten top's high edge (+111.8) to the
   splash pool. Two
   heavy hoist chains (the bible's "two heavy chains from the ceiling to the crust") run from ceiling pulleys to
   winches on the crust at 160 and 200, framing the fall.
3. **Heroes:** Ember Bridge (135, over the lava ring, broken in the middle, its ends held on chains), Obsidian Crown
   (228, nine stepped spikes round a lava pool on an island in the lava ring), Lavafall Dam (90, in the black wall,
   three spouts: the bible's three black-wall falls, merged into one place). Bridge and Crown flank the lead in the
   reveal frame.
4. **Compass pieces** (built from the start): S the crucible's upper bowl and chains (white-hot and orange on dark
   iron), E the Lantern Spire (pale ash), W the Twin Stacks (copper), N the Ember Stone (a giant glowing ore,
   red-orange). All pass the brief's sizes in the model (section 11); N has the least margin (63.5% seen).
5. **The darks are planned** (section 4.4): the bible's wall renders Oklab L 0.32 and fails the floor-to-wall rule in
   the model (0.089); **I propose the fallback wall #5E4648 ON from the start** (renders 0.386, floor gap 0.152,
   `palette_check.py` 0 problems). One config switch. Value steps: dark squares 0.32, wall 0.39, ledge fronts 0.44,
   ceiling lit from below 0.47, heroes 0.55-0.75, lava 0.58-0.71, the lead's white-hot core 0.89.
6. **Rock stays dark, lava carries the colour.** One lava family in five Neon steps, the lead alone owning the
   white-hot. Accents besides the rock family: the lava orange (palette glow) and the red-orange (palette accent).
   No pink, no near-black part colour other than the palette's floor (and the wall).
7. **Accent nudge: none.** No candidate is clean in the model (section 4.6). The accent stays #FF4A1F.
8. **Shape language:** jagged, stepped and top-heavy (inverted steps, overhanging caps, spikes), vertical chains and
   falls, glowing stepped cracks; nothing round. Sudsy Springs above is round and soft; Upside Outback below is
   flat-bottomed mesas and soft clouds in open sky.
9. **Budget (computed):** about 2,240 parts and 2,650 instances (26% of 10,000), 10 PointLights (9 mine + the
   landing's, none shadowed, all on the lead, heroes and compass pieces), about 28 emitters (cap 40). No scripts.
10. **Ambience:** "EmberCore", from the vault's "Lava" recipe under the underground rule: a high warm-grey ambient
    (the walls), a low warm top light, an orange ColorShift_Bottom (every underside lit from below), exposure 0.

---

## 1. The band, the floors and what each floor sees (computed)

Layout (`Biome.layout`): top -656, ceiling -664 (band 120), bottom -784 (band 0), open 120. Test floors
(`Shots.floors`): top band 104, middle 60, bottom 4. The capture camera's eye is 7.74 above a floor, 12.07 behind the
axis; BandTests' eye is the head (4.5 above, on the axis).

| Floor | Eye (camera) | Floor sightline (camera) at ring 80 / 96 / 112 / 128 / 140 / 160 |
|---|---|---|
| top (104) | 111.74 | 102.3 / 100.7 / 99.1 / 97.4 / 96.2 / 94.2 |
| middle (60) | 67.74 | 58.3 / 56.7 / 55.1 / 53.4 / 52.2 / 50.2 |
| bottom (4) | 11.74 | 2.3 / 0.7 / -0.9 / -2.6 / -3.8 / -5.8 |

Other occluding lines:
- **Bottom floor, over the lava lip** (ring 95, +60): hidden below +67.7 at ring 112, +74.9 at 128, +80.3 at 140,
  +89.3 at 160. The bottom floor sees the lava ring as a glowing edge on top of the black wall, and the spire field
  and backdrop from about +75 to +90 up.
- **Middle floor, over the spire field's lip** (ring 127, +76): hidden below +76.8 at ring 140 and +78.0 at 160. So the
  spire field's ground is hidden and everything standing on it is seen.
- **Head eye (BandTests)**, top floor: 102.0 at ring 92, 100.6 at 112, 98.9 at 136; middle floor: 57.7 at ring 96,
  56.6 at 112.

What each floor sees:
- **Top floor (first view after the reveal):** the ceiling (fissures, stalactites, hung rock chunks), the trim band,
  the crucible's upper bowl looking down into its molten top (its near rim is 6.4 under the eye), its four chains and
  the hoist chains, the tops of the spire field (Lantern Spire E, Twin Stacks W, Ember Stone N, small spires), the
  backdrop's dark smoke bands. Above the trim, Sudsy Springs' bright bottom (mint and white): brighter than anything
  here, which cannot be helped (as Wafer Cliffs over Glow Circuit).
- **Middle floor (at lava level):** the lava ring as a glowing line at the horizon (the lip band 1.8 degrees, the
  surface 0.9 degrees, about 15 px on a phone), the Ember Bridge (above the eye, its underside lit), the Obsidian
  Crown whole, the dam's parapet and sluice towers, the spire field's spires against the glowing horizon (smoke4 and
  smoke5), the crucible from below (17.5 x 12.4 degrees) and its fall above +57.8, the ceiling.
- **Bottom floor:** the black wall close and tall (it fills the lower half), the crust at eye level (+12 against the
  eye's +11.74: its surface is edge-on, everything on it is seen from its foot), the dam whole (27 x 26 degrees), the
  fall whole (4.7 x 43 degrees), the winches and hoist chains, the lava lip as a glowing line about 23 degrees up,
  the crucible's underside, the bridge's underside, the crown's upper 32 studs, spire tops, the ceiling.

**Eye-line traps.** Top floor: +109 to +115. The crucible's rim crosses it but is tilted (its molten top shows, not
a bar); the Ember Stone's top sits on a tall vertical face. Middle floor: +65 to +71. The bridge deck was first drawn
at +70 to +78, right on it (a flat bar from the middle floor); it moves to +80 to +85 (seen from below, 6.5 to 9.5
degrees up). The dam's parapet stays at +62 to +64 (looked down on, -3 degrees) with sluice towers rising through
the zone.

---

## 2. Shape language and the contrast with both neighbours

| | Sudsy Springs (above, draft) | **Ember Core** | Upside Outback (below, no draft) |
|---|---|---|---|
| Masses | round: tubs, bottles, foam balls, domes, arches (Ball and Cylinder parts) | stepped blocks, jagged and top-heavy: an inverted stepped bowl, spires with overhanging caps, spikes, buttresses | sandstone mesas hanging upside down, flat-bottomed; cloud banks |
| Space | a wide hall, main wall at 160 | enclosed and close: main wall at 96 (the closest of the three), the lava ring above it | open sky below, land overhead |
| Surfaces | mint tile, white foam, soft checker | dark rock with the strong tile, broken by glowing stepped cracks | sunlit sandstone, white cloud, blue sky |
| Lines | curved pipes, rising bubbles | straight verticals (chains, falls, basalt columns) and right-angled zig-zags (cracks, fissures) | gum trees, flat cloud terraces |
| Light | bright, cool white | dark, lit from below by lava | bright, sun from below |

Rules for the builder:
1. **Nothing round.** Any "round" thing (the bowl, drums, the pool) is stepped: two crossed slabs per tier (Blossom
   Valley's round-window trick). No Ball or Cylinder parts.
2. **Top-heavy where it can be:** the bowl widens upward; spires end in a wider cap; the Ember Stone's upper block is
   wider than its lower; pier tops are corbels.
3. **Jagged tops:** merlons on the bowl's rim, the bridge's parapets and the dam's parapet; stepped spikes.
4. **Glow lives in cracks, seams and falls,** never as a whole face (except the lava itself, and the Ember Stone,
   which is a lump of glowing ore).
5. **The crucible is the only big turned shape** (tilted 12 degrees). Everything else is level and square to its
   frame.

Against Sudsy Springs' draft lead (a tub that overflows; its notes call the two "vessels"): the tub stands on its
deck, is soft lilac foam and round; the crucible hangs from the ceiling, is hard dark iron, stepped, and pours glow.
Different class, material, value and silhouette. If the world session wants only one vessel in the set, the
crucible is the bible's final lead.

---

## 3. The places and the angle plan

Seven places with quiet gaps (bare tiled wall with a crack or two, empty crust). Nothing big stands in the reveal
zone 150-210 except the lead and its hoist rig.

| Place | Arc | What stands there (level, angle / ring) |
|---|---|---|
| **Arrival** (N) | 340-25 | landing (0, shared); **Ember Stone** (compass N, spire field, 11.5 / 136); VentBay wall group (30, ring 96, +34 to +54); alcove 15 (+32); cracks 3.6 and 345; ChainYard (340, crust); stalactite cluster 335 |
| *gap* | 25-48 | alcove 45 (+20); crust spot 40; hung chunk 30 |
| **Dam** (E) | 48-128 | **Lavafall Dam** (90, crust and black wall, ring 80-96); **Lantern Spire** (compass E, 90 / 140) with small spires 58, 72, 108, 122; VentYard (60, crust); ChainYard (115, crust); cracks 56.4, 63.6; alcove 120 (+44); hung chunk 60; stalactites 110 |
| **Bridge** (SE) | 120-152 | **Ember Bridge** (135, over the lava ring, ring 106-118, deck +80 to +85); cracks 131.4, 138.6 under it; alcove 150 (+32); crust spot 130 |
| **Crucible Pour** (S) | 152-208 | **Great Crucible** (180, ring 91-125 tilted, +88 to +114) and its fall (ring 85.5-88.5); splash pool (180, crust, ring 78-94); hoist winches and chains (160 and 200, ring 74-86); cracks 161.4 and 198.6 only; fissure web on the ceiling. Nothing else on the spire field or the ceiling here |
| **Crown** (SW) | 208-248 | **Obsidian Crown** (228, island in the lava ring, ring 101-127, +60 to +100); cracks 221.4, 228.6 under it; alcove 210 (+20); alcove 240 (+44); crust spot 235; PoolCorner (240, crust) |
| **Stacks** (W) | 248-292 | **Twin Stacks** (compass W, 270 / 138); BasaltOrgan wall group (255, crust against ring 96); cracks 266.4, 273.6; VentYard (282, crust); alcove 285 (+32); stalactites 250 and 285; hung chunk 255 |
| **Chains** (NW) | 292-340 | ChainBay wall group (300, ring 96, +36 to +50); small spires 300, 318; PoolCorner (305, crust); cracks 311.4, 318.6; alcove 330 (+20); crust spot 320; hung chunk 300 |

Alcoves are at 15, 45, 120, 150, 210, 240, 285, 330 (ledge heights in section 8). Cracks (section 8.1) sit only on
the ring-96 sides that carry no alcove, wall group, dam or lead, and never at 166-194 (behind the fall).

Compass looks from the top floor (each about plus or minus 51.6 degrees wide):

| Look | What shows |
|---|---|
| N | the landing (deck, posts, signs, rail, lamp); the Ember Stone glowing red right of it; stalactites at 335; the chunk at 30 |
| E | the Lantern Spire with its two shoulders and lantern; small spires 72 and 108 lower; fissures over the dam; the chunk at 60 |
| S | the crucible looking down into its molten top, its chains and anchor plates, the fissure web, both hoist chains, the S name plate |
| W | the Twin Stacks, copper with ash bands and glowing collars, smoke under the ceiling; stalactites at 250 and 285; the chunk at 255 |

Every look has a different silhouette: a block with a red glow, a tower with a lantern, a bowl on chains, two
chimneys.

---

## 4. Colours

### 4.1 Palette (BiomePalette[6], generated, unchanged)

| Key | Hex | Oklab L / C / h | Luminance | Render (preset, vertical) | Used for |
|---|---|---|---|---|---|
| cliff (wall) | #4A3436 | 0.351 / 0.032 / 13 | 0.042 | 0.322 | the cliffs (BiomeBuild), unless the fallback is on |
| second | #372628 | 0.290 | 0.024 | 0.266 | the tile's dark square (not a part colour) |
| cap | #7A5446 | 0.483 / 0.056 / 41 | 0.109 | face 0.444, top 0.462 | terrace caps' lit layer, alcove ledges |
| pop (accent) | #FF4A1F | 0.666 / 0.223 / 34 | 0.263 | 0.579 | animal spot markers only (non-Neon) |
| glow | #FF5A0A | 0.682 / 0.213 / 40 | 0.286 | - | PointLight and particle colour |
| glowNeon | #FF5A0A x 1.0 | renders #FF6D00 (measured), L 0.705 | - | - | the lava of the heroes, the crucible's flanks and seams |
| oreNeon | #FF4A1F x 1.0 | renders #FF3300 (measured), L 0.649 | - | - | the Ember Stone (N) |
| digBase / digAlternate | #261F20 / #1C1718 | 0.248 / 0.211 | 0.015 / 0.009 | top 0.235 / 0.200 | the test floor (Max's decision) |
| back1-5 | #3A1512 ... #F29A3A | 0.252 ... 0.760 | 0.015 ... 0.423 | - | **not used** (replaced by smoke1-5: back1 and back2 are under the near-black line) |

### 4.2 The value ladder (dark biome: the lead is the brightest glow)

Rendered Oklab L, modelled under the section 16 preset (Neon from the chart fit):

1. **Glow, brightest first:** `lavaHot` 0.894 (the lead only: the fall's core, the molten dome, the spout) >
   `glowNeon` 0.705 (the crucible's flanks and seams; the heroes' lava) > `windowNeon` 0.675 (spire windows, the
   lantern) > `oreNeon` 0.649 (the Ember Stone) > `lavaDim` 0.630 (the lava ring's surface and lip) > `crackNeon`
   0.580 (the wall motif, the ceiling fissures).
2. **Plain, lightest first:** ash 0.747 (Lantern Spire, the lightest solid), sheen 0.678 (the crown's lit edges),
   bridgeStone 0.634, copper 0.557, damStone 0.549, ironLight 0.529, rockLight 0.494, iron 0.471, cap face 0.444,
   then the darks (4.4).
3. **Large surfaces:** the ceiling 0.471 (a bottom face, lit from below), the backdrop 0.41 / 0.45 / 0.49 at the top
   three bands and 0.61 / 0.72 at the glowing bottom two, the wall 0.386 (fallback; 0.322 bible), its dark squares
   0.316, the floor's top 0.235.

What it buys:
- The lead owns the only near-white glow, 0.19 over any other Neon.
- Every hero is a plain body a clear step over the wall (+0.16 to +0.25) with one Neon accent (the bridge's cracks,
  the dam's spouts, the crown's pool and seams).
- The compass pieces sit in four value and hue bands: S white-hot and orange on dark iron, E pale ash, W copper (mid,
  saturated), N red glow.
- The lava ring, a large Neon surface seen mostly edge-on, is held 0.075 under the heroes' lava.

### 4.3 Secondary colours (keys in `B06.colors`; computed)

"Render": modelled L under the section 16 preset (V vertical, B bottom face, T top face). Every key is 0.07
luminance or more; none is pink (hue 330-25 with C 0.08 or more: emberRock is h 33, obsidian C 0.026).

| Key | RGB | Oklab L / C / h | Lum. | Render | Use |
|---|---|---|---|---|---|
| ceiling | 112, 88, 84 | 0.484 / 0.033 / 29 | 0.111 | B 0.471 | the slab's underside (plain, no tile) |
| trimDark | 96, 76, 74 | 0.437 / 0.027 / 25 | 0.082 | V 0.400 | trim stripes; the name plates |
| trimMid | 120, 92, 84 | 0.501 / 0.039 / 37 | 0.123 | V 0.460 | the trim's tiled stripe |
| plateText | 255, 188, 120 | 0.843 / 0.115 / 66 | 0.586 | (unlit text) | plate letters: 5.7 : 1 on the rendered plate |
| capShade | 92, 72, 72 | 0.423 / 0.027 / 18 | 0.074 | V 0.39 | ledgeShade: the dark band at the foot of each cap's front |
| rock | 94, 76, 78 | 0.436 / 0.024 / 11 | 0.081 | V 0.399 | stalactites, hung chunks, crust plates' dark faces |
| rockLight | 128, 104, 100 | 0.540 / 0.032 / 29 | 0.154 | V 0.494 | basalt, outcrops, pool rims, small spires, alcove arches |
| crucibleIron | 88, 78, 80 | 0.434 / 0.014 / 4 | 0.081 | V 0.397, B 0.420 | the bowl's body (darker than the ceiling behind it by 0.074) |
| iron | 112, 100, 100 | 0.515 / 0.015 / 18 | 0.135 | V 0.471 | chains, lugs, merlons, winches |
| ironLight | 132, 118, 116 | 0.578 / 0.018 / 27 | 0.191 | V 0.529 | the landing deck, chain highlights |
| ironDark | 90, 80, 82 | 0.442 / 0.014 / 4 | 0.085 | V 0.404 | pulleys, anchor plates, cage posts |
| ash | 206, 192, 182 | 0.817 / 0.021 / 58 | 0.542 | V 0.747 | the Lantern Spire (compass E) |
| copper | 186, 104, 66 | 0.603 / 0.117 / 45 | 0.207 | V 0.557 | the Twin Stacks (compass W) |
| emberRock | 122, 66, 54 | 0.445 / 0.080 / 33 | 0.083 | V 0.411 | the Ember Stone's crust plates (compass N) |
| bridgeStone | 176, 150, 134 | 0.692 / 0.039 / 54 | 0.328 | V 0.634 | the Ember Bridge |
| damStone | 156, 118, 100 | 0.599 / 0.055 / 47 | 0.209 | V 0.549 | the Lavafall Dam |
| obsidian | 86, 76, 90 | 0.432 / 0.026 / 316 | 0.079 | V 0.394 | the crown's spikes |
| sheen | 176, 168, 182 | 0.743 / 0.022 / 311 | 0.406 | V 0.678 | the spikes' lit edges (obsidian's gloss) |
| recess | 92, 72, 72 | 0.423 / 0.027 / 18 | 0.074 | V 0.387 | alcove backs |
| smoke1 / 2 / 3 | 96, 80, 80 / 112, 90, 86 / 134, 98, 84 | 0.447 / 0.488 / 0.529 | 0.088 / 0.114 / 0.144 | V 0.410 / 0.448 / 0.486 | the backdrop's dark smoke, top first |
| smoke4 / 5 | 206, 120, 60 / 240, 164, 82 | 0.656 / 0.778 | 0.269 / 0.457 | V 0.606 / 0.716 | the backdrop's glowing horizon |
| farSpire | 94, 72, 68 | 0.42 | 0.074 | V 0.39 | far spire outlines (on smoke4 and smoke5 only) |
| hot | 255, 236, 210 | - | - | - | a particle colour only (embers fade to it) |

Distances that matter (computed, rendered): copper to smoke2 0.137 and to smoke3 0.093 (so the stacks stand mostly in
front of smoke1 and smoke2, and carry ash bands; section 11); ash to smoke2 0.299; crucible iron to the ceiling dL
0.074 (plus its glowing outline and a light that brightens the ceiling round it).

### 4.4 The darks: the wall, the fallback, and why it is not one black field

**The model's verdict on the bible's wall.** #4A3436 renders at most its own L 0.351 under a white ambient at
exposure 0, and 0.322 under this preset (dark squares 0.266). Glow Circuit's wall at 0.31 was called "monotone deep
blue"; its fallback (0.37) was accepted. Worse, any top light that lifts the dig floor (#261F20, top face 0.235) brings
the floor within 0.089 of this wall: under the 0.10 rule. With Brightness lowered to about 0.15 the bible's wall
meets the rule again only just (about 0.10), and then every cap and the floor go flatter.

**The fallback (proposal; the world session decides).** `wallFallback = true` paints every cliff (Element `cliff*`)
in `fallback.cliff` = **#5E4648** (94, 70, 72), exactly as Biome04's switch. `palette_check.py` on a copy with the v003
swaps (`pal_fbD.json`): **0 problems**.

| | Bible #4A3436 | Fallback #5E4648 |
|---|---|---|
| Oklab L / C / h, luminance | 0.351 / 0.032 / 13, 0.042 | 0.42 / 0.03 / 13, 0.072 (over the near-black line) |
| checker step (strong tile) | 0.061 | 0.075 |
| floor to wall (model, palette) | 0.11 | 0.17 |
| cap over wall | +0.13 | +0.06 (rule +0.05) |
| border Sudsy -> Ember / Ember -> Upside | dL 0.50 / 0.45 | dL 0.43 / 0.39 (rule 0.15) |
| accent to own wall | 0.37 | 0.31 (rule 0.20) |
| temperature | neutral | neutral (C under 0.035) |
| rendered face / dark squares (preset) | 0.322 / 0.266 | **0.386 / 0.316** |
| rendered floor-to-wall (rule 0.10) | **0.089** | **0.152** |

The tighter numbers with the fallback: cap +0.06 (rule 0.05); the rest have margin. The bible is regenerated if it
is adopted, not edited.

**The planned darks, from largest to smallest:**
1. **Lifted darks.** Every part colour other than the palette's wall and floor is 0.07 luminance or more. The darkest
   large surface (the wall) renders 0.386 with the fallback; the dig floor is darker on purpose (the player's own
   layer reads apart from the wall).
2. **Value steps at every ledge.** Every cap's front is a lit 2-stud band (cap, 0.444) over a 2-stud shaded band
   (`ledgeShade`, capShade 0.39), so each terrace edge reads as a step, and the lava ring's front carries a glowing
   lip on top (lavaDim): from the bottom floor the black wall ends in a glowing line 23 degrees up, all the way round.
3. **The motif:** 14 glowing stepped cracks on the black wall and 8 on the spire field's cliff (section 8.1), lava
   seeping down from the lava ring, 3 to 6% of each wall side they sit on.
4. **Light from below:** ColorShift_Bottom orange lights every underside: the ceiling (0.471), the bowl's steps, the
   bridge's arches, every overhang and corbel. Nine PointLights pool warm light where the lava is (the fall's foot,
   the dam's basin, the crown's pool, the bridge's gap, the crucible's top).
5. **Mid-tone bodies:** the heroes and compass pieces are plain bodies 0.16 to 0.36 over the wall (ash, bridgeStone,
   damStone, copper), so the frame always holds a lighter mass against the dark.
6. **The backdrop's gradient** runs dark smoke (0.41) to a glowing horizon (0.72), with far spires in silhouette on
   the glow.

A typical bottom raised view then holds at least six value bands: floor 0.24, dark squares 0.32, wall 0.39, ledge and
ceiling 0.44-0.47, hero bodies 0.55-0.75, lava 0.58-0.89.

### 4.5 Neon part colours

The fit (exposure 0) clips any channel over 133 to 255, so a dimmer orange needs red under 133 (scaling the glow down
drifts it to red). Rows marked "fit" need a Neon chart row under the EmberCore preset (21.4).

| Key | Part colour | Render | L / C / h | Where |
|---|---|---|---|---|
| lavaHot | 255, 120, 108 | #FFD3AA (fit) | 0.894 / 0.073 / 64 | **the lead only:** the fall's core strip, the molten dome, the spout's lava |
| glowNeon | palette (255, 90, 10) | #FF6D00 (measured) | 0.705 / 0.199 / 46 | the crucible's molten plate, seams and drips, the fall's body; the dam's spouts, the bridge's cracks, the crown's pool and seams, lantern cores, furnace doors |
| windowNeon | 127, 90, 30 | #EB6D00 (fit) | 0.675 / 0.180 / 49 | spire windows |
| oreNeon | palette (255, 74, 31) | #FF3300 (measured) | 0.649 / 0.239 / 33 | the Ember Stone's core faces |
| lavaDim | 123, 85, 30 | #DD5C00 (fit) | 0.630 / 0.180 / 45 | the lava ring's surface and its lip band, the splash pool, stalactite tips |
| crackNeon | 117, 81, 30 | #C94E00 (fit) | 0.580 / 0.171 / 43 | wall cracks, ceiling fissures, the trim's line |

`lavaHot` is pale (C 0.073), so it reads white-hot, not amber: 0.144 from Glow Circuit's accent #FFA022. The
vault's "Lava and ember" recipe: "Give fire effects a white-hot core and a dark rim".

### 4.6 The accent nudge: none proposed

The rendered gap from Blossom Valley's pink accent was 0.08 (rule 0.10); the model has 0.109. Moving Ember's accent
toward orange widens it, but Glow Circuit's #FFA022 (two places up) needs 25 degrees and 0.15:

| Candidate | to Blossom's accent | to Glow Circuit's (hue gap) | to Ember's own glow | palette_check |
|---|---|---|---|---|
| #FF4A1F (now) | 0.109 | 0.170 (32) | 0.028 | 0 problems |
| #FF5020 | 0.115 | 0.161 (31) | 0.020 | 0 |
| #FF5424 | 0.118 | 0.156 (31) | 0.016 | 0 |
| #FF5A28 | 0.123 | 0.146 (30) | 0.012 | **2 problems** (Glow Circuit two apart, 0.146) |

The best clean candidate gains 0.009, about a third of what the render needs, and puts the accent 0.016 from
Ember's own glow (the two roles would merge). The corridor between pink (hue 8) and Glow Circuit's amber (hue 66) is
too narrow. Keep #FF4A1F. Biomes 1 and 6 are never on screen together, and the accent is only on spot markers here.

---

## 5. The glow rules for Ember

- **G1. Rock is dark, lava is light.** Neon only on lava (falls, pools, the lava ring, molten tops), in cracks,
  seams and fissures, in windows and lantern cores, and in the Ember Stone. Never a whole face of rock or metal.
- **G2. The ladder** of 4.2: lavaHot only on the lead; nothing else above glowNeon.
- **G3. Cracks are stepped:** segments 1.2 wide and 0.4 proud, alternating vertical runs (4 to 10) and jogs (4),
  each on one flat side of the 24-gon. Two cracks on one side are at least 8 studs apart.
- **G4. Share:** a crack covers 3 to 6% of the wall side it is on; no wall side carries more than two. The lava ring,
  the falls and the Ember Stone are flows or ore and are exempt (`GlowExempt = true`, for a later check).

---

## 6. The lead, then each hero

| Landmark | Level | Angle / ring | Bands | Height | Seen (computed) |
|---|---|---|---|---|---|
| Great Crucible + fall | hung; fall on the crust | 180 / 108 (bowl), 87 (fall) | 12-120 | 108 (fall foot to anchors) | reveal: 22.6-83.7% of the frame height; top floor: S compass 10.6 x 24.0 deg; middle: bowl 17.5 x 12.4 deg |
| Ember Bridge | over the lava ring | 135 / 106-118 | 60-120 | 60 (lava to anchors) | reveal: 8-33% of the width; middle: 26.7 deg wide, 6.5-9.5 deg up |
| Obsidian Crown | island in the lava ring | 228 / 101-127 | 60-100 | 40 | reveal: 72.6-89.1% of the width; middle 12 x 19.6 deg |
| Lavafall Dam | crust and black wall | 90 / 80-96 | 12-76 | 64 with its towers (50 the wall) | bottom E view: 27 x 26 deg |

The lead is 1.69 times the next tallest (the dam with towers); 1.8 against the bridge as a structure.

### 6.1 The Great Crucible (lead)

**Bowl** (Model `GreatCrucible`, `LF_AllowFloat`). Built in a local frame `bowl` (Kit.frame at 180, ring 108, the
rim's top at +112 before the tilt; +Z towards the pit), then tilted (section 20.2):
- **Rim:** a square ring 32 outer, bars 3 wide, 3 tall (rim top 0, bars -3 to 0), its four outer corners stepped in
  4 (a 4 x 4 notch: the octagon read). The near bar is split round a 6-wide spout gap.
- **Tiers below,** each two crossed slabs (outer size x height, corner step): T2 28 x 4 (step 4), T3 22 x 4 (step
  4), T4 16 x 3 (step 4), foot 10 x 2 (step 2): -3 to -16. A cooled drip under the foot: 4 x 3 x 4 rock and a 2 x 2 x
  2 `lavaDim` tip (-16 to -21). In `crucibleIron`.
- **Molten top:** a `glowNeon` plate 26 x 1 x 26 inside the rim, its top 0.4 over the rim bars; a `lavaHot` dome 14 x
  1 x 14 on it (to +1.4). From the top floor the eye looks over the tilted near rim into it (3 degrees of molten
  surface, 13 wide).
- **Merlons:** 11 iron blocks 4 x 2 x 3 on the rim bars (3 per side at along -10, 0, 10; two on the near side, either
  side of the spout).
- **Seams:** a `glowNeon` band 0.6 tall round the top of T2, T3 and T4 (two crossed slabs each, 0.2 proud), right
  under each overhang: from below every step has a glowing line. **Overflow:** three `glowNeon` drips down the near
  flank from the rim (stepped, 2 wide; 4, 7 and 5 long).
- **Lugs:** four iron blocks 4 x 5 x 4 outside the rim's corners (centres at along and depth plus or minus 18), from
  -3 to +2, each with a 2 x 2 x 2 ironDark eye on top.
- **Spout:** a chute 6 wide, 1.5 thick, 5 long out of the spout gap (iron), with a `lavaHot` strip 4 x 0.4 x 5 on it.

**Tilt.** 12 degrees about the tangent axis through the far rim's top edge (local z = -16, the rim top), the pit
side going down. Computed: the near rim top at +105.3, the near lugs' tops at +106.1 (ring 91.5), the far lugs'
tops at +113.2 (ring 124.8), the spout tip at ring 88.0, +103.6, the drip's tip at ring 112.7, +88.1.

**Chains** (four, straight down from ceiling anchors over each lug's top: a chain hangs plumb): links alternate a 2 x
3 x 1 and a 1 x 3 x 2 iron block; the near chains 13.9 long, the far 6.8. An `ironDark` anchor plate 6 x 1 x 6 under
the slab at each top.

**Fall** (Model `CrucibleFall`, `GlowExempt`): from the spout tip straight down to the crust (+12): a `glowNeon` body
8 along x 3 deep (ring 85.5-88.5), 91.6 tall; a `lavaHot` core strip 3 wide, 0.4 proud on its pit face; eight
`glowNeon` lumps 2 x 4 x 2 on its two sides, staggered every 10 to 12 studs (a thick slow fall, not a beam). It passes
6.5 studs in front of the lava ring's lip.

**Splash pool** on the crust (ring 78-94, along -10 to 10): a stepped `rockLight` rim (1 tall), a `lavaDim` pool 16
x 0.4 x 10, a `glowNeon` patch 6 x 0.4 x 4 where the fall lands (lavaHot stays on the fall and the bowl), three cooled
`rock` plates.

**Hoist rig** (Model `HoistRig`, Element "lead"): at 160 and 200, ring 80:
- a winch on the crust: an ironDark base 12 x 2 x 10, two iron side frames 2 x 10 x 8, a drum along the ring (two
  crossed slabs 8 x 6 x 4 and 8 x 4 x 6), a crank (2 x 6 x 2 and 2 x 2 x 4); top +24;
- a heavy chain straight up from the drum's top to a pulley block under the slab: links 3 x 6 x 1.5 and 1.5 x 6 x 3,
  iron, about 16 links;
- a pulley block 6 x 6 x 6 ironDark with a stepped wheel (two crossed slabs 8 x 8 x 2) under the slab.
- In the reveal hold they stand at 33-44% and 56-67% of the frame width, the full height from the crust to the
  ceiling: the frame round the fall.

**Lights:** `CrucibleTop` on the dome (range 28, brightness 2, (255, 170, 90)): the ceiling round the bowl and the
chains glow; `FallFoot` on the pool's rim (range 30, 1.6): the black wall round the fall and the crust; `FallMid` on
the lava ring's lip band beside the fall (+58.5, range 22, 1.2): the black wall's top round the fall.

**Particles:** embers from the molten top (short, to the ceiling); drips down the fall (two unseen plates beside it,
1.4-stud squares falling 10-14 studs a second); sparks and splash at the foot; heat shimmer beside the fall; embers
rising from the pool past the pit edge (lifetime 12: "embers rising past the player").

**Element tags:** compass S on the rim, molten plate and dome, merlons, lugs and eyes, spout, T2 and its seam, the
four chains and anchor plates (the parts in the top floor's strip); `lead` on T3, T4, the foot, the drip, their
seams, the overflow drips, the fall, the pool and the hoist rig.

### 6.2 Ember Bridge (SE, 135)

A straight stone bridge along the ring over the lava, broken in the middle, its broken ends held on chains.
- **Deck:** two halves on a chord at ring 110 (along -28 to -3 and 3 to 28; a 6-stud break), `bridgeStone` slab 8 deep
  x 2 (+80 to +82), parapets 1 wide on both edges (+82 to +85) crenellated with 2 x 1 x 1 merlons; each broken end
  sags 6 degrees towards the break.
- **Supports:** two stepped piers in the lava at along plus or minus 14 (`bridgeStone` 10 x 8 x 10, +60 to +68; 8 x 8 x
  8, +68 to +76; a corbel 10 x 4 x 10, +76 to +80, top-heavy), and at the deck's two ends stepped `rockLight` outcrops
  (10 x 20 x 10 with a 12 x 2 x 12 cap) on which the deck lands.
- **Chains:** four, from the broken ends' corners (+85) plumb to ceiling anchor plates: 35 studs, 4-stud iron links.
- **Glow (one accent):** two stepped `glowNeon` cracks along each half's pit face; the lava under the break glows up
  (a 2 x 1 x 2 `glowNeon` bubble block on the lava carries the `BridgeGap` light: range 22, 1.4).
- From the middle floor its underside (arches, corbels) is seen 6.5 to 9.5 degrees up, lit orange from below.
- Element "hero"; Model `EmberBridge`, `LF_AllowFloat` on the chains' model.

### 6.3 Obsidian Crown (SW, 228)

Nine stepped black spikes in a ring round a lava pool, on a rock island in the lava ring.
- **Island:** `rockLight` 26 x 3 x 26 in two crossed slabs (+60 to +63), a basin 18 x 2 x 18 (+63 to +65), a
  `glowNeon` pool 14 x 0.4 x 14 at +65 (its one Neon accent, with the seams).
- **Spikes:** nine on a circle of radius 11 round the pool (40 degrees apart), heights over the basin 35, 25, 31, 21,
  33, 23, 29, 19, 27 (jagged, the tallest at the back right). Each: three stacked `obsidian` blocks 6 x h1 x 6, 4 x h2
  x 4, 2 x h3 x 2 (h1 : h2 : h3 = 5 : 3 : 2), a `sheen` strip 0.6 wide on the pit-facing corner of the lower two
  blocks (the gloss), and on four spikes a stepped `glowNeon` seam up the face that looks at the pool.
- **Light** `CrownPool` on the pool (range 22, 1.5): the spikes' inner faces glow; from the pit the far spikes show
  their lit inner faces between the near ones.
- Top +100 (40 studs). In the reveal hold it fills 72.6-89.1% of the width; at the pan's 168 end it slides half out
  (one hero in each pan end).
- Element "hero"; Model `ObsidianCrown`.

### 6.4 Lavafall Dam (E, 90)

A cracked stone dam holding back the lava ring, three spouts pouring down its face: the bible's three black-wall
falls in one place.
- **Main face** on side 90, from the crust (+12) to +62: `damStone` 22 wide (fits: half-side 11.6 at ring 88), its
  face at ring 88, 8 thick (back on the black wall at 96); three `rockLight` courses 0.6 proud at +24, +36, +48; three
  stepped `crackNeon` cracks.
- **Buttresses** at the two corners (82.5 and 97.5): stepped blocks 4 wide x 8 deep, +12 to +56, turned to the corner's
  bisector, covering the joints to the wings.
- **Wings** on sides 75 and 105: `damStone` 12 wide, face at ring 92, 4 thick, +12 to +44, stepped down at their outer
  ends; one crack each.
- **Parapet** +62 to +64 with merlons, and two **sluice towers** at along plus or minus 11 (6 x 12 x 6, +62 to +74, a
  stepped 8 x 2 x 8 cap): from the middle floor two verticals over a parapet seen from above.
- **Spouts:** at along -8, 0 and 8, +46: iron lips 4 x 3 x 4; each pours a `glowNeon` fall 3 wide x 1.5 deep down the
  face into the basin (+13), with two lumps each.
- **Basin** on the crust (ring 80-88): `rockLight` trough 28 x 2 x 8 with a `glowNeon` pool 24 x 0.4 x 6; light
  `DamBasin` on its rim (range 28, 1.6).
- From the bottom floor's E view it is 27 x 26 degrees. Element "hero"; Model `LavafallDam`.

---

## 7. Flow features

1. **The crucible's fall** (section 6.1): 91.6 studs of Neon, the longest and brightest flow.
2. **The lava ring** (Model `LavaRing`, Flow, `GlowExempt`, `LF_AllowOverlap`): a `lavaDim` Neon ring 0.4 thick on top
   of cap 2 from ring 95 to 128 (`Kit.ringSolid`, 72 parts), and a lip band on cap 2's pit face (ring 94.6 to 95, +58.5
   to +60.4, `Art.ringFace`, 24 parts): from the bottom floor the black wall's top edge glows all round; from the
   landing (45 degrees down over the north) the whole lava ring is seen. About 30 cooled crust plates (`rock`, 6 to
   10 square, 1 thick, tops at +61) lie on it in clusters by the bridge, the crown and the dam (stepping slabs).
3. **The dam's three spouts** (section 6.4): the bible's three black-wall falls.
4. **The two heavy chains** (the hoist rig, section 6.1).
5. **Small spills:** at five points of the lip (63.6, 138.6, 228.6, 318.6, 345) a stepped `lavaDim` drip 2 wide runs
   4 to 8 studs down the black wall from the lip band and feeds the top of the crack below it.

The lava ring and the falls never touch the dig floor: the fall lands on the crust at ring 85.5, 21.5 outside the pit.

---

## 8. Walls, alcoves and animal spots

### 8.1 The motif: glowing stepped cracks

`B06.cracks = { { angle, wall, along start, steps } }`: wall 1 = ring 96 (+12 to +56, the black wall's cliff), wall
2 = ring 128 (+60 to +72). Steps alternate a vertical run (down) and a jog (along, sign = direction), starting under
the lip: e.g. `{ 34, 1, -4, { 8, 4, 10, -4, 6, 4, 8 } }`. Each segment is a `crackNeon` box 1.2 wide, 0.4 proud
(Biome.onWall); every segment's along is checked by `fits()` on its side. Some end in a 2 x 2 `lavaDim` ember pocket.
- Ring 96, fourteen, only on the nine sides that carry no alcove, wall group, dam or lead (sides 0, 60, 135, 165, 195,
  225, 270, 315 and 345), at most two per side and 8 or more apart: 3.6, 56.4, 63.6, 131.4, 138.6, 161.4, 198.6,
  221.4, 228.6, 266.4, 273.6, 311.4, 318.6, 345. None at 166-194 behind the fall.
- Ring 128 (seen from the middle floor only: the lava lip hides it from the bottom floor), eight, two or three
  segments each: 15, 45, 75, 105, 150, 255, 300, 345 (none behind the crown's island).
- Five of the ring-96 cracks (63.6, 138.6, 228.6, 318.6, 345) start from a spill at the lip (section 7).

### 8.2 Alcoves (8) and crust spots (4): 12 animal spots

`Biome.alcove` with `B06.alcove = { recess = (8, 7, 0.6), ledge = (9.4, 1, 3.2), arch = (9.4, 1.4, 1), spot = (3,
0.3, 3), archColor = "rockLight", spotColor = "pop" }` plus a `windowNeon` lamp 4 x 0.6 x 0.4 under each arch (as
Biome04's).

| Angle | Ledge height (band) | Seen best from |
|---|---|---|
| 15 | +32 | bottom (N look, under the landing's right) |
| 45 | +20 | bottom |
| 120 | +44 | bottom, middle (its top) |
| 150 | +32 | the reveal frame (left of the fall, 28-33% of the width) |
| 210 | +20 | the reveal frame (right, 68-74%) |
| 240 | +44 | bottom |
| 285 | +32 | bottom (beside the BasaltOrgan) |
| 330 | +20 | bottom |

All at multiples of 15 degrees, centred on a side (fits: along plus or minus 4.7 of a 12.64 half-side). Three heights
(+20, +32, +44) so some spot is just above the eye at every depth below the middle. From the bottom floor an alcove is
about 5 x 4 degrees (26 x 22 px on a phone).

Crust spots (`AnimalSpot_Crust1-4`, Where "lower terrace") at ring 70: 40, 130, 235, 320.

### 8.3 Wall pieces and the corner rule

Every piece on a wall (alcoves, cracks, the dam's faces, the wall groups) stays on one flat side of the 24-gon:
`fits(cfg, B, angle, ring, width, what)` asserts it (Biome04's helper, with `B.wallMargin = 0.5`). Half-sides: 8.43 at
ring 64, 11.58 at 88, 12.64 at 96, 16.85 at 128.

---

## 9. The ceiling

A rock lid split by glowing fissures, with blocky stalactites and the chains.
- **Slab:** `ceiling` (112, 88, 84), `ceilingTile = false` (Glow Circuit's tiled slab read as cage ribs from the top
  floor). Lit from below by the preset: 0.471.
- **Fissures** (Model `Fissures`, `GlowExempt`): stepped `crackNeon` lines 1.2 wide, 0.4 under the slab, each 2 or 3
  segments of 8 to 16 with right-angled turns:
  - a web of six round the crucible's anchor plates, radiating out 20 to 36 studs (none crossing an anchor plate):
    the bible's "glowing fissures round it";
  - four more: over the bridge (135), the dam (90), the stacks (270) and the crown (228).
  - Two parallel fissures stay 8 or more apart.
- **Stalactites:** seven clusters of three (8, 14 and 20 long: the bible's 8 to 20), each stalactite stepped (6 x 6,
  then 4 x 4, then 2 x 2 blocks of `rock`, the lengths split 2 : 3 : 5) with a 1 x 1 x 1 `lavaDim` drip at its tip:
  at 40/ring 120, 65/100, 110/132, 250/96, 285/128, 320/110, 335/140. None over the landing (345-15 within ring 90),
  none within 20 studs of the crucible's or the bridge's chains, none in 150-210.

---

## 10. Floating and hanging

The bible's "Floating and hanging" for Ember: rising embers; rock chunks with glowing undersides within 20 studs of
the ceiling; flat dark ash clouds. Nothing floats loose:
- **Hung rock chunks** (five, Model `HungChunk`, `LF_AllowFloat`, Element "hanging"): a stepped `rock` chunk (8 x 4 x
  8 over 6 x 2 x 6) with a `lavaDim` plate 6 x 0.4 x 6 under it (the glowing underside), on a 2-stud iron chain from the
  ceiling; bottoms 10 to 16 under the ceiling: at 30/ring 90, 60/112, 120/96, 255/104, 300/92. None in the reveal zone.
- **Ash clouds** are slow smoke particles under the ceiling (section 15), not parts: a flat dark slab would read as a
  floating floor.
- **Embers** are particles.
- The crucible, the bridge's chains and the hung pieces all hang plumb on chains 1 to 2 studs thick (the hoist chains
  3).

---

## 11. The compass pieces

Rule 1 (FIX3) measured as `compass_measure_v2` does (every face of every `compass` part every 1.5 studs; the floor
edge at radius 64 from the top_level capture camera; the landing's deck, hang posts, name signs and rails as
blockers; other parts not modelled). "Inside the strip": FIX3's formula from the pit-centre eye.

| Dir | Piece | Angle / ring | Parts tagged compass (band) | Inside the strip (h x w studs) | Model: seen, box (h x w deg) | Dominant colour (render L) |
|---|---|---|---|---|---|---|
| S | Great Crucible (rim, molten top, T2, lugs, spout, chains, anchor plates) | 180 / 108 (tilted) | about +98 to +120 | 18.9 x 36 | **96.5%**, 10.6 x 24.0 | white-hot and orange glow (0.89, 0.71) on dark iron (0.40) |
| E | Lantern Spire: a stout `ash` spire with a lantern cage and an overhanging cap, two shoulder spires | 90 / 140 | +94 to +118 | 22.6 x 42 | **81.9%**, 8.2 x 16.2 | pale ash (0.75), orange windows |
| W | Twin Stacks: two `copper` chimneys (to +116 and +110) with `ash` bands, `glowNeon` collars and flared iron caps, joined by a pipe | 270 / 138 | +94 to +116 | 20.3 x 32 | **86.5%**, 7.5 x 12.8 | copper (0.56), ash bands |
| N | Ember Stone: a giant stepped lump of ore on a pedestal, `oreNeon` faces under `emberRock` crust plates | 11.5 / 136 | +96 to +114 | 17.9 x 26 | **63.5%** (landing 25.4%, floor 11.1%), 7.0 x 10.6 | red-orange glow (0.65) |

All four meet 60% and 6 x 10 degrees in the model. **N is tight:** the landing's deck hides its lower left (below
about +99.8 behind the deck from the camera) whatever the shift (11.5 degrees plain, or 10 with the upper blocks
shifted clockwise 4 to 5: 63.7%). If the build measures under 60%, raise the stone 2 studs (pedestal +2) and tag from
+98. Every piece is a different silhouette: a bowl on chains, a tower with a lantern, two chimneys, a lumpy block.

Details:
- **E, Lantern Spire** (Model `LanternSpire`, Direction "E"): base 22 x 18 x 18 (+76-94, Element "hero"), tier 2 18 x
  8 x 14 (+94-102), tier 3 14 x 4 x 12 (+102-106), a lantern of four ironDark posts 2 x 8 x 2 (+106-114) round a
  `glowNeon` core 8 x 6 x 8, a cap 16 x 2 x 16 (+114-116, overhanging), a finial 4 x 2 x 4 (+116-118); five
  `windowNeon` windows 2 x 3 x 0.4 on the pit faces of the base and tier 2. Shoulders at along plus or minus 16: 10 x
  18 x 10 (+76-94, hero), 8 x 8 x 8 (+94-102), stepped iron caps 10 x 2 x 10 and 6 x 2 x 6 (+102-106), one window each.
  Light `Lantern` on the core's top (range 24, 1.4).
- **W, Twin Stacks** (Model `TwinStacks`, Direction "W"): stacks at along -9 (to +116) and 9 (to +110): base 12 x 18
  x 12 (+76-94, hero) with a `glowNeon` furnace door 4 x 4 x 0.4 in an iron frame at +80 on its pit face; shaft 10 x
  10 copper; two `ash` bands 10.4 x 1 x 10.4 (at +100 and, on the tall one, +108); a `glowNeon` collar 10.6 x 0.6 x
  10.6 three studs under the cap; a flared cap (14 x 2 x 14 over 12 x 1 x 12, iron). A pipe 8 x 4 x 4 (iron) joins
  the shafts at +98 to +102. Smoke from both tops. Light `Furnace` on the tall stack's door (range 18, 1.2).
- **N, Ember Stone** (Model `EmberStone`, Direction "N"): pedestal `rockLight` 20 x 4 x 16 (+76-80) and 16 x 12 x 12
  (+80-92), an iron cradle plate 22 x 2 x 14 (+92-94) with four claws 2 x 6 x 2 rising round the stone (hero); the
  stone: lower 22 x 8 x 14 (+96-104), upper 26 x 8 x 14 (+104-112), top 18 x 2 x 10 (+112-114), all `oreNeon`, with
  `emberRock` crust plates 0.6 proud covering about 40% of its pit face and its top (stepped patches). Light
  `EmberStone` on the cradle plate (range 16, 1.0, (255, 90, 40)).
- **S:** section 6.1.

No compass piece blocks the rail notch, the landing deck or the north plates (N stands at ring 129-143, 45 studs
behind the deck's back edge).

---

## 12. Mid-wall story groups (FIX3 Rule 2)

The black wall (ring 96) is the only tiled wall of any height; its middle and upper bands (+30 to +56) get three
odd-numbered groups, standing on the crust or wall-mounted, never floating (`wallSets` rows in a frame on the wall's
face, as Biome04's; `width` is what `fits()` checks):

| Group | Angle | How | Pieces (1 big, 2 middle, small) |
|---|---|---|---|
| **BasaltOrgan** | 255 (a side's middle: 16 wide fits the 12.64 half-side) | stands on the crust against the wall | seven `rockLight` basalt stacks (stepped square columns, each with an `ash` top cap and one `crackNeon` seam on the big one): 8 x 36 (+12-48), 6 x 26, 6 x 22, then 4 x 14, 4 x 12, 4 x 10, 4 x 8 |
| **VentBay** | 30 | wall-mounted, +34 to +54 | a big stepped ember vent (iron box 10 x 12 x 4 with a `glowNeon` grille of three 6 x 1 x 0.4 slots and a hood 12 x 2 x 6), two pipe runs (2 x 10 x 2 iron, routed at right angles into the wall), two rivet plates 3 x 3 x 0.6, a gauge with a `windowNeon` dot; smoke from the hood |
| **ChainBay** | 300 | wall-mounted, +36 to +50 | a big iron bracket 8 x 6 x 4 with a heavy chain loop hanging from it (a U of 3-stud links, its bottom at +36), two hooks 2 x 4 x 2, three bolts 1 x 1 x 0.6 |

VentBay (14 wide) and ChainBay (10 wide) sit in their sides' middles too (30 and 300), so `fits()` holds.

---

## 13. The kit and story groups

Kit (`ReplicatedStorage.WorldKit.EmberCore`; the bible's prop kit; front -Z, yaw 180 faces the pit; bodies on the
2-stud grid, poles 2 wide):

| Model | Look (rows) |
|---|---|
| EmberVent | a stepped cone of `rock` blocks (6 x 2 x 6, 4 x 2 x 4, 2 x 2 x 2) with a `glowNeon` 2 x 0.4 x 2 mouth; an ember emitter host |
| CrackedSlab | two `rockLight` slabs 6 x 1 x 4 and 4 x 1 x 6 tilted 4 degrees apart, a `crackNeon` strip between |
| LavaPool | a `rockLight` rim (four bars) round a `lavaDim` 6 x 0.4 x 6 |
| AshPile | three stepped `smoke2` blocks (6 x 2 x 6, 4 x 2 x 4, 2 x 1 x 2) |
| ChainPost | an iron post 2 x 8 x 2 on a 4 x 1 x 4 foot, a chain of three links hanging from its top hook |
| CagedLantern | a lantern silhouette: base 4 x 1 x 4, four ironDark bars 1 x 4 x 1 round a `windowNeon` 2 x 3 x 2 core, cap 5 x 1 x 5, ring 2 x 1 x 2, on a 2 x 6 x 2 iron post |
| BasaltStack | three stacked `rockLight` blocks 4 x 4 x 4, 4 x 6 x 4, 4 x 3 x 4 offset 0.5, an `ash` cap |
| SmokeStack | a small `copper` chimney 4 x 10 x 4 on a 6 x 2 x 6 base, an iron cap 6 x 1 x 6 (a smoke host) |
| CrackBlock | a `rock` cube 4 x 4 x 4 with a stepped `crackNeon` line across its front |
| SpireSmall | (not a group item: the small spires are built by `spires()`, section 14) |

Groups (3 or 5 items; { model, along, out, yaw, scale }):
- VentYard: EmberVent (0, 2), EmberVent (-8, -2, scale 0.8), AshPile (8, 1), CrackBlock (-14, 3), CagedLantern (13, -3).
- PoolCorner: LavaPool (0, 2), CrackedSlab (-8, 0), CrackedSlab (8, 3, yaw 160).
- ChainYard: ChainPost (-6, 0), ChainPost (6, 1), AshPile (0, 4).
- SpireYard (spire field): SmokeStack (0, 4), CagedLantern (-7, 0), BasaltStack (7, 2).

Placements ({ group, angle, ring, terrace }): VentYard 60/80/1, ChainYard 115/82/1, PoolCorner 240/80/1, VentYard
282/78/1, PoolCorner 305/80/1, ChainYard 340/82/1 (20 degrees west of north, clear of the landing's 10.4 degrees at
that ring), SpireYard 100/152/3, SpireYard 304/152/3. Groups on the crust stay 6 or more degrees apart (a 5-item
group spans about 20 degrees at ring 80) and clear of the BasaltOrgan (255, ring 86-94) and the dam's wings and basin.
Nothing on the crust at 150-210 but the lead's rig and its pool; nothing under the landing.

---

## 14. The backdrop and the spire field

**Backdrop** (ring 160, +76 to +120), top first: `{ { 10, "smoke1" }, { 10, "smoke2" }, { 8, "smoke3" }, { 8,
"smoke4" }, { 8, "smoke5", tile = true } }` (sums to 44). Dark smoke over the top 28 studs (seen from every floor),
the glowing horizon over the bottom 16 (seen from the middle floor, behind the spires). The bible's dark-to-orange
gradient, lifted over the near-black line (back1 and back2 are 0.015 and 0.046) and with the glow kept below the
strip, so the compass pieces stand on dark smoke.

**Far spires** (Model `FarSpires`, on the backdrop's face, 1 thick): ten stepped outlines (two steps, 0.6 shrink) in
`farSpire` on smoke4 and smoke5 only (12 tall at most, so they never reach smoke3), each with one `windowNeon` 2 x 2
window: at 30, 44, 62, 118, 132, 242, 256, 290, 306, 328. None in 150-210 or within 12 degrees of a compass piece's
direction. From the middle floor they are dark spires on the glow (0.39 on 0.61-0.72).

**Small spires** on the spire field (`spires()`): six stout spires, `rockLight` with stepped iron caps and two to
four `windowNeon` windows each, 24 to 32 tall: 58 (28), 72 (24), 108 (26), 122 (24), 300 (32), 318 (26), at ring 142 to
150. From the top floor their tops are a low skyline under the compass pieces; from the middle floor they are the
bible's "short stout spires with warm lit windows".

---

## 15. Particles and lights

### 15.1 Particles (about 28 emitters; the cap is 40)

Textures as Biome04's (`square`, `smoke`, `sparkle`). Sizes for a phone (1 degree is about 5.4 px): no particle under
0.8 studs at its smallest where it is seen from over 60 studs.

| Kind | Where | Emitters | Spec (rate, lifetime, speed, size, colours) |
|---|---|---|---|
| Embers rising | the lava ring at 40, 100, 135 (the bridge's gap), 228 (the crown's pool), 270, 320 | 6 | 3-4/s, 9-12 s, 3-5 up, 1.2 -> 0.6 (jitter 0.2), glow -> hot, emission 1 |
| Embers past the player | the splash pool and two crust vents near the pit (ring 72-80) | 3 | 4/s, 12-14 s, 6-8 up (to the top floor), 1.4 -> 0.8 |
| Crucible embers | the molten dome | 1 | 5/s, 1.5-2.5 s, 3-5 up, 1.0 -> 0.4 |
| Fall drips | two unseen plates beside the fall | 2 | 6/s, life = the fall's height / mean speed, 10-14 down, 1.6 -> 1.2, glowNeon render colour |
| Fall splash | the pool | 1 | 8/s, 0.6-1.2 s, 4-9, spread 40, gravity -30, 1.4 -> 0.5 |
| Heat shimmer | beside the fall, the dam's basin | 2 | 2/s, 3-4 s, 2-4 up, 4 -> 7, transparency 0.85 -> 1, emission 0 (a soft warm haze) |
| Dam spouts | the basin | 1 splash + 1 drips | as the fall's, smaller |
| Vent embers | four crust vents (VentYard) | 4 | 2/s, 4-6 s, 3-5 up, 1.0 -> 0.5 |
| Smoke | the Twin Stacks' tops, the VentBay hood | 3 | 1.5/s, 3-5 s, 1.5-3 up, 4 -> 8, smoke texture, (96, 80, 80) -> (134, 98, 84), transparency 0.4 -> 1 |
| Ash clouds | under the ceiling at 60, 250, 320 | 3 | 0.5/s, 10-14 s, 0.3-0.8, 10 -> 16, smoke texture, smoke1, transparency 0.6 -> 1 |
| Lantern flicker | the Lantern Spire's core | 1 | a blink (Biome04's), 2.4 studs, 0.8/s |

Total 28. Nothing moves by script; the hosts are tagged `AmbientEffect` (Biome.emitter).

### 15.2 Lights (10 PointLights: 9 here and the landing's; Shadows off; all on the lead, heroes and compass pieces)

| Light | On | Range / brightness / colour |
|---|---|---|
| CrucibleTop | the molten dome | 28 / 2.0 / (255, 170, 90) |
| FallMid | the lava lip band beside the fall (+58.5) | 22 / 1.2 / (255, 130, 50) |
| FallFoot | the splash pool's rim | 30 / 1.6 / (255, 140, 60) |
| BridgeGap | the bubble block on the lava under the break | 22 / 1.4 / (255, 140, 60) |
| CrownPool | the crown's pool | 22 / 1.5 / (255, 140, 60) |
| DamBasin | the basin's rim | 28 / 1.6 / (255, 140, 60) |
| Lantern | the Lantern Spire's core top | 24 / 1.4 / (255, 176, 110) |
| Furnace | the tall stack's door | 18 / 1.2 / (255, 140, 60) |
| EmberStone | the stone's cradle plate | 16 / 1.0 / (255, 90, 40) |
| (landing) | BiomeBuild's lamp | Shared.landingLight |

Every bulb sits on a part (Biome04's `seated`), never in mid-air. Two lights spare under the cap of 12.

---

## 16. The ambience preset (snippet `research/phase3/impl/b06_ambience.luau` in stage 2)

From the vault's "Lava and ember" recipe (Ambient (90, 45, 30), Brightness 1.2, ColorShift_Bottom (255, 80, 30),
haze 2) under the underground rule (GlobalShadows off, the sun overhead, Ambient carries the walls). Its key trick is
kept: an orange ColorShift_Bottom, so every underside glows without a local light. Its dark ambient is not: under it
the wall would render near black.

```lua
	EmberCore = { -- from the vault's "Lava and ember": the orange ColorShift_Bottom lights every underside from below (the
		-- ceiling, the crucible's steps, the bridge's arches). Ambient is high and warm-grey (the recipe's (90, 45, 30)
		-- would render the rock black), the top light low (it lifts the dig floor toward the wall: rule 3), exposure 0
		-- (the Neon chart's condition). A thin smoke haze, so the far wall stays dark smoke, not orange fog.
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 0.3,
			Ambient = Color3.fromRGB(234, 224, 218),
			OutdoorAmbient = Color3.fromRGB(234, 224, 218),
			ColorShift_Top = Color3.fromRGB(170, 140, 120),
			ColorShift_Bottom = Color3.fromRGB(255, 140, 60),
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0,
			ExposureCompensation = 0,
			GlobalShadows = false,
		},
		atmosphere = { Density = 0.26, Offset = 0, Color = Color3.fromRGB(120, 78, 64), Decay = Color3.fromRGB(72, 40, 34), Glare = 0, Haze = 1 },
		grade = { Brightness = 0, Contrast = 0.12, Saturation = 0.08, TintColor = Color3.fromRGB(255, 244, 236) },
		bloom = { Intensity = 0.7, Size = 24, Threshold = 1 }, -- Neon over 1 blooms; plain faces under 1 do not
	},
```

Its place: `BiomeAmbience.order` is positional (biome i uses `order[i + 1]`), so the world session adds
"SudsySprings" and "EmberCore" in that order after "GlowCircuit". If the world session keeps the bible's wall instead
of the fallback, Brightness goes to 0.15 (the floor-to-wall gap is then about 0.10, by the model).

---

## 17. The reveal frame

The hold pose: `Shots.pose("raised", 6, "bottom", 180)` (`lead.angle = 180`): the camera at band +11.74, 12.07 north
of the axis, pitched 25.4 degrees up; the frame runs from -9.6 to +60.4 degrees at its centre column, plus or minus
51.6 degrees across (56.6 on a 19.5 : 9 phone). At ring 112 its edges fall at about 114 and 246 degrees. Computed
(`reveal2.py`, 1358 x 753), left to right:

| Angle | What | Width (% of frame) | Height (% from the top) |
|---|---|---|---|
| 121-149 | **Ember Bridge**: two deck halves over the lava with the break, four chains to the ceiling | 8.2-33.0 | deck 20.5-42.7; chains 14.1-34.3 |
| 150 | alcove (+32) on the black wall | 27.6-32.7 | 60.5-68.2 |
| 160 | hoist chain and winch | 33.0-43.6 | 11.6-83.7 |
| **180** | **Great Crucible**: bowl, chains, anchor plates, fissure web round it | 44.3-55.7 | 22.6-45.4 |
| **180** | **its fall**, white-hot core, to the splash pool on the crust | 48.2-51.8 | 27.0-83.7 |
| 200 | hoist chain and winch | 56.4-67.0 | 11.6-83.7 |
| 210 | alcove (+20) | 68.2-73.7 | 69.7-77.7 |
| 216-240 | **Obsidian Crown** (above the lava lip's line) | 72.6-89.1 | 15.8-46.8 |

Horizontal layers: the crust's pit face (84-100% from the top), the black wall with cracks and two alcoves (54-84%),
the glowing lava lip (51.5-53.7%), the spire field's cliff, low spires and dark smoke (about 42-51%), the ceiling with
the fissure web (10-42%), the trim band and the S name plate (6.5-9.7%), and above it a sliver of Sudsy Springs.

- **The lead fills it from near the bottom to the ceiling:** the fall's foot at 83.7% (the crust, the frame's
  horizon) to the chains' anchor plates at 22.6%: 61% of the frame's height, in the middle.
- **The heroes at its edges:** the bridge left, the crown right. At the pan's 168 end the crown is half out (81-100%);
  at the 192 end the bridge is (0-25%): one in each pan end.
- **Nothing big in front of the lead:** the hoist chains frame it 7 to 11% of the width to either side; the splash pool
  is low (1% of the height); no hung chunk or stalactite in 150-210.
- The lead is the brightest thing in it: lavaHot only there; the heroes' lava is glowNeon, the lip lavaDim.

---

## 18. The budget estimate (computed, `budget.py`)

| Category | Parts |
|---|---|
| Shell (slab 76, trim 100, cliffs 74, caps with ledgeShade 440, backdrop 120) | 810 |
| Landing (shared) | 25 |
| Lead (bowl 59, chains 26, fall 14, pool 14, hoist rig 80) | 193 |
| Heroes (bridge 78, crown 63, dam 62) | 203 |
| Compass pieces E, W, N | 95 |
| Lava ring 126, cracks 130, alcoves 40, crust spots 4, wall groups 48, small spires 72, far spires 40 | 460 |
| Ceiling (fissures 50, stalactites 84) and hung chunks 35 | 169 |
| Story groups (about 10 placements, 4 items of about 6 parts) | 240 |
| Emitter hosts and light bulbs | 40 |
| **Parts** | **about 2,235** |

Plus about 223 Textures, about 28 emitters (their host parts are counted above), 10 lights, about 124 Models, 21
Folders and 5 SurfaceGuis: **about 2,650 instances, 26% of the 10,000 cap** (CP3a built 2,649 to 3,478). 10
PointLights (cap 12), about 28 emitters (cap 40). See-through parts: none planned (the heat shimmer is a particle).

---

## 19. Config: the keys and structure (representative values; the full file comes in stage 2)

`gen/ConfigB06.luau`, required by WorldConfig as `Config.B06` (a world-session snippet). Every stud and colour is here.

```lua
--!strict
-- Config.B06, Ember Core: biome 6's part of WorldConfig (its banner comment stays in WorldConfig.luau).
-- Status: reviewed, not run (2026-12-02): CP3b.
return {
	index = 6, key = "EmberCore", name = "Ember Core", folder = "B06_EmberCore",
	seed = 606, -- which spire windows are lit, the crust plates' small offsets
	strongTile = true, ceilingTile = false,
	heroesOnly = false, -- true: the shell, the landing, the lead, the heroes and the compass pieces only (BandTests greybox)
	-- the darks (spec 4.4): false keeps the bible's #4A3436; true paints every cliff fallback.cliff (proposal: on)
	wallFallback = true,
	fallback = { cliff = Color3.fromRGB(94, 70, 72) }, -- #5E4648: luminance 0.072, palette_check 0 problems
	ledgeShade = { height = 2, color = "capShade" },
	landingColors = { deck = "ironLight", trim = "ironDark", post = "ironDark", rail = "bridgeStone" },
	terraces = {
		{ floor = 12, inner = 64, outer = 96 }, -- the crust
		{ floor = 60, inner = 96, outer = 128 }, -- the lava ring (its cliff is the black wall, ring 96)
		{ floor = 76, inner = 128, outer = 160 }, -- the spire field
	},
	backdrop = { ring = 160, bands = { { 10, "smoke1" }, { 10, "smoke2" }, { 8, "smoke3" }, { 8, "smoke4" }, { 8, "smoke5", tile = true } } },
	trim = { { 2, "trimDark" }, { 4, "trimMid", tile = true }, { 1, "trimDark" }, { 1, "crackNeon", neon = true } },
	nameSides = { 6, 12, 18 },
	colors = { ceiling = Color3.fromRGB(112, 88, 84), trimDark = ..., plate = ..., plateText = Color3.fromRGB(255, 188, 120),
		capShade = ..., rock = ..., rockLight = ..., crucibleIron = ..., iron = ..., ironLight = ..., ironDark = ..., ash = ...,
		copper = ..., emberRock = ..., bridgeStone = ..., damStone = ..., obsidian = ..., sheen = ..., recess = ...,
		smoke1 = ..., smoke2 = ..., smoke3 = ..., smoke4 = ..., smoke5 = ..., farSpire = ..., hot = ...,
		lavaHot = Color3.fromRGB(255, 120, 108), windowNeon = Color3.fromRGB(127, 90, 30), lavaDim = Color3.fromRGB(123, 85, 30),
		crackNeon = Color3.fromRGB(117, 81, 30) }, -- every value as spec 4.3 and 4.5, each with its comment
	wallMargin = 0.5,
	lead = { angle = 180, ring = 108, rimTop = 112, tilt = 12, -- the reveal's hold faces lead.angle
		rim = { outer = 32, bar = 3, height = 3, corner = 4, spout = 6 },
		tiers = { { 28, 4, 4 }, { 22, 4, 4 }, { 16, 3, 4 }, { 10, 2, 2 } }, -- { outer, height, corner step }, under the rim
		drip = { Vector3.new(4, 3, 4), Vector3.new(2, 2, 2) }, molten = { plate = Vector3.new(26, 1, 26), over = 0.4, dome = Vector3.new(14, 1, 14) },
		merlon = Vector3.new(4, 2, 3), merlons = { -10, 0, 10 }, seam = 0.6, seamProud = 0.2, overflow = { 4, 7, 5 },
		lug = Vector3.new(4, 5, 4), lugOut = 18, lugEye = 2, link = Vector3.new(2, 3, 1), anchor = Vector3.new(6, 1, 6),
		chute = Vector3.new(6, 1.5, 5), chuteLava = Vector3.new(4, 0.4, 5),
		fall = { width = 8, depth = 3, core = 3, coreProud = 0.4, lump = Vector3.new(2, 4, 2), lumps = 8 },
		pool = { ring = 86, size = Vector3.new(20, 1, 16), lava = Vector3.new(16, 0.4, 10), hot = Vector3.new(6, 0.4, 4), plates = 3 },
		hoist = { angles = { 160, 200 }, ring = 80, base = Vector3.new(12, 2, 10), frame = Vector3.new(2, 10, 8), drum = { Vector3.new(8, 6, 4), Vector3.new(8, 4, 6) },
			link = Vector3.new(3, 6, 1.5), pulley = Vector3.new(6, 6, 6), wheel = Vector3.new(8, 8, 2) },
		compassFrom = "T2", -- the parts in the top floor's strip carry Element "compass", Direction "S"
		lights = { top = { range = 28, brightness = 2, color = Color3.fromRGB(255, 170, 90) }, mid = { ... }, foot = { ... } },
		embers = { ... }, drips = { ... }, splash = { ... }, shimmer = { ... },
	},
	bridge = { angle = 135, ring = 110, half = 25, gap = 6, deck = { width = 8, thick = 2, top = 82 }, parapet = { 1, 3 }, sag = 6,
		piers = { along = 14, tiers = { { 10, 8 }, { 8, 8 } }, corbel = Vector3.new(10, 4, 10) }, outcrop = { Vector3.new(10, 20, 10), Vector3.new(12, 2, 12) },
		chainLink = 4, light = { range = 22, brightness = 1.4 } },
	crown = { angle = 228, ring = 114, island = Vector3.new(26, 3, 26), basin = Vector3.new(18, 2, 18), pool = Vector3.new(14, 0.4, 14),
		radius = 11, heights = { 35, 25, 31, 21, 33, 23, 29, 19, 27 }, split = { 5, 3, 2 }, sizes = { 6, 4, 2 }, sheen = 0.6, seams = { 1, 3, 5, 7 },
		light = { range = 22, brightness = 1.5 } },
	dam = { angle = 90, face = { ring = 88, width = 22, top = 62 }, courses = { 24, 36, 48 }, wings = { width = 12, ring = 92, top = 44 },
		buttress = Vector3.new(4, 44, 8), parapet = 2, towers = { along = 11, size = Vector3.new(6, 12, 6), cap = Vector3.new(8, 2, 8) },
		spouts = { -8, 0, 8 }, spoutAt = 46, lip = Vector3.new(4, 3, 4), spoutFall = Vector2.new(3, 1.5),
		basin = { ring = 84, size = Vector3.new(28, 2, 8), lava = Vector3.new(24, 0.4, 6) }, light = { range = 28, brightness = 1.6 } },
	lantern = { angle = 90, ring = 140, ... }, stacks = { angle = 270, ring = 138, ... }, stone = { angle = 11.5, ring = 136, ... }, -- spec 11
	lavaRing = { thick = 0.4, lip = { proud = 0.4, height = 1.9 }, plates = { ... }, spills = { 63.6, 138.6, 228.6, 318.6, 345 } },
	cracks = { { 3.6, 1, -2, { 8, 4, 10, -4, 6 } }, { 56.4, 1, ... }, ... }, -- { angle, wall, along start, steps }: spec 8.1
	crack = { width = 1.2, proud = 0.4, pocket = Vector3.new(2, 2, 0.6) },
	alcoves = { { 15, 32 }, { 45, 20 }, { 120, 44 }, { 150, 32 }, { 210, 20 }, { 240, 44 }, { 285, 32 }, { 330, 20 } },
	alcove = { recess = Vector3.new(8, 7, 0.6), ledge = Vector3.new(9.4, 1, 3.2), arch = Vector3.new(9.4, 1.4, 1), spot = Vector3.new(3, 0.3, 3),
		archColor = "rockLight", spotColor = "pop", lamp = Vector3.new(4, 0.6, 0.4) },
	animalSpots = { 40, 130, 235, 320 }, animalSpotOut = 70,
	wallSets = { BasaltOrgan = { width = 16, rows = { ... } }, VentBay = { width = 14, rows = { ... } }, ChainBay = { width = 10, rows = { ... } } },
	wallGroups = { { "BasaltOrgan", 255, 1 }, { "VentBay", 30, 1 }, { "ChainBay", 300, 1 } },
	spires = { { 58, 144, 28 }, { 72, 148, 24 }, { 108, 146, 26 }, { 122, 150, 24 }, { 300, 144, 32 }, { 318, 148, 26 } }, -- { angle, ring, height }
	far = { spires = { 30, 44, 62, 118, 132, 242, 256, 290, 306, 328 }, height = 12, steps = 2, shrink = 0.6, thickness = 1, window = Vector3.new(2, 2, 0.4) },
	fissures = { ... }, fissure = { width = 1.2, proud = 0.4, gap = 8 },
	stalactites = { { 40, 120 }, { 65, 100 }, { 110, 132 }, { 250, 96 }, { 285, 128 }, { 320, 110 }, { 335, 140 } }, stalactite = { lengths = { 8, 14, 20 }, split = { 2, 3, 5 }, sizes = { 6, 4, 2 }, tip = 1 },
	chunks = { { 30, 90, 12 }, { 60, 112, 14 }, { 120, 96, 10 }, { 255, 104, 16 }, { 300, 92, 12 } }, -- { angle, ring, bottom under the ceiling }
	kit = { EmberVent = { ... }, CrackedSlab = { ... }, LavaPool = { ... }, AshPile = { ... }, ChainPost = { ... }, CagedLantern = { ... },
		BasaltStack = { ... }, SmokeStack = { ... }, CrackBlock = { ... } },
	groups = { VentYard = { ... }, PoolCorner = { ... }, ChainYard = { ... }, SpireYard = { ... } },
	placements = { { "VentYard", 60, 80, 1 }, { "ChainYard", 115, 82, 1 }, { "PoolCorner", 240, 80, 1 }, { "VentYard", 282, 78, 1 },
		{ "PoolCorner", 305, 80, 1 }, { "ChainYard", 340, 82, 1 }, { "SpireYard", 100, 152, 3 }, { "SpireYard", 304, 152, 3 } },
	blink = { ... }, blinkHost = 0.2, -- as Biome04's
	texture = { square = "rbxasset://textures/particles/SquareParticle.png", smoke = "rbxasset://textures/particles/smoke_main.dds", sparkle = "rbxasset://textures/particles/sparkles_main.dds" },
}
```

Outside my files (snippets in stage 2, exact old and new text): `Config.B06 = require(script.Parent.ConfigB06)` with
its banner, `Config.BuiltBiomes = 6` (with Sudsy Springs), `Shared.nextMarker.neon[6] = { "glowPart", 1 }` (the
measured glow, for the rail's marker over the end of biome 5), the ambience preset, `_load.luau`'s and `Dev`'s module
lists (Biome06, ConfigB06), the shot list. The reveal reads `lead.angle` from the config: no change there.

---

## 20. The generator: outline and sketches of the hard parts

### 20.1 Outline (`gen/Biome06.luau`, `--!strict`, status line `-- Status: reviewed, not run (2026-12-02): CP3b.`)

Helpers (local, as Biome04's): `yaw`, `cube`, `neon`, `partOf`, `sideOf`, `fits`, `wallOf`, `emit`, `blink`,
`seated`, `compass(parts, dir)`, `chain(m, from, top, link, look)` (plumb links), `stepped(m, name, base, sizes,
look)` (two crossed slabs per tier), `crackLine(m, cfg, B, spec, look)` (a stepped polyline on one wall side).

Builders: `wallFallback(B, ctx)`, `crucible`, `hoist`, `bridge`, `crown`, `dam`, `lanternSpire`, `twinStacks`,
`emberStone`, `lavaRing`, `cracks`, `alcoves` (Biome.alcove + lamps), `wallGroups`, `spires`, `far`, `ceiling`
(fissures, stalactites), `hung` (chunks), `spots`, then `B6.build(cfg)`:

```lua
function B6.build(cfg: any): (Folder, Folder)
	local B = cfg.B06
	local rng = Random.new(B.seed)
	local root = Kit.folder(nil, B.folder)
	root:SetAttribute("Biome", B.index); root:SetAttribute("BiomeName", B.name); root:SetAttribute("Seed", B.seed)
	local ctx = Biome.shell(cfg, B, root)
	wallFallback(B, ctx) -- before the kit, as Biome04's
	Biome.landing(cfg, B, root, ctx)
	local kit = Art.buildKit(cfg, B.key, B.kit, ctx.colors, B.name)
	local heroes, props, flow, float, markers = Kit.folder(root, "Heroes"), Kit.folder(root, "Props"), Kit.folder(root, "Flow"), Kit.folder(root, "Floating"), Kit.folder(root, "Markers")
	ctx.lights = Kit.folder(root, "Lights")
	crucible(cfg, B, ctx, heroes, flow); hoist(cfg, B, ctx, heroes)
	bridge(cfg, B, ctx, heroes); crown(cfg, B, ctx, heroes); dam(cfg, B, ctx, heroes)
	lanternSpire(cfg, B, ctx, heroes, rng); twinStacks(cfg, B, ctx, heroes); emberStone(cfg, B, ctx, heroes)
	if not B.heroesOnly then
		lavaRing(cfg, B, ctx, flow); cracks(cfg, B, ctx, flow); alcoves(cfg, B, ctx, props, markers)
		wallGroups(cfg, B, ctx, props); spires(cfg, B, ctx, props, rng); far(cfg, B, ctx, props)
		Biome.groups(cfg, B, ctx, kit, props); ceiling(cfg, B, ctx, float); hung(cfg, B, ctx, float); spots(cfg, B, ctx, markers)
	end
	for _, bulb in ctx.lights:GetChildren() do bulb:SetAttribute("LF_AllowFloat", true); bulb:SetAttribute("LF_AllowOverlap", true) end
	return root, Biome.markers(cfg, B, ctx)
end
```

### 20.2 The tilted crucible

```lua
-- The bowl's frame after the tilt: Kit.frame's +Z points at the pit, so CFrame.Angles(+t, 0, 0) about the far rim's
-- top edge takes the pit side down (+Z -> (0, -sin t, cos t)).
local T = B.lead
local level = Kit.frame(cfg, T.angle, T.ring, ctx.L.bottom + T.rimTop) -- the plan centre at the rim's top, untilted
local pivot = level * CFrame.new(0, 0, -T.rim.outer / 2) -- the far rim's top edge
local bowl = pivot * CFrame.Angles(math.rad(T.tilt), 0, 0) * CFrame.new(0, 0, T.rim.outer / 2)
-- every bowl part: Kit.box(m, name, size, bowl * CFrame.new(x, y, z), look); tiers via stepped(m, ..., bowl * CFrame.new(0, yTop, 0), ...)
-- chains hang plumb: from each lug eye's top in world space straight up to the ceiling
for _, c in { { -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 } } do
	local eyeTop = (bowl * CFrame.new(c[1] * T.lugOut, T.lug.Y - T.rim.height + T.lugEye, c[2] * T.lugOut)).Position
	chain(m, eyeTop, cfg.ORIGIN.Y + ctx.L.ceiling, T.link, { color = ctx.colors.iron })
	Kit.box(m, "Anchor", T.anchor, CFrame.new(eyeTop.X, cfg.ORIGIN.Y + ctx.L.ceiling - T.anchor.Y / 2, eyeTop.Z), { color = ctx.colors.ironDark })
end
-- the fall: from the spout tip (bowl space (0, -chute.Y / 2, rim / 2 + chute.Z)) straight down to the crust
local tip = (bowl * CFrame.new(0, -T.chute.Y / 2, T.rim.outer / 2 + T.chute.Z)).Position
local crust = cfg.ORIGIN.Y + ctx.L.terraces[1].floor
local h = tip.Y - crust
local fallCF = CFrame.fromMatrix(Vector3.new(tip.X, crust + h / 2, tip.Z), Kit.tangent(T.angle), Vector3.yAxis) -- level, along the ring
```

A `chain()` stacks links from the bottom up, alternating the link's two orientations, the last one cut to fit
(no part above the slab's underside). Every chain part: Element "compass" (the crucible's), `LF_AllowOverlap` where
it meets the lug's eye and the anchor plate.

### 20.3 Stepped cracks on one wall side

```lua
-- spec = { angle, wall, along, steps }: runs down from under the lip; odd steps are vertical runs (studs down), even
-- steps jogs (studs along, signed). Every segment stays on the side (fits); the wall face is Biome.onWall's frame.
local function crackLine(m: Instance, cfg: any, B: any, ctx: any, spec: any, look: any)
	local K = B.crack
	local ring, foot = wallOf(B, ctx, spec[2])
	local top = (if spec[2] == 1 then ctx.L.terraces[2].floor - cfg.Shared.capThickness else ctx.L.terraces[3].floor - cfg.Shared.capThickness)
	local y, x = top, spec[3]
	for i, s in spec[4] do
		if i % 2 == 1 then -- down
			fits(cfg, B, spec[1], ring, K.width, "crack", x)
			Kit.box(m, "Crack", Vector3.new(K.width, s, K.proud), Biome.onWall(cfg, spec[1], ring, K.proud / 2, y - s / 2, x), look)
			y -= s
		else -- along, the jog's ends overlap the runs by half a width
			local x1 = x + s
			fits(cfg, B, spec[1], ring, math.abs(s) + K.width, "crack", (x + x1) / 2)
			Kit.box(m, "Crack", Vector3.new(math.abs(s) + K.width, K.width, K.proud), Biome.onWall(cfg, spec[1], ring, K.proud / 2, y + K.width / 2, (x + x1) / 2), look)
			x = x1
		end
		assert(y > foot, `crack at {spec[1]} runs under its wall's foot`)
	end
end
```

(The run and the jog meet at a corner: each jog is a width longer than its step and sits on the run's foot; overlaps
inside one Model of Neon strips are allowed: `LF_AllowOverlap` on the crack model.)

### 20.4 The lava ring and its lip

```lua
local T2 = ctx.L.terraces[2]
local inner = T2.inner - cfg.Shared.capOverhang -- 95: cap 2's pit face
Kit.ringSolid(m, cfg, "Lava", inner, T2.outer, T2.floor + R.thick, R.thick, neon(C, "lavaDim")) -- 24 boxes and 48 triangles on the cap
for _, e in Art.ringFace(m, cfg, "LavaLip", inner - R.lip.proud, T2.floor + R.thick, R.lip.height, R.lip.proud, neon(C, "lavaDim")) do end
```

`Kit.ringSolid` and `Art.ringFace` take heights relative to ORIGIN (as BiomeBuild calls them). The model carries
`LF_AllowOverlap` (the crust plates, the piers, the crown's island and the dam's top meet it) and `GlowExempt`.

### 20.5 Other notes

- **Dam across corners:** the main face on side 90 at ring 88 (22 wide: `fits` with half-side 11.58), wings on sides
  75 and 105 at ring 92, buttresses at 82.5 and 97.5 built in `Kit.frame(cfg, 82.5, ...)` (a corner's bisector) and
  sized to overlap both faces by 1 stud (`LF_AllowOverlap` inside the dam's model).
- **Compass tagging:** `compass(parts, dir)` after each piece is built, on the parts whose bottom is at or over the
  piece's `compassFrom` height (E, W 94; N 96; S the named parts).
- **Fallback:** as Biome04's `wallFallback`: `ctx.colors.cliff = B.fallback.cliff` and every shell part whose Element
  starts with `cliff` recoloured. The cap faces keep the cap colour.
- **Seeded randomness:** only which spire windows are lit and the crust plates' small offsets; nothing else draws from
  the rng.
- **No magic numbers:** every stud, angle and colour from `ConfigB06`; halves, quarters and degree conversions only.

---

## 21. Checks and acceptance

### 21.1 Build and the standard checks
- `Dev.run("biome", 6)` builds with no error; then with `heroesOnly = true` for the greybox views (21.2).
- `Dev.run("checks", true)`: 0 parts in the dig cylinder (the nearest planned parts: the crust spots at ring 68.5, the
  fall at 85.5, the winches at 74), 0 unanchored, 0 floating, 0 buried, **0 prop overlaps**; markers: 5 name plates, 12
  animal spots, a landing and an elevator stop; the self-test finds 7 of 7; budget (mobile) no warnings, lights 10,
  none shadowed, emitters 28 or so.
- A pink and near-black scan of `B06.colors` (a three-line Dev check): none pink, none under 0.07 luminance.

### 21.2 `BandTests.views(cfg, 6)` targets (head eye; estimated from the sightlines, to confirm on the greybox)

| Element | top | middle | bottom |
|---|---|---|---|
| compass (all four) | 60% or more (the brief) | - | - |
| lead | 20% or more (the upper bowl) | 45% or more (bowl, fall over +57.7) | 80% or more |
| hero | - | 40% or more (bridge, crown; the dam's face is hidden) | 55% or more |
| cliff2 (the black wall) | 0 | about 8% (its top) | 95% or more |

### 21.3 The compass measure (`tools/compass_measure_v2.luau`)
Each of N, E, S, W: 60% or more seen and at least 6 x 10 degrees. Model: S 96.5% 10.6 x 24.0; E 81.9% 8.2 x 16.2; W
86.5% 7.5 x 12.8; N 63.5% 7.0 x 10.6 (the remedy in section 11 if N falls under 60).

### 21.4 Neon chart rows under the EmberCore preset
Measure lavaHot (and 0.95x), windowNeon, lavaDim, crackNeon; confirm glowNeon (#FF6D00) and oreNeon (#FF3300) hold
at exposure 0. Accept: rendered L order lavaHot > glowNeon > windowNeon > oreNeon > lavaDim > crackNeon, lavaHot at
least 0.12 over glowNeon, lavaHot's hue 55 to 70 and chroma under 0.10 (white-hot, not amber).

### 21.5 Rendered values (desktop, then phone at quality 1)
- Wall light squares L 0.36 to 0.42, dark squares 0.29 or more (fallback on); floor-to-wall 0.10 or more (rule 3).
- The lead's lavaHot is the brightest thing in the reveal hold and in `top_level_S`.
- Each hero body 0.12 or more over the wall behind it in its bottom raised view.
- The backdrop's top band not under L 0.35; the far spires 0.15 or more under smoke4.
- The crucible's bowl reads against the ceiling (its seams and the ceiling's glow round it) in `bottom_raised_S`.

### 21.6 The reveal
`Dev.run("revealShot", 6, "hold", 0.5)` and the two pan ends: the bowl at 44-56% of the width, the fall from the crust
to the bowl, the bridge left, the crown right, the S plate at the top; nothing in front of the fall.

### 21.7 Review
An adversarial code review of `Biome06.luau` and `ConfigB06.luau` before it runs (Lesson 6): overlaps of the
crossed-slab tiers, the chains' plumb lines, every wall piece's `fits`, the hoist chains against the landing (none:
160 and 200), and the compass tags.

---

## 22. Open questions for the world session or Max

1. **The fallback wall #5E4648 on from the start?** The model: the bible's wall renders L 0.32 and misses the
   floor-to-wall rule (0.089) under a preset that lifts the floor; the fallback renders 0.386 and passes (0.152), with
   `palette_check.py` 0 problems on the v003 copy (cap +0.06, the tightest). One switch; I recommend on. If it is
   adopted for good, the bible is regenerated.
2. **The crucible's 12-degree tilt.** The far rim is 8 under the ceiling as the bible says; the near rim is 14.7
   under. It shows the molten top to the top floor (the S compass's brightest part) and reads as pouring. A level bowl
   would put a flat rim on the top floor's eye line.
3. **The dam's three spouts are the bible's three black-wall falls** (one place of falls, so the lead's 92-stud fall
   stays the only long one). And **the two heavy chains are the crucible's hoist chains** (framing the fall).
4. **The accent nudge:** none is clean (section 4.6). The accent stays #FF4A1F.
5. **Sudsy Springs' draft lead is also a vessel** (its notes flag it). The crucible differs in class, material, value
   and silhouette; if only one vessel is wanted, the bible's final lead is the crucible.
6. **Upside Outback's draft** was not in when I wrote this; its main ring must not be 96. The shape contrast in
   section 2 rests on its brief line.
7. **The new compass pieces' names** (Lantern Spire, Twin Stacks, Ember Stone) and the hoist rig are working names.
   The Ember Stone shows the biome's ore at the arrival; if a giant ore lump reads as a reward the player cannot dig,
   the N piece can become a giant caged lantern on the spire field (same place, same size).
8. **Uncalibrated Neon:** lavaHot, windowNeon, lavaDim and crackNeon need chart rows (21.4) before the colours are
   final.

---

## 23. What changed against the bible (for the record)

- The crucible tilts 12 degrees (question 2); its fall is 91.6 studs from the spout, about 100 of glow from the molten
  top's high edge (+111.8).
- Its two heavy chains are hoist chains on winches (question 3); the three black-wall falls are the dam's spouts.
- The backdrop's five bands are lifted over the near-black line and re-proportioned (dark smoke 28 studs on top, the
  glow 16 at the foot) so the strip's pieces stand on dark smoke.
- "Rock chunks with glowing undersides" hang on chains; "flat dark ash clouds" are smoke particles.
- Four compass pieces are added (S is the lead's own top).
- The bridge's deck is at +80 to +85 (the bible gives no height), off the middle floor's eye line.
- The wall fallback is proposed (question 1).
