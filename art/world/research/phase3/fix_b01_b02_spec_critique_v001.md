# Critique: fix spec for Blossom Valley and Crystal Falls (v001)

Date: 2026-12-01. Reviews `research/phase3/fix_b01_b02_spec_v001.md` (848 lines). Read-only: nothing in the repo or in Studio was changed except this file.

How I checked:
- I read the spec, the six scratchpad maps, `WorldConfig` (Tile, Shared, B01, B02), `Biome01`, `Biome02`, `BiomeBuild`, `Kit`, `Art`, `Shots`, `SharedBuild`, `BandTests`, `View`, `WorldChecks` (propOverlaps), `BiomeAmbience`, `BiomePalette`, `BIOME_BIBLE.md` (entries 1 and 2), `render_check_v001.md` and `PHASE3_PLAN.md`. I looked at CP2 shots #21, #38, #50 and #59.
- **Computed** numbers come from my own Python, written independently of the spec author's scripts. It lives in `C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4a21aa32-ca9e-4c5c-baa6-4e51e08fd4f9\scratchpad\critique\`:
  - `colours.py`: Oklab and luminance.
  - `geom.py`: the `Shots.player` cameras with pitch −3.56°, 70° field of view, 753-px frame and 375-px phone; the floor disc at radius 63.98; per-azimuth silhouettes; ray tests against the tree's boxes.
  - `overlaps.py`: the `WorldChecks.propOverlaps` rule on the new placements, with the kit rows copied from `WorldConfig`.
- Angles: 0 = north, clockwise. "Band y" is studs above the band's bottom. Elevations are degrees above the horizontal from the default camera. "az" is degrees right of the look's centre.

---

## MUST FIX

