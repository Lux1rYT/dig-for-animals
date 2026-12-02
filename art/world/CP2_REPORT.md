# CP2 report: the vertical slice (world brief, Phase 2)

Date: 2026-11-30. For Max. Phase 3 has not been started.

**Max's decisions on section 9 (2026-12-01):** (1) the structure is approved, the look is not: fix Blossom Valley and Crystal Falls first, then build biomes 3 and 4 (Wafer Cliffs, Glow Circuit) for CP3a; (2) calmer dig floors with a finer pattern, the bible's dig-block palettes updated for all ten biomes; (3) keep the generated structure and swap in Blender meshes as they arrive; (4) Blossom Valley's lead tree as rounded clumps; (5) build with the working names as placeholders, check them when frames 3 to 5 arrive; (6) keep streaming at 320 / 1024 (Max sets `ModelStreamingBehavior` by hand); (7) move `World._Test` and `_Archive_OldWorld` to ServerStorage; (8) the game is owned by Max's group SlopLab, so the four tile images must be uploaded again under the group. Phase 3 started the same day.

Place: `art/world/studio/DigForAnimals_World.rbxl` (the world place; the published game place was not touched), saved at 15:31 from the Studio session the final checks ran in (at save time: 8,002 parts and 9,755 instances in the built world, streaming on at 320 / 1024, `HttpEnabled` off). Everything is under `Workspace.World`. Source of truth: `art/world/gen/` in the repo. Nothing is committed.

Labels: **Measured** (run in Studio today), **Computed**, **Seen** (my own eyes on a capture), **Not run**.

## 1. In short

The whole surface hub, Blossom Valley, Crystal Falls, the shared vertical elements and the ambience preview are built for real from seeded generators in the repo, inside the phone budget (8,002 parts and 9,755 instances in all), and every automatic check on this 6-plot world passes; the checks find all seven failures planted to test them. The same hub built with 8 plots fails one check (the Dig Tower 0.40 studs above its support, cause not found; section 5). All 18 timed walks meet the brief's targets, the lighting preview applies its blend as written at every height tested, and streaming tests settled the radii (320 / 1024). The partly dug test is done and shows what a player under a plug sees: a flat wall of dirt, no gallery. The phone-size shots cover 13 views at the iPhone 7's 16:9 shape only.

**The quality bar is not met.** A blind council of three (Art Director, Player Advocate, Skeptic) scored the slice **5.8 of 10** on the world rubric (median per criterion; bar 8.5). What holds it back is mostly what a player sees at the top of each band (half the frame is the flat dig floor), weak orientation inside the biomes, saturated floors under one coarse tile everywhere, and Blossom Valley's pink-on-pink with a lead tree that reads as flat slabs (the Art Director's point). Several of those are decisions for you (section 9), not polish I can finish alone; I stopped after one fix round and the council, as the scoring rules ask.

## 2. What was built

| Area | Parts | Instances | Point lights | Particle emitters | Texture instances | Budget warnings |
|---|---|---|---|---|---|---|
| Surface hub (`World.Surface`) | 3,614 | 4,375 | 0 | 0 | 250 | none |
| Blossom Valley (`World.Biomes.B01_BlossomValley`) | 1,865 | 2,304 | 5 | 16 | 197 | none |
| Crystal Falls (`World.Biomes.B02_CrystalFalls`) | 2,465 | 3,006 | 5 | 19 | 221 | none |
| Shared (`World.Shared`: elevator rail, depth ruler) | 58 | 68 | 0 | 0 | 0 | none |
| **The built world** | **8,002** | **9,755** | | | | |

Measured with the toolkit's `budgetReport(root, "mobile")` and `Checks.count`; the total also counts the two biome folders, so the rows add up to 9,753. The skill's rule of thumb is 3,000 to 10,000 instances for one dressed zone; each area is one zone. No light casts shadows. Not counted: the kits in `ReplicatedStorage.WorldKit` (`Surface`, `BlossomValley`, `CrystalFalls`), the test objects under `World._Test` (43,593 instances, nearly all CP1's test scenes, plus this phase's test floor and dummy; never part of the handoff) and the old `_Archive_OldWorld` (1,082 instances).

**The hub** (568 studs across): the pit with a plank rim walk, a hazard lip, six wooden stairways and three blue diving boards; the Dig Tower at north with the biome map (one big word per row: BLOSSOM and CRYSTAL named, the rest "? ? ?"); 12 stalls after your concept pictures 13 and 14, all on one build, told apart by stripe colour, sign, a floating icon and the props in front (a scale and coins at Sell, an anvil and a brazier at Upgrade, a pet bed at Pets); 6 identical plots on darker paddock grass with a gate, a flag, a podium, a pond, animal spots and two expansion steps roped off in yellow; a ring path and six plot paths in the plots' colours; lawns, a park ring, the boundary cliff with our tile, hills and block clouds.

**Blossom Valley**: three terraces of blush stone with green caps; the Great Blossom Tree (lead, 104 studs) with five pink crowns up to a tiled ceiling; the Lantern Pagoda, the Moon Bridge Gate and the Waterwheel House; three waterfalls and a vine curtain; round windows, alcoves, carved stairs and banners on the back wall; 10 blossom crowns and 19 paper lanterns under the ceiling (the keep-out zones over the landing and round the lead tree skip the rest of the configured 14 and 26); far mountains and pagodas on the backdrop; falling petals.

