# Phase 3 plan (world brief): fix biomes 1 and 2, then biomes 3 and 4 (CP3a)

Started 2026-12-01 after Max's CP2 decisions (`CP2_REPORT.md`, top). Owner: the world session. Status: in progress.

## Split with the stands session (agreed 2026-12-01)

- The world session owns `art/world/studio/DigForAnimals_World.rbxl` for the biome work and these gen files:
  - `Biome01` to `Biome04`, `BiomeBuild`, `BiomeAmbience`, `BiomeAmbiencePreview.client`, `BiomePalette` (generated);
  - `Dev`, `Shots`, `ShotList`, `WorldChecks`, `BandTests`, `SharedBuild`;
  - in `WorldConfig`: the B01 to B04 sections, `Tile`, `Shared` and `BuiltBiomes`.
- The stands session owns `HubBuild`, `HubTests`, `Art` and `WorldConfig`'s Hub section. It tests in its own copy, `D:\roblox obs\digforanimalsworld recovery 1.rbxl`. The real stall swap runs on the world place only when Max says so, after the two sessions agree how.
- In `WorldConfig`, both sessions use exact-string edits only, re-reading before each one, and never write the whole file.
- The world session serves gen/ on port 34999; the stands session uses 35002.
- **Done 2026-12-01 (Max: "Yes, rebuild the hub"):** the stands session rebuilt the hub in the world place with the
  modelled stands. It set `Hub.stands.use = true` and added `ServerStorage.StandKit` (kit modules, the imports
  uploaded under SlopLab, `Templates`).
  - `World.Surface` is now 3,289 parts / 4,121 instances; the whole built world 7,677 / 9,501.
  - `Dev.run("checks", true)`: all pass, the new "Surface stands" line included. 18 of 18 walks pass.
  - From now on, a hub rebuild in any place needs `ServerStorage.StandKit.Templates`.

## Stages

0. **Set-up.**
   - Open the world place in its own Studio window, serve gen/, load the generators.
   - Move CP1's test scenes (the contents of `World._Test` except the test floor's own machinery) and `_Archive_OldWorld` to `ServerStorage.CP1_Archive` (Max: decision 7).
   - Save.
1. **Dig floors (decision 2).**
   - Calmer dig-block palettes for all ten biomes in `bible_data_v002.json`, then `bible_build.py`, which rewrites `BiomePalette.luau` and the bible (`palette_check`: 0 problems).
   - The finer pattern: 2-stud squares on the floor (`Tile.digSquare`).
   - The test floor becomes a 24-sided disc that meets the wall with no crescent gaps.
   - A rendered check of the new floors.
2. **Fix round on biomes 1 and 2** (`research/phase3/` specs). Each item is followed by the CP2 findings it answers (R = picture review, P = prioritized fix list):
   - the lead tree as rounded clumps (decision 4);
   - first sight from the top floor (P3);
   - a value ladder in Blossom Valley (P5);
   - three to five distinct places instead of an even rhythm (P6);
   - clustered, themed ceiling dressing (P7);
   - the close view and the floor seam (P8);
   - Crystal Falls' glow and nameplate (P9, P4);
   - a next-biome marker on the rail (P4);
   - polish (P10).
3. **Re-score biomes 1 and 2.** Captures, a blind picture review, then a council on the biome pictures of the CP2 council set plus the fix views. The bar is 8.5, with at most three fix rounds.
4. **Biomes 3 and 4.**
   - Design specs that apply the CP2 lessons from the start, each checked by an adversarial critic.
   - Generators `Biome03` and `Biome04`, their config, ambience presets and shots.
   - Build, run the checks, capture.
   - A blind picture review and a council, then the **CP3a report** with screenshots and budgets.

## Progress

- Stage 0 done: the place is in its own window; CP1's scenes are in `ServerStorage.CP1_Archive`.
- Stage 1 done: the new dig palettes (`palette_check` 0 problems), 2-stud squares and the 24-sided test floor, all checked in Studio.
- Specs v002 written, each critiqued and revised (`research/phase3/`). On 2026-12-01 Max decided: option A (lower
  terrace +8), the two caps, Wafer Cliffs' entry changes, and the Glow Circuit wall fallback.
