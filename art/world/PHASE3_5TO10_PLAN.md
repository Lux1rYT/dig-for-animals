# Phase 3, biomes 5 to 10 (CP3b, CP3c, CP3d)

Started 2026-12-02 after Max chose "Biomes 5-10" on the CP3a report. Owner: the world session.

**Status: on hold, 2026-12-02.**
- **Why:** Max, through the master chat, answered "Yes, run the test" on the map-direction question (vault: `Dig for
  Animals - Map Direction (vertical vs horizontal)`). The game-code chat captures four looks of the player's own
  floor (V0 today's, V1 dirt and stone with a brown shaded rim, V2 with the shading up the whole wall, V3 a smaller
  floor) in Blossom Valley and Glow Circuit. The world chat scores them blind (Quick tier, W1 to W6), once.
- **During the hold:**
  - nothing for biomes 5-10 is built;
  - the bible entries for 5, 7 and 9 go on, since their themes are the same in every option;
  - Ember Core's spec waits after its critique.
- **If Max picks the dirt floor:** the per-biome dig-floor colours from CP2 go out of use. Keep them in config,
  switched off.
- **Later the same day (master chat):** Max is choosing a new core dig loop. The game-code chat is blocking it out in
  its dev place; nothing changes in the world place. Vault: `Dig for Animals - Dig Concepts (research and ideas)`.
  - **The loop:** the thrown shovel drills its own shaft. It smashes through a dirt crust at the top of each biome,
    falls through the open biome with the banner and a climbing luck number, and stops by Dig Power.
  - **Ending A:** the animal bursts out where the shovel stops.
  - **Ending B:** the player follows and digs by hand on a dirt floor (V1's dirt look goes into the block-out).
  - **For the world, once Max picks an ending:**
    - Ending A needs one dig patch per biome near the lead.
    - Every throw shows every biome from the pit's axis, so pop-in, streaming and simple far art matter more.
    - The crust is the CP3a report's "breakthrough drop", as a show; the reveal camera's role is to be re-decided.
- **Max, later still: every biome has three levels** ("so players ... dont just reach next biome really fast because
  this game is supposed to be a grind game").
  - Each 128-stud band splits into thirds of about 42 studs, gated by Dig Power. The game-code chat owns the rules
    and numbers.
  - The world may want a visible mark per level (a ruler or rail line, a change in wall or terrace).
  - **The built terraces against the thirds** (lines at about +43 and +85 above the band's bottom):
    - Blossom Valley +36 and +88: near both lines.
    - Crystal Falls +64: mid-level.
    - Wafer Cliffs +72: 13 under the upper line.
    - Glow Circuit +52 and +100: 10 and 15 over.
    - So only Blossom Valley lines up. A per-level mark on the ruler and rail is the cheap common answer; specs
      for 5-10 can put terrace edges on the lines from the start.
- **Ground meets the walls** (Max: the dirt floor must connect to the walls). The game-code chat lays dirt from the
  pit's edge to the walls on the client. The world chat's answers to its three questions, through the master chat:
  1. **The north opening** is the elevator notch (8 x 6, every band's full height). Its decor has CanQuery off and
     the terraces are hollow shells, so rays run through. Fix: a solid back panel at the notch's back. Small.
  2. **Terraces on the level lines:**
     - 5-10: small, at spec time.
     - 1-4: Blossom Valley small to medium; Glow Circuit medium; Crystal Falls and Wafer Cliffs large. Together large.
     - Only the lowest terrace meets the pit's edge, so the client's fill still bridges, but flush.
  3. **A bottom cap** under the deepest built band, generated from `BuiltBiomes` (it moves to -656 with biome 5),
     styled as the next biome's crust: small to medium. Later it becomes Phase 4's sealed floor.
  - Max decides what gets built.
- **Max picked the core loop: ending A, Shovel Drop** (master chat, 2026-12-02).
  - The player throws the shovel from the rim. The camera falls with it down the pit's axis past every open biome
    and its three levels, the animal bursts out where it stops, and it is carried back up. The hand dig is retired;
    its code is kept behind a switch.
  - **For the world:** the views that matter most are now the fall along the axis and the stop pose, not the
    standing view from a floor. Pop-in and far art matter, since ten biomes pass in a few seconds; when builds
    resume, note what streams in late along the axis.
  - **Waiting for Max's yes** (as the master chat recommended): the notch's back panel, the real cap under the
    deepest built biome, and biomes 5-10 specified with terraces on the level lines. Biomes 1-4 stay as they are.
  - **When builds resume, revise `research/phase3/impl/CP3B_BRIEF.md`:** the axis-fall view and the stop pose
    replace the top-floor compass strip and the standing reveal frame as the main design views. Ember Core's spec
    v002 and Sudsy Springs' spec start from that.
- **Max's go-ahead (2026-12-02, through the master chat: "Yes, go ahead"):** the two world fixes, then biome 5 alone
  as the sample, with terraces on the level lines; biomes 1-4 stay. Stop for Max's review after biome 5.
  - **Done, the fixes** (world place saved):
    - `SharedBuild.notchBack`: 8 panels, open at each landing.
    - `SharedBuild.bottomCap`: a dirt crust at -528 with cracks in the next biome's glow, generated from
      `BuiltBiomes`.
    - `Checks.digCylinder` lets the cap through (attribute PitFloor), and self-test 1b proves it hides nothing above.
    - Every check passes; self-test 8 of 8. Captures in `screens/fixes_v001/`. The game-code chat has the handover.
    - **Taken over in the game-code chat's dev place:**
      - built with the generator, same heights;
      - its stand-in slab drops when the `WorldBottomCap` attribute is set, and its ground rays stop on the panels;
      - biome 5's debris is in its config;
      - for streaming, it already calls `RequestStreamAroundAsync` round every crust and the landing, and adds a
        `ReplicationFocus` anchor before anything below about -1,000 is built.
  - **Biome 5:** `CP3B_BRIEF.md` v2 (Shovel Drop: the fall and the stop poses replace the standing views), with the
    game-code chat's camera numbers. Debris for biome 5 was sent to it: soap chips, foam, violet crumbs. The Sudsy
    Springs spec agent is at stage 1.
  - **Camera, from the code** (`DropController.fallPose`):
    - In open air the fall camera is 10 above the shovel and 14 north, looking at 4 under the shovel and 4.2 south.
      That is about 38 degrees down, not the 70 the chat's summary said; on the axis it clamps at 84.
    - The stop: the animal 3.2 north of the shovel; the camera max(12, 2.4 x size) north of it, 4 + 0.3 x size up,
      looking at the animal's middle.
  - **Biome 5 sample scored (2026-12-05):** 5.8 (`research/phase3/b05_sample_council_v001.md`). The stops were the
    weak view.
  - **Max (2026-12-05, "Yes, tilt and fix", relayed as "Yes, camera then fix"):** the game-code chat tilts the stop
    camera; one biome 5 fix round in the world place; then a blind re-score. Biomes 6-10 wait for Max's word.
    - The game's tilt: `GameConfig.Drop.camera.landTilt = 15` swings the stop camera 15 degrees down round the
      animal's middle (about 2 over the dirt, 12.4 back, looking level). `gen/DropShots.stopPose` copies it.
    - Fix round 1 done (world place saved, HttpEnabled off; all checks pass, self-test 8 of 8): darker low cliff,
      foam front band and ceiling foam, plain violet bath bombs with a glint, warm under-tub light, white steam,
      mid-wall ledges, shelves and towels. Backups in `versions/*_pre_fix1_2026-12-05.luau`.
    - **Re-score** (`research/phase3/b05_fix1_council_v001.md`, sheets in `screens/drop_b05_v002/`):
      - today's camera 5.8;
      - the tilted camera 8.8 by the median rule. No seat alone reached 8.5 (7.5, 8.3, 7.5), and W4 light is 1
        from every seat.
    - Limits found: the +110 stop is a 10-stud slot under the crust whatever the camera does (game lever:
      `Drop.reach intoStuds`); at the tilt the animal hides the tub behind it.
    - **Max accepted biome 5 (2026-12-05, "Accept, go to 6-10").** The game-code chat was told it can take the
      SudsySprings preset (`gen/BiomeAmbience.luau`) into the dev place; the master chat was told.
    - **Handed over to the dev place (2026-12-05)** from `handover/b05/HANDOVER.md`, by the game-code chat: all four
      signatures match the world place, all checks pass, self-test 8 of 8, `WorldBottomCap` -656, play solo reads 5
      biomes. Not playable until Max sets `GameConfig.Biomes` row 5 (gates, swings, luck, animals). Rollback:
      `build/backup/DigForAnimalsDev-World_pre-biome5_2026-12-05.rbxl`.
  - **Biomes 6-10 started (2026-12-05):**
    - `impl/CP3B_BRIEF.md` v3: the tilted stop camera and biome 5's lessons (the animal hides angle 180, the +110 slot,
      light per level, detail per level, the dirt cut rule, the defects to avoid). The floor-look pick is dropped.
    - Ember Core spec v002 in work (from v001 and its critique), then an adversarial critique, then the code.
    - Two camera trials (Max: "Yes, try both", in the dev place, not committed): `landSide = 5` (the stop camera 5
      studs to its left, so the animal hides about 193-214 degrees instead of 180) and `intoStuds = 20` (the
      shallowest stop of each level 20 under its top: level I +100). `gen/DropShots.stopPose` has `side` (default 5);
      the brief's capture stops are now +100, +93, +60, +17. Biome 5 was scored before both trials.
    - Still open: the bible's Sudsy Springs entry (cross-section on the level lines, foam shade `#D2CCE8`, `cliffLow`,
      the front and ceiling foam, plain bath bombs).
  - **Max's floor edge (2026-12-05, through the master chat, done with biome 6):** "create so u cant see the edge of
    the "mud" floor/circle on the different levels on each biome ... Make it connect to the biomes "wall"".
    - Cause: at some stops a terrace top sat 0.3-8 studs over the game's dirt, so the dirt ended at a low curb.
    - Rule now: at every stop (`intoStuds` 20) a terrace top is under the dirt or 8+ studs over it. The level lines
      (0, 42.667, 85.333) meet it. A proud band on a wall is safe only at +30.7..+43.7 or from +73.3.
    - Moved: B01 deck 8 to 0, balcony 88 to 85.333; B02 lower 8 to 0, shelf 64 to 42.667; B03 lower 8 to 0, plateau
      72 to 74 (plus the cake and icing fixes of round 2); B04 street 4 to 0, rooftops 52 to 42.667, deck 100 to
      85.333. The ceiling's underside is +120: B02's shelf and B03's plateau could not go to the higher line.
    - New scan `gen/FloorEdges.luau` (`Dev.actions.edges(index?, wide?)`): B01-B05 clear on every level. With
      `intoStuds` 10, B01 L3 +28.7..32.7 and B03 L2 +66.3..73.3 would still show a step.
    - Checks: ALL CHECKS PASS, self-test 8 of 8, 0 overlaps.
    - Blind council at the game's stop pose (`research/phase3/edges_council_v001.md`, sheets in
      `screens/edges_v001/`): every seat finds B01, B02 and B04 clean; B03 clean at the stops after round 2. The B03
      fall still shows the cake wall's proud layers at +20..+28.
    - Scores at the stop camera (first time for biomes 1-4): B01 7.1, B02 6.7, B03 8.3, B04 6.7, all under 8.5.
      The causes are not the fix: sparse level I, the flat dirt, B04's dark floor.
    - Hand-over: `handover/edges/HANDOVER.md` (signatures listed). Open for Max: B03's cake-wall layers, a re-dress
      of biomes 1-4 for the stop camera, the `intoStuds` 10 caveat.
    - **Round 2 (2026-12-05, the final depths):** level I `firstLevelStuds` 20 (+100..+86.3), levels II and III
      `intoStuds` 10 (+75.3..+43.7, +32.7..+1), read from `GameConfig.Drop.reach` by `FloorEdges.levels()`. The two
      steps it showed are fixed: B01 middle terrace 36 to 42.667 (buttresses 42 tall, niches 6.667 higher, the tree
      `LF_AllowBury`); B03 plateau 74 to 85.333 (backdrop, icing band, a shorter Sweet Dispenser and giant lolly).
      Sheets `screens/edges_v002/`; council round 2 in `research/phase3/edges_council_v001.md`.
    - **B03 cake wall (Max: "looks good but fix it up a bit"):** nine of eleven layers are 0.6 deep with flush lips
      (were 2 deep, lips 2.5): the five at +20 to +36 (level III and the fall) and the four at +48 to +56 (level II's
      deeper stops, seen at +58). Colours, heights, drips and under-strips kept; nothing moved; +38 and +40 stay 2
      deep. A flat stripe still lines the dirt where a stop lands inside one (Fountain at +58): Max's call.
      `Biome03.layerDepth` reads a layer's optional 6th value. Before and after: `screens/edges_v003/
      CAKE_B03_before_after_v001.jpg`; B03 at every stop: `EDGE_B03_sheet_hud_v003.jpg`.
    - Measured after the cake wall: scan B01-B05 `L1 clear; L2 clear; L3 clear` (B03 wide too), ALL CHECKS PASS,
      self-test 8 of 8; only B03's signature changed (`2606/-25703.679`). World place saved, HttpEnabled off.
    - Open for Max: OK the cake wall and the v002 sheets, then the hand-over goes to the game-code chat. The B01-B04
      re-dress for the stop camera stays for later.
- **Queued after the biome 5 sample (Max, through the master chat, 2026-12-02):** a day-and-night sky at the hub with
  sky events, using skies from freestylized.com.
  - His words: "When making the world, be sure to use sky textures or other useful stuff from this website" and "Make
    the sky change from day to night and also add different sky events that boosts the different mutations."
  - Read first: the vault notes `Dig for Animals - Sky, Events and Mutations` and `Memory/Reference/freestylized.com
    assets`.
  - **Step 1, a proposal with nothing downloaded:**
    - up to three skies each for day, golden hour, dusk and night (name, page URL, why);
    - how the cycle hides the sky swap;
    - how each of the 11 events is made (light, haze, clouds, particles);
    - the site's textures that would help the world.
    - Max picks.
  - **Step 2:**
    - a hub sample in the world place: a day-night cycle with stand-in skies, and three event looks (Lava Moon, Toxic
      Fog, one more) as presets the game-code chat can switch;
    - captures from a plot and from the rim, phone size.
  - **Addition (master chat, later):**
    - Max approved all five new mutations, so all 11 events are confirmed.
    - freestylized.com comes first. Where a slot has no good candidate there, name a local CC0 alternative (the
      vault's 997 HDRIs and Poly Haven textures, through the `robloxdev-cc0-assets` skill) and say why.
  - **The sky clock the presets plug into** (game-code chat, D2, built in its dev place; Max approved a 20-minute day
    and two events a day):
    - Client API: `local Sky = require(ReplicatedStorage.Game.Sky)`. `Sky.state()` returns { t, day, phase
      (Dawn|Day|Dusk|Night), phaseInto 0..1, secondsLeft, clockTime 0..24, event { id, name, mutation, boost,
      startsAt, endsAt, secondsLeft } or nil, nextEvent }. `Sky.Changed` fires on every phase change and on each
      event's start and end.
    - Phases, minutes into the 20: dawn 0-2 (ClockTime 5-7), day 2-14 (7-17), dusk 14-16 (17-19), night 16-20 (19-29).
    - Event slots: by day 7:00-10:00, at night 16:30-19:30.
    - Event ids:
      - any time: MudRain, Blizzard, ToxicFog, Thunderstorm;
      - day: GoldenHour, Eclipse, RainbowSky;
      - night: LavaMoon, Aurora, Starlight, MeteorShower.
    - Its stand-in lives in its AmbienceController (the port of `BiomeAmbiencePreview`).
      - In the Surface zone it sets ClockTime from the sky clock, instead of the Surface preset's 13.5.
      - In the band under the surface it blends into Blossom Valley's 12.
      - Every biome keeps its own preset (corrected 2026-12-02).
      - `GameConfig.Sky.standInLight = false` hands the surface's light to the world's sky presets.
    - Test from its server command bar: `game.ServerStorage.DevTools:Invoke("SkyEvent", nil, "Aurora")`,
      `("SkyPhase", nil, "Dusk")`, and `("SkyOffset")` for the real clock again.
  - **Rules:**
    - only Max uploads (SlopLab, private group assets, six images per sky; record page URLs);
    - the hub only, the biomes keep their light;
    - the clock and the schedule belong to the game-code chat;
    - nothing goes in the published place.
- **The level heights contract** (scripting session, 2026-12-02): the levels are thirds of the whole 128-stud band,
  from its DigVolume top to its bottom.
  - Line k = band top - 128 x k / 3, so the lines sit **+85.333 and +42.667 above the band's bottom**.
  - Level I includes the 8-stud trim under the band's top, so its open part is 34.667 studs.
  - A level's floor (where digging stops) is its bottom line.
  - Built: Blossom Valley -58.667 / -101.333; Crystal Falls -186.667 / -229.333; Wafer Cliffs -314.667 / -357.333;
    Glow Circuit -442.667 / -485.333.
  - Code: `LevelMath.bounds(row, GameConfig.Levels.count)`, count 3.
  - Specs for 5-10 take terrace floors from these lines. The scripting session's ground treats the notch's back
    (70 from the axis) as a wall, and keeps its client cap until Max approves the world's cap.
Earlier work: `PHASE3_PLAN.md` (biomes 1-4, CP3a, the reveal camera).

## Pairs and stops (world brief, section 15: "two at a time", screenshots and budgets per pair)

| Stop | Biomes | Notes |
|---|---|---|
| **CP3b** | 5 Sudsy Springs (new entry), 6 Ember Core | the first swapped-in biome and the core |
| CP3c | 7 Upside Outback (new entry), 8 Star Side | Star Side's accent changes (below); its "ocean light" ceiling line changes too, since the ocean biome was swapped out |
| CP3d | 9 Cheddar Moon (new entry), 10 Void Isles | then Phase 4 (bottom cap, map sign, descent strip, performance audit, handoff) |

Work stops at each checkpoint until Max answers.

DigVolume bands (128 studs each, from the CP3a contract): B05 -528 to -656, B06 -656 to -784, B07 to -912, B08 to -1040,
B09 to -1168, B10 to -1296.

## First: the three swapped-in entries (before CP3b's specs)

- **Palettes for 5, 7 and 9 together.** The colour rules are relational (accents two apart, glows within two), so the
  three are chosen at once. `palette_check.py` v3 in the model: 0 problems with
  - Sudsy Springs: mint wall `#86E3B8`, white cap, violet accent `#8F45D8`, a near-white glow;
  - Upside Outback: sunlit sandstone `#EDB27A`, green accent `#22B33A`, a warm white glow (the sun below);
  - Cheddar Moon: cheese yellow `#FFCF3F`, cream cap, sky-blue accent `#3FA9FF`, a cool white glow, a dark space
    backdrop.
  - **Star Side's accent changes from yellow `#FFD84A` to aqua `#3CF0D8`.** Next to Cheddar Moon's yellow wall the
    old one fails two rules (accent at least 0.10 from a neighbour's wall and 0.15 from its cap).
  - A duck-yellow accent for Sudsy Springs was tried and fails: it cannot be 0.20 from both the mint wall and Glow
    Circuit's orange accent.
- **Full entries** in `bible_data_v003.json` (v002 kept), then `bible_build.py`. After that, a web name check of
  every new name and an adversarial critic.
- Names stay working names (Max, CP2) until the reference frames 3-5 arrive.

## Lessons from CP3a, used from the start

1. **The first view is the reveal camera.** Each spec designs the hold frame (the bottom floor's raised look at the
   lead), and sets `lead.angle`. Adding a biome to `BuiltBiomes` extends the reveal's data.
2. **The top-floor strip:**
   - Four compass pieces, one per direction, each with its own silhouette and colour. Each is at least 6 x 10
     degrees and 60% visible from the capture camera, measured with measure v2.
   - They are built from the start, not added in a fix round. Nothing more is spent on the strip: three CP3a rounds
     showed it does not move the score.
3. **Each biome uses only its own accent and glow.** Borrowed accents cost cohesion in round 3.
4. **Value ladder:** the hero is the lightest or most saturated mass, floors stay calm, and caps are calmer than a
   light hero.
5. **Config:** each biome's table goes in `gen/ConfigB0N.luau`, because a ModuleScript's `Source` is limited to
   200,000 characters.
6. **Review:** every generator gets an adversarial code review before it runs. Round 3's reviews found 2 blockers
   and 8 majors.
7. **Checks:**
   - 0 parts in the dig cylinder;
   - 0 prop overlaps;
   - all markers;
   - the self-test finds 7 of 7 planted faults;
   - `budgetReport` for mobile. Per biome 3,000-10,000 instances (brief, section 13); CP3a measured 2,649-3,478.
8. **Captures:**
   - one agent at a time, with `front_wait` before each shot;
   - the camera's CFrame compared before and after;
   - the `WCP3_` list per biome, plus the reveal's frames.
9. **Councils:**
   - one seat per lens per biome, at most about 22 pictures each;
   - medians, bar 8.5, at most three fix rounds.
   - The evidence sheet says what each view is. A player sees the top-floor view only on arrival, then the floor
     descends. The real dig view waits for the scripting session's dig camera (S1).
10. **Studio:** if an update closes the world place, reopen it with
    `RobloxStudioBeta.exe -task EditFile -localPlaceFile <file>`. The studio id changes when it reopens.

## Owners

- **World session:**
  - the bible entries 5, 7 and 9;
  - specs, `Biome05` to `Biome10` and `ConfigB05` to `ConfigB10`, `BuiltBiomes`, ambience presets, shots, the
    reveal's lead angles;
  - checks, captures, councils and reports.
- **Blender meshes** arrive as they are made (Max, CP2). CP3b needs none: generated parts, with Ball and Cylinder
  shapes for Sudsy Springs' round forms.
- **Scripting session:** told when the dig blocks of 5, 7 and 9 change, and when DigVolume B05 and B06 exist.
- **GUI session:** its biome banners read `biome_palettes.json`, where 5, 7 and 9 were placeholders. It is told when
  the palettes change.
- **Stands session:** owns `HubBuild`. This plan changes nothing in the hub.

## CP3b order of work

1. Bible entries 5, 7 and 9, and Star Side's accent: build, name check, critic.
2. Specs for 5 and 6 (`research/phase3/spec_b05_v001.md`, `spec_b06_v001.md`), each critiqued adversarially and
   revised.
3. Build agents write `Biome05` / `Biome06`, `ConfigB05` / `ConfigB06`, ambience presets, shots and the reveal's
   lead angles. A code reviewer per biome, then the fixes.
4. Build in Studio, then:
   - checks and budget;
   - the compass measure;
   - a reveal check for 5 and 6.
5. Captures, then a council per biome, with at most three fix rounds.
6. `CP3B_REPORT.md` for Max.

## Progress

- 2026-12-02: plan written. Palettes for 5, 7 and 9 chosen in the model (0 problems). Not yet checked on rendered
  pixels.
- 2026-12-02, from the scripting session's first play test:
  - In the game, `World._Test.TestFloor` (y -4 to -8, inside the dig cylinder) is a solid floor over the pit. The
    S5 export must leave `_Test` out, as brief section 11 says. The scripting session moved it to `ServerStorage`
    in its copy.
  - The reveal played on a real dive to Wafer Cliffs, and the ambience presets drive Lighting through the game's own
    controller.
- 2026-12-02, **bible v003 written** (`bible_data_v003.json`, `bible_build.py` v4: 0 problems).
  - The full entries of Sudsy Springs, Upside Outback and Cheddar Moon. Each was drafted, critiqued
    (`research/phase3/swap_entries_critique_v001.md`: 0 blockers, 14 majors, all decided) and name-checked
    (`research/name_check_v003.json`; Bathrobe Bear, Peek Puffin, Holey Cow and the Mouse Telescope were renamed or
    replaced).
  - Palette changes: Upside Outback's wall `#EEA67C`; Star Side's aqua accent and glow; Cheddar Moon's lifted space;
    Ember Core's wall lifted to `#5E4648` (its spec critic agreed).
  - Star Side's and Void Isles' lines about the old neighbours were rewritten.
  - The GUI and scripting sessions were told.
- 2026-12-02, **Ember Core spec v001** and its critique (`research/phase3/b06_ember_core_spec_critique_v001.md`: 0
  blockers, 4 majors, 16 minors). Revising it to v002 and building wait for Max's floor pick.
- 2026-12-02, **the dig-view floor-look scores** (`research/phase3/floor_looks_council_v001.md`):

  | | Blossom Valley | Glow Circuit |
  |---|---|---|
  | V0 today | 7.9 | 8.3 |
  | V1 dirt + rim | 5.4 | 6.3 |
  | V2 shading up the wall | 1.3 | 0.4 |
  | V3 small floor | 7.5 | 8.3 |

  - The floor look is not the lever. The rim and the shading lose because they block the band.
  - Sent to the master chat for Max.
