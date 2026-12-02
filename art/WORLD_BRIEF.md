# World Brief for Claude Code: Dig for Animals, the Vertical Biome World (Roblox Studio)

> Paste this into a Claude Code session together with the reference images listed in section 2. It replaces every earlier map idea for this game. Work in phases and **stop at every checkpoint** for my review. Your first task is at the bottom.

---

## 0. What changed (read this first)

The earlier world ideas are cancelled: the Ant Farm Cliff, a separate shaft per player, and underground burrows. The new world is:

- **One big shared dig pit** in the centre of the map. Every player digs in the same pit.
- **The world is vertical.** Players dig down. Biomes are stacked on top of each other going down, and each biome wraps all the way around the pit.
- **The surface is a neutral hub with no biome.** Shops, upgrades, pets and sell stands stand around the pit. Each player has a **fenced plot** on the surface where their animals live.
- **The look is blocky, checkered and bright**, like the reference game.

Where an older brief (`ART_BRIEF.md` or the scripting brief) describes the map, plots, shafts, burrows or earth layers, this brief wins.

If an older world build exists in the Studio place, don't delete it. Move it to `Workspace._Archive_OldWorld` and ask me before removing anything.

---

## 1. Your role and tools

You are the world designer and builder for *Dig for Animals*, a Roblox trend game by Sloplab. You design the world and build it in Roblox Studio through the Studio MCP. I (Max) approve every checkpoint.

List your tools first and confirm each one works.

- **Roblox Studio MCP:** `execute_luau`, `multi_edit`, `search_game_tree`, `inspect_instance`, `start_stop_play`, `character_navigation`, `screen_capture`, `get_console_output`, `get_studio_state`.
- **LihFolk V2 plugin and vault** (`lihfolk-cy/v2-vault`). If it isn't installed:
  ```
  /plugin marketplace add lihfolk-cy/v2-vault
  /plugin install lihfolk@lihfolk
  ```
  Load **`lihfolk-worldbuilding`** first and follow it:
  - fill its `references/world-brief-template.md` from this brief
  - use its toolkit `src/LihFolkWorld.luau` (`placeOnGround`, `scatter`, `budgetReport`, `auditWorld`)
  - take budgets from its `references/budgets.md`
  - score with the world rubric, `skills/quality-score/rubrics/world.md` (minimum 8.5)

  Also use `roblox-performance-audit`, `lihfolk-vfx` (its conventions for ambient effects) and `/lihfolk:council` (Art Director lens).
- Before each task, search the vault: `python "LihFolk Vault V2/_tools/vault.py" "<task>"`. Cite the notes you use.

**When this brief and the vault disagree:** on style, this brief wins (the vault suggests Terrain for cliffs and caves; our blocky look is deliberate). On budgets, limits and API facts, the vault wins.

**Studio place:** ask me which place to build in. The default is a separate place (e.g. `DigForAnimals_World`). Build everything under `Workspace.World`. Don't add gameplay scripts.

---

## 2. Reference images

These are attached with this brief, in this order. If one is missing or you can't see it, stop and tell me.

| # | Image | Use it for |
|---|---|---|
| 1 | A fenced plot with a pond and a display pedestal by the gate (reference game) | Our player plot (section 6.4) |
| 2 | The reference game's hub, looking down its canal: cliffs on both sides, palms, huts, bunting, a rainbow | Style, density and quality bar |
| 3–5 | `reference-game-frames-1`, `-2`, `-3`: the reference game's hub and its 21 zones, one frame each | How one path is re-skinned into many biomes |
| 6 | Blossom Valley mood (painted cherry-blossom valley) | Biome mood |
| 7 | Neon Grid mood (dark city of glowing blocks) | Biome mood |
| 8 | Lava Wasteland mood (lava river and dark spires) | Biome mood |
| 9 | Crystal Falls mood (blocky crystal forest with waterfalls) | Biome mood |
| 10 | Void Isles mood (purple floating islands) | Biome mood |

### How the reference game works
It's a fishing game. The player stands on a platform at one end of a long, straight canal and casts. The line flies down the canal through 21 themed zones in a row. A luck multiplier climbs the whole way, and a banner names each zone as it's passed. Player plots are fenced ponds beside the hub (image 1).