- Stage 2 built (2026-12-01), measured in Studio:
  - Blossom Valley 1,507 parts / 1,876 instances; Crystal Falls 1,822 / 2,229; Shared 60 / 70. All three exactly as
    estimated.
  - Three prop overlaps in Crystal Falls fixed: wall crystals at 338 and 120, the Geode Hall shore at 115.
  - `Dev.run("checks", true)`: all checks pass, and the self-test finds 7 of 7 planted faults.
  - First sight (`BandTests.views`, seen from top / middle / bottom floor): Blossom Valley's lead tree 29 / 76 / 100%,
    its hanging lanterns 83% from the top floor. Crystal Falls' crown 59% from the top floor, its hanging crystals 100%.
  - The place is saved. Captures are still to come: they need the Studio window in front.
- Stage 4 built (2026-12-01), measured in Studio:
  - Wafer Cliffs 1,570 parts / 1,873 instances, 5 lights, 15 emitters. Glow Circuit 1,820 / 2,261, 6 lights,
    23 emitters. Both built first time.
  - Glow Circuit's floating drones were re-pivoted to the audit's level bottom centre.
  - `WorldConfig.luau` hit Roblox's 200,000-character limit on a ModuleScript's `Source`. The four biome tables moved
    unchanged into `gen/ConfigB01.luau` to `ConfigB04.luau`; WorldConfig requires them and is now 80,017 characters.
    Both load lists include them, and the stands session was told.
  - `Config.BuiltBiomes = 4`. Shared (rail, ruler, markers) is 113 parts / 131 instances; DepthPlate 8 of 8.
  - The built world is 10,121 parts / 12,495 instances. `Dev.run("checks", true)`: all checks pass, and the
    self-test finds 7 of 7 planted faults. 0 prop overlaps in every biome; `Biome04.glowShares` is {}.
  - First sight from the top floor (`BandTests.views`): Wafer Cliffs' candles (leadTop) 52%, heroes 28%, ceiling
    pours 100%. Glow Circuit's leadTop 31%, heroTop 99%, floating 100%. Every target in the two specs is met.

