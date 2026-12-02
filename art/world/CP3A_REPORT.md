# CP3a report: biomes 1 to 4 (world brief, Phase 3)

Date 2026-12-02. This covers Max's CP2 decisions, biomes 1 and 2 fixed, biomes 3 and 4 built, and three fix rounds
judged by blind councils against the world rubric (bar 8.5). The plan is `PHASE3_PLAN.md`; the councils are in
`research/phase3/cp3a_council_v001.md` (round 2) and `cp3a_council_v002.md` (round 3). Nothing is committed.

## 1. In short

- **Built:** all four biomes (Blossom Valley, Crystal Falls, Wafer Cliffs, Glow Circuit). They run in the world place
  (`studio/DigForAnimals_World.rbxl`, saved 2026-12-02 08:38). Every automatic check passes, with 0 prop overlaps. Each
  biome is 2,239 to 2,963 parts, well inside a phone's budget.
- **Bar not met:** the bar (8.5) is not met after the three fix rounds the plan allows. Round 3 scores 5.8, 6.7, 5.8
  and 7.1; round 2 was 5.8, 7.1, 5.0 and 7.9.
- **Cohesion fixed:** W3 is 2 in all four biomes and from every seat.
- **What holds it back is not art in the biome:**
  - The two weight-3 criteria, composition and navigation, stay at 1.
  - All 24 seat reports of rounds 2 and 3 name the same cause: the first view on digging into a biome. From the top
    floor about half the frame is dig floor and the top third is the band above, so the biome is a thin strip.
  - Round 3 put a big, distinct landmark in each direction of that strip: all 16 measure 6.6 to 11 degrees tall,
    above the vault's 3-to-5-degree rule. The seats still read them as "slivers at the horizon".
  - The same biomes are called strong, even striking, from the middle and bottom floors.
- **The next lever is where the player stands and looks** when entering a biome. That is a game decision; see
  section 7.

## 2. What was built

| | Blossom Valley | Crystal Falls | Wafer Cliffs | Glow Circuit |
|---|---|---|---|---|
| Parts / instances | 2,877 / 3,403 | 2,382 / 2,860 | 2,239 / 2,649 | 2,963 / 3,478 |
| Point lights (none shadowed) | 7 | 11 | 10 | 10 |
| Particle emitters | 17 | 22 | 10 | 26 |
| Lead (S) | Great Blossom Tree | Glimmer Crown chandelier and falls | Layer cake with candles | Ring Reactor tower |
| Compass pieces (N / E / W) | golden gate / pagoda lantern / waterwheel | crystal wings / geode / ice arch | chocolate bar / dispenser dome / lollipop | lit tower / amber signal mast / white crane |

- Max's CP2 decisions are all in:
  - calmer, finer dig floors;
  - the lead tree as rounded clumps;
  - working names;
  - streaming at 320 / 1024;
  - CP1's test scenes in ServerStorage;
  - the tiles' owner is SlopLab (the uploads are still Max's, section 8).
- The spec decisions are in: option A, the two caps, Wafer Cliffs' entry changes, and Glow Circuit's wall fallback
  (now on).
- **Fix round 2** answered the 65 confirmed findings of a blind picture review:
  - calm checkered terrace tops with a bright lip, and shaded ledges;
  - per-biome landing colours, upright rail posts, bigger plate text;
  - first-sight pieces.
- **Fix round 3** answered the round-2 council (brief `research/phase3/impl/FIX3_BRIEF.md`):
  - **Compass pieces:** four per biome, one per direction, each with its own silhouette and colour.
  - **Walls:** mid-wall story groups, with the clutter thinned.
  - **Blossom Valley:** a value step (deep-rose wall, the tree lightest), lanterns cut from 38 to 16 and visibly hung.
  - **Wafer Cliffs:** two candy accents (red and blue), caramel bottles instead of grey.
  - **Glow Circuit:** Max's wall fallback, three window patterns, its own cyan, amber and white only.
  - **Crystal Falls:** the arch moved to ice, so no biome borrows another's accent.

  Each fixer's change went through an adversarial code review, which found 2 blockers (prop overlaps) and 8 majors.
  All are fixed and checked in Studio.

## 3. Key screenshots

![First view against the raised look](screens/CP3A_first_view_vs_raised_v001.png)

`screens/CP3A_first_view_vs_raised_v001.png`. One row per biome, three columns:
- round 2's first view from the top floor, looking south;
- round 3's first view (with the compass pieces);
- round 3's raised look from the bottom floor.

