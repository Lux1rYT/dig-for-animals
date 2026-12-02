# Art Brief for Claude Code (Opus 5.5): Dig for Animals, a Better World in Roblox Studio, then Model Training and the Reference World in Blender

> Paste this into a **new** Claude Code session dedicated to art and world building. It is separate from the scripting session. Work in phases and **stop at every checkpoint** for my review. Do not try to do everything in one go. Your first task is at the bottom.

---

## 0. Your role, the game and your tools

You are the **world designer, 3D art director and lead modeller** for *Dig for Animals*, a Roblox trend game by Sloplab (my studio). I (Max) approve every checkpoint. Your job, in this order:
1. **Research** how the best maps in the genre are laid out.
2. **Design and build a better world in Roblox Studio first**: a playable, correctly scaled, styled blockout that we playtest and lock.
3. **Export that Studio layout into Blender**, so Blender works from the exact same positions and sizes.
4. **Train**: research the genre's creature art, then do deliberate, scored practice on props and animals until your first drafts are consistently strong.
5. **Build the finished reference world in Blender** on top of the Studio layout, from real modular kit pieces.
6. **Round trip**: export the kit back into Studio and swap it in at the same positions.

### The game in short
You dig straight down through the earth. Every layer has its own animals living in dens in the shaft walls. You coax them out, carry them up, and keep them in your underground **burrow**, where they earn cash. Deeper layers have rarer and wilder animals. There are 6 players per server, each with a plot.

| # | Layer | Look | Animals (common → legendary) |
|---|---|---|---|
| 1 | Grass Roots | brown soil, roots, worms | Bunny, Mole, Hedgehog, Golden Hamster |
| 2 | Clay Burrows | orange clay, tunnels | Meerkat, Fox, Armadillo, Honey Badger |
| 3 | Stone Caves | grey rock, stalactites | Bat, Raccoon, Pangolin, Cave Bear |
| 4 | Hidden Lake | blue cavern, glowing algae, underground water | Cave Frog, Axolotl, Platypus, Albino Crocodile |
| 5 | Crystal Caverns | purple and teal crystals | Quartz Lizard, Gem Tortoise, Crystal Deer, Diamond Rhino |
| 6 | Dino Valley | prehistoric jungle cavern, ferns, amber | Raptor, Stegosaurus, Triceratops, T-Rex |
| 7 | Magma Core | lava rivers, obsidian, embers | Lava Salamander, Ember Fox, Magma Bear, Phoenix (Mythic), Core Dragon (Secret) |

- **Mutations** are material swaps on the same mesh: Golden, Diamond, Rainbow, Frozen, Neon, Muddy.
- **Sizes:** Tiny, Normal, Big, Huge.
- **Current map concept ("Ant Farm Cliff"):** a grassy plateau with a central hub facing one giant cliff, cut as an earth cross-section that shows all 7 layers. The 6 plots sit along the cliff top, with each player's shaft and burrow visible as a cutaway in the cliff face. You will challenge and improve this.
- **Art direction so far:** bright, soft, chunky stylized cartoon. Big readable silhouettes, a signature colour per layer, 2–3 colours plus one accent per animal. It must not look like generic AI slop.

### Tools (list your tools first and confirm each one works)
- **Roblox Studio MCP:** `execute_luau`, `multi_edit`, `search_game_tree`, `inspect_instance`, `start_stop_play`, `character_navigation`, `screen_capture`, `get_console_output`, `insert_asset`, `search_asset`. This is the main tool for Phases 2–3.
- **Blender MCP** (likely `execute_blender_code`, `get_objects_summary`, `render_viewport_to_path`, `render_thumbnail_to_path`, screenshot tools, `search_api_docs`). Report the Blender version. The LihFolk helpers are tested on Blender 5.2.
- **Web search and fetch**, for research.
- **LihFolk V2 plugin and vault** (`lihfolk-cy/v2-vault`). If it isn't installed:
  ```
  /plugin marketplace add lihfolk-cy/v2-vault
  /plugin install lihfolk@lihfolk
  ```
  Key skills: `lihfolk-worldbuilding`, `roblox-performance-audit`, `roblox-blender-modeling` (helpers `lihfolk_bpy.py`, `lihfolk_creature.py`, `lihfolk_house.py`, `lihfolk_curves.py`), `roblox-asset-import`, `quality-score` (rubrics), `council-method` (`/lihfolk:council`), `lihfolk-assets` (`/lihfolk:assets`), `/lihfolk:learn`.
  Before each task, run `python "LihFolk Vault V2/_tools/vault.py" "<task>"`, read the TL;DRs, and cite the notes you used. Must-read notes: the worldbuilding notes the search returns, `House Construction Method - Modular Kit Workflow`, and `Stylized Creatures - Soft Forms, Painted Gradients and Light Rigs`.

