# Dig for Animals: world design (CP1, v8)

Dates: 2026-11-27 (v1 to v3), 2026-11-29 (v4 and v5), 2026-11-30 (v6 to v8). Follows `art/WORLD_BRIEF.md`, Phase 1. Status: **CP1 is decided. Max took all five decisions on 2026-11-30: round pit of radius 64, biome height 128, an own dig floor for each player, the panel's three biome swaps, lead landmarks of about 100 studs. Open: his go-ahead for Phase 2 and the requests at the end of section 11**. Nothing here is built for real; only greybox tests exist (`Workspace.World._Test` in `art/world/studio/DigForAnimals_World.rbxl`).

v2 applied the first CP1 council review; v3 applies the second (section 14 lists every point of both and what was done). **v4 (2026-11-29) takes in Max's reference image 12, which shows a square pit:** a square hub and a square band were built and measured beside the round ones (section 3, "The square hub"; decision 1 in section 11), and three earlier results are corrected by walking computed shortest routes: with 8 plots three sell stands are enough, radius 80 meets the walk target, and stalls need not serve both sides to meet it at radius 64. **v5 (2026-11-29) applies an independent claim check of v4** (three verifiers, 63 findings; section 14, "Claim check on v4"). The dig-cell count, one walk and the comparison of what a digger sees are corrected, and two faults of the round greybox hub that no check had looked for are reported. No recommendation changes. **v6 (2026-11-30) applies a re-check of v5** (three verifiers, 30 findings; section 14, "Re-check of v5"). v5's own correction of what a digger sees was too exact: on a fine sample grid the round and the square pit show the same share of a band within about 2 points in a level view (with the camera tilted up the square shows up to 4 points less at the bottom), so neither v4's "the square shows more" nor v5's "5 points less at the bottom" stands. The check of masts against stairways could not see stairways and now can. Still no recommendation changes. **v7 (2026-11-30): Max chose the round pit, radius 64** (decision 1). I had recommended the square; it stays in this document as the alternative that was measured and not chosen, and wherever the text describes the square pit, read it that way. The one fault of the round hub that waited on this choice is fixed: no stairway lies under the Dig Tower any more (the six stairways are mirrored about the tower's axis; section 3 and section 14, "Decision 1 and the stairways"). **v8 (2026-11-30): Max took decisions 2 to 5**, each as I had recommended: biome height 128, an own full-width dig floor for each player, the judging panel's three biome swaps, and lead landmarks of about 100 studs (section 11; section 14, "Decisions 2 to 5"). Nothing was measured for v8. v1 to v7 are in `versions/`.

The measurements behind every recommendation are in `CP1_TESTS.md`. The biomes are in `BIOME_BIBLE.md`. Labels: **Measured** (run in Studio today), **Computed** (arithmetic from the config), **Vault** (a LihFolk note, with its own label), **Docs** (Roblox documentation read today), **Guess** (my judgment, not tested). View shares marked "by wall area" are v6's, measured on a fine grid. Every other view share was counted in samples on rows 8 studs apart and cut to a whole percent, not rounded (14% stands for 14.7%, 44% for 44.8%, 88% for 88.9%). Those are another count, not a rougher reading of the wall-area shares: for the same view the old count gives 14.7% where the wall-area share is 25%, and 43% where it is 57% (the 43% of the open floor in sections 1 and 9 is the middle figure of decision 1's table). Compare them only with each other.

---

## 1. Recommendations at a glance

| Decision | Brief's start | I recommend | Main reason |
|---|---|---|---|
| Pit shape (v4; **decided in v7**) | round, 24 sides | **Round, radius 64: Max's decision of 2026-11-30.** I had recommended the square, side 112, of reference image 12 | What the round hub keeps: the shorter walk to the farthest stall (15.9 s against 17.6 s, target 20; its sell stands are farther, 5.9 s against 4.7 s) and, with 6 plots, a stairway 17 studs from every plot path. What the round pit costs, for the later phases to handle: its wall cuts 108 of the 856 dig cells on a layer, so the dig mechanic needs a rule for cut cells; the tile closes round the ring by itself on four rings only; a ring is 24 boxes, not 4; and with 6 plots the two plots beside the tower see 3 of the biome map's 11 rows from their rims. Measured and Computed, `CP1_TESTS.md` section 4; the comparison is in section 11, decision 1. |
| `PIT_RADIUS` (**decided in v7: 64**) | 64 | **64** | Four checker squares fit each of the 24 wall sides exactly, so the pattern closes round the ring; at 48 and 80 a side holds 3 and 5 squares, an odd count, so every other side must be shifted by one. With 6 plots every size meets both walk targets on the shortest routes (Measured, v4 and v5): the farthest stall takes 13.5 s at 48, 15.9 s at 64 and 18.6 s at 80, and the worst plot's nearest sell stand 7.1 s, 5.9 s and 6.6 s. With 8 plots: 16.2 s and 7.0 s at 64 (Measured); at 80 the nearest sell stand sits on the 8-second line (8.02 s, Computed, not built). v1 said 80 misses the 20 s target; that walk took a longer route. Radius 48 does not build a clean hub: four stalls stand in plot paths (Measured, v5: 8 collidable parts in four paths), 1.7 studs deep (Computed). On the hubs up to v5 one stairway lay under a leg of the Dig Tower (Measured, v5); the stairways of v7 are mirrored about the tower's axis and none does (Measured, v7). |
| `BIOME_HEIGHT` (**decided in v8: 128**) | 192 | **128** | At the bottom of a band a level camera holds 53% of a 128 biome's wall area (41% near the wall), against 21% at 192 and 14% at 256; at the top 25% against 16% and 12%; in the middle 57, 55 and 51% (Measured in v6 by wall area on a fine grid, landmarks scaled to the band; v1 to v5 gave 57, 31 and 24% at the bottom, counted in samples on coarse rows). A preference, not a proof. |
| `GALLERY_DEPTH` | 96 | **96** | Cliffs sit on the rings 64, 96, 128 and 160, where the tile closes round the ring by itself (an even count per side; measured at 64 and 160). |
| Dig floor (**decided in v8: an own floor each**) | "a wide shared floor" as an example (brief section 12) | **Each player stands on a floor that spans the whole pit, at their own depth; other players' floors are never solid (glass is the candidate)** | With a 40- or 12-stud hole a player sees 0% of the biome; with the whole floor open, 43% (Measured, partly dug test). Drawn solid, another player's floor is a ceiling that hides the pit above (Measured, a static two-player mock); glass looked workable in the same frame. Section 9. |
| Stations | 12 stalls facing the ring path | **12 stalls that serve on both sides, grouped by colour, roof and icon** | By the shortest routes the farthest stall takes 15.9 s on the round hub and 17.6 s on the square one with a pit-side counter, and 17.0 s and 18.8 s without (Measured; the last Computed). So the second counter saves about a second and is not needed for the target; v1's claim that it was needed came from a longer route. The council found 12 identical boxes unreadable. |
| Plots | 6, must work with 8 | **6**, layout checked with 8 | Round hub: 8 fit after one fix (two stalls stood inside the Dig Tower's legs, so with 8 plots the tower's sector has none; Measured: no overlaps), and three sell stands are enough: the worst plot's nearest one is 7.03 s away by the shortest route (v3 said 8.37 s and asked for a fourth stand; that walk took a longer route). The gap between a stall and a plot path is 2.9 studs at the closest corner with 8 plots, 8.5 with 6 (Computed). Square hub: the same 12 stall slots serve 6 and 8 plots (two more plots on the tower's side); farthest stall 17.5 s, nearest sell stand 6.6 s with 8 plots (Measured). |
| Surface pattern | "likely a texture overlay" | **Texture overlay now; a custom material only after one upload shows our tile on a wall, a cap and a triangle** | The overlay is the only option seen with our tile; it works on walls, caps and the triangle pieces (Measured). The custom material may be cheaper (no extra layer), but that is untested with our tile and on a phone. |
| Tile strength | one tile | **Soft tile (15%) on bright walls, strong tile (26%) on mid and dark walls** | The strong tile reads down to a wall luminance of 0.040 (Measured). On rendered pixels the soft tile at 11.5% fell short of the 0.06 step on all five bright walls; at 15% it passes (Measured). |
| Biome cross-sections | 2–3 terraces stepping back | **One main wall per biome, at a different ring in neighbours; low small detail; first sight high** | The dig floor hides everything below eye level (Measured). |
| Landmarks (**decided in v8: a lead of about 100 studs**) | 4 heroes, 30–80 studs | **1 lead landmark of about 100 studs reaching the ceiling, plus 3 of 40–64** | Worldbuilding skill: the hero is at least 1.5 times anything else. Goes beyond the brief's 80 studs; your call. |
| First sight | not stated | **Every biome hangs things within 20 studs of its ceiling and has a lead landmark that reaches it** | About nine in ten hanging stand-ins were seen on entering a band (88.9% on the first grid, 93% on the fine one); slabs 30+ studs below the ceiling were not seen (Measured). |
| Biome order and names (**decided in v8: the three swaps**) | In the brief | `BIOME_BIBLE.md` v2, **with three swaps the panel recommends** (section 11, decision 4): Sudsy Springs for Giant's Garden (biome 5), Upside Outback for Jelly Sea (7), Cheddar Moon for Nebula Nest (9) | Bright and dark alternate at every border; no three warm or cool in a row; every colour rule passes in the model; on rendered pixels the rules measured there pass and six relational rules still fail (next palette pass). This holds for the current ten; for the swaps only the main wall colours were checked, for brightness and temperature. The judging panel scored the best idea for each open place 10 to 13 points higher (of 60) than my candidate. Reference image 12 shows the bible's ten, by name and in the bible's order, not the swaps; if the picture is your choice, say so and the swaps are dropped. |
| Glows and ores | – | **On Neon parts, use the colour times a measured scale (0.5 to 1.0)** | Neon brightens and saturates colours: eight of ten glows rendered as plain yellow, cyan or magenta, six of them more than 15° off their hue (Measured, close views and the Neon chart). |

Things I am pushing back on are in section 10. Decisions I need from you are in section 11.

---

## 2. World brief (the worldbuilding skill's template, filled in)