Every zone is the same cross-section with a new skin:
- the canal floor and cliff walls in a two-tone checkerboard of the zone's colours
- a brighter cap layer on top of each bank, with an uneven lip
- themed props in a steady rhythm along both banks, plus a few large landmarks
- themed blocks floating overhead
- glowing accents
- a hard colour cut where one zone meets the next

**Our world turns that canal on its end.** The canal becomes the pit, the banks become the pit walls, and "farther" becomes "deeper".

### What to take and what to leave
- **Take:** the structure, the quality bar, the prop density, the readability and the blocky checkered look.
- **Leave:** its zone names, props, buildings, signs, UI, colour pairings and the plot pedestal design. The reference game also has candy, crystal, neon and volcano zones, so ours must look clearly different from its versions.
- **Images 6–10:** mood, palette and shape language only. Don't recreate their compositions, and take no characters, creatures, vehicles or logos from them.

---

## 3. Rules that can't be broken

1. **Vertical.** Players dig down, and biomes are stacked downward.
2. **One shared pit** in the centre of the map. No per-player dig sites.
3. **No biome on the surface.** The surface is a neutral hub. The first biome starts below the rim.
4. **Shops, upgrades, pets and sell stands** stand on the surface, around the pit.
5. **Each player has a fenced plot** on the surface for their animals.
6. **Every biome wraps the full 360° around the pit**, is big, and puts its detail on the walls where a digging player sees it.
7. **The dig volume stays clear.** Nothing from the world may stick into it.
8. **Blocky checkered style.** No Roblox Terrain, no smooth organic meshes, no Toolbox assets.
9. **Original designs only.**
10. **Mobile first.**

---

## 4. World structure

Terms used in this brief:
- **Pit:** the round hole in the middle of the map.
- **Dig volume:** the diggable space inside the pit. The scripting session fills it; you keep it empty.
- **Gallery:** the ring of biome scenery around the pit.
- **Band:** one biome's range of depth.

Side view:
```
                         sky
   plots   stations  [    PIT    ]  stations   plots      ← surface hub (neutral, no biome)
 ════════════════════╗           ╔════════════════════
     biome 1 gallery ║   shared  ║ biome 1 gallery        ← biome 1 wraps 360° around the pit
 ────────────────────╢    dig    ╟────────────────────
     biome 2 gallery ║   volume  ║ biome 2 gallery
 ────────────────────╢   (kept   ╟────────────────────
     biome 3 gallery ║   clear)  ║ biome 3 gallery
          ...              ↓              ...
```

Top view of the surface, from the centre out: pit → rim walkway → station ring → ring path → plots → boundary.

---

## 5. Dimensions

Keep every dimension in one `WorldConfig` module. The values below are starting points. Test the marked ones at CP1 and recommend.

| Setting | Start | Test at CP1 | Notes |
|---|---|---|---|
| `CELL` | 4 studs | – | Assumed dig-block size. Big dimensions are multiples of it. |
| `PIT_RADIUS` | 64 | 48 / 64 / 80 | Radius of the clear dig cylinder. |
| `PIT_SIDES` | 24 | – | The round pit is a 24-sided polygon. |
| `DIG_START_DEPTH` | 8 | – | The dig floor starts 8 studs below the rim, so it reads as a pit from the first second. |
| `SURFACE_THICKNESS` | 16 | – | |
| `BIOME_HEIGHT` | 192 | 128 / 192 / 256 | Per biome, including its transition band. |
| `TRANSITION_HEIGHT` | 8 | – | The trim ring at the top of each biome. |
| `GALLERY_DEPTH` | 96 | – | How far a biome reaches outward from the pit edge. Open biomes (Space, Void) may use up to 160 if the budget holds. |
| `PLOT_COUNT` | 6 | – | The layout must also work with 8. |
| `PLOT_SIZE` | 64 × 48 | – | Inside the fence, plus two expansion steps. |
| `BIOME_COUNT` | 10 | – | Adding an 11th underneath must need no changes above. |

The surface is at Y = 0, so ten biomes reach about Y = −1,940. Set `Workspace.FallenPartsDestroyHeight` well below the bottom of the world. The default is −500, which would kill players in the third biome. Check the property in the docs.

---

## 6. The surface hub