**Crystal Falls**: a wide lower terrace and a shelf of dark teal rock; four crystal pillars of different thickness from floor to ceiling; the Glimmer Crown (lead) hanging on three pale chains, with spires on its band and 13 crystal strands reaching down to about 14 studs above the terrace, a shaft of light through them into a glowing pool; the Twin Falls Arch, the Geode Hall and the Crystal Organ; three glowing waterfalls; veins, crystals in rock sockets and alcoves on the walls; a tiled leaf ceiling with glowing crystal clusters; spire silhouettes on a lilac haze; dragonflies and drifting motes.

**Shared**: the elevator rail and the depth ruler down the notch at north (plates every 64 studs), and in each biome a landing deck with the biome's name under the ceiling.

**Ambience**: `BiomeAmbience` (three presets as data) and the one runtime script, `BiomeAmbiencePreview`, which blends them by camera depth across each 8-stud transition band.

## 3. Key screenshots

All in `art/world/screens/cp2/` (100 fixed shots plus 2 swatch pictures; the list and every camera are in `art/world/shots.json` v007, generated from `gen/ShotList.luau`; any shot can be taken again with `Dev.actions.cp2shot(index)`).

| Look at | File |
|---|---|
| A new player's first view | `WCP2_hub_gate_v001.jpg`, phone: `WCP2_phone_hub_gate_v001.jpg` |
| The rim with Blossom Valley open below | `WCP2_hub_rim_deep_v001.jpg`; leaning out over the rim: `WCP2_hub_rimdown_SE_v001.jpg` (Blossom Valley), `WCP2_hub_rimdown_SE_b02_v001.jpg` (open down through Crystal Falls) |
| The Dig Tower and its biome map | `WCP2_hub_tower_v001.jpg` |
| The whole hub | `WCP2_hub_thumbnail_deep_v001.jpg`, `WCP2_hub_plan_v001.jpg` |
| Stalls after pictures 13 and 14 | `WCP2_hub_stall_sell_v001.jpg`, `_upgrade`, `_pets`, `_spare` |
| A plot | `WCP2_hub_plot_v001.jpg` |
| Blossom Valley, first sight and the lead | `WCP2_b01_top_level_S_v001.jpg`, `WCP2_b01_middle_raised_S_v001.jpg`, `WCP2_b01_bottom_raised_S_v001.jpg` |
| Crystal Falls, first sight and the lead | `WCP2_b02_top_level_S_v001.jpg`, `WCP2_b02_middle_raised_S_v001.jpg`, `WCP2_b02_bottom_raised_S_v001.jpg` |
| Crystal Falls, the arch and the organ | `WCP2_b02_middle_raised_W_v001.jpg`, `WCP2_b02_bottom_raised_N_v001.jpg` |
| Phone size (iPhone 7 in Studio's device simulator: its 16:9 shape only, no taller phone) | the 13 files `WCP2_phone_*` |
| Scale against an R15 avatar | the 9 files `WCP2_scale_*` |
| The partly dug test | looking straight up: `WCP2_partlydug_hole40_up_v001.jpg`, `WCP2_partlydug_hole12_up_v001.jpg`; the player's raised view under the 40-stud hole: `WCP2_partlydug_hole40_raised_v001.jpg` |
| Without shadows, and at graphics quality 1 | `WCP2_hub_gate_noshadow_v001.jpg`, `WCP2_hub_gate_quality1_v001.jpg`, `WCP2_b01_bottom_raised_S_quality1_v001.jpg`, `WCP2_b02_bottom_raised_S_quality1_v001.jpg` |
| Our tile as a custom material, beside the Texture overlay | `WCP2_material_swatch_front_v001.jpg`, `WCP2_material_swatch_top_v001.jpg` |

Notes on the pictures: the phone pictures are saved at 1000 x 562 by the capture tool; the simulator drew them at 667 x 375, so text on a real small phone is a third smaller than in the files. The "raised" views tilt the look up without moving the camera, which a Roblox camera would do; the scale pictures use the real orbiting camera instead. The object on the far horizon of some hub views (left edge of the thumbnail) is CP1's test hub `R64_6plots_v6`, 4,000 studs away; it is not part of the world. The first set of pictures, taken before the review fixes, was replaced; the first review's findings (`research/cp2_review_v001.md`) refer to that set. Shots 14 (taken again), 99 and 100 come from after the council and a claim check of this report; no reviewer has seen them.

## 4. What passed

All Measured in Studio on the final build (`Dev.actions.checks(true)`; the code is `gen/WorldChecks.luau`).

| Check | Result |
|---|---|
| Parts inside the dig cylinder (`Checks.digCylinder`) | 0 in Surface, 0 in Biomes, 0 in Shared |
| Unanchored parts | 0 |
| `HubTests.check` | clean: audit 0, overlaps between groups 0 (decor included), masts near stairs 0 (nearest step 2.01 studs), stall parts in a plot path 0, path stripes over a stairway 0, tower foot points without ground 0 of 20, layout faults 0, plots identical (largest difference 0.0000), budget warnings none |
| Every hub prop against every other, decor included | 0 overlaps |
| Hub markers | 6 plots and 12 stalls with full sets; 1 `ElevatorStop` at the tower |
| Shared | audit 0; `DepthPlate` 4 of 4; surface `DigVolume` 1 |
| Blossom Valley | budget no warnings; audit 0; props against props 0; `AnimalSpot` 12, `BiomeLanding` 1, `BiomeNameplate` 5, `DigVolume` 1, `ElevatorStop` 1, `PitBoundary` panels 27 |
| Crystal Falls | budget no warnings; audit 0; props against props 0; the same marker counts |
| The checks themselves | 7 planted failures, 7 found (a part in the dig cylinder, an unanchored part, a prop inside a stall, a floating prop, a missing tag, a changed plot, a missing claim pad) |
| Rebuilding from the repo | after the crash (section 12) every area came back with identical part and instance counts |

Deliberate exceptions, counted on the final build (`research/cp2_measurements_v001.txt`, section 11; not every exemption line in the generators carries a comment): `LF_AllowFloat` on 132 pieces that hang, sit on a wall or fly (at the hub 11 clouds and 6 mast flags; in the biomes the alcoves and their animal spots, wall stairs, windows, banners, wall crystals, the ceiling dressing, the vine curtain and Blossom Valley's three waterfalls, the landmark lights, dragonflies, motes and petals, the landing's trim, glow strips, rails, lamp and name signs, the backdrop silhouettes; in Shared the elevator rail and the depth ruler); `LF_AllowBury` on 6 (the hub's three diving boards, and Crystal Falls' two waterfalls and Twin Falls Arch, which stand on two levels); `LF_AllowOverlap` on 96 (the hub's 6 mast feet and 24 prompt pads; in each biome the landing's 4 hang posts, 3 rails and 7 rail posts, the elevator stop and vendor pads, the four terrace animal-spot pads and the 4 landmark lights; in Blossom Valley the two footbridges' decks and posts, which stand in their ponds on purpose; in Crystal Falls the four mote emitters). Crystal Falls' two waterfalls and its arch carry both ground exemptions, so no automatic test checks whether they meet the ground; I checked them by eye in the pictures only.

The checks found real faults on the way, which is why I trust them: 34 overlapping prop pairs in the first build of Blossom Valley, 12 findings in the first build of Crystal Falls (crystal bases touching in five clusters, a leaf slab through the crown's chains, three props under the landing deck, and three two-level models read as buried) and 3 pairs after the review fixes moved two pillars into tree groups (the raw lines are in `research/cp2_measurements_v001.txt`, sections 1 and 10). Blossom Valley's pairs, the pillar pairs and 9 of Crystal Falls' 12 findings were fixed in the config, except two of Blossom Valley's pairs: its footbridges stand in their ponds on purpose and are marked so in the config's kit. The other 3 Crystal Falls findings, the two-level models, were exempted in `Biome02.luau` as above.

### Walk times on the built hub (Measured, `gen/PlayTests.luau`; on the hub before the review fixes, which changed no walkable surface)

A real character at WalkSpeed 16, on paths computed by Roblox's PathfindingService without jumps, from each plot's gate; time runs from the first step until it is within 2.5 studs of the goal. "Nearest" and "farthest" stall are chosen by path length to each stall's nearer prompt pad. The brief names the `character_navigation` tool for these walks; I used PathfindingService with a server-owned character instead, so every route is found the same way, and did not cross-check a route with the tool.

| Route (target) | Plot 1 | Plot 2 | Plot 3 | Plot 4 | Plot 5 | Plot 6 |
|---|---|---|---|---|---|---|
| Gate to the pit rim (5 s) | 4.17 s | 4.15 s | 4.15 s | 4.15 s | 4.18 s | 4.17 s |
| Gate to the nearest sell stall (8 s) | 2.52 s | 5.88 s | 2.52 s | 5.88 s | 2.52 s | 5.90 s |
| Gate to the farthest stall (20 s) | 17.07 s | 16.67 s | 17.66 s | 17.55 s | 16.67 s | 17.68 s |

All 18 pass and every route arrived, at 15.9 to 16.0 studs a second. The worst route took 15.90 s on CP1's greybox and takes 17.68 s on the built hub, but the methods differ (CP1 walked computed shortest routes with a script; these walks follow PathfindingService), so the 1.8 s is not all props and stalls. Two things I found on the way: Studio throttles an unfocused window to about 15 frames a second, and a character simulated by that client walked at 9.3 to 9.8 studs a second (the test now lets the server own the character); and with jumps allowed, the planner climbs onto a stall's pit counter (3.4 studs) through the stall's open side, where the character got stuck. A player could do that too; it does not block a route.

### The lighting preview (Measured, play test)

The camera was moved to 12 heights from 40 studs above the surface to the bottom of Crystal Falls, and Lighting, Atmosphere, ColorCorrection and Bloom were compared with what a copy of the same blend formula (`gen/PlayTestsClient.luau`) computes from the presets and the zone heights: every value as expected at every height, largest difference 0.03 (colour channels counted in steps of 1/255 and numbers in hundredths; tolerance 2). This shows that the script applies its formula at each height, not that the formula gives the right look; that is what the pictures are for. The blend runs across each 8-stud band (for example Ambient at 4%, 50% and 96% of the way at heights -17, -20 and -23); `GlobalShadows` switches at the band's middle.

### Scene numbers in Studio (Measured, desktop, play test)

| View | Draw calls | Triangles |
|---|---|---|
| Hub, plot 4's gate | 83 | 23,668 |
| Hub, the whole hub from above | 80 | 39,344 |
| Blossom Valley, bottom, looking S / N | 33 / 36 | 10,239 / 10,945 |
| Crystal Falls, bottom, looking S / N | 33 / 32 | 13,007 / 11,077 |

Far under the phone rule of thumb (300,000 to 600,000 visible triangles; a few hundred draw calls). Measured before the review fixes, which changed the part counts by about 2% at most (Blossom Valley 1,902 to 1,865 parts). The frame rate read 15 everywhere because Studio throttles a window in the background; it says nothing about a phone.

### View shares (Measured, `gen/BandTests.luau`, fine grid: rows 0.5, columns 1)

Share of a biome's wall faces in line of sight from the pit centre. Only the shell, the floors and the plug block a ray; landmarks and props do not.

| Biome | Floor | Whole band | Lead | Other landmarks | Hanging | Flow | Backdrop |
|---|---|---|---|---|---|---|---|
| Blossom Valley | top | 24.6% | 20% | 0% | 71% | 0% | 70% |
| | middle | 56.9% | 69% | 49% | 100% | 47% | 81% |
| | bottom | 66.5% | 100% | 93% | 100% | 87% | 36% |
| Crystal Falls | top | 21.7% | 57% | 8% | 96% | 3% | 40% |
| | middle | 58.9% | 94% | 61% | 100% | 46% | 100% |
| | bottom | 85.6% | 100% | 97% | 100% | 86% | 74% |

The greybox stand-in of CP1 gave 23 / 47 / 61% for the whole band. A lead that hangs from the ceiling (Crystal Falls) is seen far earlier than one that grows up to it (Blossom Valley): 57% against 20% on entering. Blossom Valley's hanging lanterns were seen 54% from the top floor before the review fixes shortened the longest ceiling-lantern strings to 14 studs; now 71% (one lantern of the lead tree still hangs on a 16-stud string).

### The partly dug test, repeated on the real biomes (Measured)

| Eye on the middle floor | Blossom Valley seen | Crystal Falls seen | Blossom Valley seen from Crystal Falls |
|---|---|---|---|
| The whole pit open | 56.9% | 58.9% | 6.7% |
| Under a plug with a hole 40 studs wide | 0.0% | 0.0% | 0.0% |
| Under a plug with a hole 12 studs wide | 0.0% | 0.0% | 0.0% |

The same finding as at CP1, now on built biomes: the galleries exist only for a player whose floor spans the pit. Your decision (an own full-width floor per player) is what makes this world visible. The pictures say the same. Looking straight up either shaft from Blossom Valley's middle floor shows only the opening: a flat red plane round a disc of sky, no shaft wall (the Skeptic: "The hole12 test picture shows only flat red"). The player's raised view in the 40-stud shaft is one flat red frame, the plug's side (the plug is a plain block in the dig colour). The raised view in the 12-stud shaft cannot be taken: that camera stands 12 studs off the axis, inside the plug. Taken in Crystal Falls, the first pictures came out black (next section).

### The biome map from the plots (Measured, `HubTests.mapSight`)

| From | Eye | Rows of 11 clear |
|---|---|---|
| Spawn pad, every plot | follow camera | 11 of 11 (least-seen row 93% at plots 2 and 5, behind the Gear and Sell stall signs) |
| Spawn pad, plots 2 and 5 | head | 7 of 11 (the same two signs) |
| Spawn pad, plots 1 and 6 | head | 10 of 11 |
| Rim, plots 2 to 5 | head and camera | 11 of 11 |
| Rim, plots 1 and 6 (beside the tower) | head / camera | 3 of 11 / 6 of 11 (the known limit of 6 plots) |

### Streaming (Measured, play tests)

The streaming properties took a write from the Studio MCP (the docs say game scripts cannot set them): `StreamingEnabled`, `StreamingMinRadius`, `StreamingTargetRadius`, `StreamOutBehavior` = Opportunistic, `StreamingIntegrityMode` = PauseOutsideLoadedArea. `ModelStreamingBehavior` (Improved) could not be written ("not a valid member of Workspace"); set it in Studio's Properties panel if you want it.

The character stood still; the client's parts were counted 15 to 20 seconds later. Runs A to C: on the bottom floor of Crystal Falls next to its south pit wall. Run D, after the claim check, on the final build: on Blossom Valley's top floor, to see the band below.

| Run | Radii (min / target) | Character | Hub (3,614) | Shared (58) | Blossom Valley (1,863; D 1,865) | Crystal Falls (2,463; D 2,465) | Crystal Falls' far wall (120) |
|---|---|---|---|---|---|---|---|
| A | 64 / 64 | Crystal Falls, bottom | 0 | 0 | 0 | 846 | 2 |
| B | 320 / 1024 | Crystal Falls, bottom | 3,614 | 58 | 1,863 | 2,463 | 120 |
| C | 320 / 320 | Crystal Falls, bottom | 3,534 | 58 | 1,863 | 2,463 | 120 |
| D | 320 / 320 | Blossom Valley, top | 3,614 | 58 | 1,865 | 2,465 | 120 |

So streaming distance counts height (Blossom Valley, 121 studs and more above, was not loaded at 64); with both radii at 64 the far wall of the player's own band was lost (2 of its 120 parts loaded); and a minimum of 320 alone keeps the far wall, the band above and the band below loaded. The place's default (minimum 64, target 1024) was not run. **Chosen and saved in the world place: minimum 320, target 1024, Opportunistic stream-out, PauseOutsideLoadedArea.** Not measured: loading while a player moves down the pit, the memory a 320-stud guaranteed radius costs on a phone, and teleports (a fast-travel script must call `RequestStreamAroundAsync` before it moves a player).

### The custom-material test (Seen)

Our grey tile as a `MaterialVariant` darkens the part colour (the variant multiplies it), draws on wedges and cannot be offset, so the world keeps the Texture overlay. The test swatch and its two MaterialVariants were lost in the crash (section 12; they had not been saved) and are not in the place; the two pictures remain (section 3).

## 5. What did not pass, or was not run

- **The quality bar.** A blind council of three scored the slice 5.8 of 10 on the world rubric (bar 8.5); see section 11.
- **The hub with 8 plots fails one check.** The brief says the layout must also work with 8 plots, so the real hub was built and checked with 8: it passes every hub check except the toolkit audit, which reads the Dig Tower as 0.40 studs above its support, although its legs stand as in the 6-plot hub. I did not find the cause (`research/cp2_measurements_v001.txt`, section 8b).
- **The partly dug pictures show no gallery.** The brief asks for what a player sees in each hole. Under the 40-stud hole the player sees a flat wall of dirt; under the 12-stud hole only the straight-up view exists, and it shows the opening only (section 4).
- **Crystal Falls' dig blocks are near-black on a wall.** Its dig colour (`#0C302D`, from the bible) is so dark that the sides of a dug shaft render black under the biome's light (the first partly dug pictures, taken there, were black frames with a white dot). Wherever players see dug edges in that biome, the scripting session will need a lighter dig colour, more ambient light, or a light on the player.
- **Not run:** anything on a real phone (frame time, memory, heat, how text reads); the `roblox-performance-audit` skill the brief asks for at each checkpoint (the budget reports, scene numbers and streaming tests in section 4 cover part of it; frame time, the part that matters, needs a phone); the ambient effects' sleep when far (needs a second runtime script, see section 6); sound; a cross-check of a walk route with `character_navigation`; a picture review of shots 91 to 100 (taken after the review); a phone shape taller than 16:9.
- **Picture review findings still open.** I did not mark each of the 93 findings in `research/cp2_review_v001.md` as fixed or open; section 12 lists what was fixed, and many of the rest are still visible. Examples: the rim masts stand beside each plot path where players stop (CP1 asked for them so the pit reads from a gate); every stall is labelled twice, a short icon word and a longer board ("PETS" over "Pet Shop Here"); the story groups on the terraces repeat in an even rhythm round the ring instead of forming distinct places; the biome nameplates are too small to read from the dig floor on a phone (the brief plans a banner on entering a biome for the scripting phase); the floor of a level view fills about half the frame at the top of each band, so first sight is a strip; Blossom Valley's lead tree shows only its flat top crown from the top floor; the tower's crown is cut off at the top of the gate view; the near-white spawn square; the seam in the stall awnings; the untextured backdrop hills; Crystal Falls' crown washing out at graphics quality 1; falls cut off by the frame; Crystal Falls' nameplates, which still render black (their plate colour, 10, 34, 40, was not lightened).
- **CP1's test scenes are visible from the hub**: `World._Test.SizeTests.R64_6plots_v6` and the hubs behind it, 4,000 studs west, show on the horizon. They are not mine to move (section 9).

## 6. What is stubbed

- **No gameplay scripts.** Digging, animals, shops, plots, fast travel: nothing runs. The world carries markers only (CollectionService tags `DigVolume`, `PitBoundary`, `PlotClaimPad`, `PlotOwnerSign`, `PlotDisplay`, `PlotAnimalSpot`, `PlotSpawn`, `PlotExpansion`, `StationPrompt`, `StationNPC`, `ElevatorStop`, `BiomeLanding`, `BiomeNameplate`, `DepthPlate`, `AnimalSpot`, and my own `BiomeMapRow` and `AmbientEffect`).
- **Nothing moves by script.** The waterwheel does not turn, the Crystal Organ does not light up pipe by pipe, dragonflies and clouds hang still. Motion comes from 35 particle emitters only (water drops, mist, petals, sparkles, motes).
- **Ambient effects never sleep.** Each emitter's host is tagged `AmbientEffect`; the script that puts far ones to sleep would be a second runtime script, which the brief rules out.
- **The elevator is scenery**: a rail, a cage in the notch and a stop marker on each landing.
- **No NPCs, no sounds.** Each stall has an unseen `StationNPC` marker.
- **Texts are placeholders set at build time**: nameplates, depth plates, stall signs, owner signs, the biome map.
- **The pit ends in nothing under biome 2.** The bottom cap is Phase 4.
- **Other players' floors** (the glass look of CP1) are not built; they are a scripting matter.
- **The test dig floor and the dummy** are under `World._Test` and are not part of the world. The partly dug test's plug (`World._Test.PartlyDugPlug`) exists only while a test or shot runs; it was removed before saving.

## 7. Numbers that want your eye

Each is a value in `gen/WorldConfig.luau` or `gen/BiomeAmbience.luau`, except the bible's Neon scales, which live in the generated `gen/BiomePalette.luau` (edit `bible_data_v002.json` and re-run `bible_build.py`); change it and re-run the generator.

| What | Where | Now | Why you might change it |
|---|---|---|---|
| Blossom Valley's light | `BiomeAmbience.presets.BlossomValley` | ambient 232, 214, 208; brightness 0.9; haze 1.2 | tuned by my eye on a desktop, not on a phone |
| Crystal Falls' light | `BiomeAmbience.presets.CrystalFalls` | ambient 150, 168, 188; bloom 0.8 at threshold 1 | how dark is "dark, never gloomy" is your call |
| Glow strength | `Hub.neonScale`, the bible's Neon scales (`BiomePalette`), `B02.colors.waterNeon` | 0.65; 0.5 and 0.65; water dimmer than the glow | the falls were clipped flat cyan at full glow |
| Stall icons | `Hub.icon`, `Surface.iconDistance` | 3.4 studs tall, 25.5 studs up, seen within 110 studs | CP1 sized them in pixels; they crowded a phone's sky |
| Stall size and awning | `Hub.stall` | posts 9 and 13.5 tall, 5 stripes | after pictures 13 and 14 |
| Prop density | `B01.groups` / `placements`, `B02.groups` / `placements` | 31 and 36 story groups | more or fewer groups per terrace |
| Ceiling dressing | `B01.canopy.count`, `B01.lanterns`, `B02.hanging`, `B02.canopy` | configured 14 crowns and 26 ceiling lanterns on strings of up to 14 studs (10 and 19 placed); 26 crystal clusters and 22 leaf slabs (19 and 15 placed) | fewer read calmer, more read richer |
| Landmark sizes | `B01.lead` ..., `B02.lead` ... | lead about 100 studs | decided at CP1; the others are 35 to 67 (the Waterwheel House 35, the Crystal Organ 67 with its glowing tip) |
| Lights | `<landmark>.light`, `Shared.landingLight` | 4 landmark lights and the landing light per biome, range 30 to 56 | the brief allows 8 to 12 |
| Particle rates | `B01.fall`, `B01.petals`, `B02.fall`, `B02.motes` | 2 to 7 a second per emitter | cheap now; more reads as richer |
| Tile strength | `Config.Tile`, the bible's `tile` per biome | soft 15%, strong 26% | the draft look you did not object to |

## 8. What I would change

1. **Make the dig floor part of the composition.** It is half of every level view; all three council seats read it as empty and two of the three as too coarse, Blossom Valley's floor as too saturated and Crystal Falls' as too dark. A calmer floor (less saturated, a softer pattern) with things on it (ore glints, animals, other players' glass floors) will do more for the score than anything on the walls. The look of the dig blocks belongs to the scripting session, but it should be set now (decision 2).
2. **Raise first sight.** Hang the biggest, brightest pieces where a level camera on the top floor sees them (10 to 16 studs under the ceiling, rings 64 to 90), and give each lead landmark a shape at eye level from the top floor: Blossom Valley's top crown is an edge-on bar there.
3. **Give Blossom Valley a value structure.** Darker walls or ceiling so the blossom is the lightest thing in view, and lead-tree tiers that read as a tree from below (rounded clumps, not plates).
4. **Name the biome on screen, not on the wall.** The nameplates cannot be read from the dig floor on a phone at any size that fits the transition band; the banner on entering a biome that the brief already plans for scripting is the fix.
5. **Turn the even rhythm of story groups into three to five distinct places per biome**, with empty ground between them.
6. **Fewer competing hues at the hub**: stall groups, plot colours and the biome map all fight; I would keep the plot colours and the map and tone the stall stripes down to two families.
7. **If the art moves to Blender, keep this structure.** The generated hub, shells, terraces, slots, markers, checks, ambience and streaming are independent of how a prop is made; meshes would replace the busiest part groups (the 12 stalls alone are 1,023 parts today).

## 9. Decisions for you

1. **The quality bar.** The slice scores 5.8 (bar 8.5). My recommendation: do not approve it as the bar; approve the structure (hub layout, slots, shells, terraces, markers, checks, ambience, streaming) and decide items 2 to 4 before more art goes in.
2. **The dig floor's look.** Keep the bible's dig colours, or a calmer, less saturated floor with a finer pattern? Crystal Falls' dig colour (`#0C302D`) also renders near-black on any dug wall (section 5). Recommendation: calmer floors; I would update the bible's dig blocks for all ten biomes.
3. **Parts or Blender.** Today you asked the CP1 session to model the stalls and a rebirth landmark in Blender, and to "build the world in Blender also". This slice is parts and one tile texture, as the brief asked. (a) Keep the generated structure and swap props and landmarks for Blender meshes as they arrive (my recommendation: the checks, markers and budgets carry over), or (b) rebuild everything in Blender.
4. **Blossom Valley's lead tree.** The bible's design (five flat crowns widening upward) reads as stacked slabs to the Art Director seat, and one picture reviewer saw its top crown as an edge-on bar from the top floor; the Player Advocate found the tree a clear hero. Keep it, or redesign it as a rounded canopy? Recommendation: redesign the crowns as rounded clumps (section 8, item 3), keeping the tree's height and place.
5. **Biome names and themes.** Approve Blossom Valley and Crystal Falls as built, or send frames 3 to 5 and I check them for closeness to the reference game. Recommendation: leave both unapproved until the frames arrive, as the bible says; the names appear only in placeholder texts (nameplates, the biome map), which a rebuild changes.
6. **Streaming.** Keep minimum 320 / target 1024 (now saved in the world place), or make the biome shells persistent instead (that needs the shells grouped as models)? `ModelStreamingBehavior` needs setting by hand either way. Recommendation: keep 320 / 1024, set `ModelStreamingBehavior` to Improved by hand, and measure memory on a phone before changing either.
7. **CP1's test scenes and the old archive.** `World._Test` holds 43,593 instances, nearly all CP1 tests, and `_Archive_OldWorld` (1,082 instances) sits in the same place; one CP1 test hub shows on the hub's horizon. Delete them, or move them to ServerStorage? I will not touch them without your yes. Recommendation: move them to ServerStorage now (that takes them off the horizon and loses nothing) and delete them once Phase 3 no longer compares against CP1.
8. **Tile ownership.** If a group owns the game, the four tile images need uploading again to the group (the files are in `art/world/textures/`).

## 10. Limits carried forward

- With 6 plots, the two plots beside the Dig Tower read 3 of the biome map's 11 rows from their rims (6 through the follow camera).
- The round wall cuts 108 of 856 dig cells on a layer; the dig mechanic needs a rule for them.
- View shares on the default sample grid are good to about 4 points; the numbers above are on the fine grid.
- No bunting over the pit: it has no place that hides no row of the biome map.
- Names and themes of both biomes are **not approved**: frames 3 to 5 of the reference game never arrived, and you said to build without them. Anything too close to the reference game is redone once you send them.
- Wall details of Blossom Valley are placed by ring and angle, so away from the middle of a wall side they stand up to 1.1 studs off the flat face (at 128 studs' distance I could not see it). Crystal Falls and every later biome snap to the face (`BiomeBuild.onWall`).
- Everything was judged on a desktop screen and in the phone-size simulator. Nothing ran on a real phone.

## 11. The review

**How it was scored.** `/lihfolk:council`, Standard tier: three blind seats (Art Director, Player Advocate, Skeptic) in parallel, each given only `research/cp2_council_evidence_v001.md` (the question, the world rubric with its four hard gates, 31 named pictures and the measured numbers as claims to doubt) and the picture folder; the score is the median per criterion (the quality-score rule for a pass decision). One error in that sheet: it gave the phone pictures as 667 x 375, but the files are 1000 x 562, so the seats saw phone text about 1.5 times larger than a real small phone shows it, and their phone legibility marks are optimistic (the W1 median stays 1). Before the council, five blind reviewers, one area each, read the 90 pictures that existed then (93 findings, `research/cp2_review_v001.md`); the eight scale shots 91 to 98 were taken afterwards and never had a picture review. The fixes in section 12 were built and re-shot; the council saw the fixed pictures. The seats' answers, condensed, are in `research/cp2_council_v001_raw.txt`.

| Criterion | Weight | Art Director | Player Advocate | Skeptic | Median |
|---|---|---|---|---|---|
| W1 Composition and focal point from the player's view | 3 | 1 | 2 | 1 | 1 |
| W2 Navigation readability | 3 | 1 | 1 | 1 | 1 |
| W3 Style cohesion | 2 | 1 | 1 | 1 | 1 |
| W4 Lighting and atmosphere | 2 | 1 | 2 | 2 | 2 |
| W5 Detail density | 1 | 1 | 1 | 1 | 1 |
| W6 Scale against the R15 avatar | 1 | 1 | 2 | 1 | 1 |
| **Score** (10 x sum of weight x points / 2, over 12) | | 5.0 | 7.5 | 5.8 | **5.8** |

The Art Director's own verdict says "about 5.8"; its points give 5.0 by the rubric's formula. Hard gates: all four pass for the Art Director and the Player Advocate; the Skeptic failed the gate "decoration without collision" because the evidence did not show it (its words: "Collision of decoration is not evidenced"). I measured it afterwards, and again on the final build: no decoration collides anywhere, and CanTouch is off on every part (`research/cp2_measurements_v001.txt`, sections 7b and 11).

**What reads well** (their words, condensed): the first view from the spawn pad (the tower centred at the end of the path between two stalls); Crystal Falls' raised view and mood (dark but tinted, the crown as a clear hero); the two biomes feel clearly different; the avatar's scale at the stalls.

**What holds it back** (their top fixes, merged; each was raised by at least two seats unless marked):
1. The level view on entering a biome is about half empty dig floor, with the landmark small.
2. The floors carry the strongest saturation, and one large tile covers every surface; it reads as wallpaper and makes the avatar look small.
3. Inside a biome nothing says where to look or what lies deeper; the nameplate is too small to read on a phone.
4. Blossom Valley has no value structure (pink on pink on pink), and its lead tree reads as flat slabs (Art Director).
5. Density is uneven: empty floors and hub flats, crowded ceilings.
6. The hub has many saturated hues competing, and pale sign panels (Art Director).

**After the council** I added the collision evidence and the landing's tiled underside with a glowing edge (two picture reviewers had found the underside flat and unmarked from below; one wrote "nothing says to stop here"), re-ran every check and re-shot the 18 north-facing and straight-up views (15 of them show a landing; two replaced, under the same names, pictures the council had scored). After a claim check of this report I took the rim-down view again (shot 14, now leaning out over the rim) and added shots 99 and 100. I did not run a second scoring round: the fixes that would move W1 to W3 are decisions 2 to 4. The result is logged in `.lihfolk/ledger.jsonl`.

## 12. What I changed in the place, and what I did without asking

**Built** under `Workspace.World`: `Surface`, `Biomes.B01_BlossomValley`, `Biomes.B02_CrystalFalls`, `Shared`; their markers in `World._Markers` (`Surface`, `B01_BlossomValley`, `B02_CrystalFalls`); kits in `ReplicatedStorage.WorldKit`; the generators in `ServerStorage.WorldGen` (you said keep them).

**The one runtime script**: `StarterPlayerScripts.BiomeAmbiencePreview`, with its data in `ReplicatedStorage.WorldAmbience` (`BiomeAmbience`, `BiomeZones`).

**Settings**: `Workspace.FallenPartsDestroyHeight` from -500 to -2,500 (the built world reaches -272, ten biomes reach about -1,300); streaming switched on with the values in section 4 (it was off); Lighting holds the Surface preset (what the editor shows; the preview sets it while playing); `HttpService.HttpEnabled` on only while loading the generators from a local file server, off in the saved place.

**Uploads**: the four tile images, with your permission (ids in `WorldConfig.Tile`).

**Test objects** under `World._Test`: `TestFloor` (the dig floor stand-in, saved at -4) and `Dummy` (an R15 for the scale shots, parked at (2000, 3, -5400)); the partly dug test's `PartlyDugPlug` was made for each test and shot and removed afterwards. CP1's test scenes are untouched.

**The review fixes** (after the first 93 picture findings): the biome map shows one big word per row (dark text on light rows); stall icons sized in studs and hung 25.5 studs up; the Sell and Upgrade stalls got their own props (a scale and coins; an anvil and a brazier: three new kit props); darker paddock grass; the expansion plates are unseen markers with chunky yellow ropes; stairways in the rim's plank colours; blue diving boards. Blossom Valley: the ceiling tiled and a step darker; the loose branch bars removed; a configured 14 crowns instead of 20 (10 placed), clear of the lead tree's top; no ceiling lantern longer than 14 studs; dark rail posts on the gate; white clouds; solid carved stairs. Crystal Falls: no near-black colours except the nameplate plates (10, 34, 40), which still render black; the ceiling tiled; dimmer Neon water, a light rock lip with foam at each fall's source; the crown on thick pale chains with glowing links, diamond jewels and four spires; pillars at uneven angles and thicknesses; wall crystals in rock sockets. The test floor uses each biome's own tile strength. Two shots moved: the rim-down view to 135 degrees (at 180 it stood over a diving board; at 135 it still showed mostly rim, so after the claim check the camera leans out over the rim) and the partly dug pictures to Blossom Valley looking up. After the council: the landings' tiled underside and glowing edge. After the claim check: the last stud sizes written in the generators moved into `WorldConfig` (`Shared.lightBulb`, each fall's `dropInset`), and every generator's status line now says what ran.

**The crash.** The PC slept from 05:02 to 12:47, and the Studio window of the world place crashed on waking. Phase 2 had not been saved yet (my mistake: I meant to save at the end). I rebuilt it from the repo (identical counts, every check passed) and saved it at once. After that I did not save after every pass as I meant to: the file on disk stayed at 14:02, before the map text change, the streaming settings and the landing change, until the claim check caught it; the final state was saved at 15:31. The CP1 file is kept as `studio/versions/DigForAnimals_World_cp1_2026-11-30_0203.rbxl`.

**The autorecovery window.** At about 13:21 the Studio window I had opened for the world place switched to Studio's autorecovery file (`%LOCALAPPDATA%\Roblox\RobloxStudio\AutoSaves\DigForAnimals_World_AutoRecovery_0.rbxl`, the state of 04:37), I believe through Studio's recovery prompt. I left that window as it is and opened the world place in a new window. It can be closed without saving.

**Done on your PC without asking**: opened the world place file in Studio twice (after the crash, and after the switch above); kept the display on during the capture runs with a Windows execution-state request from a background process (no setting changed; it ends with the process); this morning, once moved the mouse pointer one pixel and back to wake the display.

**Not touched**: the published game place; CP1's test scenes; `_Archive_OldWorld`; the Blender session's files.

## 13. Files

- Generators: `art/world/gen/` (`WorldConfig`, `Kit`, `Layout`, `Art`, `HubBuild`, `BiomeBuild`, `Biome01`, `Biome02`, `SharedBuild`, `BiomeAmbience`, `AmbienceTools`, `BiomeAmbiencePreview.client`, `WorldChecks`, `BandTests`, `PlayTests`, `PlayTestsClient`, `Shots`, `ShotList`, `Dev`, `_load`, and the CP1 modules).
- Documents: this report; `art/world/BIOME_BIBLE.md` (as-built notes for biomes 1 and 2; the CP1 text is `versions/BIOME_BIBLE_v002.md`); `art/world/shots.json` v007 (v005 and v006 in `versions/`); `art/ART_LOG.md`.
- Evidence: `art/world/screens/cp2/`; `art/world/research/cp2_review_v001.md` (the first picture review), `research/cp2_council_evidence_v001.md` (what the council was given), `research/cp2_council_v001_raw.txt` (the council's answers), `research/cp2_measurements_v001.txt` (the raw Studio output behind every number), `research/cp2_claim_check_v001.json` (a check of this report's claims by four agents: 59 findings, all answered in this version).
- The place: `art/world/studio/DigForAnimals_World.rbxl`; the CP1 version is `studio/versions/DigForAnimals_World_cp1_2026-11-30_0203.rbxl`.
- Vault notes written: `Memory/Projects/Dig for Animals (memory).md`, `Projects/Dig for Animals/Dig for Animals - World CP2 (vertical slice).md`, `Memory/Reference/LihFolk library lessons.md`, `Memory/Memory Index.md`.
- Vault notes used: in the project vault, `Memory/Memory Index.md`, `Dig for Animals (memory)`, `LihFolk library lessons` and the World CP1 note; in the LihFolk vault, "Instance Streaming", "Level of Detail and Model Streaming", "Developer Console and Stats", "Draw Calls", "Art Budgets - Triangles Draw Calls Memory", "Rendering Performance", "Lighting Technologies and Settings", "Stylized Lighting Recipes", "Lighting Mood and Time of Day", "Particle Emitters In Depth", "ParticleEmitter - Engine Reference Card" and "Engine Limits, Quotas and Defaults - Cheat Sheet" (through a lookup agent), and the world rubric and council method of the LihFolk skills.