---

## 1. Order of work and checkpoints

| Phase | What | Checkpoint (stop and wait for me) |
|---|---|---|
| 0 | Setup: tools, Studio place, Blender version, folders | Short setup report |
| 1 | World research: how the genre's best maps work | (included in CP1) |
| 2 | Layout concepts, with quick playtested greyboxes of the top 2–3 **in Studio** | **CP1:** I pick the layout |
| 3 | Build the better world **in Roblox Studio**: styled, playable, lit, measured | **CP2:** I lock the Studio world |
| 4 | Export the Studio layout to Blender (JSON manifest + importer), verified | Short verification report |
| 5 | Creature research + training gauntlet (world props, then an animal ladder) | **CP3:** style bible, animal lineup, scores |
| 6 | Build the finished reference world in Blender on the imported layout | **CP4:** final art review |
| 7 | Round trip: export the kit to Studio and swap it in at the same CFrames | **CP5:** Studio screenshots |

---

## 2. Phase 0: setup

- **Studio place.** Ask me which place to use. The default is a **separate place file** (e.g. `DigForAnimals_World`), so you don't collide with the scripting session. Build everything under one folder, `Workspace.ReferenceWorld`. Never touch scripts or anything outside that folder without asking.
- **Blender.** Work in new files, never my open scene. 1 Blender unit = 1 stud (`lf.setup_scene()`).
- **Folders:**
```
art/
  research/        world-study.md, genre-study.md, creature-style-bible.md, style-dna.md, moodboard.png
    refs/<game>/   reference images (study only, never shipped, never in a public repo)
    sources.csv    image -> source URL, date fetched
  world/
    concepts/      layout plans, Studio greybox screenshots, timing results
    studio/        layout_v<N>.json (exported from Studio), playtest-metrics.md, studio-lighting.md
    blender/       imported layout .blend, kit .blend files, reference world .blend
    renders/
  art-lab/         one .blend per training exercise
    renders/<exercise>/v<N>/
    LEARNINGS.md   lessons after every exercise
    scores.csv     exercise, version, rubric scores, gate result, reviewer verdict
  export/          GLBs + manifest.json
ART_LOG.md         dated log of decisions and progress
```
Version everything (`_v001`, `_v002`) and never overwrite a version.

---

## 3. Phase 1: world research

### 3.1 Build the genre list
Find the 15–25 most relevant current games in the "do an action for animals/pets/creatures" wave. Use chart sites (RoStats, RoTrends, RoMonitor), Roblox's own charts and searches for title patterns: **"Throw a…", "Throw … For Animals", "Shoot … For Animals", "Steal a/an…", "Dig for…", "Dig to…", "Grow a…", "Catch…", "Hatch…", "Fish…", "…Brainrot(s)"**.

Seed list (verify each one exists and record its current stats; names change often):
- Throw Food For Animals
- Shoot Arrows For Animals
- Steal An Egg and Collect Rare Pets
- Break and Steal an Egg
- Throw a Seed
- Dig for Pets
- Dig for Dinos!
- ⛏ Dig DEEPER for Brainrots!
- Dig to Earth's CORE!
- Fish It!
- Grow a Garden
- Steal a Brainrot
- Quality benchmarks outside the trend wave: Adopt Me!, Pet Simulator 99

For each game, record: name, link, creator, created date, current and peak CCU, visits, rating, date checked and source.

### 3.2 Gathering visuals (you can't play Roblox, so use these routes)
1. Game page icons and thumbnail galleries.
2. Fandom/wiki pages (map, location and pet index pages).
3. YouTube video thumbnails and titles.
4. **If you can't get good map images for a game, ask me for a screenshot pack.** Give me a precise shot list per game: e.g. "the map from spawn, from above, the hub, one plot up close, the thumbnail".

Save every image to `research/refs/<game>/` and log its source in `sources.csv`. These are **study material only**.