All 61 round-3 views (four directions per floor, the phone views, the scale dummy, the landing, the rim-down view) are
in `screens/cp3_fix3/`; round 2's are in `screens/cp3_fix2/`.

## 4. Scores

Medians of three blind seats (Art Director, Player Advocate, Skeptic) per biome. W1-W6 weights are 3/3/2/2/1/1, and
the score is sum(weight x median) / 24 x 10.

| Biome | W1 composition | W2 navigation | W3 cohesion | W4 lighting | W5 detail | W6 scale | Round 3 | Round 2 |
|---|---|---|---|---|---|---|---|---|
| Blossom Valley | 1 | 1 | 2 | 1 | 1 | 1 | **5.8** | 5.8 |
| Crystal Falls | 1 | 1 | 2 | 2 | 1 | 1 | **6.7** | 7.1 |
| Wafer Cliffs | 1 | 1 | 2 | 1 | 1 | 1 | **5.8** | 5.0 |
| Glow Circuit | 1 | 1 | 2 | 2 | 1 | 2 | **7.1** | 7.9 |

- For reference, CP2's council scored biomes 1 and 2 plus the hub at 5.8.
- No gate failed in any round.
- To reach 8.5, a biome needs W1 to W4 all at 2.

## 5. What passed (measured in Studio, 2026-12-02)

- **`Dev.run("checks", true)`:** all checks pass.
  - 0 parts in the dig volume, 0 unanchored, 0 floating, buried or overlapping props in each biome.
  - The full markers: 5 name plates, 8 to 12 animal spots, a landing and an elevator stop.
  - The hub and the stands, the leaderboards included, pass too.
  - The self-test finds 7 of 7 planted faults.
- **Phone budget report:** no warnings.
- **Compass pieces, measured from the real top-floor camera** (the default player camera, 12 studs behind the head),
  with every opaque part blocking (`research/phase3/fix3_build_v001.md`):
  - all 16 are at least 6.6 x 10.8 degrees and at least 68% visible;
  - S, the lead, is 9.6 to 10.9 degrees tall and 22.6 to 43.5 wide.
- **Captures:** 61 of 61, none failed, and the camera did not move during any shot (checked after each).

## 6. What did not pass, and why