```
WORLD BRIEF: Dig Site Park and the Vertical Biome World

Fantasy      You are a kid at a cheerful dig site built round an impossible hole. Every few minutes of digging
             drops you into a new world wrapped round the pit, and the animals you find come home to your own paddock.
Play pattern spawn at your plot gate -> rim (4 s) -> dig down, find animals -> ride up -> sell stand or shop -> plot.
             6 players per server (8 fit). Sessions of 10 to 30 minutes.
Target       mobile first; 6 to 8 players; StreamingEnabled on (set by hand in Studio; tested in Phase 2)
Scale        R15 default (5 studs); WalkSpeed 16; JumpHeight 7.2
Style        voxel/studs family: chunky right-angled blocks on a 2 or 4-stud grid, a two-tone checker with an
             inset tile on every large surface, a brighter cap on every cliff and ledge
Mood         bright cartoon, ClockTime 13.5, on the surface; one ambience preset per biome below
Palette      grass 118,200,88 | sand path 238,216,152 | cliff 184,128,84 | cap 140,218,96 | wood 172,122,78
Accents      hazard yellow 255,204,51 (rim lip, prompt pads) and Dig Tower red 220,60,50; five stall-group
             colours; plot colours on gates, flags, path stripes, spawn pads and rim-mast flags only
Hero         the Dig Tower: a winch tower on the north rim, legs 96 studs, about 130 to the top of the wheel
             (stalls are about 20, the boundary cliff 20), carrying a four-sided biome map. Measured: from most
             plot spawns most of the map is in view; from two spawns per hub a stall's sign hides the lower rows,
             and with 8 plots the two plots beside the tower see its top rows steeply (61-70 deg); on a small
             phone its names read from the rims away from the tower (round hub); on the square hub with 6 plots
             its rows are clear from every plot's rim (names read on the one phone capture, from plot 4's rim);
             its colours read from wherever they are in view
Districts    the pit (centre) | rim walkway | station ring (12 slots in 5 groups) | ring path | plots (6) | boundary park
Paths        ring path 24 wide; plot paths 12 wide, straight from gate to rim, with a 3-stud stripe in the plot's
             colour; rim walkway 16 wide. Paths are sand on green; the pit edge is the raised hazard lip.
Not this     no biome props on the surface; no Terrain; no smooth organic meshes; no Toolbox assets;
             nothing over the pit except diving boards and bunting; never a dark hub; never 12 identical stalls
Story        a "coming soon" stall still half built; wheelbarrows of dirt blocks by the stairways;
             painted paw prints from every plot gate to the rim
Budget       hub at most 6,000 instances, 10 lights, 2 with shadows; each biome at most 6,000 instances and 8 to 12 lights
             (Vault "Art Budgets": hub 2k-10k, dressed zone 3k-10k, rule of thumb)
Assets       everything built from Parts by the generators in art/world/gen; our tile image (two strengths) to upload;
             every kit piece carries a Kit attribute so a later pass can merge it into one mesh
```

---

## 3. The surface hub: plan with distances

Top view, north up. Distances are from the pit centre, at radius 64.

```
                          N  (Dig Tower)
                     .-------------------.
                 .-'    boundary cliff 260 '-.
              .'      .---------------.       '.
            .'   plot 6             plot 1      '.          rings, from the centre:
           /        \  ring path 108-132 /        \           0 - 64    the pit (24 sides)
          |          \  .-----------.   /          |          64 - 80    rim walkway, raised hazard lip, 6 stairways
          |           \/ stalls 80-108\/           |          80 - 108   station ring: 12 stalls, centres at 94
   W  plot 5 ----- path --( rim 64-80 )-- path ----- plot 2  E   108 - 132  ring path
          |           /\     PIT      /\           |         136 - 184   plots (64 wide, 48 deep), gates at 136
          |          /  '-----------'   \          |         184 - 232   two expansion steps of 24 behind each plot
           \        /                    \        /          232 - 260   park edge, then the boundary cliff
            '.   plot 4             plot 3      .'
              '.                              .'
                 '-.                      .-'
                     '-------------------'
                               S
```

- **Plots** at 30°, 90°, 150°, 210°, 270° and 330°; north stays free for the Dig Tower. With 8 plots, every 45° from 22.5°.
- **Stalls** at 15°, 45°, 75° and so on, two between each pair of plot paths and two flanking the tower. Placeholder assignment, clockwise from the tower: Animal Index, Sell, Shovels and Gear, Codes, Upgrade Workshop, Sell, Top Diggers, Pet Shop, Event Stage, Sell, Coming Soon, Rebirth Shrine. By the shortest routes the worst plot's nearest sell stand is 5.90 s away with 6 plots and 7.03 s with 8 (Measured, v4 and v5), so three sell stands meet the 8-second target in both. The scripting session decides the final stations.
- **Stairways:** six, cut into the rim, 8 steps down to the dig floor's start; outside the dig cylinder (Measured: 0 parts inside). Since v7 they are mirrored about the tower's axis, and each goes down away from the tower. With 6 plots they stand at 45°, 105° and 165° and at 315°, 255° and 195°, each 15° (about 17 studs) from a plot path, on the side away from the tower. With 8 plots, whose paths run to the corners of the 24-sided rim, they stand at 45°, 90° and 135° and at 315°, 270° and 225°, so that no path ends on a stairway: every path ends 15° from the end of one. Until v5 they were spread evenly from 45° for both plot counts: the sixth, at 345°, lay under the tower's west leg, and with 8 plots four paths ended on a stairway. Down a stairway from the spawn pad to the dig floor: 5.08 s on the east and on the west with 6 plots (back up 5.13 s and 5.12 s); 5.68 s with 8 plots (back up 5.73 s) (Measured, v7). v3 walked another route to the side-3 stairway in 5.18 s each way; the comparison tables keep that number.

### Identity rules (after the council)

| Element | Rule | Why |
|---|---|---|
| Stall groups | sell (yellow, striped awning), shops (blue, gable roof), upgrades (purple, stepped roof), info (grey, board), event (orange, tent) | Players tell stalls apart by colour and roof shape before they can read a sign |
| Signs | three or four words, both faces, above the roof | A sign that sat in the roof ridge lost its second line (Measured) |
| Floating icons | one short word on a coloured disc, 40 pixels, visible only within 110 studs of the camera (the edit-mode captures do not apply this cut-off reliably: on the v4 gate capture an icon about 145 studs away still showed; to check in play mode) | At 260 studs all 12 showed at once; at 64 pixels they filled a sixth of a small phone screen (Measured) |
| Plots | 24-stud flag, gate arch and a 3-stud path stripe in the plot's colour, gate to rim | A player coming up from the pit follows their colour home |
| Dig Tower | the biome map on all four faces, ten colour bands with names | Two plots saw the single-faced sign edge-on (Measured) |
| Pit rim | the pit's top 8 studs in the first biome's colour | A hint of what is below, seen from every gate across the pit |

### The first ten seconds (Measured in the greybox)

| Time | The player sees |
|---|---|
| 0 s | Spawn on their plot-colour pad outside the gate, facing the pit: the colour stripe running to the rim, two stalls with icons, the tower with the biome map, the first biome's blush colour across the pit |
| 3.3 s | At the rim: the stripe ends at the hazard lip; the pit, a stairway, the tower straight ahead or to the side |
| about 5 s | Down the stairway or straight onto the dig floor 8 studs below: first dig |

### Walk times at radius 64 (Measured)

| Target | Result |
|---|---|
| Plot gate to rim, 5 s or less | 4.18 s |
| Any plot to the nearest sell stand, 8 s or less | Shortest routes: 5.90 s for the worst plot with 6 plots (the straight line to the path side, walked in v3 and again in v5; v4 walked the pit side, 1.5 studs longer, in 6.02 s) and 7.03 s with 8 (v4). v3's hand-planned route with 8 plots took 8.37 s |
| Any plot to the farthest station, 20 s or less | Shortest routes (v4): 15.90 s with 6 plots, 16.20 s with 8. Hand-planned routes: 17.33 s and 17.35 s (hub v2); 17.35 s and 17.65 s (hub v4b) |

### The square hub (v4, reference image 12)

The same bands round a square pit of side 112: everything in the plan above keeps its distance from the pit wall, measured square to the wall instead of from the centre. `WCP1_square112_plan.jpg` is the plan; `WCP1_square112_gate.jpg`, `_rim.jpg` and `_thumbnail.jpg` are the views.

```
                    N  (Dig Tower)
      +-----------------------------------------+      from the pit wall outward (wall at 56 from the centre):
      |  [stall]   [st] TOWER [st]   [stall]    |        0 - 16    rim walkway, hazard lip, 5 stairways
      |   corner  +---------------+   corner    |       16 - 44    stall band: 2 stalls per side at 24 left and
 plot | [st]      |               |      [st]   | plot              right of its middle, 1 in each corner (45 deg)
  6 --+ path -----+      PIT      +----- path --+-- 1    44 - 68    ring path
      |           |   112 x 112   |             |        72 - 120   plots, two per side, gates 48 left and right
 plot | [st]      |   28 x 28     |      [st]   | plot              of the side's middle; none on the tower's
  5 --+ path -----+   dig cells   +----- path --+-- 2               side with 6 plots, two there with 8
      |   corner  +---------------+   corner    |       120 - 168   two expansion steps
      |  [stall]   [st]       [st]   [stall]    |       168 - 196   park edge, then the boundary cliff
      +----------- path ------- path -----------+
                  plot 4       plot 3
                         S
```

| Target (brief 6.6) | Round, radius 64 | Square, side 112 | Square, side 128 |
|---|---|---|---|
| Any plot to the farthest station, 20 s or less | 15.90 s (6 plots), 16.20 s (8) | 17.57 s (6), 17.53 s (8) | 19.20 s (6) |
| Any plot to the nearest sell stand, 8 s or less | 5.90 s (6), 7.03 s (8) | 4.73 s (6), 6.57 s (8) | 4.72 s (6) |
| First dig: spawn pad to the dig floor | over the lip 4.32 s (74.8 studs), by a stairway 5.18 s | over the lip 4.07 s (62.8 studs; the walk ends nearer the wall), by a stairway 5.90 s | not walked |
| Biome map, rows of 11 clear from the worst plot's rim (head / camera), 6 plots | 3 / 6 | 11 / 11 | 11 / 11 |
| The same from the worst plot's spawn, 6 plots | 5 / 9 | 8 / 11 | 7 / 11 |
| Hub parts | 1,066 without bunting | 623 | 623 |