**Theme:** a bright, friendly dig-site park. Checkered green grass, sandy paths, wooden fences, striped barriers, flags, bunting, and blocky clouds in a blue sky. No biome props up here.

### 6.1 Layout, from the centre out
1. The pit.
2. A rim walkway, about 16 studs wide.
3. The station ring: stalls for shops and upgrades.
4. A ring path. Main paths are 20–34 studs wide, as the worldbuilding skill recommends.
5. The plots.
6. The boundary: low checkered cliffs with a grass cap, trees, backdrop hills and an invisible wall.

A straight path runs from every plot gate to the rim, with no stall in the way.

### 6.2 The pit rim
- A raised lip with a hazard-striped edge and a low rail with wide gaps.
- 4–6 stairways down to the dig floor, cut into the rim so they stay outside the dig cylinder.
- A few diving boards and bunting lines across the pit. These sit above the dig floor's start level and are the only things allowed over the pit.
- The rim must look right both when the pit is full (dig floor 8 studs down) and when it's hundreds of studs deep.

### 6.3 Stations
Build **12 identical station slots** around the ring, two between each pair of plot paths, so any station can be swapped. Each station is a small stall (about 16 × 16 studs) with:
- a big readable sign of 3–8 words (SurfaceGui text, easy to change)
- a marker for an attendant NPC and a marker for the prompt zone
- clear ground in front

| Station | Count | Notes |
|---|---|---|
| Sell stand | 3 | Spread evenly, so one is near every plot |
| Gear shop (shovels and tools) | 1 | |
| Upgrade workshop | 1 | |
| Pet shop | 1 | |
| Rebirth shrine | 1 | |
| Index board (collection) | 1 | |
| Leaderboards | 1 | |
| Codes and daily reward | 1 | |
| Event stage | 1 | |
| Spare ("coming soon") | 1 | |

This list is a placeholder set. The scripting session decides the final stations.

### 6.4 Plots (image 1)
Build one plot as a template model and clone it to every position, so a change to the template updates all plots.
- A rectangular paddock with a chunky wooden fence and a gate on the pit side.
- At the gate: a claim pad, an owner sign (text "Unclaimed") and a **display podium** for the owner's best animal. Design our own podium; don't copy the pedestal in the image.
- Inside: checkered grass, 12 animal-spot markers on a grid, and light decor that suits animals (a small pond or mud wallow, a shade tree, a trough). Keep the middle clear.
- A spawn point just outside the gate, facing the pit. Players will spawn at their own plot.
- A colour accent per plot (flag and gate trim), so players can find theirs.
- Two marked expansion footprints behind the plot (`Expansion1`, `Expansion2`) for plot upgrades.
- Check the size with an R15 dummy and a 16-stud placeholder for a Huge animal.

### 6.5 The Dig Tower (the surface's hero landmark)
A tall winch tower at the north rim. It is at least 1.5× taller than anything else on the surface and visible from every plot gate. It carries:
- the top of the elevator rail (section 7.5), with a parked elevator cage
- a giant vertical **biome map** sign: a cross-section of the world showing every biome in order from top to bottom, each with a nameplate in its colours. The text must be changeable, and "???" plates must work for undiscovered biomes.

### 6.6 Timing targets
Walk speed is 16 studs/s. Measure these with `character_navigation`:
- plot gate → pit rim: 5 s or less
- any plot → nearest sell stand: 8 s or less
- any plot → the farthest station: 20 s or less

If the ring makes a target impossible, propose a fix (move stations, add speed pads, shrink a ring). Don't quietly miss it.

---

## 7. The biome module

### 7.1 Interface
Every biome has the same interface, so biomes stack in any order and new ones can be added underneath:
- It occupies the ring from `PIT_RADIUS` to `PIT_RADIUS + GALLERY_DEPTH`, and `BIOME_HEIGHT` studs of height.
- **Nothing sits inside `PIT_RADIUS`.** Write a check script that counts parts intruding into the dig cylinder. The count must be 0.
- It has a transition band at the top, an elevator notch and a landing ledge at north, and nameplates at N, E, S and W.
- It is self-contained: one folder, one generator, one seed. Regenerating one biome never touches another.

### 7.2 Cross-section
Think of an amphitheatre wrapped around the pit: 2–3 terraces that step back as they rise, with cliff faces between them.