- Captures (2026-12-01, with Max's OK to take the screen): 61 key views in `screens/cp3/` (the `WCP3_` list). The
  landing pose was fixed: its camera had stood in the elevator rail's notch.
- Blind picture review of the 61 views (`research/phase3/review_p3_v001_findings.md`): five reviewers, each checked
  by an adversarial verifier. 65 findings confirmed, 21 refuted. The reviewers' rough read is about 1 of 2 on most
  criteria, so far from the bar.
  - Problems in all four biomes:
    - first sight from the top floor is still a thin strip;
    - flat, untextured terrace tops are the brightest surfaces (cyan in Crystal Falls, near-white in Glow Circuit);
    - the secondary heroes are too small or dull.
  - Blossom Valley overcorrected: dusty mauve, blossoms paler than the wall, sparse terraces.
  - Crystal Falls regressed: a tan pillar out of palette, and the crown lost its points.
  - Kept as gains: the tree's shape, the lanterns, the calm floors, the cleaner ceilings, the cake tower, the
    reactor from below.
- **Fix round 2** (built 2026-12-01): four biome fixers plus a shared-builder fixer, each followed by an adversarial code
  reviewer.
  - Brief: `research/phase3/impl/FIX2_BRIEF.md`.
  - New shared keys: a calm checkered terrace top with a bright lip (`capTop`, `capLip`), `ledgeShade`, per-biome
    landing colours, upright railing posts, bigger nameplate text.
  - Rebuilt from the final files at 23:53 and measured in Studio:

    | | Parts / instances | Lights | Emitters |
    |---|---|---|---|
    | Blossom Valley | 3,005 / 3,526 | 7 | 17 |
    | Crystal Falls | 2,631 / 3,132 | 10 | 22 |
    | Wafer Cliffs | 2,342 / 2,732 | 10 | 16 |
    | Glow Circuit | 2,819 / 3,327 | 10 | 24 |
    | Shared | 113 / 131 | | |

    The built world (Surface, Biomes, Shared) is 14,199 parts / 16,973 instances. `Dev.run("checks", true)`: all checks
    pass, the self-test finds 7 of 7 planted faults, 0 prop overlaps, no budget warnings. The status lines of the ten
    changed generators now say run.
  - First sight from the top floor (`BandTests.views`): Blossom Valley's lead 17%, hanging pieces 71%; Crystal Falls'
    lead 50%, heroes 21%; Wafer Cliffs' candles 47%, heroes 19%; Glow Circuit's top ring 44%, hero tops 100%, heroes 6%.
- **Round-2 captures** (`screens/cp3_fix2/`, the same 61 `WCP3_` views): Max said "do it now" on 2026-12-01. The run only
  brings Studio forward when that is safe: never over another Studio window (the GUI session captures too), and only
  after 30 s without mouse or keyboard input while Max is in Claude or Studio, or 10 minutes when he is in another app.
  Paused at 23:51 for the GUI session's captures, and again on 2026-12-02 at 00:23 for the stands session's
  leaderboard swap in the world place (Max: "Yes, swap it in"). All 61 are taken again after that swap, so every picture
  shows the same hub. After the swap the stands session measured the hub at 3,238 parts / 4,079 instances, with all
  checks passing and the self-test finding 7 of 7.
- **Play-test spawn fixed (2026-12-02):** the place's only SpawnLocation, `World._Test.TestSpawn`, sat on nothing at
  (8054.6, 0.5, -110.5), a leftover of an old test area. In a play test the character fell and `PlayTests.startWalks`
  hung (found by the stands session). It now lies on `RingPath_80` at (0, 0.3, 120), 6 x 0.2 x 6, invisible, facing
  the pit: the spot where the stands session's 18 walks passed. To be saved after the capture run.
  All 61 taken on 2026-12-02 between 00:43 and 01:47, none failed, the camera never moved (checked after every shot).
  The place was saved afterwards with the spawn fix.
- **CP3a council on the round-2 pictures** (`research/phase3/cp3a_council_v001.md`, Standard tier: Art Director,
  Player Advocate, Skeptic; medians):

  | Biome | W1 | W2 | W3 | W4 | W5 | W6 | Score |
  |---|---|---|---|---|---|---|---|
  | Blossom Valley | 1 | 1 | 2 | 1 | 1 | 1 | 5.8 |
  | Crystal Falls | 1 | 1 | 2 | 2 | 1 | 2 | 7.1 |
  | Wafer Cliffs | 1 | 1 | 1 | 1 | 1 | 1 | 5.0 |
  | Glow Circuit | 2 | 1 | 2 | 2 | 1 | 1 | 7.9 |

  - Below the bar (8.5) everywhere. No gate fails.
  - The shared cause: the top-floor first sight shows no landmark, and the four directions look alike (W2 = 1
    everywhere).
  - Method lesson: with 61 pictures per seat, the seats' context purged the first biomes' pictures. Blossom Valley and
    Crystal Falls were re-scored with one seat per lens and biome (about 15 pictures each). Do that from the start
    next time.
- **Fix round 3** (the last; brief `research/phase3/impl/FIX3_BRIEF.md`):
  - four compass pieces per biome in the top-floor strip, one per direction, at least 6 by 10 degrees from the
    top-floor eye, each with its own silhouette and colour, tagged `Element = "compass"`;
  - mid-wall story groups, with the clutter thinned;
  - the per-biome items: Blossom Valley's value step and lanterns, Wafer Cliffs' two-accent palette and bottles,
    Glow Circuit's approved wall fallback and window patterns.

  The state before it is in `research/phase3/impl/pre_fix3/`.
  - Four fixers wrote it. Each change then went through an adversarial code review: two blockers (two prop overlaps)
    and eight majors, all fixed.
  - The majors:
    - Blossom Valley's cords vanished against the deeper ceiling.
    - North pieces were hidden behind the landing in the real camera.
    - Glow Circuit's green and violet copied Crystal Falls' accents; it now keeps to cyan, amber and white.
    - Crystal Falls' arch blue copied Wafer Cliffs' candy blue; it is now ice.
    - Wafer Cliffs' flat shade band.
  - Studio updated itself at 07:44 and closed the world place; it was opened again (studio id `ba26da4e-…`).
  - Built and checked on 2026-12-02 by 08:38:

    | Biome | Parts / instances | Lights | Emitters |
    |---|---|---|---|
    | Blossom Valley | 2,877 / 3,403 | 7 | 17 |
    | Crystal Falls | 2,382 / 2,860 | 11 | 22 |
    | Wafer Cliffs | 2,239 / 2,649 | 10 | 10 |
    | Glow Circuit | 2,963 / 3,478 | 10 | 26 |

    All checks pass, with 0 prop overlaps, and the self-test finds 7 of 7. The place is saved.
  - All 16 compass pieces measure at least 6.6 x 10.8 degrees and 68% visible from the real capture camera, with every
    opaque part blocking. The numbers are in `research/phase3/fix3_build_v001.md`.
  - The round-3 captures: all 61 `WCP3_` views in `screens/cp3_fix3/`, from 08:41 to 09:07. None failed, there were
    no waits, and the camera never moved.
  - Re-score: one seat per lens and biome (12 seats) on `research/phase3/cp3a_council_evidence_v002.md`
    (`research/phase3/cp3a_council_v002.md`). Every seat saw all of its pictures. The medians:

    | Biome | W1-W6 | Round 3 | Round 2 |
    |---|---|---|---|
    | Blossom Valley | 1 1 2 1 1 1 | 5.8 | 5.8 |
    | Crystal Falls | 1 1 2 2 1 1 | 6.7 | 7.1 |
    | Wafer Cliffs | 1 1 2 1 1 1 | 5.8 | 5.0 |
    | Glow Circuit | 1 1 2 2 1 2 | 7.1 | 7.9 |

    - W3 is 2 everywhere, but W1 and W2 stay at 1.
    - Landmarks in the top-floor strip that pass the size rule two to three times over did not move them: the first
      view is limited by where the player stands and looks.
- **CP3a report:** `CP3A_REPORT.md` (2026-12-02). The bar is not met after the three allowed rounds. Decision for Max:
  the first view into a biome. The recommendation is a reveal camera on breaking into a biome (a gameplay script);
  the alternatives are a breakthrough drop, or accepting CP3a and going on to biomes 5-10.
- **Max's decision (2026-12-02): "Reveal camera".** Spec: `research/phase3/reveal_spec_v001.md`.
  - The camera dives from the player's view down the pit to the bottom floor's raised look toward the lead, pans 24
    degrees with the biome's name as a banner, and returns: 3.9 s, once per biome, skippable, a cut under reduced
    motion.
  - From the top floor the lead is under the player's own floor, so tilting up alone would not show it.
  - The prototype is written: `gen/BiomeReveal.luau` (edit time), `gen/BiomeRevealPlayer.luau` (runtime) and
    `gen/BiomeRevealPreview.client.luau` (the trigger). An adversarial code review is under way.
  - Next: install it in the world place (after the prop kit session's hub rebuild), play-test it, capture its frames,
    and re-score with the reveal as the first view.
  - One plate per biome with per-direction banners stays a proposal for Max.
- **The reveal (2026-12-02), built and tested:**
  - Review: seven majors fixed.
  - Play tests passed: full shot, cut path, skip, death.
  - Frames in `screens/reveal_v001/`; the banner was moved above the heroes after the first frames.
- **Re-score with the reveal** (`research/phase3/cp3a_council_v003.md`): 5.8 / 7.1 / 6.3 / 7.1.
  - The reveal is the strongest view of every biome, by all 12 seats.
  - W1 and W2 stay at 1 because the seats judged the top-floor view as the persistent one. Evidence v003 overstated
    that: the floor descends while digging, and the dig camera (scripting S1) decides the real view.
  - Recommended: stop iterating the strip; re-score the dig view once S1's camera exists; go on with biomes 5-10 and
    the shared per-direction banners.
  - The world place is saved with the reveal installed: all checks pass, self-test 7/7, 13,946 parts.

## Not in this plan (for Max or the stands session)

- **The four tile images** must be uploaded again under the group SlopLab, which owns the game. Max uploads `tile_overlay_v002.png` and `tile_overlay_strong_v002.png`; their new ids go into `Config.Tile`.
- **Hub items the CP2 council tied to the score:**
  - the tower's "???" rows;
  - the empty hub flats;
  - the pink path;
  - the stall colour families;
  - the stock sky.

  The hub belongs to the stands session's swap, and Max decides these.
- **The dig mechanic's edge:** the real dig floor must follow the 24-sided wall. This goes in the scripting handoff.