**The bar, in all four biomes.** The reviewers' evidence over two rounds points at one cause, and round 3 tested it:
- **The top floor sees a strip.** It stands 16 studs under the biome's ceiling, so the eye is 8 studs under it.
  - The dig floor's edge hides everything below a line that is at most 12 studs under the floor at the backdrop.
  - What the top floor sees of a biome is a strip about 24 studs tall.
  - In the frame that strip is 10 to 15% of the height. The floor (a stand-in now, the player's dig layer in the game)
    takes 45 to 60%, and the band above takes the top third.
- **Size alone did not fix it.** Round 3 filled that strip with landmarks that pass the vault's size rule two to three
  times over. W1 and W2 did not move: the medians stayed at 1, and one seat dropped Glow Circuit's W1 from 2.
- **Navigation:** four identical name plates in the four directions make the top views look alike. Several seats ask
  for one plate or a different banner per side.
- **What the seats rate high:** the views they call strong are the raised looks from the middle and bottom floors.

**Smaller items the seats name:**
- Blossom Valley still reads pink on pink.
- Glow Circuit sits in about two value bands of blue.
- Wafer Cliffs has empty shelf bands.
- Crystal Falls has an empty wall band between terrace and ceiling.

Each of these is an art fix of a day or less. None of them moves the weight-3 criteria.

## 7. Decision for Max: the first view into a biome

**Recommended: A, a reveal on breaking into a biome.**
- When the player's floor crosses into a new biome, the camera eases up to the raised look, about 35 degrees, for 2
  to 3 seconds and back. The biome's name shows as a banner.
- This is the view the councils rate highest, and it makes entering a biome a moment.
- It is a client script, part of the scripting handoff, not world art. It can be play-tested in the world place, and
  the council re-run on the views it gives.

**Alternatives:**
- **B. The camera in the pit tilted up by default.** Cheapest, but the player digs the floor and needs to see it, so it
  fights the core action. I would not.
- **C. A breakthrough drop.** The top 32 to 48 studs of each band are a crust the player breaks through in one go, so
  the first stop is near the middle floor. A strong moment, but it changes the dig mechanic and the economy's
  pacing; it is a bigger design change.
- **D. Accept CP3a as it stands.** Judge the biomes on the floors where players spend most of their time, and go on to
  biomes 5 to 10 with the lessons.

**Either way, one small art change I recommend:** one name plate per biome where the player arrives, and per-direction
banners instead of four identical plates. It is a shared change in `BiomeBuild`.

## 7b. After Max's decision: the reveal (2026-12-02)

**The reveal works.** Max chose the reveal camera.
- **The shot:** the camera dives under the player's own floor to the bottom floor's raised look at the lead, pans with
  the biome's name, and returns: 3.9 s, once per biome, skippable, with no roll and a still cut under reduced motion.
- **Code:** `gen/BiomeReveal*.luau`, spec and test log `research/phase3/reveal_spec_v001.md`.
- **Review and tests:**
  - An adversarial review found seven majors, all fixed.
  - The play tests passed: the full shot, the cut path, a Space skip that does not jump, and a death mid-shot.
  - A first-run bug, a stale camera after a teleport, is fixed.
- **Frames:** `screens/reveal_v001/`.

**The re-score** (12 seats, `research/phase3/cp3a_council_v003.md`):

| | Blossom Valley | Crystal Falls | Wafer Cliffs | Glow Circuit |
|---|---|---|---|---|
| With the reveal | 5.8 | 7.1 | 6.3 | 7.1 |
| Round 3 | 5.8 | 6.7 | 5.8 | 7.1 |

- **What moved:** every seat calls the reveal the strongest view of its biome.
- **What did not:** W1 and W2 stay at 1, because the seats judged the top-floor view as the one the player keeps.
- **My error:** that judgement rests partly on my evidence sheet, which called the top-floor views "what they see while
  they dig on". With "your floor is the lift", the floor descends through the band. What players see most while
  digging is the dig camera, which the game-scripting session is designing now (S1).
- **The real gap:** the view while digging. More art in the strip will not move it.

**Recommended next:**
- stop iterating the strip;
- keep the reveal;
- re-score the dig view at several depths once S1's dig camera exists;
- meanwhile build biomes 5-10 with the pipeline that is now proven, and add the small shared fixes the seats keep
  naming: per-direction banners instead of identical plates, value steps.

## 8. Other things for Max

1. **Tiles:** upload `tile_overlay_v002.png` and `tile_overlay_strong_v002.png` under SlopLab, and send the asset ids
   for `Config.Tile`.
2. **Glow Circuit's dig colour (29, 36, 52) is close to black;** the round-2 seats noticed. With the lighter wall now
   in use, it can rise to about (44, 52, 70) and still pass the palette's floor-to-wall rule (0.105 against 0.10). It
   is a dig-palette change (your CP2 decision 2), so yours to make.
3. **Glow Circuit's facade** uses your approved #4060A0, now that the fallback is on. The round-2 value (80, 114, 180)
   steps further from the new wall (+0.15 Oklab L against +0.09), if you prefer it.
4. **The Blender copy** (`world/blender/`) still shows CP2, as you decided: Studio is the real map.
5. **Working names:** all of them are still placeholders until frames 3 to 5.

## 9. What I did without asking

- **Studio updated itself at 07:44 and closed every Studio window.** I opened the world place again (the published
  place was not touched).
- **The play-test spawn had nothing under it,** a leftover from an old test area found by the stands session. I moved
  it onto the ring path, where 18 walks pass, and saved the place.
- **Status lines:** I updated those of the generators that ran.
- **Glow Circuit's fallback wall is on.** You approved it in advance ("without asking"); the seats called the wall too
  dark.
- **Screen time:** the capture runs only took the screen at safe moments (30 s without input while you were in Claude
  or Studio, never over another Studio window). The other sessions were told before each run.

## 10. Files

- Plan and progress: `PHASE3_PLAN.md`.
- Briefs: `research/phase3/impl/FIX2_BRIEF.md`, `FIX3_BRIEF.md`; the state before round 3 is in
  `research/phase3/impl/pre_fix3/`.
- Councils: `research/phase3/cp3a_council_evidence_v001.md` and `v002.md` (the evidence sheets),
  `cp3a_council_v001.md` and `v002.md` (the scores and words).
- The round-3 build and measurements: `research/phase3/fix3_build_v001.md`.
- Pictures: `screens/cp3_fix2/` (round 2), `screens/cp3_fix3/` (round 3),
  `screens/CP3A_first_view_vs_raised_v001.png`.
- Generators: `gen/Biome01-04.luau`, `gen/ConfigB01-04.luau` (status lines say what ran).
- Quality ledger: `../../.lihfolk/ledger.jsonl` (lines 2 and 3).