All Measured in play mode or with view rays (`CP1_TESTS.md` section 4). The round hub's two map rows are the same with its bunting taken off: its worst plots are the two beside the tower and the two that look over a stall. `WCP1_compare_round_square_thumbnail.jpg` shows both hubs from one camera. What the square changes besides the walls:
- **The whole surface is axis-aligned,** so the checker can run clean across the rim walkway too (on the round hub the rim is the one 24-sided piece and cannot carry it).
- **The same 12 stall slots serve 6 and 8 plots.** Sell stands sit on the three slots that are best for both counts; the two stalls that the southern plots of the east and west sides look over are the low board stalls. The brief asks for two stalls between each pair of plot paths; the square hub has two between the paths of each side and one in each corner (`CP1_TESTS.md`, "Where the square hub bends the brief").
- **Four corners.** In a biome a corner frames a landmark from the pit's middle (`WCP1_square_band_H128_middle_corner.jpg`); from a bottom corner a digger sees least of the band (33.5% of its wall area in a level view against 41% beside a wall; v6, fine grid).
- **No bunting.** Across the pit it hid up to 7 of the map's 11 rows from the south rim, and a low ring hung its pennants at camera height (Measured, five variants). Plot masts mark the rim; bunting waits for Phase 2 and a place that crosses no view of the map.

### How the hub is built (for Phase 2)

- **Ground:** large axis-aligned slabs whose sizes are multiples of 8 studs, so the checker runs clean across the park. A 24-sided ring cannot carry a clean checker on its top, because every piece starts its pattern at its own corner (Measured).
- **Rim walkway:** on the round hub the only 24-sided piece on the surface (on the square hub it is axis-aligned like the rest), raised one stud, plank and stone look with a hazard-striped lip; its inner wall shows the first biome's colour.
- **Stalls:** five group templates (`WorldConfig.StationGroups`), each cloned into its slots, with counters and prompt markers on both sides.
- **Plots:** one template model cloned to every position (paddock 64 x 48, fence, gate arch, claim pad, owner sign, our own display podium, 12 animal spots, two expansion footprints). A 16-stud "huge animal" cube and an R15 dummy fit with room to walk round.
- **Dig Tower:** four legs straddling the rim walkway at north; the biome map is a plus-shaped stack between them from 30 to 90 studs up, every face 0.5 studs in front of the legs, with the ties below and above it (v4: the legs and a tie hid parts of the v3 map).
- **Rim masts:** one per plot, flying its colour, 1 stud outside the stair band and 8 studs to the side of the plot path. The round greybox joins opposite masts with bunting across the pit; the square one has none (Measured: bunting hides rows of the map).
- **Boundary:** a low checkered cliff at 260 studs with trees and hills behind, and an invisible wall in its own collision group (Vault "Kill Planes, Map Boundaries and Out-of-Bounds Recovery").

---

## 4. Side view

Heights are studs below the surface with `BIOME_HEIGHT` 128. With 192, multiply the biome numbers by 1.5.

```
   +96  Dig Tower legs (wheel top about +130)
     0  ══ surface ═══════╗            ╔═══════ surface ══   plots, stalls, paths
    -8   first biome's    ║ dig floor  ║                     the pit's top 8 studs show biome 1's colour
   -16  ──colour──────────╨─ starts ───╨──────────────────   underside of the surface slab
        ▓▓ trim ring ▓▓▓▓▓│            │▓▓▓▓ biome 1 name     -16 to -24: transition band
        ceiling (underside of the slab): things hang within 20 studs of it
        │                ┌─── balcony: landmarks ────────┐   │  the main wall is the big canvas
        │   main wall    │       lead landmark reaches   │   │  (its ring differs between neighbours)
        │        ┌───────┘       the ceiling             │
        │  ┌─────┘ middle terrace                        │
        ├──┘ lower terrace (small detail, animal spots)  │
  -144  ═══════════ next slab ═══ biome 2 name ══════════╡   and so on, 128 studs per biome
   ...
 -1296  bottom of biome 10; below it the sealed floor with the locked hatch
```

| | H 128 | H 192 (brief) |
|---|---|---|
| Top of biome k | −16 − (k − 1) × 128 | −16 − (k − 1) × 192 |
| Bottom of the world (10 biomes) | −1,296 | −1,936 |
| `Workspace.FallenPartsDestroyHeight` | −2,500 | −2,500 |

`FallenPartsDestroyHeight` is −500 by default (Measured in the place; Docs). Scripts can read it but only Studio, the command bar or a plugin can set it (Docs); it is clamped to ±50,000 (Vault "Engine Limits" cheat sheet). I will set it to −2,500 when the first biome is built.

---

## 5. The biome module

### 5.1 Interface (as in the brief, with the grid made exact)

- A biome fills the ring from 64 to 160 studs and `BIOME_HEIGHT` studs of height. Nothing reaches inside 64 (the check script must print 0).
- **On a square pit (decision 1)** the band runs from the pit wall (56 studs from the centre at side 112) to 152, measured square to the wall; its corners are 41% farther out. Cliffs stand on the same four steps out from the wall (0, 32, 64 and 96 studs), where a wall holds 28, 44, 60 and 76 of the 4-stud squares, always a whole and even number (Computed). The square band that was built and tiled has its inner cliffs 26.88 and 57.6 studs from the wall, where a wall holds 41.44 and 56.8 squares, so it shows whole squares on the pit wall (28) and the backdrop (76) only. Nothing reaches inside the square prism, corners included.
- Cliffs stand only on the rings **64, 96, 128 and 160**. There a wall side holds 4, 6, 8 and 10 checker squares, always even, so the checker closes round all 24 sides by itself (Measured at 64 and 160).
- The top 8 studs are the transition band: its pit edge is the trim ring with nameplates at N, E, S and W; its underside is the ceiling.
- North side: the elevator notch and the landing ledge. One folder, one generator, one seed per biome.

### 5.2 Rules from the visibility tests

1. **A digging player sees only what is above them** (Measured).
2. **First sight is the ceiling.** On entering a band the player sees the biome above, the trim band, the top of this biome's backdrop, things hanging within about 20 studs of its ceiling (89 to 93% seen) and its lead landmark's top. Floating things 30+ studs below the ceiling are not seen then (0%). Every biome gets a ceiling treatment, hanging elements and a lead landmark that reaches up. The trim band is the gate: it carries the new biome's nameplates at N, E, S and W, and the scripting session can fire the biome banner when a player's depth crosses it (council: a clear gate on entry).
3. **One main wall per biome, at a different ring in neighbours** (128, 160, 96, 128, 160, 96, open, floating, 128, floating), so neighbouring cross-sections never match.
4. **Small detail goes low.** The lower terrace and the pit-edge cliff are seen last but from a few studs away: that is where 8-stud detail and the animal spots go.
5. **Terrace tops are almost never seen** by a digger. Plain cap colour, not the full pattern, unless a landing ledge looks down on them.
6. **Flow features start at the ceiling or the balcony** and fall to the lower terrace, so they are in view the whole way down.
7. **At the pit edge, detail goes in, never out.** Anything that sticks out is inside the dig cylinder.

### 5.3 Joints of the 24-sided ring (Measured)

Cliff faces: one box per side, meeting exactly at the corners, overlapping only behind. Floors, caps, lips and trims: one box and two flat triangles per side, sharing edges exactly. The tile is 4.213 studs wide on ring walls; close-ups at rings 64 and 160 show no slivers, gaps or flicker.

---

## 6. Style and the surface pattern

Our tile (`art/world/textures/`, drawn by `make_tile.py`): 2 x 2 checker squares, each with an inset rounded-square outline, a lighter panel and a thin light line under its top edge. Two strengths: soft (darker squares 15%, was 11.5% until the rendered check) and strong (26%, heavier lines). It is our own drawing and a first draft. Current files: `*_v002.png`.

| | Texture overlay | Custom material | One part per square |
|---|---|---|---|
| Seen with our tile | Yes, on walls, caps and triangles | No (it does not draw the preview) | Checker only, no outline |
| Instances for one biome shell | +480 | +0 | about +9,000 (estimate, not computed) |
| Draw calls in Studio | 39 → 43 | 39 → 41 | not measured |
| Extra see-through layer on every wall | Yes | No | No |
| Can shift or stretch the tile per face | Yes | No | – |

**Recommendation:** build with the **overlay** now: it is the only option seen with our tile, and +480 instances is small against a 6,000 budget. Test the custom material once our tile is uploaded, on a wall, a cap and a triangle, and switch if it looks the same on a phone. Two of three council seats said the same.

**Floating biomes keep the look.** Star Side's asteroids and Void Isles' islands are blocks too: every rock face carries the strong tile, so the checker look runs through all ten biomes (council: half the world must not lose it).

**The checker is modelled, then checked on rendered pixels.** Each wall has one colour; the tile makes the second shade. `palette_check.py` computes it and requires a step of at least 0.06 in Oklab lightness. Sampled from Studio captures (`research/render_check_v001.md`), for the per-biome rules (checker, floor, ore, cap) the model was right for the dark biomes and too kind to the bright ones: their checker, three of their floors, two ores and one cap fell short. After the changes (soft tile 15%, three darker floors, measured Neon colours, one wall, one cap) the rules measured on rendered pixels pass too (checker step, floor, ore, cap, glow hue), under one lighting preset and one wall orientation, with small margins (worst checker step 0.068 against 0.06, worst floor 0.12 against 0.10, caps measured in the wide view only). Six relational rules (accent distances, one near-duplicate wall pair) fail on rendered colours although they pass in the model; they are left for the next palette pass, after the swap decision.

**Neon shifts colour (Measured).** Neon brightens and saturates a part colour: the strongest channels rise about 1.4 to 1.9 times and clip at 255, and at lower scales the weakest falls to zero; colours with two strong channels land on yellow, cyan or magenta, and pale colours go white. A chart of every glow and ore at four scales showed which scale keeps each hue; `BiomePalette.luau` now exports `glowPart` and `orePart` for Neon parts. Accent colours used in Neon motifs (Glow Circuit's windows, Void Isles' specks) are not calibrated yet.

