# Dig for Animals: world design (CP1, v2)

Date: 2026-11-27. Follows `art/WORLD_BRIEF.md`, Phase 1. Status: **a proposal waiting for Max at CP1**. Nothing here is built for real; only greybox tests exist (`Workspace.World._Test` in `art/world/studio/DigForAnimals_World.rbxl`).

v2 applies the CP1 council review (three blind seats; section 14 lists every point and what was done). v1 is in `versions/WORLD_DESIGN_v001.md`.

The measurements behind every recommendation are in `CP1_TESTS.md`. The biomes are in `BIOME_BIBLE.md`. Labels: **Measured** (run in Studio today), **Computed** (arithmetic from the config), **Vault** (a LihFolk note, with its own label), **Docs** (Roblox documentation read today), **Guess** (my judgment, not tested).

---

## 1. Recommendations at a glance

| Decision | Brief's start | I recommend | Main reason |
|---|---|---|---|
| `PIT_RADIUS` | 64 | **64** | Four checker squares fit each of the 24 wall sides exactly, so the pattern closes round the ring. With stalls that serve both sides every timed route meets the targets (farthest stall 17.3 s both ways round; 16.7 to 17.7 s with 8 plots). 48 walks faster but needs shifted tiles; 80 misses the 20 s target even with the fix (Measured). |
| `BIOME_HEIGHT` | 192 | **128** | At the bottom of a band a level camera holds 57% of a 128 biome (44% near the wall), against 31% at 192 and 24% at 256; at the top 14% against 9% and 7%; in the middle they are equal (Measured, landmarks scaled to the band). A preference, not a proof. |
| `GALLERY_DEPTH` | 96 | **96** | Cliffs sit on the rings 64, 96, 128 and 160, where the tile fits (measured at 64 and 160). |
| Dig floor | not stated | **Each player stands on a floor that spans the whole pit, at their own depth** | With a 40- or 12-stud hole a player sees 0% of the biome; with the whole floor open, 43% (Measured, partly dug test). Section 9. |
| Stations | 12 stalls facing the ring path | **12 stalls that serve on both sides, grouped by colour, roof and icon** | Farthest stall 20.07 s from the path side only, 17.33 s with a pit-side counter (Measured). The council found 12 identical boxes unreadable. |
| Plots | 6, must work with 8 | **6**, layout checked with 8 | 8 fit; the gap between a stall and a plot path is 4.5 studs (Measured). |
| Surface pattern | "likely a texture overlay" | **Texture overlay now; a custom material only after one upload shows our tile on a wall, a cap and a triangle** | The overlay is the only option seen with our tile; it works on walls, caps and the triangle pieces (Measured). The custom material may be cheaper (no extra layer), but that is untested with our tile and on a phone. |
| Tile strength | one tile | **Soft tile on bright walls, strong tile on mid and dark walls** | The council found the checker too faint on dark colours; the strong tile reads down to a wall luminance of 0.040 (Measured). |
| Biome cross-sections | 2–3 terraces stepping back | **One main wall per biome, at a different ring in neighbours; low small detail; first sight high** | The dig floor hides everything below eye level (Measured). |
| Landmarks | 4 heroes, 30–80 studs | **1 lead landmark of about 100 studs reaching the ceiling, plus 3 of 40–64** | Worldbuilding skill: the hero is at least 1.5 times anything else. Goes beyond the brief's 80 studs; your call. |
| First sight | not stated | **Every biome hangs things within 20 studs of its ceiling and has a lead landmark that reaches it** | 88% of hanging stand-ins were seen on entering a band; slabs 30+ studs below the ceiling were not seen (Measured). |
| Biome order and names | In the brief | `BIOME_BIBLE.md` v2 | Bright and dark alternate at every border; no three warm or cool in a row; all nine colour rules pass. |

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
             colours; plot colours on gates, flags and path stripes only
Hero         the Dig Tower: a winch tower on the north rim, 96 studs tall (stalls are about 20, the boundary
             cliff 20), carrying a four-sided biome map; in view from every plot (Measured)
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

- **Plots** at 30°, 90°, 150°, 210°, 270° and 330°; north stays free for the Dig Tower. With 8 plots, 22.5° steps.
- **Stalls** at 15°, 45°, 75° and so on, two between each pair of plot paths and two flanking the tower. Placeholder assignment, clockwise from the tower: Animal Index, Sell, Shovels and Gear, Codes, Upgrade Workshop, Sell, Top Diggers, Pet Shop, Event Stage, Sell, Coming Soon, Rebirth Shrine. Every plot has a sell stand within 45° (5.9 s at worst, Measured). The scripting session decides the final set; the list lives in `WorldConfig.Stations`.
- **Stairways:** six, cut into the rim, 8 steps down to the dig floor's start; outside the dig cylinder (Measured: 0 parts inside).