```
 pit │←──── gallery (about 96 studs) ────→│ backdrop
     │             ceiling                │
     │                   ┌────────────────┤  upper terrace: big landmarks
     │            cliff  │                │
     │          ┌────────┘                │  middle terrace
     │   cliff  │                         │
     │ ┌────────┘                         │  lower terrace: at the pit edge, small and medium props
     │ │ cliff face                       │
     ╞═╧═════════ transition band ════════╡
```

- Give every biome its own profile (terrace heights and depths). No two neighbours share one.
- Some biomes break the pattern on purpose. Void Isles and Space have no cliffs at all, only islands or asteroids floating in open space.
- A digging player must have something to look at from every depth in the band. Check from the top, the middle and the bottom.

### 7.3 What goes on the walls
The cliff faces are the main canvas, because that's what a digging player looks at.

- **Checkered faces and caps:** every cliff face in a two-tone checker of the biome's colours, and every terrace edge with a brighter cap layer and an uneven lip.
- **Wall detail on every face:** things built into or hanging from the cliff. Alcoves, windows, doors, balconies, vines, roots, pipes, crystals growing sideways, banners, carved shapes, embedded fossils or machines.
- **Vertical flow features (2–4):** things that run down the wall and show depth. Waterfalls, lava falls, chains, light beams, giant vines, pillars the full height of the band.
- **Hero landmarks (4):** one per quarter of the ring, each different, 30–80 studs big and readable from across the pit.
- **Prop kit (8–12 types):** placed in a steady rhythm so every 15° has something, with seeded variation in type, size and rotation. Group props in story clusters; don't sprinkle them.
- **Floating elements:** blocks, islands, lanterns, crystals or clouds hanging in the gallery air.
- **Glow:** one glow colour per biome, mostly from Neon parts.
- **Two scales of detail:** big shapes that read from 130 studs across the pit, and small detail on the lower terrace and the pit-edge face that holds up from 8 studs away.

### 7.4 Ceiling and backdrop
- **Backdrop** at the outer radius: a wall of 4–6 flat colour bands (a blocky gradient) with far-off silhouettes. Haze hides its flatness.
- **Ceiling:** the underside of the biome above. Treat it per biome: a sky lid with clouds for outdoor biomes, a cave roof with hanging detail for cave biomes, a starfield for Space and Void.

### 7.5 Shared vertical elements
- **Transition band (8 studs):** a trim ring between biomes that hides the colour cut, with the lower biome's nameplate at N, E, S and W.
- **Elevator rail:** a notch in the wall at north, running the full depth from the Dig Tower, with a rail and stops. It stays outside the dig cylinder.
- **Landing ledge:** one walkable platform per biome beside the rail, with a marker for the elevator stop and room for a future vendor.
- **Depth ruler:** tick marks every 16 studs beside the rail and a number plate every 64 (changeable text).
- **Pit boundary:** invisible collision panels at `PIT_RADIUS` around each biome, tagged and open at the landing. They keep players out of the scenery unless the scripting session opens it.

### 7.6 Bottom cap
Under the last biome: a sealed floor with a locked hatch and a "new biome coming soon" sign.

---

## 8. The biomes

### 8.1 Launch set
Ten biomes: my five reference biomes, plus Space and Candy, plus three of your own. The names below are working titles. Propose better ones.

| Biome | Image | Look | Must-haves |
|---|---|---|---|
| Blossom Valley | 6 | Pink and magenta blossom trees on mossy green terraces, warm golden haze, turquoise water | Curved-roof pavilions on the cliff tops, small arched bridges, waterfalls into pools, lanterns, drifting petals |
| Neon Grid | 7 | Near-black blue blocks with glowing cyan edge lines and orange accent lights | Stacked machine towers, glowing rings, hovering drones, light strips running down the walls |
| Lava Wasteland | 8 | Black rock, orange-red lava, smoky orange haze | Lava rivers on the terraces, lava falls down the cliffs, thin dark spires with lit windows, embers |
| Crystal Falls | 9 | Pastel pink, lilac and aqua crystals, dark teal foliage, glowing teal water | Crystal pillars the full height of the band, waterfalls, flower patches, glowing dragonflies |
| Void Isles | 10 | A starry purple-pink void with no solid wall | Floating islands at many depths, tall dark obelisks with glowing magenta specks, amethyst clusters, a far tower silhouette |
| Space | – | You've dug through the planet into an open starfield | Ringed planets, asteroids, a moon base, a rocket, satellites, comets |
| Candy | – | Bright pastel sweets | Wafer and biscuit cliffs, icing caps that drip, chocolate falls, lollipop trees, gumdrops, candy-cane pillars |