---

## 7. Lighting and atmosphere

- **Surface:** the skill's "Bright cartoon" preset is set in the test place (ClockTime 13.5, Brightness 2.5, Ambient 110,110,125, OutdoorAmbient 150,150,160, Atmosphere 0.25 / 0.1 / 0.5, mild contrast, saturation and bloom). The vault's full recipe adds `ColorShift_Top` 255,240,215, `EnvironmentDiffuseScale` 0.3 and a bloom threshold of 1.2; I will add those in Phase 2 and judge by eye.
- **Underground:** the greybox bands stay readable with no sun, because `Ambient` lights sky-occluded spaces (Measured, screenshots; Vault "Lighting Technologies and Settings"). Shells will have `CastShadow` off.
- **Per biome:** a `BiomeAmbience` table and one small `BiomeAmbiencePreview` LocalScript that blends by camera depth across the transition band; one script writes each Lighting property; resolve 5 to 10 times a second (Vault "Stylized Lighting Recipes", "Zone Detection").
- **No-shadow check:** at Studio's quality level 1 the greyboxes still read (Measured in Studio, not on a phone).

---

## 8. Performance plan

| Budget | Number | Source |
|---|---|---|
| Hub | 2,000 – 10,000 instances; I plan for at most 6,000 | Vault "Art Budgets", rule of thumb |
| One dressed biome | 3,000 – 10,000 instances; I plan for at most 6,000 | Vault "Art Budgets", rule of thumb |
| Visible triangles on a phone | 300k – 600k | Vault, rule of thumb |
| Local lights in view | 8 – 12, 2 – 3 with shadows | Vault "Light Sources and Shadows", rule of thumb |
| Textures | 512 x 512 or smaller | Vault "Textures Decals and Texture Memory", Docs label |
| Headroom for VFX and UI | 20 – 30% | Skill `budgets.md` |

Estimate for one biome (Guess, from greybox counts): about 2,900 instances; ten biomes and the hub about 33,000. The greybox hub v2 is 1,269 instances. On a square pit the shell and its tile overlay are about 145 instances per biome instead of about 860 (Measured on dummy bands: 64 parts and 80 textures against 384 and 480), so a dressed square biome would be about 2,200 and the world about 26,000 (Guess). Props, landmarks and effects, the larger share, do not depend on the shape.

Streaming (Phase 2): the properties cannot be set from a script (Docs), so you will set them in Studio. The far backdrop is 224 studs from a player at the near wall and 258 to its top corner at height 128 (Computed); on a square pit of side 112 it is 208 studs from the near wall, but 294 from a pit corner to the far corner of the backdrop and about 321 to that corner's top (Computed). The default minimum radius is 64 (Docs). Either the minimum radius rises to about 320 (a little more for the square's corners) or the shell is made persistent; which is cheaper is a Phase 2 test. Whether streaming distance counts height is not in the vault; I will measure it.

Not measurable here: frame time and memory on a real phone.

---

## 9. What the dig mechanic has to do for this world to work

These go into `WORLD_HANDOFF.md`. They are the scripting session's decisions, but the world depends on them.

1. **Each player needs a floor that spans the whole pit, at their own depth.** Measured: a 40- or 12-stud hole shows 0% of the biome; the full floor 43%. Three ways to get there:

   | Option | What it means | Verdict |
   |---|---|---|
   | One shared floor for the server | Everyone stands at the same depth; it sinks as people dig | Breaks per-player progress: a new player would join deep and skip biomes. Not recommended. |
   | **Each player's own floor** | The depth is one server number per player (server-authoritative, as your rules require). The player's client draws a full-width floor and the current layer's blocks at that depth. Other players appear at their own depths | **Recommended.** Cheapest to replicate (one number per player), and the walls are always open |
   | Real shared blocks | Every block anyone digs stays dug | 25,736 blocks per biome and 257,359 in the world (Computed from the circle's area divided by 16, an estimate; a square pit of side 112 has 25,088 and 250,880); the floor becomes holes, which hide the walls. Not recommended. |

   With each player's own floor, other players at other depths would seem to stand on air. The static mock (`CP1_TESTS.md`, "Two players on their own floors") rules out one thing: drawn solid, another player's floor becomes a ceiling that hides the whole pit above. Glass (70% transparent with a lighter edge ring, `WorldConfig.OtherFloor`) looked workable in the same single frame; stacked floors and their cost on a phone are untested. A player never sees floors below their own. Hiding players more than one biome away is the scripting session's choice.
2. **The world's height no longer sets the dig time.** The council's Skeptic showed that clearing the real floor would take hours. With each player's own floor, the server decides how much depth each dig gives; that is an economy number, and it can be set for any band height. Placeholder targets for you to tune (Guess, in line with the vault's simulator notes, which say players stall at zone 3 to 5 when prices outrun income): biome 2 within 3 minutes, biome 3 by about 15 minutes, biome 5 around the first rebirth, biome 10 after several rebirths. In today's game code, depth already comes only from Dig Power earned by training; Dig Power could open biomes the same way it opens layers now.
3. **Players only see upward.** A default camera pitched a little up while in the pit would put more of each biome on a phone screen. Not tested.
4. **Fast travel is needed.** Free fall to the bottom takes 3.6 s and ends at over 700 studs a second (Computed). A lift players stand on should stay under about 30 studs a second (Vault "Standing on Moving Vehicles and Platforms", rule of thumb), 43 s for the full depth. So the elevator should be a seated ride or a teleport with a short animation; the rail and cage are scenery. Teleports need `RequestStreamAroundAsync` first (Vault "Instance Streaming", Docs label).
5. **Luck should rise with depth**, with a banner naming each biome as a player enters it.
6. **A rule for the cells the round wall cuts** (v7, decision 1). On every 4-stud layer 748 cells are whole and 108 are cut by the 24-sided wall, keeping 9 of their 16 square studs on average (Computed). Whether a cut cell can be dug, and what it gives, is the scripting session's decision.

---

## 10. Where I push back on the brief

1. **Biome height 192 is too tall for a phone** at the bottom and the top of a band (section 1). I recommend 128.
2. ~~The farthest-station target fails at radius 64 and above with stalls that face only the ring path.~~ **Withdrawn in v4.** That came from routes I planned by hand. On shortest routes the farthest stall takes 17.0 s at radius 64 and 19.6 s at 80 with one-sided stalls, and 15.9 s and 18.6 s with stalls that serve both sides (Measured). Stalls that serve both sides are still worth having, for the second or so they save and because the council asked for them, but the target does not need them.
3. **The suggested biome order has weak borders** (three pastel biomes in a row, two dark pairs). `BIOME_BIBLE.md` v2 proposes an order where brightness alternates at every border.
4. **"The cliff faces are the main canvas"** is only half true. Cliffs below the player are never seen; the canvas that counts is the main wall above the player, the ceiling and what hangs from it.
5. **Hero landmarks of 30 to 80 studs** leave no single hero. One lead landmark of about 100 studs per biome, reaching the ceiling.
6. **A texture overlay is the right start**, but the custom material should be tested once the tile is uploaded.
7. **Ten biomes at once is a lot of art.** At about 2,900 instances each it fits the budget, but each needs a lead landmark, three landmarks, a kit and an ambience. Two biomes per checkpoint, as the brief plans.
8. **This brief cancels the map the game code is built on** (per-player shafts, dens, burrows, seven layers). That scripting change is not part of this brief and is not planned yet.
9. **The brief's round pit and the new picture's square one cannot both stand** (v4). I measured both instead of choosing quietly, and recommended the square (section 11, decision 1); Max chose the round pit on 2026-11-30. Two things in the picture I would not copy. It shows the hub filling the top of the block; with the brief's two expansion steps behind every plot and a boundary park, our top is about four and a half times as wide as the pit (five times on the square hub of the look test). And it is a picture of a cutaway: its ladders, caves and players on the outside faces are not things the world has, so it should not be used as a thumbnail as it is (Vault "AI Image Generation for Icons Thumbnails and Concepts": no thumbnails that show what the game does not have). `WCP1_strata_look_full.jpg` is the same view built from our own sizes and colours. The square hub's other bends of the brief (stall slots, sell stands not evenly spread, no bunting, farther stairways, the timing method, gate to rim not walked) are listed in `CP1_TESTS.md`, "Where the square hub bends the brief".

---

## 11. Decisions for Max at CP1

Ranked by how much of the world depends on them. **All five are taken (Max, 2026-11-30): the pit is round, radius 64 (v7); biome height 128, an own dig floor each, the panel's three swaps, lead landmarks of about 100 studs (v8).** Each has my recommendation, its trade-off and the captures to look at (all in `art/world/screens/cp1/`). What passed and what did not is at the end of this section.

