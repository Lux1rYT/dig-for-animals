# Dig for Animals: world design (CP1 draft)

Date: 2026-11-27. Follows `art/WORLD_BRIEF.md`, Phase 1. Status: **a proposal waiting for Max at CP1**. Nothing here is built for real yet; only greybox tests exist (`Workspace.World._Test` in `art/world/studio/DigForAnimals_World.rbxl`).

The measurements behind every recommendation are in `CP1_TESTS.md`. The biomes are in `BIOME_BIBLE.md`. Labels: **Measured** (run in Studio today), **Computed** (arithmetic from the config), **Vault** (a LihFolk note, with its own label), **Docs** (Roblox documentation read today), **Guess** (my judgment, not tested).

---

## 1. Recommendations at a glance

| Decision | Brief's start | I recommend | Main reason |
|---|---|---|---|
| `PIT_RADIUS` | 64 | **64** | Four checker squares fit each of the 24 wall sides exactly, so the pattern closes round the ring with no tricks. 48 walks faster but needs shifted tiles; 80 misses the 20 s station target even with the fix below (Measured). |
| `BIOME_HEIGHT` | 192 | **128** | At the bottom of a 128 band 57% of the biome is inside a level camera frame; at 192 it is 31%, at 256 it is 24% (Measured). It also cuts the dig volume by a third. |
| `GALLERY_DEPTH` | 96 | **96** | Cliffs then sit 64, 96, 128 and 160 studs from the centre, which are exactly the rings where the tile fits. |
| Stations | 12 stalls facing the ring path | **12 stalls that serve on both sides** | With a prompt on the pit side too, the farthest station drops from 20.07 s to 17.33 s at radius 64 (Measured). |
| Plots | 6, must work with 8 | **6**, layout checked with 8 | 8 fit with 4.5 studs between stalls and paths (Measured). |
| Surface pattern | "likely a texture overlay" | **One custom material** (our tile, tinted by each part's colour); the overlay stays as the fallback | Same low cost in Studio, no extra instances and no see-through layer over every wall. It needs one image uploaded before I can show our tile on it. |
| Terrace profile | 2–3 terraces stepping back | **Low terraces near the pit, one tall back wall, one high balcony for the landmarks** | The dig floor hides everything below eye level, so a biome's first impression has to sit high (Measured). |
| Biome order and names | In the brief | See `BIOME_BIBLE.md` | The suggested order puts three pastel-pink biomes in a row and two dark pairs next to each other. |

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
Accents      hazard yellow 255,204,51 (rim lip, prompt pads) and Dig Tower red 220,60,50; plot colours on gates and flags only
Hero         the Dig Tower: a winch tower on the north rim, 96 studs tall (stalls are 19, the boundary cliff 20),
             carrying the biome map sign; readable from every plot gate (Measured)
Districts    the pit (centre) | rim walkway | station ring (12 slots) | ring path | plots (6) | boundary park
Paths        ring path 24 wide; plot paths 12 wide, straight from gate to rim; rim walkway 16 wide.
             Paths are sand on green; the pit edge is marked by the raised hazard lip.
Not this     no biome props on the surface; no Terrain; no smooth organic meshes; no Toolbox assets;
             nothing over the pit except diving boards and bunting; never a dark hub
Story        a "coming soon" stall still half built; wheelbarrows of dirt blocks by the stairways;
             painted paw prints from every plot gate to the rim
Budget       hub at most 6,000 instances, 10 lights, 2 with shadows; each biome at most 6,000 instances and 8 to 12 lights
             (Vault "Art Budgets": hub 2k-10k, dressed zone 3k-10k, rule of thumb)
Assets       everything built from Parts by the generators in art/world/gen; one tile image of our own to upload;
             every kit piece carries a Kit attribute so a later pass can merge it into one mesh
```

---

## 3. The surface hub: plan with distances

Top view, north up (the greybox, `screens/cp1/WCP1_plan_R64_6plots_top_v001.jpg`). Distances are from the pit centre, at the recommended radius 64.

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

- **Plots** sit at 30°, 90°, 150°, 210°, 270° and 330° from north, so north is free for the Dig Tower. With 8 plots they sit at 22.5° steps and north is still free.
- **Plot paths** run straight from each gate to the rim. No stall stands on one (Measured: 0 overlaps; smallest clearance 4.5 studs with 8 plots).
- **Stalls** stand at 15°, 45°, 75° and so on: two between each pair of plot paths, and two flanking the Dig Tower. Three sell stands at stalls 1, 5 and 9 put one within 45° of every plot.
- **Stairways**: six, each cut into one side of the rim between the lip and the walkway, 8 steps down to the dig floor's start level. They stay outside the dig cylinder (Measured: 0 parts inside).

### Walk times at radius 64 (Measured)

| Target | Result |
|---|---|
| Plot gate to rim, 5 s or less | 4.18 s |
| Any plot to the nearest sell stand, 8 s or less | 5.90 s for the worst plot |
| Any plot to the farthest station, 20 s or less | 20.07 s with stalls that face only the ring path; **17.33 s when stalls also serve from the pit side** |

### How the hub is built (for Phase 2)

- **Ground:** large axis-aligned slabs whose sizes are multiples of 8 studs, so the checker runs clean across the whole park. A 24-sided ring cannot carry a clean checker on its top, because every piece starts its pattern at its own corner (Measured).
- **Rim walkway:** the only 24-sided piece on the surface. It is raised one stud (a step up to the pit), has its own plain plank-and-stone look with a hazard-striped lip, and covers the edge where the square ground meets the round pit.
- **Stalls:** one template, cloned 12 times, with a counter and a prompt marker on both sides and a two-sided roof sign. The scripting session can still switch one side off.
- **Plots:** one template model cloned to every position: paddock 64 x 48, chunky fence, gate on the pit side, claim pad, owner sign, our own display podium, 12 animal spots on a 4 x 3 grid, two expansion footprints behind. A 16-stud "huge animal" cube and an R15 dummy both fit with room to walk round them (Measured in the greybox).
- **Dig Tower:** four legs straddling the rim walkway at north, so players walk through it. The biome map sign faces the pit. From the rim right next to it the top is out of frame, so the sign's lower edge starts at 30 studs.
- **Boundary:** a low checkered cliff with a grass cap at 260 studs, trees and backdrop hills behind it, and an invisible wall in its own collision group (Vault "Kill Planes, Map Boundaries and Out-of-Bounds Recovery").

---

## 4. Side view

Heights are studs below the surface, with `BIOME_HEIGHT` 128 (recommended). With 192, multiply the biome numbers by 1.5.

```
   +96  Dig Tower top
     0  ══ surface ═══════╗            ╔═══════ surface ══   plots, stalls, paths
    -8        rim blocks  ║ dig floor  ║                     the dig floor starts 8 below the rim
   -16  ──────────────────╨─ starts ───╨──────────────────   underside of the surface slab
        ▓▓ trim ring ▓▓▓▓▓│            │▓▓▓▓ biome 1 name     -16 to -24: transition band
        ceiling (underside of the slab)                      │
        │                ┌─── balcony: landmarks ────────┐   │  the back wall is the big canvas
        │   back wall    │                               │   │
        │        ┌───────┘                               │   backdrop at 160 from the centre
        │  ┌─────┘ middle terrace                        │
        ├──┘ lower terrace (small detail, animals)       │
  -144  ═══════════ next slab ═══ biome 2 name ══════════╡   and so on, 128 studs per biome
   ...
 -1296  bottom of biome 10; below it the sealed floor with the locked hatch
```

| | H 128 | H 192 (brief) |
|---|---|---|
| Top of biome k | −16 − (k − 1) × 128 | −16 − (k − 1) × 192 |
| Bottom of the world (10 biomes) | −1,296 | −1,936 |
| `Workspace.FallenPartsDestroyHeight` | −2,500 | −2,500 |

`FallenPartsDestroyHeight` is −500 by default (Measured in the place; Docs). It can be read by scripts but only set from Studio, the command bar or a plugin (Docs), and is clamped to ±50,000 (Vault "Engine Limits" cheat sheet, Docs label). I will set it to −2,500 when the first biome is built.

---

## 5. The biome module

### 5.1 Interface (as in the brief, with the grid made exact)

- A biome fills the ring from 64 to 160 studs from the centre and `BIOME_HEIGHT` studs of height. Nothing reaches inside 64 (the check script counts intruders; it must print 0).
- Cliffs stand only on the rings at **64, 96, 128 and 160** studs. On those rings a wall side holds 4, 6, 8 and 10 checker squares, always an even number, so the checker closes round all 24 sides by itself (Computed, and Measured at 64).
- The top 8 studs are the transition band: a slab right across the gallery. Its pit edge is the trim ring with the nameplates at N, E, S and W; its underside is the ceiling.
- North side: the elevator notch and the landing ledge.
- One folder, one generator, one seed per biome.

### 5.2 What the visibility tests change

Rule: **a digging player sees only what is above them.** The profile and the dressing follow from that.

1. **First sight sits high.** On entering a biome the player sees its ceiling, the top of the backdrop, the tops of landmarks and whatever floats or hangs. So every biome gets a designed ceiling, floating elements near the top, and landmarks tall enough to reach the top third.
2. **A high balcony for the landmarks.** The four hero landmarks stand on a balcony at about three quarters of the height, at the back of the gallery. In the test this doubled how much of them is seen in the first view.
3. **One tall back wall is the main canvas.** Between the middle terrace and the balcony, 50 to 60 studs tall, 96 to 128 studs from the centre. It is in view for most of the descent. Wall detail goes here first.
4. **Small detail goes low.** The lower terrace and the pit-edge cliff are seen only in the last part of the descent, but from a few studs away. That is where the 8-stud-distance detail and the animal spots go.
5. **Terrace tops are almost never seen** by a digger. They get the plain cap colour, not the full pattern, unless a landing ledge looks down on them.
6. **Flow features start at the ceiling or the balcony** and fall to the lower terrace, so they are in view the whole way down.
7. **At the pit edge, detail goes in, never out.** The pit-edge cliff stands exactly on the 64-stud ring. Alcoves, windows and carved shapes are cut into it; nothing sticks out, because anything that does is inside the dig cylinder.

Each biome still gets its own profile (heights and depths), and no two neighbours share one. Void Isles and Space keep no cliffs at all.

### 5.3 Joints of the 24-sided ring (Measured)

- Cliff faces: one box per side. The faces meet exactly at the corners. The boxes overlap only behind the faces, where nothing is seen.
- Floors, caps, lips and trims: one box and two flat triangles per side, so neighbours share an edge with no gap and no overlap, and tops cannot flicker.
- The tile is 4.213 studs wide on ring walls, so a whole number of squares fits every side. Close-ups: `WCP1_joint_fitted_v001.jpg` (clean) and `WCP1_joint_unfitted_v001.jpg` (a sliver at every joint with a plain 4-stud tile).

---

## 6. Style and the surface pattern

Our tile (`art/world/textures/tile_grey_v001.png` and `tile_overlay_v001.png`, drawn by `make_tile.py`): 2 x 2 checker squares, each with an inset rounded-square outline, a slightly lighter panel inside it and a thin light line under its top edge. It is our own drawing. It is a first draft; the line weight and corner radius are easy to change.

### The options, tested

| | Texture overlay | Custom material | One part per square |
|---|---|---|---|
| Looks right | Yes (previewed) | Not seen with our tile yet | Checker only, no tile outline |
| Instances for one biome shell | +480 | +0 | about +9,000 (Computed) |
| Draw calls in Studio | 39 → 43 | 39 → 41 | not measured |
| Extra see-through layer on every wall | Yes | No | No |
| Fits the ring | Yes, any ring | Yes, on the 64 / 96 / 128 / 160 rings | Yes |
| Can be previewed without an upload | Yes | **No** | Yes |

### Recommendation

Use **one custom material** for cliffs and ground, and keep the overlay for things that must scroll or shift (lava, water, conveyor-like surfaces).

- Every part keeps its own colour, and the material draws the darker squares and the outlines over it. Checked with a stand-in image: the part's colour does tint a custom material, and it tiles from each part's corner (Measured).
- It is used by name on parts. It is **not** a global material override, so the vault's warning about overrides does not apply (Vault "MaterialService and Custom Materials").
- Two variants share the one image: 8 studs per image for axis-aligned ground, 8.426 for ring walls.
- Later, the same material can carry a glow mask, which would give Neon Grid its glowing edge lines without thousands of neon parts (Docs: `MaterialVariant.EmissiveMaskContent`; not tested).

**What I need for this:** one upload. See section 11, decision 5.

What I could not check: the cost of either option on a real phone. In Studio both are cheap.

---

## 7. Lighting and atmosphere

- **Surface:** the skill's "Bright cartoon" preset is set in the test place (ClockTime 13.5, Brightness 2.5, Ambient 110,110,125, OutdoorAmbient 150,150,160, Atmosphere 0.25 / 0.1 / 0.5, mild contrast, saturation and bloom). `Lighting.LightingStyle` and `PrioritizeLightingQuality` both exist in this Studio (Measured). The vault's full recipe adds `ColorShift_Top` 255,240,215, `EnvironmentDiffuseScale` 0.3 and a bloom threshold of 1.2; I will add those in Phase 2 and judge by eye.
- **Underground:** the greybox bands stay readable under this preset with no sun, because `Ambient` lights sky-occluded spaces (Measured, screenshots; Vault "Lighting Technologies and Settings"). Shells will have `CastShadow` off.
- **Per biome:** a `BiomeAmbience` table and one small `BiomeAmbiencePreview` LocalScript that blends by camera depth across the transition band. Vault rules I will follow: blend each field by position, not by a trigger; exactly one script writes each Lighting property; resolve 5 to 10 times a second ("Stylized Lighting Recipes", "Zone Detection").
- **No-shadow check:** at Studio's quality level 1 the greyboxes still read, without shadows or glow (Measured). A real phone is not tested.

---

## 8. Performance plan

Budgets, with their source:

| Budget | Number | Source |
|---|---|---|
| Hub | 2,000 – 10,000 instances; I plan for at most 6,000 | Vault "Art Budgets", rule of thumb |
| One dressed biome | 3,000 – 10,000 instances; I plan for at most 6,000 | Vault "Art Budgets", rule of thumb |
| Visible triangles on a phone | 300k – 600k | Vault, rule of thumb |
| Local lights in view | 8 – 12, 2 – 3 with shadows | Vault "Light Sources and Shadows", rule of thumb |
| Textures | 512 x 512 or smaller | Vault "Textures Decals and Texture Memory", Docs label |
| Headroom for VFX and UI | 20 – 30% | Skill `budgets.md` |

First estimate for one biome (Guess, from the greybox counts): shell about 400 parts, wall detail about 1,000, props about 600, landmarks about 600, flow and floating elements about 200, markers about 100: roughly **2,900**. Ten biomes and the hub come to about **33,000 instances** in the place.

Streaming (to set and test in Phase 2):
- The streaming properties cannot be set from a script (Docs); you will need to set them in Studio's Properties window. I will give exact values and screenshots of the test.
- The far backdrop is 224 studs from a player at the near wall, and 258 to its top corner at height 128 (Computed). The default minimum radius is 64 (Docs). So the minimum radius has to rise to about 320 for "the far wall is always loaded", or the shell must be marked persistent. Which is cheaper is a Phase 2 test.
- Whether streaming distance counts vertical distance is not stated in the vault. I will measure it.

Not measurable here: frame time and memory on a real phone.

---

## 9. What the dig mechanic has to do for this world to work

These go into `WORLD_HANDOFF.md` later. They are the scripting session's decisions, but the world depends on them.

1. **The pit must be open down to the viewer's own depth.** The walls are the whole show, and a player in a narrow personal hole sees dirt. The partly dug test in Phase 2 will show how much survives a 40-stud and a 12-stud hole.
2. **The world's size sets how long it takes to dig.** At radius 64 and height 128 a biome is 25,736 blocks; the whole world is 257,359 (Computed). If six players had to clear the whole floor at 2 blocks a second each, one biome would take 36 minutes and the world 6 hours. Options: a shared floor that sinks by total dig progress (one number, always open, cheapest); layer-by-layer clearing; or a floor that each player sees at their own depth. This needs a decision before Phase 2's partly dug test means anything.
3. **Players only see upward.** A default camera pitched a little up while in the pit would put more of each biome on a phone screen. Not tested.
4. **Fast travel is needed.** Free fall to the bottom takes 3.6 s and ends at over 700 studs a second (Computed). A lift players stand on should stay under about 30 studs a second (Vault "Standing on Moving Vehicles and Platforms", rule of thumb), which is 43 s for the full depth. So the elevator should be a seated ride or a teleport with a short animation; the rail and cage are scenery. Teleports need `RequestStreamAroundAsync` first (Vault "Instance Streaming", Docs label).
5. **Luck should rise with depth**, with a banner naming each biome as a player enters it. The nameplates on the trim rings and the depth plates are there for this.

---

## 10. Where I push back on the brief

1. **Biome height 192 is too tall for a phone.** See section 1. I recommend 128.
2. **The farthest-station target fails at radius 64 and above** with stalls that face only the ring path. Stalls that serve on both sides fix it at 64. Nothing I tested fixes it at 80.
3. **The suggested biome order has weak borders**: three pastel-pink biomes in a row at the top, lava directly on space (both dark), and space next to void (both dark and starry). `BIOME_BIBLE.md` proposes an order and palettes that fix this.
4. **"The cliff faces are the main canvas"** is only half true. Cliffs below the player are never seen. The canvas that counts is the tall back wall and everything that hangs, floats or rises to the ceiling.
5. **A texture overlay is not clearly the cheap answer.** In Studio a custom material costs the same and adds no see-through layer.
6. **`character_navigation` does not report a time.** I timed walks with a script that moves the real character, and checked it against the tool once (4.22 s against 4.18 s).
7. **Ten biomes at once is a lot of art.** At about 2,900 instances each it fits the instance budget, but each biome needs 4 landmarks, a kit of 8 to 12 props and its own ambience. The brief's plan of two biomes per checkpoint is right; I would not go faster.
8. **This brief cancels the map the current game code is built on** (per-player shafts, dens and burrows, seven layers). That is a large scripting change, and it is not part of this brief. I am flagging it so it is planned.

---

## 11. Decisions for Max at CP1

1. **Pit radius:** 48, 64 or 80. I recommend 64.
2. **Biome height:** 128, 192 or 256. I recommend 128.
3. **Stalls that serve on both sides:** yes or no. I recommend yes.
4. **Biomes, names and order:** see `BIOME_BIBLE.md`.
5. **Surface pattern, and one upload.** If you agree to the custom material, please upload `art/world/textures/tile_grey_v001.png` (512 x 512, 14 KB) as an image to the account or group that will own the game, and give me the asset id. If you prefer the overlay, upload `tile_overlay_v001.png` (19 KB) instead. Or tell me to upload it through Studio myself. Until one of them is uploaded, patterned surfaces only show in a Studio session where I have re-run the preview.
6. **The tile's look:** keep this first draft or change it (line weight, corner radius, square size 4 studs).
7. **Where the generators live:** I put a copy in `ServerStorage.WorldGen` in the test place so they can be re-run there. They are edit-time tools, not gameplay scripts. Say if you would rather keep the place free of them.

---

## 12. Not done, not tested

- The three reference frames (images 3 to 5) were not in `art/refs/world/` at any point today. Every "how it differs from the reference game" line in the biome bible is written without them and marked unchecked.
- No real phone, no real art, no sound, no more than one player.
- Streaming, the partly dug test, the ambience preview and the world rubric score belong to Phase 2. The rubric scores a built world; a greybox has nothing to score yet.
- The custom material was tested with a stand-in image, not our tile.
- A biome height of 160 was not tested.
- The second terrace profile was measured but not captured in screenshots.

## 13. Vault notes used

"Lobby and Hub Design", "Level Design for Roblox", "Zone and Biome Art Direction", "Environment Art Styles", "World Composition and Set Dressing - Designed, Not Scattered", "Materials MaterialVariants and SurfaceAppearance", "MaterialService and Custom Materials", "Tiling Trim Sheets and Decal Tricks", "Textures Decals and Texture Memory", "Art Budgets - Triangles Draw Calls Memory", "Mesh Optimization for Mobile", "Rendering Performance", "Instance Streaming", "Level of Detail and Model Streaming", "Lighting Technologies and Settings", "Stylized Lighting Recipes", "Atmosphere Sky Clouds and Post-Processing", "Zone Detection - Area Enter and Exit", "Kill Planes, Map Boundaries and Out-of-Bounds Recovery", "Standing on Moving Vehicles and Platforms", "Engine Limits, Quotas and Defaults - Cheat Sheet", "Colour-Blind Safe Design", and the worldbuilding skill's `world-brief-template.md` and `budgets.md`. The full fact sheet is `art/world/research/vault_facts_v001.md`.
## Council review (2026-11-27, Standard tier, three blind seats)

Seats: Art Director, Player Advocate, Skeptic. None saw another's answer.

| | Player experience | The brief | Evidence | Art direction | Buildable on mobile | Verdict |
|---|---|---|---|---|---|---|
| Player Advocate | 5 | 5 | 6 | 6 | 6 | ready with fixes |
| Art Director | 5 | 6 | 6 | 5 | 6 | ready with fixes |
| Skeptic | 5 | 4 | 6 | 6 | 6 | **not ready** |
| Median | 5 | 5 | 6 | 6 | 6 | |

Before reading the proposal, all three chose pit radius 64, biome height 128 and stalls that serve on both sides. Two of three chose the **texture overlay** as the default until our tile has been seen on a custom material.

Their main problems, most serious first:
1. **The reference frames (images 3 to 5) are missing**, so no biome or name has been compared with the reference game. The Skeptic's "not ready" rests on this: do not approve biomes or names before the frames are checked.
2. **The ranked backlog of 15 ideas is empty.** The idea panel had not finished.
3. **Dig time contradicts ten biomes.** At radius 64 and height 128 one biome is about 36 minutes if six players clear the floor; sessions are 10 to 30 minutes. The dig mechanic and a target time per biome have to be settled before the height is locked.
4. **The checker is too faint** on mid and dark colours, and the dig floor has the same colour as the walls in every biome.
5. **The colour chain is weaker than its check says**: cool runs at biomes 4-5-6 and 8-9-10, repeated hues (Crystal Falls and Jelly Sea), pink glows in several biomes.
6. **No single lead landmark per biome**, and the shape language of Blossom Valley, Sugar Stacks, Giant's Garden and Pillow Clouds is too alike.
7. **The hub has no identity yet**: twelve identical stalls, plots hard to find, no colour at the rim.
8. **Names to change:** the ores "Rainbow Quartz" and "Star Chip", and the animals "Tea Panda" and "Jelly Cub", are too close to existing characters or items.
9. **Overstated claims:** "192 is too tall" (the gap is at the bottom of a band only), "the tower sign is readable from every gate", and the custom material's cost (Studio only, stand-in image).

### Done in answer to the council (Measured, same day)

- **Tower sign from all six plot spawns:** in line of sight from all (66% to 100%), but plots 1 and 6, next to the tower, see it **edge-on**. The sign has to be four-sided. My earlier claim was wrong for those two plots.
- **Height test repeated with landmarks scaled to the band and a second eye position:** the result holds. Level-view share at the bottom: 57% / 31% / 24% from the centre, 44% / 32% / 25% from 8 studs off the wall. At the top: 14% / 9% / 7%. In the middle there is no difference (43 / 40 / 41). So 128 is a preference backed at the bottom and the top of a band, not a proof.
- **First-sight test** (height 128, second profile, with pieces hanging from the ceiling, floating slabs and one lead landmark): at the top of the band 88% of the hanging pieces, 66% of the landmarks and 80% of the backdrop are seen, and 22% of the whole biome (14% before). Slabs floating 30 studs or more below the ceiling are not seen from the top. Screenshot: `WCP1_firstsight_H128_top_v001.jpg`.
- **A stronger tile and dark-wall samples:** a second tile strength reads clearly on dark teal, navy, dark brown and purple; glowing lines and a glowing stepped crack work as extra motifs. Specks need to be bigger. Screenshots: `WCP1_swatch_dark_biomes_v001.jpg` and `_close_`.

### Not yet applied to the documents (work stopped here)

- `BIOME_BIBLE.md` still has the first order and palettes. Planned changes: a strict bright/dark alternation (Blossom Valley, Crystal Falls, Sugar Stacks, Neon Grid, Giant's Garden, Ember Core, Jelly Sea, Star Side, Pillow Clouds, Void Isles), Pillow Clouds made warm, wider checker steps, dig-block colours that differ from the walls, one lead landmark per biome at 1.5 times the others, the renames above, more varied profiles, and the backlog.
- `WORLD_DESIGN.md` still recommends the custom material first. After the council I would start with the overlay and switch only after one upload shows our tile on a wall, a wedge and a cap.
- The hub requirements (stall colour and icon per type, tall plot flags, a four-sided tower sign, the first biome's colour at the rim) are not written into the design yet.