### 8.2 Your own biomes
Give me **at least 15 more biome ideas**, ranked. For each: a name, a one-line look, two colours and three landmarks. Prefer ideas the reference game doesn't have.

Starting points: mushroom grotto, toy box, honey hive, dino jungle, cloud kingdom, haunted hollow, jelly sea, giant's garden, disco cavern, gold vault, pillow dreamland, robot scrapyard.

The top three join the launch set. The rest become the backlog for weekly updates.

### 8.3 Order and contrast
- Neighbouring biomes must contrast strongly in colour, and in brightness where possible, so every transition is obvious.
- **Suggested order, top to bottom:** Blossom Valley, Crystal Falls, Candy, (yours), Neon Grid, (yours), Lava Wasteland, Space, (yours), Void Isles.
- The story: lava is the planet's core, then you break out the far side into space, and the void is the end.
- Propose your final order with reasons. I approve it at CP1.

### 8.4 Biome bible
Write one entry per biome in `world/BIOME_BIBLE.md`:
- name, one-line fantasy, position in the order
- palette as hex values: cliff checker A and B, cap, accent, glow, backdrop bands
- **dig-block palette** for the scripting session: three block looks (base, checker alternate, special ore) that match the walls
- cross-section profile: terrace heights and depths
- the 4 hero landmarks, the prop kit list, the flow features, the floating elements
- ceiling and backdrop treatment
- ambience preset (section 10) and ambient particles
- 5 ideas for animals that would live there (a name and one line each; no models)
- how it differs from the reference game's nearest zone

---

## 9. Style

### 9.1 What the look is made of
- Chunky right-angled blocks on a 2 or 4-stud grid.
- A two-tone checkerboard on every large surface (two close shades of one colour), plus a repeating inset rounded-square tile pattern.
- A brighter cap layer on top of every cliff and ledge, slightly overhanging, with an uneven lip.
- Saturated colour, soft shadows, lots of ambient light, and glow from Neon parts and bloom.
- Props made from few blocks. A tree is a segmented trunk and flat leaf slabs; a cloud is 3–5 flat blocks.
- Hero landmarks that stay blocky but are big and instantly readable.

### 9.2 How to make the surface pattern cheaply
- Don't alternate the colour of thousands of small parts.
- The likely answer is one tileable overlay texture that we draw ourselves: darker checker squares and inset outlines, with transparency, so the part's own colour shows through. Apply it with a MaterialVariant or with Texture instances.
- Test at least two options on a swatch, measure instance count and memory, and pick one. Check the vault and the docs for current behaviour. The vault warns that material overrides are global, so plan them up front.
- Draw our own tile. Don't use a texture taken from another game. If an image has to be uploaded, tell me exactly what to upload.
- Plan the joints of the 24-sided rings so there are no gaps and no z-fighting. Show me a close-up of one joint.

---

## 10. Lighting and atmosphere

- **Surface:** start from the skill's "Bright cartoon" preset. Use `Lighting.LightingStyle` and `PrioritizeLightingQuality` (the vault notes that `Technology` is deprecated).
- **Underground:** sunlight won't reach, and the skill notes that phones below quality level 4 have no shadows anyway. A biome must never go dark. Carry the look with colour and ambient light, turn `CastShadow` off on the shells, and run the skill's no-shadow check.
- **Real lights** only on hero landmarks, 8–12 per biome at most. All other glow is Neon and colour.
- **Ambience per biome:**
  - a data table (`BiomeAmbience` ModuleScript) holding Lighting, Atmosphere, ColorCorrection and Bloom values for each biome
  - one small LocalScript, `BiomeAmbiencePreview`, that blends between presets by camera depth across the transition band
  - use the zone-blend guidance in the vault's `Stylized Lighting Recipes` note
  - this preview script is the only runtime script you add; keep it self-contained so the scripting session can replace it