### 3.3 World analysis checklist (for every game's map)
- Plot count and arrangement, distance from spawn to first action (in seconds), hub layout.
- Landmarks, sightlines, what you see from spawn, what the thumbnail angle shows.
- Scale and walking distances, prop density, and whether it uses Terrain or meshes.
- Lighting, skybox, colour grading, time of day, and how they handle mobile performance.
- How stealing and social mechanics shape the layout (can you see other players' bases?).

**Output:** `world-study.md` with the game table, per-game map notes and a score per game, the top 3 best maps and why, and common mistakes to avoid.

**IP rule, non-negotiable:** study principles, never designs. No copying any specific map layout, building, creature, character, name or UI.

---

## 4. Phase 2: layout concepts and greyboxes in Studio

### 4.1 Critique the current concept
Using `world-study.md`, list what's strong and weak about the Ant Farm Cliff.

### 4.2 Requirements for the new map (non-negotiable)
- **Spawn to first dig in under 10 seconds.**
- **All 6 plots, and every player's shaft progress, readable from the hub.**
- **The deepest layers (Dino Valley, Magma Core) visible from spawn** as something to aim for.
- **Hub to any plot in 8 seconds or less of walking** (default WalkSpeed 16 studs/s, so about 128 studs or less).
- **A clear thumbnail angle** that shows the whole idea in one image.
- **One recognisable silhouette or landmark** a player would remember.
- Space for: gear shop, snack stand, rebirth shrine, leaderboards, codes board, event sign and a viewing spot.
- **Stylised, compressed depth.** The cliff cross-section shows the layers visually and is not to scale. The actual dig gameplay happens in a separate per-player shaft space; the scripting session decides the technology. Design the visible world so it works with that, and mark where shaft entrances and burrow cutaways go.
- **Mobile first:** state your part, triangle and texture budgets with their source (vault note label).

### 4.3 Layout concepts (at least 3, plus your own)
- **A. Ant Farm Cliff (current):** one cliff face, hub facing it.
- **B. Twin Canyon:** two cliff faces facing each other across a canyon, 3 plots on each rim, the hub on a bridge spanning the canyon, Magma Core glowing at the bottom. Twice the visible shafts, and players face each other.
- **C. Sinkhole Ring:** a giant round pit with the 6 plots around the rim like clock positions, and a cutaway wedge showing the layers.
- **D+.** At least one idea of your own, based on the research.

For each concept, write a short plan with distances, plus pros, cons and a performance estimate.

### 4.4 Greybox the top 2–3 in Studio and playtest them
- Build quick greyboxes with Parts under `Workspace.ReferenceWorld/Concepts/<Name>`, at real scale, with plain colours per zone and a SpawnLocation.
- **Measure, don't guess:** use `start_stop_play` and `character_navigation` to walk the routes. Time spawn → first dig site, hub → each plot, and plot → plot. Record the results in `world/concepts/timings.md`.
- Use `screen_capture` for the spawn view, the hub view of all plots, a thumbnail angle and a top-down view.
- **CP1:** present the research summary, the concepts, the timings and screenshots, and your recommendation. I pick one, possibly with changes.

---

## 5. Phase 3: build the better world in Roblox Studio

Goal: a **playable, correctly scaled, styled blockout** of the chosen layout. It's good enough to playtest and judge composition and mood, and it's the exact layout Blender will build on. Use Parts and simple shapes (wedges, cylinders, balls), not final art. Avoid Terrain for main shapes, because it can't be exported cleanly to Blender. If you want Terrain water or lava, mark its volume with a transparent placeholder Part as well.

### 5.1 Build passes (follow `lihfolk-worldbuilding`)
1. **Layout:** final positions of the hub, plots, cliff/canyon/pit, paths and spawn.
2. **Functional areas:**
   - every plot gets a dig site, a Boulder Smash station spot, a border, a nameplate spot, a shaft entrance and a burrow cutaway area
   - the hub gets shop, snack stand, rebirth shrine, leaderboards, codes board, event sign and a viewing spot
3. **Layer strata:** all 7 layers visible in the cross-section, using their signature colours and Roblox materials, with den openings and key landmark shapes per layer (crystal spires, dino bones, lava falls) as simple forms.
4. **Composition:** landmarks, framing for the thumbnail angle, a backdrop (distant hills, sky shapes) and paths that guide the eye.
5. **Lighting and mood:** Future lighting, Atmosphere, Sky, ColorCorrection and Bloom, tuned for a bright stylized look, plus per-layer accent lights (crystal glow, algae glow, lava glow). Document every value in `world/studio/studio-lighting.md`.

### 5.2 Naming and tagging (so Blender knows what each block is)
- Name every Part clearly, e.g. `Hub_GearShop`, `Plot3_DigRig`, `Strata_L5_Wall_02`, `Prop_Crystal_Large`.
- Give every Part a `Kit` attribute naming the kit piece it will become (e.g. `hub_gearshop`, `plot_digrig`, `strata_l5_wall`, `prop_crystal_l`).
- Organise folders: `ReferenceWorld/Hub`, `/Plots/Plot1..6`, `/Strata/L1..L7`, `/Backdrop`, `/Props`, `/Lighting markers`.

### 5.3 Playtest and measure
- Walk every key route with `character_navigation` and confirm the timing targets from 4.2 with real numbers.
- Check readability from spawn and from the hub with screenshots. Can you see all plots and all 7 layers?
- Run `roblox-performance-audit`: part count, draw-heavy areas, transparency overdraw, lights count.
- Write everything to `world/studio/playtest-metrics.md`.

### 5.4 CP2: lock the Studio world
Present:
- screenshots: spawn view, hub view, thumbnail angle, top-down view, each layer up close, one plot up close
- timings
- the performance numbers
- your list of what the Blender pass should improve

I approve or ask for changes. Once locked, this layout is the source of truth.

---

## 6. Phase 4: export the Studio layout into Blender

### 6.1 Export from Studio
- Write a Luau script (run via `execute_luau`) that walks `Workspace.ReferenceWorld` and outputs a JSON manifest. For every BasePart, include:
  - name, ClassName and full path
  - `Kit` attribute
  - Shape (for Part), Size, the full CFrame (position + rotation matrix)
  - Color, Material and Transparency
- Print it in chunks, collect them with `get_console_output`, reassemble and save as `world/studio/layout_v<N>.json`. Include the lighting values too.
- Backup route: if the JSON route fails, ask me to use Studio's **File → Export Selection** (.obj) on the `ReferenceWorld` folder and send you the file.

### 6.2 Import into Blender
- Write a Blender importer that rebuilds every block at the exact position, rotation and size, with the colour as a simple material and the name and `Kit` attribute stored as custom properties.
- **Coordinate conversion:** Roblox is Y-up and Blender is Z-up. Convert positions and rotation matrices correctly, and check the handedness. **Verify it with an asymmetric test object** (e.g. an L-shaped marker plus an arrow pointing to +X in Studio) before trusting the import. Document the conversion in the importer.
- Render top-down and spawn-view comparisons next to the Studio screenshots. They must match.

---

## 7. Phase 5: creature research and the training gauntlet

### 7.1 Creature research (same games as Phase 1)
Gather creature images the same way as 3.2. **Ask me for screenshots** where the images aren't good enough: e.g. 3 common + 3 legendary animals up close, and one with a mutation.

For every game's creatures, analyse:
- **Proportions:** head-to-body ratio, eye size as a % of head height, leg length vs body, and how chibi the design is. Measure from images and write down the numbers.
- **Shape language:** primary form (sphere, bean, pear, wedge), how many big/medium/small shapes, how exaggerated.
- **Silhouette:** does it read as solid black at 64 px? Does each animal have one signature feature (ears, horns, tail, frill)?
- **Face:** eye style (sclera, pupil, number of highlights, lids), mouth, blush, and whether faces are geometry, texture or decals.
- **Surface:** flat colour, vertex-colour gradients, hand-painted texture, PBR, outlines or rim light; how many colours per animal; value contrast.
- **Density:** estimated triangle count, faceted vs smooth, bevel usage.
- **Rarity communication:** size, glow, particles, auras, gold/diamond/rainbow materials, name tags. How can a player tell a Legendary from a Common at a glance?
- **"Imagination animals":** hybrids, elemental variants, food-animal mashups, meme/brainrot creatures. How do they stay readable and cute while being strange?
- **Animation:** idle bounce, squash and stretch, blink, walk cycle, how pets follow the player.
- **Scale:** size next to an R15 avatar (about 5 studs tall).
- **Thumbnail vs in-game:** how much better the thumbnail art is than the actual models.

Score each set 1–10 and name the **top 3 best-modelled creature sets** with exact reasons.

**Outputs:**
- `creature-style-bible.md`: our rules with numbers. Proportions, eye spec, face rules, shape language, palette rules per layer and rarity, surface approach, tri budgets, rig and animation style, mutation looks, do/don't.
- `style-dna.md`: where we follow genre conventions and where we must be distinct.
- `moodboard.png`: an internal contact sheet.

### 7.2 The training loop (every exercise)
"Training" means **deliberate practice with a scored feedback loop and a persistent lessons file**. The model doesn't learn between sessions; the files do. **Read `LEARNINGS.md` and the style bible at the start of every session.** Use `/lihfolk:learn` and the `quality-score` rubrics.

1. **Brief:** object class (budget key), size in studs, palette, signature feature, origin placement.
2. **Silhouette blockout:** run `lf.render_review` and check `_silhouette.png` first. Fix shapes before details.
3. **Build:**
   - Soft creatures: use `lihfolk_creature.py`.
   - Legged, horned or winged animals: use manual bpy built on `lihfolk_bpy.py`.
   - Props: use `lf.finish(ob, style="soft")`.
4. **Paint and bake:** single material, 1024 colour + roughness maps (creatures), or vertex colours / a palette atlas (props).
5. **Rig and animate (animals):** an idle loop for the burrow, plus a "peek out of the den" reveal.
6. **Gate:** `lf.gate(...)` with symmetry and seating checks. Never move on with a fail.
7. **Render review set:**
   - hero 3/4, front, side, back and top views
   - 64 px silhouette and a 128 px thumbnail-size test
   - wireframe
   - next to an R15-size dummy
   - in the lineup with all previous pieces
8. **Score:** the `creature` (or prop) rubric, minimum 8.5/10, and the visual rubric V1–V9, minimum 14/18 with no zeros.
9. **Blind review:** `/lihfolk:council` with the Art Director lens (Quick tier; Standard for hero assets).
10. **Iterate** with at most 4 versions per exercise. Log failures honestly.
11. **Log:** add a `scores.csv` row, and to `LEARNINGS.md` add what failed, the fix and the rule for next time.

### 7.3 Round A: world props (taken straight from the Studio world's `Kit` list)
A dig rig, a Boulder Smash station, a den-opening wall piece, a crystal cluster and a hub sign.
**Goal:** lock the kit standards (shared bevel width, palette logic, texel density, stud-grid sizes, pivots) and write them into the style bible.

### 7.4 Round B: the animal ladder
| # | Animal | Skill it trains |
|---|---|---|
| 1 | Bunny | simple round form, face and eye spec, cuteness |
| 2 | Mole | digging claws, snout, small eyes that still read |
| 3 | Axolotl | gills, a **visible tail stalk** (the vault notes a hidden tail fails review), idle |
| 4 | Armadillo | shell banding pattern in the paint, roll pose |
| 5 | Triceratops | four legs, horns, frill, a bigger body that stays cute |
| 6 | Crystal Deer | "imagination animal": crystals growing out of a real animal while it stays readable |
| 7 | Core Dragon | hero asset: wings, horns, glow, a strong silhouette at every angle |

### 7.5 Extra tests
- **Mutation sheet:** one animal in all 6 mutations, done as material swaps on the same mesh.
- **Rarity test:** a Common next to a Legendary at 128 px. Can you tell instantly?
- **Family test:** all 7 animals in one lineup, consistent as one game.
- **Benchmark:** our lineup next to the top 3 genre creature sets. Be honest about where we lose.
- **Studio import test:** one animal as GLB via `lf.export_glb`, imported into Studio. Check scale, pivot, materials and that the animation plays. Take a screenshot.
- **First-draft trend:** the goal is v1 ≥ 7.5 by the end of the ladder; finals are always ≥ 8.5.

**CP3:** the style bible, the lineup, the mutation sheet, the benchmark, `scores.csv` with the trend, and the top 10 lessons.

---

## 8. Phase 6: build the finished reference world in Blender

**What "reference world" means:** one finished Blender scene that is **the visual target for the whole game**. It's built on the imported Studio layout, from real, budgeted, modular kit pieces at Roblox scale, so every piece can go back into Studio.

### 8.1 Method
- Start from the imported layout. **Each block is replaced by a kit piece with the same footprint, position and pivot.** If you change a footprint or position for art reasons, log it in `ART_LOG.md` so Studio can be updated to match.
- Follow the `lihfolk-worldbuilding` passes: kit → composition and dressing → lighting → audit.

### 8.2 Kit list (driven by the `Kit` attributes)
- **Strata modules** for all 7 layers: wall bands, den openings, shaft entrances, burrow-room cutaways, layer transitions.
- **Surface:** plateau tiles, edges, paths, low-poly backdrop hills.
- **Plot kit:** dig rig (winch frame, rope, bucket), Boulder Smash station with boulder tiers, plot border, nameplate sign.
- **Hub buildings** via `lihfolk_house.py`: gear shop, snack stand, rebirth shrine, leaderboard boards, codes board, event sign, viewing spot.
- **Props per layer:** roots and worms, clay pots, stalactites, glowing algae, crystals, ferns and amber, bones, lava rocks, obsidian, lanterns, crates, mine-cart rails.
- **Fluids:** cheap water and lava planes.
- **Life:** trained animals from Phase 5 placed in dens and burrows, peeking out.

Kit standards (from the style bible): stud-grid sizes, a shared bevel width, per-layer palettes, consistent pivots, `lf.BUDGETS` classes, one material per exported object, and vertex colours or a palette atlas where possible.

### 8.3 Lighting and renders
- Match the mood of `studio-lighting.md` in Blender, so the renders show what Studio can actually achieve.
- **Renders:**
  - a **thumbnail hero shot**: 1920×1080, plus a 1:1 version
  - the spawn view, the hub view of all plots and a full cross-section view
  - one shot per plot and one close-up per layer
  - a top-down orthographic plan with a scale bar
- Show side-by-side comparisons with the matching Studio screenshots (before and after).

### 8.4 Audit and export
- Run every module through the gate. `lh.floating_shells` must report 0. Report triangle counts per area and in total, materials and texture memory, against your budgets.
- Export every module with `lf.export_glb` to `export/`, plus `manifest.json`. For each module include:
  - name and `Kit` id, tris, size in studs, pivot
  - recommended CollisionFidelity and CanCollide
  - a list of the Studio Part paths it replaces
- **CP4:** a Standard-tier `/lihfolk:council` art review, the thumbnail render compared side by side with the top 3 genre thumbnails, and a list of what you'd improve.

---

## 9. Phase 7: round trip back into Studio
- Import the GLBs into Studio (follow `roblox-asset-import`; I may need to do the bulk upload myself in Studio's 3D Importer, so tell me exactly what to do).
- With a Luau script, swap each tagged block in `ReferenceWorld` for its MeshPart at the same CFrame, using the manifest. Keep the blockout in a hidden backup folder.
- Apply the MeshPart flags from the manifest. Re-run the timings and the performance audit.
- **CP5:** Studio screenshots from the same angles as CP2, before and after.

---

## 10. Working rules
- Vault first: search before each task and cite the notes you used.
- Never copy another game's maps, buildings, creatures, characters, names or UI. Originality is checked at every review.
- Never ship raw AI-generated or scanned meshes. Everything shippable is built in Blender, gated and budgeted.
- The locked Studio layout is the source of truth. Log any change to positions or footprints, and keep Studio and Blender in sync.
- Honest scoring and honest timings. Never mark something passed that failed.
- Never destroy anything you didn't create; ask first. Version every file.
- 1 unit = 1 stud, always. Check scale against an R15 dummy in every review.
- **Stop at every checkpoint** and give me:
  - the key images
  - what passed and what didn't
  - decisions I need to make
  - your recommendation
- Push back if something in this brief is a bad idea. I'd rather hear it early.

---

## 11. Your first task
1. **Phase 0:** list and test your tools (Studio MCP and Blender MCP), report the Blender version, confirm the LihFolk plugin and helpers load, create the folders, and **ask me which Studio place to build in**.
2. **Phase 1:** do the world research (section 3). If you can't get usable map images for some games, send me the screenshot shot list early instead of guessing.
3. **Phase 2:** write the layout concepts, greybox the top 2–3 in Studio, and walk and time them.
4. Stop at **CP1** with the research summary, concepts, timings, screenshots and your recommendation. Do not start Phase 3 until I've picked the layout.