### 1. From the top floor, the dome is CP2's flat bar again (P2; R4:93, R4:94)
- **The two silhouettes match** (Computed: top floor, S level look, the spec's own camera):

  | | CP2 crown 5 + light plate + tuft | Spec's dome |
  |---|---|---|
  | Width | 42.5° | 39.5° |
  | Top edge | steps +0.2°, +1.2°, +3.1° | −2.2° to +2.7° (peaks +1.4° and +2.7°; the right lobe is flat at +0.2°, which is the eye line) |
  | Bottom | −5.0° | −5.8° |
  | Tallest column | 8.2° | 8.5° |
  | Mean column | 6.7° | 6.1° |
  | Height on a phone | about 40 px | about 40 px |

  Both are a band about 5 times as wide as it is tall, with a top that steps by 1-3°. The spec's claim that "the top floor sees an outline, not a bar" does not hold. The same argument (14 studs tall, crosses both eye lines) was also true of CP2's tuft stack.
- **The "58% (CP2: 20%)" compares two definitions.**
  - On the same canopy-only basis, CP2 was 34%: crown 5's 360 of 1,060 studs².
  - BandTests does not let decor block rays. So the dome's crossed slabs also count faces that are hidden inside the clump.
  - The share does not measure the read.
- **Change: lower the two side lobes below the top floor's sightline**, so the top floor sees one dome and the middle floor sees a full crown:
  - `{ "DomeLeft", -22, 92, 0, 22, 28, "L10" }`
  - `{ "DomeRight", 22, 94, -1, 22, 26, "L10" }`
  - `DomeCentre` stays as it is.
  - The two top branches move under the lowered lobes: `{ -14, 88, 12, 0 }` and `{ 14, 90, 12, 0 }`.
  - Shorten the side-lobe lantern cords to 4-6.
- **What that gives** (Computed):
  - From the top floor, a 19.5° × 8.5° dome (2.3:1; 104 × 46 px on a phone) with a stepped round top. The side lobes show only as slivers at −4° to −5.5°.
  - From the middle floor, a lobed crown 41.5° × 14.1° (2.9:1; the spec's is 40.5° × 10.7°, 3.8:1).
  - The bare trunk above the mid clump shrinks from 30 studs to 20.
- **Keep pale crowns off the dome's flanks.**
  - From the top floor, the Balcony group at 168 puts a BlossomTreeL crown at az −19° to −12°, against the dome's left edge.
  - The Balcony group at 212 puts one at az +21.5° to +29°, rising 1.6° above the right lobe.
  - Replace both with a low balcony group with nothing above band 100: StoneLantern, BambooFence, TeaTable, FlowerPatch.
- **Acceptance test:** replace "B01 lead ≥ 50% from the top floor" with a capture check on #21. The pass is one dome of 3:1 or narrower, which differs from the band behind it by ΔL ≥ 0.15 (item 2).

### 2. The value ladder fails where it matters: the hero has no value step against its background (P5; AD lines 10 and 14)
- **Against the band behind each dome face** (Computed: a ray from the top-floor camera through each face to the backdrop):

  | Dome face | L | Band behind it | L | ΔL |
  |---|---|---|---|---|
  | leadBody | 0.842 | haze2 / haze3 | 0.825 / 0.775 | +0.02 / +0.07 |
  | leadLight | 0.912 | haze2 | 0.825 | +0.09 |
  | leadTop | 0.964 | haze1 | 0.870 | +0.10 |

  - CP2 had a step of −0.13: crown 0.794 against back2 0.921.
  - So the new ladder separates the hero from its background less than CP2 did. In greyscale the dome merges into the haze.
- **The hero is not the lightest large mass.**
  - "leadTop 0.964 is the lightest large mass", but leadTop is the smallest layer (faces 12 × 2 and 10 × 2).
  - The dome's area-weighted face is L ≈ 0.84. That is darker than:
    - the ceiling clumps, ≈ 0.87 (blossomA 0.871 bodies, blossomC 0.918 tops);
    - the balcony crowns next to the dome;
    - `wall` 0.921 (pagoda tiers, mill);
    - `cloud` 0.922;
    - the optional B01 light plate, 0.950. The plate is a 12.8° × 5.8° rectangle straight above the dome in the S look.
  - The spec's own ladder line puts blossomC, leadLight, the cap and blossomA above leadBody.
- **Change** (new Oklab L in brackets):
  - **The hero:**
    - leadTop (255,242,247) [0.973]
    - leadLight (255,222,236) [0.932]
    - leadBody (255,198,222) [0.884, C 0.071]
    - leadUnder (214,128,166) [0.702, C 0.115]
  - **The haze, haze1 to haze4:**
    - (198,172,186) [0.771]
    - (186,158,176) [0.730]
    - (172,144,166) [0.686]
    - (158,130,154) [0.640]
  - **What that gives:** every dome face sits at least 0.15 above the band behind it:
    - body against haze2: +0.154
    - body against haze3: +0.198
    - light against haze2: +0.202
    - top against haze1: +0.202
  - **Everything else stays at least 0.04 below the hero's body:**
    - blossomA (226,182,198) [0.820], blossomB (204,156,176) [0.743], blossomC (226,192,204) [0.840]
    - wall (212,198,188) [0.835], cloud (208,196,202) [0.832]
    - far1 (128,100,128) [0.541] and far2 (142,114,146) [0.590], each 0.10 under the band it stands on
    - Keep the spec's ceiling (0.809).
  - L 0.64 and above keeps B01's "not this: no dark shrine mood".
- **Check:** sample #21, #30 and #38 with the `render_check_v001` method. The dome's faces must sit at least 0.15 above their background, and the hero must be the lightest large patch.

### 3. The backlight is hidden behind the dome in the council views (P2; AD line 14)
- **Computed:** a ray test from each camera to the `SkyGlow` underside (the spec's three slabs at ring 114, band 119-120) against the tree's boxes:

  | From | Visible |
  |---|---|
  | Top floor | 100% |
  | Middle floor, level and raised (#30) | 0% |
  | Bottom floor, raised (#38) | 5% |

  - From below, the dome (rings 70-102, band 102-116) covers the ceiling behind it.
  - "Sits behind and above the dome's top edge" in #30 and #38 is wrong.
  - From the top floor it is only a line about 1.25° thick, just above the dome.
- **Change:** put the glow on the ceiling in front of the dome's top: `skyGlow = { ring = 76, thickness = 1, slabs = { { 36, 8 }, { 28, 12 } } }`, which covers rings 70-82.
  - Computed: visible 100% from the top floor, 100% from the middle floor raised, 75% from the bottom floor raised. This holds with the spec's dome and with item 1's lowered lobes.
  - It stays outside ring 66, under the slab.
  - The Neon chart row is still needed before adoption.

### 4. Two story-group overlaps in Crystal Falls would fail the props check (P6)
- **Computed** with the `propOverlaps` rule: part against part between units, 0.3 shrink, parts with a side of 0.6 or less ignored.
  - **Shore 50 against PoolSide 58.** PoolSide's GlowFlowers (along −6, out −10, ring 72) and SteppingCrystals overlap Shore's CrystalSmall (along 6, out 2, ring 72). The two centres are 1.9 studs apart.
  - **Shore 102 against Cluster 96.** Cluster's CrystalSmall (along 11, out −5, 104.6°) overlaps Shore's CrystalSmall (106.8°) and its GlowFlowers.
  - The spec says PoolSide's stepping crystals clear Shore 50. They do not.
- **Change:**
  - Shore 50 → 44, with `B02.animalSpots` 37.5 → 20. The spot then lies in the 12-28 gap, clear of the shore's fern.
  - Shore 102 → 110.
  - Computed result: 0 pairs. Then run `Dev.run("overlaps", "B02_CrystalFalls")`.
- Blossom Valley's new placements gave 0 pairs in the same check, including against the tree's root, the 125 fall's pond rocks and the gate.

### 5. Lowering Blossom Valley's lower terrace (P8) adds Blossom Valley to Crystal Falls' first sight, and the Max question leaves this out (R3:60, high)
- **The effect on #50** (Computed: Crystal Falls' top-floor S level camera). Above Blossom Valley's lower-terrace lip at ring 64 the view enters Blossom Valley's gallery:

  | Lower terrace | Gallery starts at | Share of the frame |
  |---|---|---|
  | +12 (now) | +20.4° | 18.3% |
  | +8 (P8) | +17.7° | 22.2% |

  The new LipGarden at 182 (its stone lantern reaches band 16) appears over the lip in the middle of #50.
- **Change:** add this cost to item 3 of "could not settle". Offer Max the alternative of keeping +12 with taller lip-garden props.
  - The close eye is at band 8.5 and 8 studs from an 8-stud ledge. It sees props at ring 70 above band 14.6.
  - So use LipGarden = StoneLantern (top 8.1 above the terrace), BlossomTreeS (crown to 14.2) and BambooFence. Their tops show over the ledge.
  - If Max takes +8, re-shoot #50, #51 and #59 next to it.

### 6. Blossom Valley's orange Neon ring stays the loudest shape at first sight (P9 left Blossom Valley out; lesson 6; PA line 30)
- `B01.trim` keeps `{ 2, "glowNeon", neon = true }`, which renders `#E68F00`, Oklab C 0.159. The hero's visible faces have C 0.101 / 0.053 / 0.020.
- From the top floor it is a 1.5°-tall orange line round the whole pit at +6.2° to +7.7°, in all four looks. With the calm floor, it is the most saturated shape that appears in every view (see #21).
- **Change:** `B01.trim = { { 2, "trimDark" }, { 4, "trimMid", tile = true }, { 1, "trimDark" }, { 1, "glowNeon", neon = true } }`.
  - This is Crystal Falls' 1-stud form. It adds 22 boxes, and the lowest stripe is built with `Art.band`.
  - The chart row (x0.5) already exists.

### 7. The ceiling clusters copy the hero's clumps, and the east and west first sight rests on them (P3, P7; R4:99, R4:100)
- **The clumps are the hero's shape in pale pink.** The S, M and L hanging clumps are built exactly like the lead's clumps: two crossed slabs with cut corners per layer, three layers.
- **They are the biggest pieces of the east and west looks** (Computed, top floor):

  | Look | Piece | Size |
  |---|---|---|
  | E | clump L | 14.1° × 6.6° |
  | E | clump M | 10.8° × 5.3° |
  | W | Mill Falls clump L | 13.9° × 6.4° |
  | E | each "pagoda lantern" body | 2.6-3.3° wide (14-18 px on a phone) |
  | E | each pagoda lantern roof | 1.3-1.7° tall |

  - So the E, S and W looks all read "pink blossom mass".
  - R4:100 ("the ceiling crowns keep the hero's colour and shape") stays open, and R4:99 (interchangeable top views) with it.
  - The clump bodies sit 4-11 studs under the ceiling, across the eye line. So their rounded plan is never seen from the top floor.
- **The west spring is weak too.** It is 3.5° wide (19 px on a phone), and its `fall` sheet (L 0.872) matches haze1 (0.870).
- **Change:**
  1. **Pagoda Hill: one large pagoda lantern instead of three small ones.**
     - Parts, top down: cord 1; knob 2×2×2 (`roofLight`); roof 16×2×16 (`roof`); body 8×8×8 (`paper`, with a 1-stud Neon `glowNeon` band at mid-height); plate 12×2×12 (`roof`); tassel 2×1×2 (`gold`).
     - Hang it at angle 70, ring 78, 1-16 studs under the ceiling.
     - Computed: 11.3° × 8.7° from the E look (60 × 47 px on a phone).
     - Give Moon Gate and Mill Falls one large lantern each in the same size class, in their own shapes: a round stepped "moon" lantern 12 across, and a square mill lantern.
  2. **Replace the three-layer clumps with one-layer blossom puffs**, 8×4×8 with a 2-stud corner cut, on 2×2 stems, two or three per cluster. Then no ceiling piece repeats the hero's layered clump.
  3. **West spring:** widen the sheet to 14. Frame it with 2×24×2 `stoneDark` posts and a `stoneDark` lip. With item 2's haze, the sheet then sits 0.10 above haze1.

### 8. Crystal Falls' new nameplate is the lightest large shape in its south first-sight view (P4; lesson 5)
- The new `plate` (214,238,232) has L 0.930.
- The S plate is 12.8° × 5.8° at +6.2° to +12.0°, next to the crown's band (19.1° × 4.7° at −1.6° to +3.1°).
- It is lighter than every crown part except the 1-stud rims; the band is L 0.518. In a dark biome the hero must be the brightest thing in view.
- **Change, Crystal Falls:** `plate` (56,104,110) [L 0.486; luminance 0.119, above the near-black line] and `plateText` (220,255,245). Text contrast 5.8:1.
- **Change, Blossom Valley:** do not apply the optional light plate; at 0.950 above the dome it breaks that ladder too. Instead lift the current plate (86,44,66), whose luminance is 0.042, to (124,66,92) [luminance 0.090], with `plateText` (255,241,207). Text contrast 6.7:1.

### 9. Blossom Valley keeps near-black part colours and the spec builds new parts in them (hard rule: luminance ≥ 0.07)
- `trunkB` (88,52,50) and `roof` (92,48,70) both have luminance 0.048.
- The spec builds new parts in them:
  - the trunk's alternate segments, the root and 4 branches
  - 7 clump stems and 13 lantern strings and cords
  - 3 pagoda-lantern roofs and plates
  - 7 window frames and 14 bars
  - the moon bars
- The spec lifts every near-black colour in Crystal Falls and Shared, but not these.
- **Change:** `trunkB` → (106,64,60) [0.071]; `roof` → (112,60,86) [0.073]; the plate as in item 8.

---

## SHOULD FIX

1. **The crown's band is still a bar at the eye line (P3).**
   - It is unchanged at 19° × 4.7°, 3-11 studs under the ceiling; the teeth add 4.3° below it.
   - Make the band 5 tall (3-8 under) and the points 6×10×6 then 4×6×4 (plus the tip). Make the jewels 3×3×1 diamonds, which fit a 5-stud band.
   - Then vertical shapes lead the outline.
2. **The mid clump straddles the middle floor's eye (camera at band 67.74).**
   - It spans −2.4° to +2.7°, and its 24-wide body sits at −1.1° to +0.2°, so it is seen exactly side-on.
   - Move it to band 76-84, or let item 1 of MUST FIX's lowered lobes replace it.
3. **The crystal clusters glow over a sixth (dark-biome rule).**
   - The Neon crystal is the longest one: 11-12 of 25-42 crystal studs, and about 27% of the face area of the cluster at 136°.
   - Make the Neon crystal the shortest (6), or a 2×2×2 tip.
4. **The spring clusters at rings 150-154 are specks.** Their 2-wide crystals are about 160 studs away: 0.7°, about 4 px on a phone. Move them to rings 120-135 over the streams, or use 4-wide crystals.
5. **Stalactite turns of 23°, 46° and 69° read as scatter.** Use 0° and 45°, the crystals' diamond convention.
6. **The halo is a large pale plate on a dark ceiling.**
   - It is 48 across, about 1,900 studs² at L 0.93, larger than the crown's whole face.
   - From below and in the up views it will read as a light blob (R5:130).
   - Use three 6×1×6 `crownRim` anchor plates under the chains, or a `crown`-violet halo with a 1-stud `crownRim` edge.
7. **The next-biome marker's scale.**
   - A flat 0.75 × `glowPart` puts Wafer Cliffs at about x0.49. On the chart that is `#4801F5` (render_check L34): off its hue, with no star, and close to the candy-blue accent.
   - Set the scale per biome in config: Crystal Falls 0.75 (`#00DA79`, starred); Wafer Cliffs 1.0 (= x0.65, `#9D0CFF`, starred).
   - Skip biomes whose palette is still a placeholder (5, 7, 9) when `BuiltBiomes` reaches them.
8. **The balcony and the far wall keep an even rhythm in the top-floor views.**
   - The six Balcony groups (0, 60, 140, 168, 212, 262) are the props the top floor sees.
   - Their flat 20×3.4 crowns sit 4-14 studs under the ceiling, in the eye-line zone.
   - Cut them to three, none within 30° of the tree (MUST FIX 1), with BlossomTreeL at scale 0.8 or less.
   - Group the ten far mountains by place; they still stand every 30-40°.
9. **The mill wheel looks like it floats.**
   - At `wheelAt` 30 it hangs on the roof line (band 55-77; the body ends at 62), 19 studs above the stream, and no water leaves it.
   - Use `wheelAt` 22 (band 47-69; still 6.4° from the middle floor, against 10.4° at 30) and add a 4-wide water sheet from the wheel's foot to the stream.
10. **Crystal Falls' floor fallback.**
    - Raising Ambient to (170,186,204) lifts every wall and wears away "dark but tinted".
    - Put two floor options to Max instead:
      - keep `#293836`: luminance 0.036; the darker squares are 0.020 with the strong tile and 0.027 with the soft tile;
      - or a floor lighter than the wall, such as `#5A706E`: luminance 0.149, 0.106 from the wall.
11. **The conditional cap fails palette rule 4.**
    - The spec's (166,214,140) is only +0.029 over the wall; the rule needs +0.05.
    - Use (176,222,150): L 0.851, C 0.108, +0.055.
    - After MUST FIX 2 lowers `leadUnder`'s chroma, the lime cap (C 0.148) out-saturates the hero on every terrace lip. So take this bible change to Max now.
12. **The dragonfly wings float.** At ±2.6 with width 4 they leave a 0.1-stud gap to the 1-wide body. Use ±2.5.
13. **The window bars are thin detail.** At 0.6 studs wide they break Blossom Valley's "not this: no thin detail". Make them 1 stud.
14. **The gate tiles need the part kept.** `Biome01` L148 chains `:SetAttribute` onto `box(...)`. Store the part in a local before tiling its faces.
15. **Text fixes in the spec.**
    - "5 LipGardens, 80 parts": the placements make 4, so 64 parts.
    - The dome "61 wide": the lobes span 64.
    - "CrownWest" at 136° is east of the crown (165°); call it CrownEast.
    - Rename `B01.clumps` (the hanging kinds) to `hangingClumps`, because `B01.lead.clumps` also exists.
16. **The 1.5× statement needs one correction.**
    - Raising the pagoda 16 studs (72 tall = 108 / 1.5) is allowed, but only its spire clears the horizon.
    - The 24-stud platform option makes it 80 tall (1.35×), which breaks the rule. Say both in the Max item.
17. **Six trim corners stay half open.** `Art.band` skips the name sides, so the corners next to the three plates stay half open. Build the plates with `Art.band` too, or accept it.
18. **Crystal Falls' tiled darker squares are near-black.** Under the strong tile, the darker squares of `rockFoot` (0.044), the ceiling (0.048) and the cliff stay under 0.07. Check them in the stage-1 render.

---

## Checked and fine
- **Budget arithmetic:**

  | | Parts | Instances | Lights | Emitters |
  |---|---|---|---|---|
  | Blossom Valley | 1,865 → 1,508 | 2,304 → 1,880 | 5 | 17 |
  | Crystal Falls | 2,465 → 1,805 | 3,006 → 2,212 | 5 | 18 |

  - The part counts per change add up.
  - The groups come to 363 and 433 parts; I recounted them from the kit rows.
- **The code sketches match the real functions and signatures:**
  - `Art.band` and `Art.ringFace`
  - `Kit.frame` (+Z towards the pit), `Kit.box`, `Biome.light`
  - `paperLantern`, `hang`, `yaw`, `cube`, `NEON`
  - `NumberSequenceKeypoint` with an envelope
  - The trim stripes still sum to 8, and the haze bands sum to 32.
- **The config keys** each sketch reads are all defined in the spec's config blocks, and every new colour key is defined.
- **Placement:**
  - Nothing new comes inside ring 64.
  - The 125° stream passes 2.5 studs under the moon frame (7.5 studs with `moonAt` 18).
  - The frame then clears arch block 2 by 1 stud.
- **Pink rule:** peach (h 55.9, C 0.068), peachDark (h 45.4, C 0.089) and the new flowerA (h 298.6) are all outside 330-25°. No Crystal Falls colour is pink after the change.
- **Neon:** `trimGlow` (x0.5 → `#00DA79`) is on the chart. `skyGlow` and the Wafer Cliffs marker still need chart rows, as the spec says.
- **The crown's first sight:** the points now show (band 4.7° plus teeth to −5.9°); the parts change is +4.