- **Haze** should fade the biomes above and below, so the one you're in dominates.
- **Ambient effects** (waterfalls, lava, petals, embers, sparkles) follow the `lihfolk-vfx` conventions: client-only, budgeted, at focal points, asleep when far. Prefer ParticleEmitters, Beams and scrolling textures over scripts.

---

## 11. How to build it

- **Parametric and seeded.** Write the generators as Luau modules, keep them in the repo under `world/gen/`, and run them at edit time with `execute_luau`. All dimensions come from `WorldConfig`. No magic numbers in generators.
- **Kit first.** Each biome has a kit of prop models in `ReplicatedStorage.WorldKit.<Biome>`. Generators clone and place them with seeded variation. Hero landmarks are built once and placed at explicit positions.
- **Follow the skill's pass order** in every area: blockout → primary forms → composition check → medium props → small detail. Don't dress a biome before its blockout has passed the view checks in section 14.
- **Folders:**
  ```
  Workspace.World
    Surface/   PitRim, Stations/<Name>, Plots/Plot1..N, DigTower, Boundary, Decor
    Biomes/    B01_<Name>/  Shell, Terraces, Heroes, Props, Flow, Floating, Lights, Landing, TransitionBand, Markers
    Shared/    ElevatorRail, DepthRuler, BottomCap
    _Markers/  DigVolume parts, PitBoundary
    _Test/     test floor, plugs, dummies (never part of the handoff)
  ```
- **Names and attributes.** Use clear names (`B03_Candy/Heroes/CakeTower`). Every kit model gets a `Kit` attribute, so a later pass can turn it into one optimised mesh, and a `Biome` attribute.
- **Flags.** Everything is anchored. Decor has `CanCollide`, `CanTouch` and `CanQuery` off. `CastShadow` is off on small, far and Neon parts. Collision exists only where players can stand. Tag deliberate floaters `LF_AllowFloat`, so the audit passes for the right reason.

---

## 12. Gameplay markers

Leave the dig volume empty; the scripting session fills it. Mark things, don't script them.

| Tag (CollectionService) | Where | For |
|---|---|---|
| `DigVolume` | One invisible, non-colliding part per biome band and one for the surface section, each with a `Biome` attribute | The exact bounds of the diggable space |
| `PitBoundary` | The collision panels at the pit radius | Keeping players out of the scenery |
| `PlotClaimPad`, `PlotOwnerSign`, `PlotDisplay`, `PlotAnimalSpot`, `PlotSpawn`, `PlotExpansion` | Each plot | Plot systems |
| `StationPrompt`, `StationNPC` | Each station, with a `Station` attribute | Shop prompts and attendants |
| `ElevatorStop`, `BiomeLanding` | Each landing and the Dig Tower | Fast travel |
| `BiomeNameplate`, `DepthPlate` | The transition bands and the depth ruler | Text set by script |
| `AnimalSpot` | 8–12 per biome, on lower terraces and in alcoves | Showing animals that live in the biome |

Write `world/WORLD_HANDOFF.md` for the scripting session. Include the config values, the folder map, every tag and attribute, the ambience table and each biome's dig-block palette. Add these notes:
1. **The walls are only visible if the pit stays open.** Test this (section 14) and state what the dig mechanic needs, for example a wide shared floor instead of narrow personal holes.
2. **Luck should rise with depth**, with a banner naming each biome as a player enters it, like the reference game's rising multiplier.
3. **Players need fast travel** between the surface and their depth.

---

## 13. Performance

- Mobile first. Take every budget from the skill's `references/budgets.md` and the vault, with its source label. Numbers measured in this project beat them.
- Starting points from the skill: a dressed zone stays within 3,000–10,000 instances; phones handle 300k–600k visible triangles; leave 20–30% headroom for VFX and UI.
- Treat each biome as one zone and keep it inside the zone budget. Reuse a small set of base shapes and clone them so they batch.
- **Streaming:** start from the skill's settings (Opportunistic stream-out, Improved model streaming, `PauseOutsideLoadedArea`). Two things must hold:
  - the far wall of the biome a player is in (about 320 studs across) is always loaded
  - the biomes directly above and below load before the player reaches them

  Test it and state the radii you chose.