### Identity rules (after the council)

| Element | Rule | Why |
|---|---|---|
| Stall groups | sell (yellow, striped awning), shops (blue, gable roof), upgrades (purple, stepped roof), info (green, board), event (orange, tent) | Players tell stalls apart by colour and roof shape before they can read a sign |
| Signs | three or four words, both faces, above the roof | A sign that sat in the roof ridge lost its second line (Measured) |
| Floating icons | one short word on a coloured disc, 40 pixels, visible only within 110 studs | At 260 studs all 12 showed at once; at 64 pixels they filled a sixth of a small phone screen (Measured) |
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
| Any plot to the nearest sell stand, 8 s or less | 5.90 s for the worst plot |
| Any plot to the farthest station, 20 s or less | 17.33 s clockwise and 17.35 s the other way (hub v2); 8 plots: 17.67 s and 16.73 s |

### How the hub is built (for Phase 2)

- **Ground:** large axis-aligned slabs whose sizes are multiples of 8 studs, so the checker runs clean across the park. A 24-sided ring cannot carry a clean checker on its top, because every piece starts its pattern at its own corner (Measured).
- **Rim walkway:** the only 24-sided piece on the surface, raised one stud, plank and stone look with a hazard-striped lip; its inner wall shows the first biome's colour.
- **Stalls:** five group templates (`WorldConfig.StationGroups`), each cloned into its slots, with counters and prompt markers on both sides.
- **Plots:** one template model cloned to every position (paddock 64 x 48, fence, gate arch, claim pad, owner sign, our own display podium, 12 animal spots, two expansion footprints). A 16-stud "huge animal" cube and an R15 dummy fit with room to walk round.
- **Dig Tower:** four legs straddling the rim walkway at north; the biome map box hangs between them from 30 to 90 studs up.
- **Boundary:** a low checkered cliff at 260 studs with trees and hills behind, and an invisible wall in its own collision group (Vault "Kill Planes, Map Boundaries and Out-of-Bounds Recovery").

---

## 4. Side view

Heights are studs below the surface with `BIOME_HEIGHT` 128. With 192, multiply the biome numbers by 1.5.