1. **DECIDED by Max on 2026-11-30: round, radius 64.** The question was: **the pit's shape: square, side 112 (my recommendation), or round, radius 64** (new in v4). The brief's text says "the round hole" with 24 sides. Your picture of 2026-11-29 shows a square pit. Both hubs meet the farthest-station and nearest-sell targets with 6 and 8 plots and three sell stands (walked). Gate to rim is the same 69-stud run on both: walked at 4.18 s on the round hub, Computed at 4.31 s for the square. What each one costs:

   | | Round, radius 64 | Square, side 112 |
   |---|---|---|
   | Asked for by | the brief's text | the picture of 2026-11-29 |
   | Farthest stall (target 20 s) | 15.9 s | 17.6 s |
   | Worst plot's nearest sell stand (target 8 s), 6 / 8 plots | 5.9 / 7.0 s | 4.7 / 6.6 s |
   | First dig: over the lip / by a stairway | about 4 s / 5.2 s | about 4 s / 5.9 s |
   | Nearest stairway from a plot's path | about 17 studs | 48 studs |
   | Biome map from the worst rim, 6 plots, no bunting on either (rows of 11 clear, from head height) | 3 (two plots stand beside the tower) | 11 |
   | The same with 8 plots | 0 | 6 |
   | The two plots beside the tower with 8 plots, from their spawns (head / camera) | 4 / 4 | 2 / 7 |
   | A digger's level view of a 128-stud band, as a share of its wall area: top / middle / bottom, from the centre (v6: one scale and a fine grid for both) | 25 / 57 / 53% | 26 / 56 / 51% |
   | The weakest place at the bottom of a band (the same scale) | beside a wall, 41% | in a corner, 33.5% |
   | Dig cells cut by the wall, on each layer (Computed) | 108 of 856 | none |
   | Tile | 4.213 studs wide; fits any ring at a multiple of 16 studs and closes round the ring by itself on four of them (64, 96, 128, 160) | 4 studs, on any wall on the grid |
   | Shell parts and tile textures per band | 384 and 480 | 64 and 80 |
   | Faults in the greybox hub (v5) | one stairway lay under a leg of the Dig Tower (**fixed in v7:** the stairways are mirrored about the tower's axis) | none found |
   | Tested on it | everything in CP1 | the hub, the walks, the map, the view shares, first sight, the two-player mock; not the partly dug test or low quality |

   All Measured unless marked. **What the choice of the round pit means:** the hub of sections 1 to 3 stands as measured, with its stairways moved (v7); the round greybox still carries its bunting across the pit, which hides two or three rows of the biome map from the far rims with 6 plots and up to four with 8 (Measured), and under the default below it comes off until it has a place that hides no row, which bends brief 6.2; the square generator stays in the repo, switched off (`PIT_SHAPE = "round"`); the dig mechanic needs a rule for the 108 cells a layer that the wall cuts; cliffs stay on the four rings where the tile closes; and with 6 plots the two plots beside the tower read the biome map poorly from their rims (3 of 11 rows from head height, 6 from the camera: the map is too steep from there). Nothing tested eases that: with the bunting taken off, those two rims read the same 3 and 6 (Measured), and a taller map is steeper from there, not clearer (Computed in the check of v7: 2 rows at a sign height of 72). Keeping the plots away from the tower would, at the cost of uneven spacing (not tested). My recommendation, for the record, was the square: it suits a world of blocks, it is the lighter kit, and it is what you drew. Its real costs are the longer walks, the farther stairways and the corners, where a digger sees least and where nobody has played yet. On one scale and a fine grid the two pits show a digger the same share of a band in a level view, within about 2 points at every place measured (v6): the square 1 to 2 points more at the top, 2 less from the middle of the bottom. With the camera tilted up the square shows 4 points less from the middle of the bottom (51.2% against 55.1%) and 3 less beside a wall there. v4's table had the square ahead and v5's had it 5 points behind at the bottom; the first, and 3 of the second's 5 points, came from the test's sampling, and both are withdrawn. First sight on entering a band is the same too (within about 1 point in a level view). Side 128 also passes, with 0.8 s to spare (19.2 s). Two council seats chose the square; the Skeptic seat would not choose on this evidence. Look at: `WCP1_compare_round_square_thumbnail.jpg`, `WCP1_compare_round_square_rim.jpg`, `WCP1_square112_plan.jpg`, `WCP1_square112_rim_phone.jpg`, `WCP1_square_palette_corner.jpg`.
2. **DECIDED by Max on 2026-11-30: 128.** The question was: **biome height: 128 (my recommendation) or 192.** 128 keeps 53% of a biome's wall area in a level phone frame at its bottom, against 21% at 192 and 14% at 256 (Measured in v6 on round bands, fine grid; a square band of 128 gives 51%; counted the old way, in samples on coarse rows, 57% against 31%), and makes ten biomes 1,296 studs deep instead of 1,936. The cost: less room per biome for terraces and landmarks, and every biome needs its first sight packed into the top 20 studs. Look at: `WCP1_band_H128_bottom_v001.jpg`, `WCP1_band_H192_bottom_v001.jpg`, `WCP1_square_band_H128_bottom.jpg`.
3. **DECIDED by Max on 2026-11-30: each player's own floor.** The question was: **the dig floor: each player's own full-width floor (my recommendation) or one wide shared floor** (the brief's own example, section 12). Both keep one shared pit with no per-player dig sites (brief rule 2), and both keep the walls visible. Own floors let every player progress through the biomes at their own pace; the cost is that other players' floors cannot be drawn solid (they hide the pit; glass is the candidate, tested in one static frame), and the scripting session owns the change. A shared floor is simpler, but a new player would join wherever the floor has sunk to and skip biomes. Look at: `WCP1_partly_dug_hole12_up_v001.jpg`, `WCP1_twoplayer_glass.jpg`, `WCP1_square_twoplayer_solid.jpg`.
4. **DECIDED by Max on 2026-11-30: the panel's three swaps.** Sudsy Springs replaces Giant's Garden (biome 5), Upside Outback replaces Jelly Sea (biome 7) and Cheddar Moon replaces Nebula Nest (biome 9). What that starts: three palettes and full bible entries, each through the colour check and a render check, and a web name check for the three names, all before biomes 5, 7 and 9 are built (Phase 3); biomes 1 to 4 do not change. The question was: **the biome set: accept the judging panel's three swaps (my recommendation) or keep my ten.** Sudsy Springs, Upside Outback and Cheddar Moon scored 47 to 49 of 60, against 34 to 39 for Giant's Garden, Jelly Sea and Nebula Nest (`BIOME_BIBLE.md` section 4). The cost: three new palettes and full entries, each through the colour check and a render check, and a web name check for the three new names. My ten are fully written and checked. **Your new picture shows my ten, by name and in my order.** If that picture is your choice, the swaps are dropped and the bible stands as it is. **Still blocked:** themes and names wait for reference frames 3 to 5 of the reference game. Either way the build order stays as the brief plans: biomes 1 and 2 at CP2, then 3 and 4; the swaps only touch biomes 5, 7 and 9. Look at: `WCP1_palette_walls_left_v4.jpg`, `WCP1_palette_walls_right_v4.jpg`.
5. **DECIDED by Max on 2026-11-30: about 100 studs.** The question was: **lead landmarks of about 100 studs (my recommendation), beyond the brief's 80.** One lead per biome reaching the ceiling gives each biome a single hero and a first sight; the cost is about 25% more height per lead and fewer, bigger hero pieces. Look at: `WCP1_lead_silhouettes.jpg`.

**Defaults I will keep unless you say otherwise:** the tile's draft look (square 4 studs; soft 15% on bright walls, strong 26% on dark); the darker floors for Blossom Valley, Wafer Cliffs and Nebula Nest (a louder version was tested and dropped); the biome map at its current size, whose names read on a small phone from the rims away from the tower (on the square hub with 6 plots every rim is clear) but not from the gates (`towerSignHeight` makes it taller); twelve stalls in five groups that serve on both sides (the walk times in decision 1 assume it; with one-sided stalls the farthest stall takes 17.0 s on the round hub, Measured, and 18.8 s on the square, Computed); no bunting over the pit until it has a place that hides no row of the map.

**Not decisions, but things I need from you:**
- Reference frames 3 to 5 of the reference game in `art/refs/world/` (they never arrived; the picture of 2026-11-29 is filed there as number 12).
- The tile upload: `art/world/textures/tile_overlay_v002.png` and `tile_overlay_strong_v002.png` (512 x 512, about 20 KB each) to the account or group that will own the game, with the asset ids back to me; or permission to upload them through Studio myself. For the custom-material test, `tile_grey_v002.png` and `tile_grey_strong_v002.png` too.
- A yes or no on keeping the generators in `ServerStorage.WorldGen` of the test place (edit-time tools, not gameplay scripts).
- Whether the hub should fill the top of the block, as in your picture. With the brief's two expansion steps behind every plot and a park edge, the round hub you chose is 568 studs across with its boundary cliff (520 inside it), and the pit, 128 across, is a little under a quarter of it. Without the expansion steps, and with the park edge cut from 28 studs to 8, it is 432 across (472 with the steps alone removed) (Computed). The look test and the side-by-side picture (`WCP1_compare_reference12_and_build.jpg`) show the square hub, where the same three widths are 552, 416 and 456; the tighter top looks much more like your picture, but plots could then only grow some other way.
- Whether the world's outside should be seen at all. In the picture the block floats in the sky with its strata showing. In the brief the hub ends at a boundary cliff and nobody sees the outside. `WCP1_strata_look_full.jpg` shows what it would look like; it costs about 300 parts and could serve the biome map, the loading screen and thumbnails.

**What passed and what did not (CP1, greybox only):**
- **Passed** on the five hubs of the comparison (round 64 with 6 and 8 plots, square 112 with 6 and 8, square 128 with 6): nothing in the dig volume, nothing unanchored, `auditWorld` 0, no overlaps between the tower, the stalls, the plots and the masts (decor included since v5), plots identical, no mobile budget warnings, and the farthest-station and nearest-sell walk targets. The square hubs also pass the two checks added in v5 (no stall in a plot path, every tower leg on the ground). No mast stands within 0.5 studs of a stairway on any hub (v6: the check can now see the steps).
- **Fixed in v7:** on the round hubs up to v5 one stairway lay under a leg of the Dig Tower (3 of the tower's 20 foot points had no ground). With the stairways mirrored about the tower's axis, the new round hubs with 6 and 8 plots pass every check: 0 of 20 foot points without ground, no layout fault, no mast within 0.5 studs of a stairway, no plot path ending on a stairway. That last check is new: with 8 plots four paths ended on a stairway, on the hubs up to v5 and on my first v7 build, so the 8-plot hub now has its own stairway sides.
- **Did not pass:** at radius 48 four stalls stand in plot paths (not the size chosen). Six relational colour rules fail on rendered colours. The biome map from the plots beside the tower: round hub 3 of 11 rows from the rim with 6 plots and 0 with 8; square hub with 8 plots 6.
- **Not run:** gate to rim and `character_navigation` on the square hub; the partly dug test, the scaled-landmark test and low quality on a square pit; a real phone; more than one player; reference frames 3 to 5.

---

## 12. Not done, not tested

- Reference frames 3 to 5 were not in `art/refs/world/` at any point. No biome or name has been compared with the reference game.
- No real phone, no real art, no sound, no more than one player.
- The square pit (v4) has a hub, two band stacks, a band in palette colours and a two-player mock in greybox. The partly dug test, the scaled-landmark test and the low-quality capture were not repeated on square bands. Side 120 is computed only, and side 96 does not fit with the plot paths 48 studs from a side's middle (`Layout` refuses it). Nobody has played in a square pit, so whether its corners feel awkward is not known.
- The biome map does not read from every place (round hub): from two spawns per hub a stall's sign hides its lower rows from head height; from the rims beside the tower it is too steep to read (3 of 11 rows clear with 6 plots, none with 8); the bunting hides two or three rows from the far rims with 6 plots and up to four with 8. On the square hub with 6 plots the rims are clear; with 8 plots its two plots on the tower's side see 2 of 11 rows from head height at their spawns.
- The look tests of the world from outside were built on the square hub only; no round hub on a block has been built.
- Streaming, the ambience preview and the world rubric score belong to Phase 2. The rubric scores a built world; a greybox has nothing to score yet.
- The custom material was tested with a stand-in image, not our tile.
- A biome height of 160 was not tested.
- Two players were shown only as a static mock; nothing moved.
- Colours were checked on rendered pixels under one lighting preset and one wall orientation, in Studio on a desktop; caps were measured in the wide view only; the margins over the rules are 0.008 to 0.09.
- The first-dig times were measured once per route, from one plot, at radius 64, with no other players.
- The two-player view is one static frame: it rules out solid floors for other players but does not prove glass (stacked floors, phone cost and digging players untested).
- The Neon colours were calibrated under the daytime surface preset; underground ambience and Bloom are not set yet.
- Six relational colour rules fail on rendered colours (they pass in the model): see `research/render_check_v001.md`.
- Walk times are one run per route with one player. At radius 48 and 80 the shortest routes were walked with 6 plots only (v5: 13.53 s and 7.13 s at 48; 18.62 s and 6.63 s at 80). With 8 plots those sizes are Computed, and at radius 80 the nearest sell stand then sits on the 8-second line (8.02 s).
- **v5, found by the claim check; fixed in v7:** on every round hub up to v5 the stairway on side 23 lay under the Dig Tower's west inner leg, whose foot hung over its lowest steps. It had been there since v1 (measured in v6 on the v1 hubs, which still stand in the test place) and shows on `WCP1_hub_v4_rim.jpg`. v5 named two cures: start the stairways one side earlier (a stairway at the end of every plot path, and the masts would have to move), or leave that stairway out (five stairways; plot 6 then about 50 studs from the nearest). When Max chose the round pit I took a third: mirror the three western stairways, so the hub keeps six and, with 6 plots, every plot keeps one 17 studs from its path (section 14). The old hubs are kept in the test place as the record of what was measured before.
- **v5, not fixed:** radius 48 does not build a clean hub. With the tower's sector emptied of stalls, four stalls stand in plot paths (Measured), 1.72 studs inside (Computed; with 8 plots ten stalls would touch paths by 0.19 studs, Computed). Left as it is because 48 is not a size anyone is choosing and the cure is a new rule for spreading stalls; `Layout.faults` reports it and `WorldConfig` says so beside `PIT_RADIUS`.
- **v5:** `auditWorld`'s own overlap pass still cannot see decor against decor; `HubTests.overlaps` now can.
- The view test measures line of sight to greybox stand-ins from a few fixed eye points. On its default grid a whole-band share by wall area moves by 3 to 4 points with where the sample rows and columns fall (4.1 at most in these runs), and the share of a single element by up to 14; on the fine grid of v6 whole-band shares are steady within 1 point (checked on the two plain 128 bands). Differences smaller than that between two bands should not be read as real.

## 13. Vault notes used

v4 (2026-11-29): "Modular Environment Kits" and "Voxel Props Environments and Modular Tiles" (one grid, even cell counts, corner pieces), "World Composition and Set Dressing - Designed, Not Scattered" (one hero framed from the spawn and the gates), "AI Image Generation for Icons Thumbnails and Concepts" and "Thumbnail Composition for High CTR" (what a generated picture may and may not be used for).

"Lobby and Hub Design", "Level Design for Roblox", "Zone and Biome Art Direction", "Colour Scripts and Value Structure for Untextured Art", "Colour-Blind Safe Design", "Environment Art Styles", "World Composition and Set Dressing - Designed, Not Scattered", "Materials MaterialVariants and SurfaceAppearance", "MaterialService and Custom Materials", "Tiling Trim Sheets and Decal Tricks", "Textures Decals and Texture Memory", "Art Budgets - Triangles Draw Calls Memory", "Mesh Optimization for Mobile", "Rendering Performance", "Instance Streaming", "Level of Detail and Model Streaming", "Lighting Technologies and Settings", "Stylized Lighting Recipes", "Atmosphere Sky Clouds and Post-Processing", "Zone Detection - Area Enter and Exit", "Kill Planes, Map Boundaries and Out-of-Bounds Recovery", "Standing on Moving Vehicles and Platforms", "Engine Limits, Quotas and Defaults - Cheat Sheet", "Genre Playbook - Simulators", and the worldbuilding skill's `world-brief-template.md` and `budgets.md`. Fact sheet: `art/world/research/vault_facts_v001.md`.

---

## 14. The council review and what changed

Standard tier, three blind seats (Art Director, Player Advocate, Skeptic), 2026-11-27. Scores out of 10, median: player experience 5, the brief 5, evidence 6, art direction 6, buildable on mobile 6. Verdicts: ready with fixes, ready with fixes, not ready. Before reading the proposal all three chose radius 64, height 128 and stalls on both sides.

| Council point | What was done | Evidence |
|---|---|---|
| Reference frames missing; stop rule | Still missing. Biome and name approval is now gated on the frame check (section 11, decision 4). I should have stopped again when I found them missing after you said they were added. | `art/refs/world/` |
| Ranked backlog empty | A judging panel ranked the ideas | `BIOME_BIBLE.md` section 4 |
| Dig time contradicts ten biomes | Partly dug test run; each player's own full-width floor recommended; pacing becomes an economy number | Section 9; `CP1_TESTS.md` "Partly dug test" |
| Checker too faint; dark biomes | Strong tile drawn and tested; checker step modelled and checked for every palette | `WCP1_swatch_dark_biomes_close_v001.jpg`, palette walls |
| Floor the same colour as the wall | Every dig-block colour now at least 0.10 from its wall | `BIOME_BIBLE.md` section 3 |
| Colour chain weaker than its check | Order changed so brightness alternates; no three warm or cool in a row; accents checked against neighbours' caps and glows; pink only in Blossom Valley | `palette_check.py` v2: 0 problems |
| No single hero per biome; shape language repeats | One lead landmark per biome; shape language rewritten so it changes at every border | `BIOME_BIBLE.md` |
| First sight unproven | First-sight test with hanging, floating and lead stand-ins, phone-size screenshot | `CP1_TESTS.md` "First sight" |
| Hub: 12 identical stalls, plots hard to find | Stall groups, both-side counters, icons, flags, path stripes, four-sided biome map, rim teaser | `WCP1_identity_gate_v001.jpg`, `WCP1_phone_identity_gate_v001.jpg` |
| Pattern choice unproven | Overlay is now the start; material only after the upload test | Section 6 |
| Tower sign "readable from every gate" | Measured from all six plots: wrong for the two next to the tower; now four-sided | `CP1_TESTS.md` |
| Height test biased | Repeated with scaled landmarks and a second eye position; claim narrowed | `CP1_TESTS.md` section 2 |
| Station target "with 2.7 s to spare" from one route | Both ways round and with 8 plots timed | `CP1_TESTS.md` "Hub v2" |
| Tile fit claimed for rings not measured | Measured at ring 160 | `WCP1_joint_ring160_v001.jpg` |
| Second profile without screenshots | Captured at phone size | `WCP1_phone_firstsight_top_v001.jpg`, `WCP1_phone_balcony_bottom_v001.jpg` |
| Names too close to existing work | "Rainbow Quartz", "Star Chip", "Tea Panda", "Jelly Cub", "Forge Spire" replaced; Neon Grid renamed Glow Circuit | `BIOME_BIBLE.md` |
| Pillow Clouds breaks the story, weakest biome | Replaced in the proposal by Nebula Nest, a star nursery between space and the void | `BIOME_BIBLE.md` section 4 has the panel's view |

### Second review (fresh seats, after v2)

Standard tier again, three new blind seats, 2026-11-27. Scores (player experience, the brief, evidence, art direction, buildable on mobile): Art Director 5, 5, 7, 6, 6, ready with fixes; Player Advocate 5, 6, 7, 5, 6, ready with fixes; Skeptic 4, 4, 6, 5, 5, not ready.

| Council point | What was done | Evidence |
|---|---|---|
| The pit and the hero cannot be seen from a gate | Masts in each plot's colour on the rim and bunting across the pit (v3); masts moved off the path line and the stair band (v4) | `WCP1_hub_v4_gate.jpg`, `WCP1_hub_v4_rim.jpg` |
| The four-sided map was never re-measured | Measured from every plot spawn, head and camera, 6 and 8 plots. The v3 captures had shown the legs and a tie hiding parts of the map; after the fix the map was measured from every plot spawn. With collidable parts only, nothing blocked it; with every part in the rays (v4b), stall signs hide the lower rows from two spawns per hub, and with 8 plots the two plots beside the tower see its top rows 61° to 70° off-axis; names readable on a phone from the rim only | `CP1_TESTS.md` "The biome map from every plot" |
| First dig by the stairway untested | Timed in play mode: 4.3 s dropping in, 5.2 s by the stairway, 5.2 s back up | `CP1_TESTS.md` "First dig" |
| Two players never shown | Static mock (no gameplay scripts): solid floors for other players are ruled out; glass looked workable in one frame | `CP1_TESTS.md` "Two players on their own floors" |
| Colours only modelled | Checked on rendered pixels: 11 failures, all fixed and re-measured; six relational rules still fail on rendered colours (next palette pass) | `research/render_check_v001.md` |
| Lead landmarks may look alike | Silhouette row and overlap measure; the cake and the egg clutch are the closest pair (0.58) | `WCP1_lead_silhouettes.jpg` |
| Per-player floors against brief rule 2 | Kept as a decision for you, with the brief's own example (a wide shared floor) next to it | Section 11, decision 3 (decision 2 until v4 put the pit's shape first) |
| Build order | Build biomes 1 and 2 at CP2 as the brief plans, then 3 and 4; the panel's swaps only touch biomes 5, 7 and 9 | Section 11, decision 4 (last sentence) |
| No real phone | Not possible from here; every phone claim is the Studio simulator at an iPhone 7's size | `CP1_TESTS.md` |
| Replacement names | Checked in a second pass; four renamed again | `BIOME_BIBLE.md`, name note |

### Quick review of v3 (one fresh blind seat, Skeptic lens)

2026-11-27, after the v3 changes. Scores: evidence 6, limits 7, player experience 5, art direction 5, decisions 4. Verdict: ready with fixes, medium confidence. My own verdict, written before reading it, was the same.

| Point | What was done |
|---|---|
| "Nothing hides the map" overstated: with 8 plots the two plots beside the tower see only 4 to 5 of 11 rows clear | Reworded: with collidable parts only nothing blocked it, but those two plots see the top rows 61° to 70° off-axis. The claim check then found that decor had not been in the rays at all (see below) |
| Eleven decisions are too many | Section 11 now has five ranked decisions with trade-offs, three defaults and three requests |
| Glow hue metric unstated; Jelly Sea borderline | The metric is the Oklch hue, now stated with HSV beside it; Jelly Sea's glow went to x0.8 (8° off) and Star Side's, at 14.4°, to x0.58 (2° off), both measured |
| Caps measured in the wide view only; thin margins | Stated in sections 6 and 12, the bible's section 3 and the test record, with a margins table (`research/render_check_v001.md`) |
| The three floor fixes read loud | Replaced by darker, earthier floors found the same way and measured: about the same gaps (0.13 to 0.14; Nebula Nest's 0.01 lower than the loud version), less saturated; Nebula Nest's wall one step darker for its cap (+0.066) |
| The two-player mock does not prove glass | Reworded: solid is ruled out, glass is plausible; what was not tested is listed |
| First-dig times and Neon colours as general results | Caveats added: one run per route at radius 64; Neon calibrated under the daytime preset only |

### Claim check of v3 (three verifiers, after the quick review)

Three fresh agents checked every claim in the documents against the data on disk (colours; hub tests; consistency and the brief's rules). What they found, and what was done:

| Finding | What was done |
|---|---|
| "Every colour rule passes on rendered pixels" overclaimed: only some rules had been run on rendered colours | The relational rules now run on rendered colours too (`research/render/render_rules.py`): six fail; every summary now says which rules pass and which fail |
| The before-failures were miscounted (two ores, not one; eight glows collapsed, six lost their hue; Blossom Valley's cap failed only after the tile change) | Corrected in every document |
| With 8 plots two stalls stood inside the Dig Tower's legs; the audits had run group by group | Layout fixed (the tower's sector gets no stalls when they would touch it); whole-hub overlap check and audit: 0 |
| The map rays could not see signs, roofs, masts or bunting | Re-measured with every part in the rays; plot 3's own mast hid its view, so the masts moved to the side away from the tower; stall signs still hide the lower rows from two spawns per hub. From the rim the signs are out of the way, but the bunting hides two to four rows from the far plots and the map is too steep to read from the rims nearest the tower |
| The 8-plot nearest-sell time was never measured | Measured then as 8.37 s with three sell stands, a miss of the 8-second target. **Corrected in v4:** that walk followed a hand-planned route round the rim; by the shortest route it is 7.03 s, so three stands are enough |
| Inline world dimensions in the hub and biome generators | Moved to `WorldConfig.HubParts`, `Surface` and `Biome`; the rebuilt 6-plot hub (1,138 parts) and a rebuilt pair of test bands (955 parts) matched the old ones part for part |
| Two lead silhouettes drawn about 6 studs short; the crucible's fall drawn to the floor | Fixed and re-measured: the closest pair is unchanged (0.58 at real size); scaled to the same box (32 x 32 cells) the tree and the crucible are among the four most alike (second at 32 cells, third or fourth at other box sizes; 0.48 to 0.55). The diagram is drawn for a 128-stud band; only its trim height comes from the config |
| Stale or missing text: an image that does not exist, the old tile strength, a brightness step from v1, a lava fall the cross-section does not allow, pillars taller than their lead | Fixed in the bible data and rebuilt |
| No raw records for the council reviews and the first name check | Saved: `research/council_cp1_reviews_v001.json`, `research/name_check_v001.json`, `research/hub_v4_measurements_v001.txt` |
| The place file on disk predates the v3 work | Saved at the end of the session |

### Re-check of the v3 fixes, and reference image 12 (v4, 2026-11-29)

Two fresh verifiers re-checked all 32 items of the second re-check against the files (`research/council_cp1_recheck2_v001.json`): 31 closed, one partly, and a few slips in passages I had edited.

| Finding | What was done |
|---|---|
| The silhouette table left out one pair of the scaled top eight (Great Crucible / Launch Rocket, 0.33) | Row added |
| The scaled silhouette overlaps depend on the box size, which was not stated; "second" holds only at 32 cells | Box size stated; reworded to "among the four most alike (0.48 to 0.55)" here, in `CP1_TESTS.md` and in `ART_LOG.md` (it read "three" until v5; the pair is fourth at 40 and 80 cells) |
| "The bunting hides two or three rows" is up to four with 8 plots | Reworded in every summary |
| Section 12 had no line about the map; the hero line and a default read as if the map read from every rim | Line added to section 12; the hero line and the default reworded |
| A sentence without a verb in the bible's name note; "11 failures in the bright biomes and the Neon glows" read as if the glows were among the 11; a stale comment on `Swatch.DARKEN` | Fixed |

Reference image 12 arrived on 2026-11-29. What it changed:

| What the picture shows | What was done |
|---|---|
| A square pit in a square block | A square hub (sides 112 and 128, 6 and 8 plots) and a square band built and measured beside the round ones; now decision 1 |
| Ten strata named as in the bible, in the bible's order | Noted in decision 4: the picture shows my ten, not the panel's swaps |
| The world's outside as a layered block | Built as a look test from our sizes and colours (`WCP1_strata_look_full.jpg`); whether the outside is ever seen is a request to Max |
| A hub that fills the top, striped stall awnings, fenced paddocks with animals, no tower, ladders on the outside | Recorded as look references for Phase 2 (awnings, fences); the tower stays (brief 6.5); the hub's width follows the brief's plot sizes, and a tighter top without expansion steps is shown beside it (`WCP1_compare_reference12_and_build.jpg`) as a question for Max; the outside ladders and caves are the picture's way of showing the inside |
| A pit whose walls seem to close in as they go down | Ours are straight: the dig volume is a prism of whole cells. Not built otherwise |

Measuring the square hub also corrected the round one. Walks now follow computed shortest routes, and three earlier conclusions came from longer routes than a player would take: "8 plots need a fourth sell stand" (7.03 s, not 8.37 s), "radius 80 misses the 20-second target" (18.62 s, not 20.53 s) and "radius 64 misses it with one-sided stalls" (17.00 s, not 20.07 s). They are corrected in sections 1, 3, 10 and 12 and in `CP1_TESTS.md`.

### Council on v4 (three blind seats, 2026-11-29)

Standard tier: Art Director, Player Advocate and Skeptic, each given the brief, the picture, the documents, the raw data and 16 captures, and asked to compare the two pits and to judge the package. Record: `research/council_cp1_v4_reviews_v001.json`.

| Seat | Player experience | Brief and picture | Evidence | Art direction | Buildable on mobile | Verdict | Pit |
|---|---|---|---|---|---|---|---|
| Art Director | 7 | 7 | 8 | 6 | 8 | ready with fixes | square |
| Player Advocate | 7 | 7 | 8 | 6 | 8 | ready with fixes | square |
| Skeptic | 6 | 7 | 7 | 5 | 8 | ready with fixes | cannot say from this evidence |

Medians 7, 7, 8, 6, 8 (the second council's were 5, 5, 7, 5, 6). My own verdict, written before reading them, was "ready with fixes, square". What they found and what was done:

| Point | What was done |
|---|---|
| The map comparison was unequal: the round hub had bunting, the square none (Player Advocate and Skeptic) | The round hub measured again with its bunting off. The worst-rim numbers do not change (3 of 11 with 6 plots: its two plots beside the tower); `CP1_TESTS.md` now shows both rows and says which differences belong to the layout |
| The owner cannot see where the picture and the build differ (all three) | Side-by-side picture; a tighter top built and shown beside it; the cause named (expansion steps and park edge); now a question to Max |
| The digger's view of a square biome was a grey box (all three) | One square band in Blossom Valley's colours with the tile, wall landmarks, corner columns and first-sight stand-ins, captured from a bottom corner at desktop and phone size |
| Square never tested with two players (all three) | The two-player mock repeated on a square stack: same result. First sight repeated too. The partly dug test and low quality are still not repeated, and are listed |
| Advantages in the headline table, costs in prose (Skeptic) | Decision 1 now carries one table of what each pit costs, with the stairway and corner rows in it |
| Part counts compared shells as if they were worlds (Skeptic) | Stated; a per-biome estimate for both shapes added (section 8), labelled Guess |
| Rim capture cluttered by a mast; phone-size names small from a gate (Art Director, Player Advocate) | Not changed: the mast marks the plot's colour, and the map's height is a default Max can raise (`towerSignHeight`). Round and square are shown from one camera in `WCP1_compare_round_square_thumbnail.jpg` |
| No real phone, one player, one run per walk, sides 96 and 120 computed only | Unchanged, listed in section 12 |

### Claim check on v4 (three verifiers), and what v5 changed

Three independent verifiers read v4 against the raw files, the generators and the route script: one for consistency (240 claims checked, 20 findings), one for numbers (450 checked, 24 findings), one for code (64 checked, 19 findings). Record: `research/claim_check_cp1_v4_v001.json`. Every finding was applied or answered, except for the leftovers the re-check of v5 found (next subsection); the ones that changed a number or a conclusion:

| Finding | What was done |
|---|---|
| The cell count took cells that only touch the round wall as cut: 132 of 880 | Counted by clipped area: 108 of 856 (13%). Corrected in every table |
| The route script chose the pit side of a stall when it was up to 1.5 studs longer; the round hub's nearest sell stand with 6 plots was computed as 6.18 s and walked by the longer side (6.02 s) | Fixed: 6.08 s computed. Walked again by the path side: 5.90 s. Every other walked route was already the shortest |
| The script's stall table was wrong at radius 48 (the generator empties the tower's sector there), so that route ran into a stall and its 13.43 s was for stalls that do not exist | The script now places stalls by the generator's rules. Radius 48 walked: 13.53 s, 7.13 s, and 14.82 s from the path side only. Radius 80's nearest sell stand walked too: 6.63 s |
| The view test weighted the rings differently in the two shapes, so "the square shows more at the top and in the middle" was an artefact | `View.luau` v3 also weights by wall area; both bands measured again. On one scale: the same at the top and middle, the square 5 points less from the middle of the bottom. Decision 1's table corrected (v6: the 5 points came from coarse sample rows; on a fine grid it is 2, see the re-check below) |
| `HubTests.overlaps` could not see decor (spatial queries skip parts with `CanQuery` off) | The hub answers queries for the test and each candidate is confirmed by an exact box test; a planted overlap was found; all seven hubs: none |
| A stairway lies under a leg of the Dig Tower on every round hub, and no check looked | `HubTests.towerFooting` and `Layout.faults` added; reported as a failed check (3 of 20 foot points at radius 64). Not fixed: the fix goes with decision 1 |
| At radius 48 four stalls stand in plot paths, and no check compared the two | `HubTests.stallsInPaths` and `Layout.faults` added; reported (8 parts in four paths) |
| The band's prop count hung on float rounding; `Config.Square.side` was read by nothing; a square config was not checked | The rule rewritten (same 28 props per band as built); `Config.square()` reads the side; `Layout` refuses a square with the wrong side count, plot paths past the corners (side 96) or stalls inside the tower's clearance |
| Text slips: "every size" for walks of two sizes, "radius 80 on hand-planned routes only", a default that still said "from the rim", council points credited to the wrong seats, "decision 2" for decision 3, "three most alike", "416 wide" without the park edge, sections 5 and 8 silent on the square pit, no captures named per decision, no passed / did not pass list | All corrected in this version |

Found while applying them (mine): the view tables of v1 to v4 cut percentages to whole numbers instead of rounding (a `%d` format on a fraction), stated in `CP1_TESTS.md`. And with 8 plots the camera at the spawns of plots 1 and 8 reads 4 rows in v4 where v3 read 5: the verifier's explanation (row 6 at 60.0° off-axis, the eye 0.15 studs lower) was measured and holds.

### Re-check of v5 (three verifiers), and what v6 changed

Three fresh verifiers read v5 against the raw files and the code: numbers (520 claims checked, 10 findings), code (310 checked, 8 findings) and coverage of the 63 findings above (330 checked, 12 findings). Record: `research/claim_check_cp1_v5_v001.json`. Of the 63, they found 49 fixed as proposed, 11 fixed another way, 2 answered by reporting and 1 half applied; that one and the leftovers are now done. Raw outputs of the v6 runs: `research/square_pit_measurements_v003.txt`.

| Finding | What was done |
|---|---|
| v5's "the square shows 5 points less at the bottom" came from the sample grid: rows 8 studs apart, and one backdrop row a little above a shadow line in one band and a little below it in the other | `View.luau` v4 takes the grid as an argument. Both bands, the first-sight bands and the three band heights measured again with rows 0.5 studs apart and columns 1 stud. Round against square: within about 2 points everywhere in a level view, and up to 4 less for the square at the bottom with the camera tilted up. Decisions 1 and 2 now quote those numbers |
| `HubTests.mastsNearStairs` could not see a stairway (its box stopped at the rim; the steps lie below it), and the first claim check had passed it | The box reaches down and an exact test decides; a planted mast over a stairway was found; all seven hubs: none, the nearest step 0.67 to 31.4 studs from a mast in plan |
| `View.from` still cut decimals; the overlap check told pairs apart by name | One decimal; pairs are told apart by part |
| Leftovers of the first claim check: the owner's note still said 6.02 s and "416 wide" without the park edge; decision 1's tile row; two block estimates without a label | Corrected |
| "Since v1" for the stairway under the tower leg had no measurement | Measured: the four v1 hubs in the test place show it (3, 3, 5 and 1 of 20 foot points) |
| Decision 1 left out two things that count against the square: the first-sight bands and the 8-plot view from the spawns beside the tower | The first-sight bands measured on the fine grid (the same within about 1 point); the 8-plot spawn row added to the table (round 4 / 4, square 2 / 7) |
| Radius 48's stalls in plot paths: no reason given for leaving them, no note in the config | Reason given; `WorldConfig` now says beside `PIT_RADIUS` that 48 does not build a clean hub |
| Labels and wording (1.72 studs marked Measured; "1.4 studs apart"; "two lowest steps" for every radius; the cause of the quicker walks; "built and tiled" for rings the built band does not have; old view shares cut, not rounded) | Corrected here and in `CP1_TESTS.md` |

Also in v6: the three captures that had timed out were taken (`WCP1_square112_overview.jpg`, `WCP1_square128_gate.jpg`, `WCP1_square128_rim.jpg`).

**Final check of v6** (two fresh verifiers: numbers and coverage, 440 claims; code, 1,260; record `research/claim_check_cp1_v6_v001.json`). No wrong number, all 30 findings of the re-check dealt with, and 14 points of wording, applied in this text: "the same within about 2 points" is true of a level camera only (decision 1 now gives the tilted-camera numbers too); the old sample-counted view shares are another count, not a rougher reading; the default grid's tolerance is about 4 points for a whole band; and the mast check counted mast-and-step pairs (it now counts masts, run again). The checking stops here: three rounds found 63, then 30, then 14 things, the last without a wrong number.

### Decision 1 and the stairways (v7)

Max chose the round pit, radius 64, on 2026-11-30. What was done the same day:

| What | Result |
|---|---|
| `WorldConfig`: `PIT_SHAPE` and `PIT_RADIUS` marked decided; `Surface.stairSides`, by plot count, replaces the even spread | 6 plots: stairways on sides 3, 7 and 11 and their mirror images 21, 17 and 13 (45°, 105°, 165°, 315°, 255°, 195°). 8 plots: sides 3, 6 and 9 and 21, 18 and 15 (45°, 90°, 135°, 315°, 270°, 225°) |
| `Layout.luau` v6 and `SurfaceBlockout.luau` v6: a mirrored stairway goes down the other way | Every stairway starts at its end nearer the tower; with 6 plots that end is beside a plot path |
| What the change moved (fresh builds against the hubs that stand, part by part) | The same part counts (1,138 and 1,232). 6 plots: 78 rows differ (three stairways of 8 steps, and the rim and lip pieces of six sides). 8 plots: 120 rows (five stairways, and the pieces of eight sides). Square hub: 0 differences |
| New test hubs through every check (`R64_6plots_v6`, `R64_8plots_v7`) | Tower foot points without ground 0 of 20 (were 3); layout faults 0 (were 1); no mast within 0.5 studs of a stairway (nearest step 2.0 studs with 6 plots, 11.3 with 8); no plot path over a stairway; dig volume, unanchored, overlaps, plots identical, budget: all as before |
| The biome map from every plot, spawn and rim | The same rows as on the v4 hubs, plot for plot |
| Walks in play mode | 6 plots: down the east stairway 5.08 s and back up 5.13 s; down the mirrored west stairway 5.08 s and back up 5.12 s; farthest stall 15.90 s (15.90 s before). 8 plots: down a stairway 5.68 s and back up 5.73 s; farthest stall 16.20 s (16.20 s before) |
| Captures | `WCP1_round64_v6_plan.jpg`, `WCP1_round64_v6_rim.jpg`, `WCP1_round64_v7_8plots_plan.jpg` |

**The check of this change** (two fresh verifiers, 315 claims, 19 findings; record `research/claim_check_cp1_v7_v001.json`) confirmed the geometry and every number, and found one real gap. With 8 plots the plot paths run to the corners of the 24-sided rim, and with the stairway sides of my first v7 build four of them ended on a stairway: half the path's width over its steps, and a strip of the path's stripe in the air. It was not new (the hubs up to v5 had it for four other plots), but no check compared plot paths with stairways, so it had never shown. Done: the 8-plot hub has its own stairway sides, none of which touches a path's corner; `Layout.faults` and a new `HubTests.pathsOnStairs` look for it (4 on the v4-layout 8-plot hub and on my first v7 build, 0 on the hub that stands now and on every 6-plot and square hub); the 8-plot hub was built and walked again. The rest was wording, corrected in this text: the stairway distance of 17 studs holds for 6 plots; a taller map does not help the two plots beside the tower; the outside-look numbers were the square hub's; the dig mechanic's list (section 9) lacked the rule for cut cells.

Raw outputs: `research/round_hub_v6_stairs_v001.txt`; the stairway routes: `research/round_hub_v6_stair_routes_v001.json`. Not done: radius 48 still puts four stalls into plot paths; the old round hubs were not rebuilt (they are the record of the earlier measurements), and my first v7 build with 8 plots (`R64_8plots_v6`) stands beside the one that replaced it.

### Decisions 2 to 5 (v8)

Asked on 2026-11-30, after decision 1, as four questions with two answers each; Max chose the first answer of each, which was my recommendation every time.

| Decision | Max's answer | Recorded in |
|---|---|---|
| 2. Biome height | 128 studs | `WorldConfig.BIOME_HEIGHT = 128` (was 192, the brief's start) |
| 3. Dig floor | An own floor for each player | `WorldConfig.OtherFloor` (the comment; the glass values stay to be tuned); section 9, for the scripting session |
| 4. Biome set | The panel's three swaps | `BIOME_BIBLE.md`, first note and section 4: Sudsy Springs, Upside Outback and Cheddar Moon take the places of Giant's Garden, Jelly Sea and Nebula Nest. Their full entries are not written yet |
| 5. Lead landmarks | About 100 studs | `WorldConfig.Biome` (the comment); the bible's rule of one lead landmark per biome |

Not done, and why: the three new biomes' entries, palettes, render checks and name checks belong to the work before biomes 5, 7 and 9 (Phase 3), and names and themes still wait for reference frames 3 to 5. The picture of 2026-11-29 shows the earlier ten, so it no longer matches the launch set at three places. Phase 2 (the vertical slice: the surface hub, biomes 1 and 2, the shared vertical elements, the ambience preview) has not started: it waits for Max's go-ahead.