- Run `budgetReport(root, "mobile")` after every pass and `roblox-performance-audit` at every checkpoint. Report instance counts per biome and in total.
- If you can't measure something (for example frame time on a real phone), say so. Don't present an estimate as a measurement.

---

## 14. Testing and review

- **Test floor:** `_Test/TestFloor` is a movable disc you can place at any depth, so you can stand where a digging player would stand.
- **Fixed camera shots:** save camera positions in `world/shots.json`, so every checkpoint uses the same angles. Capture in 16:9 and in phone aspect.
  - Per biome: from the pit centre at the top, middle and bottom of the band, looking N, E, S and W; a close-up 8 studs from the wall; straight up; and from the rim looking down.
  - Surface: from a plot gate, from the rim, an overview and a thumbnail angle.
- **Partly dug test:** fill the pit with a temporary plug that leaves a hole down the middle, once 40 studs wide and once 12 studs wide. Capture what a player sees in each. This shows how much of the walls survives real digging.
- **Automatic checks (Luau):**
  - 0 parts inside the dig cylinder
  - 0 unanchored parts
  - every biome has all its markers
  - all plots are identical
  - `auditWorld(root)` is clean, with deliberate exceptions tagged
- **Timings:** the targets in section 6.6, measured.
- **Scoring:** the world rubric (`rubrics/world.md`), minimum 8.5, judged by blind reviewers as the skill describes, plus `/lihfolk:council` with the Art Director lens at every checkpoint. Compare with the reference frames for quality level only, never to match them.

---

## 15. Phases and checkpoints

| Phase | What | Checkpoint (stop and wait for me) |
|---|---|---|
| 0 | Setup: tools, place, vault, reference images | Setup report |
| 1 | Design: layout, size tests, biome bible, style swatch | **CP1:** I choose sizes, biomes, order and style |
| 2 | Vertical slice: the whole surface hub, biomes 1 and 2, the shared vertical elements, the ambience preview | **CP2:** I approve the quality bar |
| 3 | The other 8 biomes, two at a time | **CP3a–3d:** screenshots and budgets per pair |
| 4 | Polish and handoff | **CP4:** final review |

**Phase 1 delivers:**
- `world/WORLD_DESIGN.md`: the skill's world-brief template filled in, a top-down plan with distances and a side-view plan.
- Greybox size tests:
  - the pit at radius 48, 64 and 80, each with the rim and one plot (screenshots from a plot gate and from the rim, plus timings)
  - one dummy biome ring at heights 128, 192 and 256, seen from the test floor
- `world/BIOME_BIBLE.md`: the 10 launch biomes and the ranked backlog.
- A style swatch: a small sample scene (checkered ground, a cliff with a cap, a tree, a cloud, a fence, one glowing prop) in each surface-pattern option, with measurements.
- Your recommendation for each decision.

**Phase 2 also delivers** the partly dug test and the phone-aspect shots.

**Phase 4 delivers:**
- the bottom cap and the finished biome map sign on the Dig Tower
- a **descent strip**: one shot per biome from the same camera offset, stitched top to bottom into one tall image. It doubles as artwork for the biome map sign and as thumbnail material.
- the full performance audit
- `world/WORLD_HANDOFF.md`

---

## 16. Working rules

- Vault first: search before each task and cite the notes you use.
- Original work only. No Toolbox models, no Studio AI generators (`generate_mesh`, `generate_procedural_model`) for world pieces, and no textures or designs from other games. Never invent asset ids; list any uploads I need to do.
- Never delete or overwrite anything you didn't create. Ask first.
- Every dimension lives in `WorldConfig`. Every generator is seeded and can be re-run.
- Report what you measured, not what you expect. Never mark a failed check as passed.
- Stop at every checkpoint and give me:
  - the key screenshots
  - what passed and what didn't
  - the decisions I need to make
  - your recommendation
- Push back if something in this brief is a bad idea, especially on size, biome count or performance.

---

## 17. Your first task

1. **Phase 0.** List and test your tools. Confirm the vault and the worldbuilding skill load. Ask me which Studio place to use, and report what's already in it. Then describe each reference image back to me in one or two lines, so I know you can see them. If any is missing, stop and tell me.
2. **Phase 1.** Produce everything listed for CP1.
3. **Stop at CP1.** Don't start the vertical slice until I've chosen.