```
   +96  Dig Tower top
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
- Cliffs stand only on the rings **64, 96, 128 and 160**. There a wall side holds 4, 6, 8 and 10 checker squares, always even, so the checker closes round all 24 sides by itself (Measured at 64 and 160).
- The top 8 studs are the transition band: its pit edge is the trim ring with nameplates at N, E, S and W; its underside is the ceiling.
- North side: the elevator notch and the landing ledge. One folder, one generator, one seed per biome.

### 5.2 Rules from the visibility tests

1. **A digging player sees only what is above them** (Measured).
2. **First sight is the ceiling.** On entering a band the player sees the biome above, the trim band, the top of this biome's backdrop, things hanging within about 20 studs of its ceiling (88% seen) and its lead landmark's top. Floating things 30+ studs below the ceiling are not seen then (0%). Every biome gets a ceiling treatment, hanging elements and a lead landmark that reaches up. The trim band is the gate: it carries the new biome's nameplates at N, E, S and W, and the scripting session can fire the biome banner when a player's depth crosses it (council: a clear gate on entry).
3. **One main wall per biome, at a different ring in neighbours** (128, 160, 96, 128, 160, 96, open, floating, 128, floating), so neighbouring cross-sections never match.
4. **Small detail goes low.** The lower terrace and the pit-edge cliff are seen last but from a few studs away: that is where 8-stud detail and the animal spots go.
5. **Terrace tops are almost never seen** by a digger. Plain cap colour, not the full pattern, unless a landing ledge looks down on them.
6. **Flow features start at the ceiling or the balcony** and fall to the lower terrace, so they are in view the whole way down.
7. **At the pit edge, detail goes in, never out.** Anything that sticks out is inside the dig cylinder.

### 5.3 Joints of the 24-sided ring (Measured)

Cliff faces: one box per side, meeting exactly at the corners, overlapping only behind. Floors, caps, lips and trims: one box and two flat triangles per side, sharing edges exactly. The tile is 4.213 studs wide on ring walls; close-ups at rings 64 and 160 show no slivers, gaps or flicker.

---

## 6. Style and the surface pattern

Our tile (`art/world/textures/`, drawn by `make_tile.py`): 2 x 2 checker squares, each with an inset rounded-square outline, a lighter panel and a thin light line under its top edge. Two strengths: soft (darker squares 11.5%) and strong (26%, heavier lines). It is our own drawing and a first draft.

| | Texture overlay | Custom material | One part per square |
|---|---|---|---|
| Seen with our tile | Yes, on walls, caps and triangles | No (it does not draw the preview) | Checker only, no outline |
| Instances for one biome shell | +480 | +0 | about +9,000 (Computed) |
| Draw calls in Studio | 39 → 43 | 39 → 41 | not measured |
| Extra see-through layer on every wall | Yes | No | No |
| Can shift or stretch the tile per face | Yes | No | – |

**Recommendation:** build with the **overlay** now: it is the only option seen with our tile, and +480 instances is small against a 6,000 budget. Test the custom material once our tile is uploaded, on a wall, a cap and a triangle, and switch if it looks the same on a phone. Two of three council seats said the same.

**Floating biomes keep the look.** Star Side's asteroids and Void Isles' islands are blocks too: every rock face carries the strong tile, so the checker look runs through all ten biomes (council: half the world must not lose it).

**The checker is modelled.** Each wall has one colour; the tile makes the second shade. `palette_check.py` computes it and requires a step of at least 0.06 in Oklab lightness; every palette passes (`BIOME_BIBLE.md`, section 3).

**Neon shifts colour (Measured).** On Neon parts pale colours render white and orange renders yellow. Glow colours are now saturated; Glow Circuit's amber windows need a deeper orange than the accent's hex on Neon parts.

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

Estimate for one biome (Guess, from greybox counts): about 2,900 instances; ten biomes and the hub about 33,000. The greybox hub v2 is 1,269 instances.

Streaming (Phase 2): the properties cannot be set from a script (Docs), so you will set them in Studio. The far backdrop is 224 studs from a player at the near wall and 258 to its top corner at height 128 (Computed); the default minimum radius is 64 (Docs). Either the minimum radius rises to about 320 or the shell is made persistent; which is cheaper is a Phase 2 test. Whether streaming distance counts height is not in the vault; I will measure it.

Not measurable here: frame time and memory on a real phone.

---

## 9. What the dig mechanic has to do for this world to work

These go into `WORLD_HANDOFF.md`. They are the scripting session's decisions, but the world depends on them.

1. **Each player needs a floor that spans the whole pit, at their own depth.** Measured: a 40- or 12-stud hole shows 0% of the biome; the full floor 43%. Three ways to get there:

   | Option | What it means | Verdict |
   |---|---|---|
   | One shared floor for the server | Everyone stands at the same depth; it sinks as people dig | Breaks per-player progress: a new player would join deep and skip biomes. Not recommended. |
   | **Each player's own floor** | The depth is one server number per player (server-authoritative, as your rules require). The player's client draws a full-width floor and the current layer's blocks at that depth. Other players appear at their own depths | **Recommended.** Cheapest to replicate (one number per player), and the walls are always open |
   | Real shared blocks | Every block anyone digs stays dug | 25,736 blocks per biome and 257,359 in the world (Computed); the floor becomes holes, which hide the walls. Not recommended. |

   With each player's own floor, other players at other depths would seem to stand on air. One answer: show them on a faint ring of floor, and hide players more than one biome away. That is the scripting session's choice.
2. **The world's height no longer sets the dig time.** The council's Skeptic showed that clearing the real floor would take hours. With each player's own floor, the server decides how much depth each dig gives; that is an economy number, and it can be set for any band height. Placeholder targets for you to tune (Guess, in line with the vault's simulator notes, which say players stall at zone 3 to 5 when prices outrun income): biome 2 within 3 minutes, biome 3 by about 15 minutes, biome 5 around the first rebirth, biome 10 after several rebirths. In today's game code, depth already comes only from Dig Power earned by training; Dig Power could open biomes the same way it opens layers now.
3. **Players only see upward.** A default camera pitched a little up while in the pit would put more of each biome on a phone screen. Not tested.
4. **Fast travel is needed.** Free fall to the bottom takes 3.6 s and ends at over 700 studs a second (Computed). A lift players stand on should stay under about 30 studs a second (Vault "Standing on Moving Vehicles and Platforms", rule of thumb), 43 s for the full depth. So the elevator should be a seated ride or a teleport with a short animation; the rail and cage are scenery. Teleports need `RequestStreamAroundAsync` first (Vault "Instance Streaming", Docs label).
5. **Luck should rise with depth**, with a banner naming each biome as a player enters it.

---

## 10. Where I push back on the brief

1. **Biome height 192 is too tall for a phone** at the bottom and the top of a band (section 1). I recommend 128.
2. **The farthest-station target fails at radius 64 and above** with stalls that face only the ring path. Stalls that serve both sides fix it at 64; nothing I tested fixes it at 80.
3. **The suggested biome order has weak borders** (three pastel biomes in a row, two dark pairs). `BIOME_BIBLE.md` v2 proposes an order where brightness alternates at every border.
4. **"The cliff faces are the main canvas"** is only half true. Cliffs below the player are never seen; the canvas that counts is the main wall above the player, the ceiling and what hangs from it.
5. **Hero landmarks of 30 to 80 studs** leave no single hero. One lead landmark of about 100 studs per biome, reaching the ceiling.
6. **A texture overlay is the right start**, but the custom material should be tested once the tile is uploaded.
7. **Ten biomes at once is a lot of art.** At about 2,900 instances each it fits the budget, but each needs a lead landmark, three landmarks, a kit and an ambience. Two biomes per checkpoint, as the brief plans.
8. **This brief cancels the map the game code is built on** (per-player shafts, dens, burrows, seven layers). That scripting change is not part of this brief and is not planned yet.

---

## 11. Decisions for Max at CP1

1. **Pit radius:** 48, 64 or 80. I recommend 64.
2. **Biome height:** 128, 192 or 256. I recommend 128.
3. **Stalls that serve on both sides, in five colour groups:** yes or no. I recommend yes.
4. **The dig floor:** each player's own full-width floor (recommended), a shared floor, or real shared blocks. This is mostly the scripting session's, but the world only works with a full-width floor.
5. **Lead landmarks of about 100 studs** (beyond the brief's 80): yes or no.
6. **The ten biomes, their names and their order:** see `BIOME_BIBLE.md` v2. Because reference frames 3 to 5 never arrived, please approve **themes and names only after I have compared them with the frames**. The order logic and the colour rules can be approved now.
7. **The surface pattern and the upload.** Please upload `art/world/textures/tile_overlay_v001.png` and `tile_overlay_strong_v001.png` (512 x 512, about 20 KB each) as images to the account or group that will own the game, and give me the asset ids; or tell me to upload them through Studio myself. For the custom-material test, `tile_grey_v001.png` and `tile_grey_strong_v001.png` as well.
8. **The tile's look:** keep this draft or change it (line weight, corner radius, square size 4 studs).
9. **Where the generators live:** a copy is in `ServerStorage.WorldGen` in the test place, so they can be re-run there. They are edit-time tools, not gameplay scripts.

---

## 12. Not done, not tested

- Reference frames 3 to 5 were not in `art/refs/world/` at any point. No biome or name has been compared with the reference game.
- No real phone, no real art, no sound, no more than one player.
- Streaming, the ambience preview and the world rubric score belong to Phase 2. The rubric scores a built world; a greybox has nothing to score yet.
- The custom material was tested with a stand-in image, not our tile.
- A biome height of 160 was not tested.

## 13. Vault notes used

"Lobby and Hub Design", "Level Design for Roblox", "Zone and Biome Art Direction", "Colour Scripts and Value Structure for Untextured Art", "Colour-Blind Safe Design", "Environment Art Styles", "World Composition and Set Dressing - Designed, Not Scattered", "Materials MaterialVariants and SurfaceAppearance", "MaterialService and Custom Materials", "Tiling Trim Sheets and Decal Tricks", "Textures Decals and Texture Memory", "Art Budgets - Triangles Draw Calls Memory", "Mesh Optimization for Mobile", "Rendering Performance", "Instance Streaming", "Level of Detail and Model Streaming", "Lighting Technologies and Settings", "Stylized Lighting Recipes", "Atmosphere Sky Clouds and Post-Processing", "Zone Detection - Area Enter and Exit", "Kill Planes, Map Boundaries and Out-of-Bounds Recovery", "Standing on Moving Vehicles and Platforms", "Engine Limits, Quotas and Defaults - Cheat Sheet", "Genre Playbook - Simulators", and the worldbuilding skill's `world-brief-template.md` and `budgets.md`. Fact sheet: `art/world/research/vault_facts_v001.md`.

---

## 14. The council review and what changed

Standard tier, three blind seats (Art Director, Player Advocate, Skeptic), 2026-11-27. Scores out of 10, median: player experience 5, the brief 5, evidence 6, art direction 6, buildable on mobile 6. Verdicts: ready with fixes, ready with fixes, not ready. Before reading the proposal all three chose radius 64, height 128 and stalls on both sides.

| Council point | What was done | Evidence |
|---|---|---|
| Reference frames missing; stop rule | Still missing. Biome and name approval is now gated on the frame check (section 11, decision 6). I should have stopped again when I found them missing after you said they were added. | `art/refs/world/` |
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
