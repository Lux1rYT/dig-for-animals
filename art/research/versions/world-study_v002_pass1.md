# World study: how the genre's best maps work

Phase 1 of the art brief (section 3) for **Dig for Animals**. Written for checkpoint CP1.

- **Checked:** first pass 2026-11-26 (stats read at 23:18 UTC). Second pass 2026-11-27, 01:00 to 02:10 UTC (missing games, text sources, every disputed image looked at again).
- **Evidence:** 428 still images (424 downloaded, 4 from Max), one row each in `sources.csv`. 89 text claims checked against named pages (section 12). No game was played.
- **Rule:** study principles, never designs. Nothing in this file is to be copied into the game.
- **Status:** v002, revised after a critic pass; not yet reviewed by Max.
- **Earlier version:** `versions/world-study_v001.md`. The critic's notes are in `review/critic_round1.md`.

## What changed in v002

1. **18 games added** (section 3): 9 wave games the first pass missed, 4 games with our title or close to it, and 5 extra finds. Drill for Eggs is a new deep study (D6). Fake an Egg and Bike For Egg! get a line each.
2. **New: a ranked Originality watch** (section 6). It replaces two claims that contradicted each other about which game is "closest to ours".
3. **Throw a Seed is no longer counted as independent evidence.** Its store art and wall kit are Throw Food For Animals'. It is ranked only on what is its own.
4. **29 marks re-scored** against written scales (section 4). Every score is now the average of its marks, rounded to the nearest half point. The top 3 changed.
5. **"4 of 17 games show their real map" is now 2 of 18**, which is what the images prove.
6. **Eleven claims that did not match the images are corrected**: the six the critic found, and five more found on the second look.
7. **Every Spawn view row has a tag:** seen, inferred or missing (5, 11 and 3 maps).
8. **The sky is described** for the three games that lacked it.
9. **Text sources are named** (section 12). Of 83 claims in v001, 69 are confirmed, 8 differ and are corrected in place, and 6 could not be verified and are marked in place.
10. **The method is written down** (section 12): how the game list was built, one line per title pattern, and what was never searched.
11. **Principles, not elements.** P7, P8 and P17 are reworded. Every "Take" line is now a "Principle" line that names the job a thing does, not the thing.
12. **Small fixes:** Throw Food For Animals is "the biggest game of the wave", not the one that started it; the per-server note; "Candy look" is defined; all dates in `sources.csv` are UTC.

Nothing was deleted from the evidence. Where v001 was wrong, the old claim is named next to the correction.

## Contents

1. Summary
2. Words used here
3. The games
4. Scores at a glance
5. The top 3 maps, and why
6. Common mistakes to avoid (with the Originality watch)
7. What this means for Dig for Animals
8. Map notes per game
9. Games not studied deeply
10. Checked and dropped
11. Limits of this research
12. Method, sources and notes used

---

## 1. Summary

- **What I checked.** 56 games have stats on record: 38 from the first pass and 18 added in v002. 18 maps are studied in depth, plus the 4 screenshots Max sent. 12 more games get a line each. 26 were checked and dropped, each with a reason.
- **The genre's maps share one skeleton.** A row of small plots faces one shared line of progress: a lane, a canyon, a corridor or a carpet. Stalls stand in the strip between the plots and that line. Farther (or higher) means rarer, and each zone has its own colour.
- **Top 3 maps,** ranked by the average of six marks:
  1. Steal a Brainrot (8/10).
  2. Escape Tsunami For Brainrots! (7.5/10).
  3. A three-way tie at 7/10: Break and Steal an Egg, Throw a Seed and Plants & Brainrots, in that order of evidence confidence.

  Adopt Me! (8/10) is the benchmark for what the wave lacks: a landmark and a designed arrival view. v001's top 3 was Throw a Seed, Plants & Brainrots and Steal a Brainrot. Section 4 shows why it changed.
- **Three gaps in the genre are our openings.**
  1. Only 2 of the 18 games clearly show their real map in their store art.
  2. Few have a landmark you would remember. 6 of the 19 scored maps get a landmark mark of 7 or more, and only 2 of those 6 are plot games of the wave.
  3. Every game with a vertical goal hides that goal from home. Most show a meter on screen instead; Drill for Eggs steps its pits down out of sight of the farms. The genre draws cross-sections only in store art. No game here makes one a place you can stand in front of. Our cliff cross-section can.
- **The catch.** A cross-section can only be seen from in front of it. Spawning on your own plot (the genre's fastest first action) and seeing the deepest layers from spawn pull against each other on one cliff. Phase 2 must solve both at once and time it (section 7).
- **Originality: flags for CP1.** Our exact title is already used by two dead games. Our layer name Crystal Caverns, our stat name Dig Power, our top creature (a phoenix) and the pitch "seven layers down to a lava core" all appear in other games. The obvious thumbnail templates are taken. The ranked list is in section 6.
- **One kit family.** Throw Food For Animals, Throw a Seed and Max's reference game share one wall kit and the same plot furniture, and Throw a Seed reuses Throw Food's store art. Where they agree, count it as one piece of evidence.
- **Image quality:** good for 4 maps, partial for 15 (including Max's reference game). Spawn views are seen for 5 maps, inferred for 11 and missing for 3. The shot list for Max is in `screenshot-shot-list.md`, most important first.
- **A newer brief.** `art/WORLD_BRIEF.md` (saved 2026-11-27) replaces the cliff-and-shafts map idea that section 7 was written for. See the note at the top of section 7.

## 2. Words used here

| Word | Meaning |
|---|---|
| CCU | Concurrent users: players online at the same moment. Peak CCU is the record. |
| Faded | A game that once had many players and now has few. |
| Plot, base, pen, farm | The player's own space, where their creatures earn money. |
| Axis, spine | The one line the game's progress runs along: a lane, canyon, corridor or carpet. For us it is depth. |
| Hub | The shared area with shops and boards. |
| Sightline | What you can see from a spot. |
| Landmark | A big, unique shape that people remember and steer by. A shape that repeats on every plot is a focal point, not a landmark. |
| Stud | Roblox's unit of length. An avatar is about 5 studs tall. Default walking speed is 16 studs per second. |
| HUD | The buttons and numbers drawn over the game view. |
| Terrain | Roblox's built-in sculpted landscape, as opposed to Parts and meshes. |
| Kit | The set of reusable pieces a map is built from: walls, fences, stalls, trees. |
| Streaming | The device loads only the part of the map near the player. |
| LOD | Level of detail: simpler versions of models used far away. |
| Bloom | A glow effect around bright things. |
| Store art | The icon and the gallery thumbnails on a game's Roblox page. |
| Template | A store-art composition that several games reuse with small swaps. |
| Candy look | The project's bright stud-brick look (the bright stud simulator style). In the game's art settings it is the value `ArtConfig.Look = "Candy"` (`src/Shared/ArtConfig.luau`). The project note "Dig for Animals - Style Study (bright stud simulator look)" describes it. |
| Seen, inferred, missing | Tags for a spawn view. **Seen:** a saved frame from the spawn spot in the first moments (a spawn bubble, or starting stats with the camera in its start position). **Inferred:** pieced together from later frames, a turned camera or text. **Missing:** no evidence saved. |
| Storyboard frame | One of the small preview frames YouTube makes for a video's seek bar. Each saved sheet holds 9 of them. |
| First pass, v001 | The first draft of this study (2026-11-26). |
| Vault note | A note in the LihFolk vault, a third-party Roblox knowledge base installed on this machine. Its figures are rules of thumb unless a Roblox page backs them (section 12). |

---

## 3. The games

### 3a. First pass: 27 games (checked 2026-11-26, 23:18 UTC)

| # | Game (link) | Study | Creator (group) | Created | Per server | Playing now | Peak CCU | Visits | Rating (votes) | Universe ID | Checked | Source |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | [Steal An Egg](https://www.roblox.com/games/107778070777162) | Deep | "and Collect Rare Pets" | 2026-07-25 | 7 | 499,184 | 14,293,524 | 12.0 B | 91.2% (4.76 M) | 10563114921 | 2026-11-26 | API, RT |
| 2 | [Throw Food For Animals](https://www.roblox.com/games/120219252362013) | Deep | Goofy Chupacabra | 2026-09-18 | 5 | 136,779 | 2,420,128 | 476 M | 94.0% (261 K) | 10766972131 | 2026-11-26 | API, RT |
| 3 | [Fish It!](https://www.roblox.com/games/121864768012064) | Deep | Fish Atelier | 2024-10-21 | 20 | 66,487 | 2,712,152 | 4.84 B | 82.8% (1.63 M) | 6701277882 | 2026-11-26 | API, RT |
| 4 | [Break and Steal an Egg](https://www.roblox.com/games/114326934417838) | Deep | ILGames x Eggs | 2026-09-05 | 7 | 41,628 | 1,306,712 | 496 M | 96.8% (528 K) | 10765288803 | 2026-11-26 | API, RT |
| 5 | [Steal a Brainrot](https://www.roblox.com/games/109983668079237) | Deep | BRAZILIAN SPYDER | 2025-05-16 | 8 | 39,166 | 25,800,128 | 74.6 B | 85.1% (18.3 M) | 7709344486 | 2026-11-26 | API, RT |
| 6 | [Throw a Seed](https://www.roblox.com/games/129081220403721) | Deep | Fish Time Studios | 2026-11-07 | 5 | 27,264 | 170,852 | 25.5 M | 93.9% (18.4 K) | 10775182046 | 2026-11-26 | API, RT |
| 7 | [Fish For Sea Animals](https://www.roblox.com/games/90296841634441) | Line | The Rusty Studio | 2026-10-31 | 5 | 23,067 | 41,566 | 9.76 M | 88.7% (3.43 K) | 10774071683 | 2026-11-26 | API, RT |
| 8 | [Shoot Arrows For Animals!](https://www.roblox.com/games/128749725449995) | Line | +1 Games Club | 2026-11-05 | 5 | 19,713 | 84,539 | 14.7 M | 98.7% (63.0 K) | 10774784939 | 2026-11-26 | API, RT |
| 9 | [Grow a Garden](https://www.roblox.com/games/126884695634066) | Deep | The Garden Game | 2025-03-25 | 4 | 13,030 | 22,346,725 | 36.0 B | 89.9% (10.5 M) | 7436755782 | 2026-11-26 | API, RT |
| 10 | [Wake Up An Animal](https://www.roblox.com/games/122281262593872) | Line | FixEyeGames | 2026-11-11 | 5 | 10,494 | 15,468 | 2.39 M | 92.7% (2.22 K) | 10775965400 | 2026-11-26 | API, RT |
| 11 | [Kick a Lucky Block](https://www.roblox.com/games/89469502395769) | Line | No More Flops | 2026-04-07 | 5 | 8,208 | 1,687,817 | 1.98 B | 94.9% (1.38 M) | 10004244222 | 2026-11-26 | API, RT |
| 12 | [+1 Melt Ice for Dinos!](https://www.roblox.com/games/135771443416012) | Line | Cryosaur Studios | 2026-09-12 | 6 | 7,712 | 12,756 | 3.89 M | 99.1% (86.1 K) | 10766176458 | 2026-11-26 | API, RT |
| 13 | [Drill to Earth's Core](https://www.roblox.com/games/101906032112547) | Deep | Game Name. | 2026-02-25 | 20 | 6,319 | 30,484 | 101 M | 92.2% (122 K) | 9796898051 | 2026-11-26 | API, RT |
| 14 | [Climb For Animals Eggs](https://www.roblox.com/games/85738654635245) | Deep | 100% GRIND | 2026-09-06 | 5 | 4,855 | 167,349 | 107 M | 98.5% (256 K) | 10765490774 | 2026-11-26 | API, RT |
| 15 | [Catch A Pet And Ride it!](https://www.roblox.com/games/139317045424759) | Line | MeowLabs | 2026-10-28 | 6 | 4,547 | 22,099 | 2.97 M | 97.4% (10.3 K) | 10773488984 | 2026-11-26 | API, RT |
| 16 | [Harpoon a Fish](https://www.roblox.com/games/113384248926706) | Line | FirstTry | 2026-08-28 | 6 | 4,114 | 19,667 | 28.6 M | 97.1% (179 K) | 10764240948 | 2026-11-26 | API, RT |
| 17 | [Steal A Pet And Ride It!](https://www.roblox.com/games/95168737547508) | Line | Snail Riders | 2026-10-04 | 7 | 3,783 | 126,260 | 49.8 M | 94.1% (45.8 K) | 10769315427 | 2026-11-26 | API, RT |
| 18 | [Drill Blocks For Animals](https://www.roblox.com/games/108188860576826) | Line | "and Find Rare Pets" | 2026-09-16 | 5 | 3,190 | 3,645 | 1.45 M | 92.7% (1.31 K) | 10766690560 | 2026-11-26 | API, RT |
| 19 | [Escape Tsunami For Brainrots!](https://www.roblox.com/games/131623223084840) | Deep | Wave of Brainrots | 2025-12-15 | 8 | 2,644 | 4,985,942 | 5.76 B | 83.1% (2.34 M) | 9363735110 | 2026-11-26 | API, RT |
| 20 | [Plants & Brainrots](https://www.roblox.com/games/127742093697776) | Deep | Splitting Point - PVB | 2025-08-01 | 5 | 1,907 | 8,755,332 | 4.73 B | 94.8% (3.20 M) | 8316902627 | 2026-11-26 | API, RT |
| 21 | [Dig For Eggs](https://www.roblox.com/games/121831322352666) | Deep | RoDark Studios | 2026-09-03 | 6 | 1,019 | 29,393 | 22.8 M | 90.8% (12.9 K) | 10765013362 | 2026-11-26 | API, RT |
| 22 | [Dig to Earth's CORE!](https://www.roblox.com/games/81440632616906) | Deep | Slime Mine Studios | 2025-03-31 | 12 | 148 | 60,068 | 345 M | 95.5% (310 K) | 7468338447 | 2026-11-26 | API, RT |
| 23 | [Dig DEEPER for Brainrots!](https://www.roblox.com/games/84514721527976) | Deep | DIGDIGDIG 12 | 2026-02-25 | 6 | 81 | 56,912 | 58.7 M | 85.5% (47.2 K) | 9797688646 | 2026-11-26 | API, RT |
| 24 | [Jump for Animals!](https://www.roblox.com/games/126870639873289) | Line | AnimalByte | 2026-08-12 | 5 | 70 | 375,037 | 108 M | 93.5% (103 K) | 10690360998 | 2026-11-26 | API, RT |
| 25 | [Dig for Dinos!](https://www.roblox.com/games/138485603458691) | Deep | Nibblebyte | 2026-04-26 | 5 | 9 | 8,218 | 8.20 M | 93.7% (39.1 K) | 10088904125 | 2026-11-26 | API, RT |
| 26 | [Adopt Me!](https://www.roblox.com/games/920587237) | Deep | Uplift Games | 2017-07-14 | 35 | 151,429 | 1,875,291 | 45.5 B | 86.4% (11.2 M) | 383310974 | 2026-11-26 | API, RT |
| 27 | [Pet Simulator 99](https://www.roblox.com/games/8737899170) | Deep | BIG Games Pets | 2022-02-05 | 10 | 48,586 | 480,972 | 2.72 B | 94.7% (3.26 M) | 3317771874 | 2026-11-26 | API, RT |

Rows 1-25 are the trend wave, sorted by players now. Rows 26-27 are the benchmarks.

### 3b. Added in v002: 18 games (checked 2026-11-27, 01:00 to 01:08 UTC)

Sorted by peak CCU. The first pass missed or never recorded these (section 12 says how).

| # | Game (link) | Study | Creator (group) | Created | Per server | Playing now | Peak CCU | Visits | Rating (votes) | Universe ID | Checked | Source |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 28 | [Fisch](https://www.roblox.com/games/16732694052) | Dropped | Fisching | 2024-03-13 | 20 | 56,064 | 1,257,353 | 5.18 B | 90.9% (3.43 M) | 5750914919 | 2026-11-27 | API, RT |
| 29 | [Fake an Egg](https://www.roblox.com/games/97289366402005) | Line | Slime Time Studios | 2026-10-04 | 10 | 4,908 | 163,873 | 91.7 M | 88.1% (107 K) | 10769384180 | 2026-11-27 | API, RT |
| 30 | [Bike For Egg!](https://www.roblox.com/games/74023858073178) | Line | Huron Games | 2026-09-15 | 7 | 3,262 | 148,486 | 81.8 M | 94.2% (37.8 K) | 10766620257 | 2026-11-27 | API, RT |
| 31 | [Catch a Monster](https://www.roblox.com/games/98664161516921) | Dropped | LDS II | 2025-11-10 | 12 | 2,103 | 73,748 | 474 M | 97.8% (552 K) | 9141743926 | 2026-11-27 | API, RT |
| 32 | [Break a Brainrot Egg!](https://www.roblox.com/games/119271610514030) | Dropped | Brainrot Game by BadPirate | 2026-01-02 | 5 | 3,707 | 46,848 | 170 M | 81.9% (47.9 K) | 9491545867 | 2026-11-27 | API, RT |
| 33 | [Backflip for Animals!](https://www.roblox.com/games/88611017452341) | Dropped | Backflip for Animals | 2026-09-02 | 6 | 905 | 35,774 | 21.7 M | 97.7% (75.4 K) | 10764839604 | 2026-11-27 | API, RT |
| 34 | [Drill for Eggs](https://www.roblox.com/games/120656419209274) | Deep | Crazay Future | 2026-09-16 | 5 | 94 | 29,175 | 32.7 M | 93.9% (25.9 K) | 10766721625 | 2026-11-27 | API, RT |
| 35 | [Skate for Animals!](https://www.roblox.com/games/93689328551068) | Dropped | Teddy x Pixel | 2026-09-08 | 5 | 778 | 20,500 | 22.7 M | 83.8% (5.66 K) | 10765629147 | 2026-11-27 | API, RT |
| 36 | [Climb and Steal an Egg](https://www.roblox.com/games/129575489050393) | Dropped | `$ Up` | 2026-09-17 | 6 | 2,780 | 20,487 | 15.1 M | 94.9% (16.4 K) | 10766777819 | 2026-11-27 | API, RT |
| 37 | [Fall for Animals](https://www.roblox.com/games/93139739987803) | Dropped | { CLASSIFIED } | 2026-08-28 | 5 | 0 | 1,197 | 363 K | 87.7% (1.28 K) | 10763812743 | 2026-11-27 | API, RT |
| 38 | [Dig Fossils & Revive Animals](https://www.roblox.com/games/88219622386096) | Dropped (title) | Feiyu Studio | 2026-10-07 | 6 | 11 | 341 | 279 K | 87.4% (428) | 10769710740 | 2026-11-27 | API, RT |
| 39 | [Dig & Hatch Animals!](https://www.roblox.com/games/82875060666566) | Dropped (title) | Stick by stick | 2026-09-15 | 6 | 0 | 298 | 124 K | 83.7% (399) | 10766565939 | 2026-11-27 | API, RT |
| 40 | [Dig Down For Animals](https://www.roblox.com/games/120354771722292) | Dropped (title) | YSALP GAMES | 2026-11-05 | 5 | 2 | 124 | 23.5 K | 75.0% (52) | 10774777178 | 2026-11-27 | API, RT |
| 41 | [Dig for Animals](https://www.roblox.com/games/112864568914230) | Dropped (title) | Karpath Games | 2026-10-19 | 8 | 0 | 112 | 50.2 K | 66.7% (18) | 10771935780 | 2026-11-27 | API, RT |
| 42 | [Dig For Animals Eggs](https://www.roblox.com/games/88998775835051) | Dropped (title) | Digging Some CCU | 2026-09-19 | 7 | 0 | 77 | 78.0 K | 88.9% (27) | 10767117463 | 2026-11-27 | API, RT |
| 43 | [Dig For Animals](https://www.roblox.com/games/71677202833111) | Dropped (title) | TimaSisera | 2026-07-24 | 7 | 0 | 47 | 38.1 K | 66.7% (24) | 10557813547 | 2026-11-27 | API, RT |
| 44 | [Dig and Hatch Animals](https://www.roblox.com/games/97661454089250) | Dropped (title) | Buy me LV | 2026-09-15 | 6 | 0 | 32 | 21.7 K | 81.7% (82) | 10766594827 | 2026-11-27 | API, RT |
| 45 | [Mine For Animals!](https://www.roblox.com/games/131306380226177) | Dropped (title) | Solid_Games | 2026-10-03 | 5 | 0 | 20 | 13.5 K | 89.5% (19) | 10769217063 | 2026-11-27 | API, RT |

Rows 28-36 are wave games the first pass missed. Row 37 is an extra find. Rows 38-45 have our title or one close to it; rows 41 and 43 use our exact title.

**How to read the tables**
- **Study:** "Deep" games have full map notes in section 8. "Line" games get one line in section 9. "Dropped" games are in section 10 with the reason. "Dropped (title)" games are also in the Originality watch (section 6).
- **Per server:** the most players one server holds (Roblox games API). In most plot games this is also the plot count, but not always: Plants & Brainrots has 6 islands for 5 players, and Grow a Garden went from 6 gardens to 4 when its server size changed (both from their wikis).
- **Rating:** up votes divided by all votes. Visits and vote counts are rounded to 3 figures.
- **Source:** "API" means the Roblox public APIs (universes v1, games v1, games v1 votes). Each place ID was matched to its universe ID. "RT" means the all-time peak field on the game's RoTrends page (`rotrends.com/game/<universe ID>`).
- **Read times.** Rows 1-27: one batch at 23:18 UTC on 2026-11-26, peaks at the same time. Rows 28-45, on 2026-11-27: API at 01:00:59 UTC (rows 35 and 36 at 01:03:17; rows 38, 39, 44 and 45 at 01:07:17; row 37 at 01:07:45); RoTrends peaks between 01:02 and 01:39 UTC. The dates of the peaks are not on the pages read: not found.
- **Created** is the day the place was made. It is not the day the game got its current title: titles change (row 41's own text and store art still call it Dig for Pets).

**Notes**
- **Other trackers.** Steal An Egg: RoWatcher gives a 14.3 M peak on 2026-09-19 (re-read 2026-11-27, confirmed). Jump for Animals!: RoWatcher gives about 380 K in September 2026 (confirmed). Adopt Me!: Uplift Games' own news post of 2021-05-11 reports 1.92 M concurrent players in April 2021 (confirmed; URL in section 12), so RoTrends probably undercounts that early record.
- **Names.** Steal An Egg is the brief's "Steal An Egg and Collect Rare Pets"; the second half is now the owner group's name. Plants & Brainrots is Plants vs Brainrots under a new title (TechWiser's codes guide, updated 2026-10-02, states the rename; URL in section 12); the owner group and the August 2025 place match that game's launch. Title tags in brackets and emoji are left out of the tables. Two creator names differ on RoTrends: Teddy x Pixel is still shown under an older name, and `$ Up` as `$$ Up`.
- **Favourites are not used.** Nine small games have favourites equal to 1.4-8.3% of visits (Climb and Steal an Egg 8.3%, Fish For Sea Animals 6.4%, Shoot Arrows For Animals! 5.6%, Drill for Eggs 4.5%, Drill Blocks For Animals 3.7%, Harpoon a Fish 2.8%, +1 Melt Ice for Dinos! 2.4%, Kick a Lucky Block 1.4%, Drill to Earth's Core 1.4%). The big hits are under 0.2%. These games probably ask players to favourite in game.
- **Two snapshots.** 2026-11-26 was a Thursday and US Thanksgiving; 23:18 UTC is early evening in the US. The second pass ran about two hours later. "Playing now" can swing a lot from day to day.
- **Who came first.** Throw Food For Animals (created 2026-09-18) is the biggest game of the "X For Animals" wave, not the first. Older places with such a title: Jump for Animals! (2026-08-12), Fall for Animals (2026-08-28), Backflip for Animals! (2026-09-02), Climb For Animals Eggs (2026-09-06), Skate for Animals! (2026-09-08) and Drill Blocks For Animals (2026-09-16). The place of the dead Dig For Animals (row 43) is older still (2026-07-24), but when it got that title is unknown.

**Seed list from the brief: what I found**

| Seed | Status on 2026-11-26 |
|---|---|
| Throw Food For Animals | Live. Studied. |
| Shoot Arrows For Animals | Live as "Shoot Arrows For Animals!". One line here; its style is already broken down in the project note "Dig for Animals - Style Study (bright stud simulator look)". |
| Steal An Egg and Collect Rare Pets | Live as "Steal An Egg". Studied. |
| Break and Steal an Egg | Live. Studied. |
| Throw a Seed | Live, rising. Studied. |
| Dig for Pets | Three games use this title. All three had 0 players. Dropped (section 10). |
| Dig for Dinos! | Live but nearly empty (9 playing). Studied. |
| Dig DEEPER for Brainrots! | Live, faded (81 playing). Studied. |
| Dig to Earth's CORE! | Live, faded (148 playing). Studied. |
| Fish It! | Live. Studied. |
| Grow a Garden | Live, fading (13,030 playing). Studied. |
| Steal a Brainrot | Live. Studied. |
| Adopt Me!, Pet Simulator 99 | Benchmarks. Studied. |

---

## 4. Scores at a glance

Each map gets six marks out of 10:
- **Readability:** can you tell at a glance where to go and what is what?
- **First action:** how fast can you do the first thing the game asks for after spawning?
- **Landmark:** is there a built shape you would remember and steer by?
- **Social:** can you see other players' plots and progress?
- **Thumbnail (map):** does the store art show the map as it really is?
- **Cohesion:** does it look designed, in one consistent style?

### The scales (new in v002)

v001 gave three of these marks without a written scale, and the critic found marks that contradicted the study's own text. These scales are now used for every map.

| Mark | 9-10 | 7-8 | 5-6 | 3-4 | 1-2 | ? |
|---|---|---|---|---|---|---|
| Landmark | A tall, one-of-a-kind built shape, seen from most of the map | A one-of-a-kind built shape at a key spot | Unique but small, or moving, or big but repeated | Only the axis, repeated plot pieces or players' collections | – | – |
| Thumbnail (map) | An image shows the real layout as it looks in game | Real map pieces at their in-game look | One corner, a staged or diagram version of the real kit, or real landmarks as a soft backdrop | Only generic floor, sea or cave behind hero art | No world, or a world the game lacks | No store art seen |
| First action | 10: at the spawn spot itself. 9: a few steps away, up to about 5 s | 8: about 4-8 s. 7: about 5-10 s | 5: about 20-40 s | – | – | The spawn is not seen and the time is a guess |

Two notes on First action:
- It times **the first thing the game asks for**, which is often a training or starter step and not the core loop. Five marks are of that kind and carry a † in the table: Throw a Seed (training bar), Steal An Egg (starter egg and treadmill), Climb For Animals Eggs (treadmill), Dig For Eggs (training bed) and Drill for Eggs (training rock). Max's stopwatch times (shot list) will let v003 score the core action instead.
- A 10 needs the action at a spawn spot that is seen in a large frame. No map has that yet.

**Score.** The score is the average of the marks, rounded to the nearest half point. Nothing else goes into it. Where a mark is "?", the average is taken over the marks that exist, and the table says so. Maps are ranked by the unrounded average.

| Game | Images | Spawn view | Readability | First action | Landmark | Social | Thumbnail (map) | Cohesion | Average | Score |
|---|---|---|---|---|---|---|---|---|---|---|
| Steal a Brainrot | good | inferred | 10 | 9 | 5 | 10 | 7 | 8 | 8.2 | **8** |
| Adopt Me! (benchmark) | good | missing | 8 | ? | 10 | 8 | 5 | 9 | 8.0 (5 marks) | **8** |
| Escape Tsunami For Brainrots! | good | inferred | 10 | 9 | 5 | 8 | 9 | 5 | 7.7 | **7.5** |
| Max's reference game (unnamed) | partial | missing | 8 | ? | 5 | 7 | ? | 9 | 7.25 (4 marks) | **7** |
| Break and Steal an Egg | partial | inferred | 9 | 8 | 7 | 8 | 4 | 7 | 7.2 | **7** |
| Throw a Seed | partial | seen | 9 | 9† | 4 | 6 | 6 | 9 | 7.2 | **7** |
| Plants & Brainrots | partial | seen (2025 frame) | 8 | 7 | 5 | 9 | 6 | 8 | 7.2 | **7** |
| Drill to Earth's Core | good | seen | 9 | 5 | 9 | 6 | 5 | 8 | 7.0 | **7** |
| Dig to Earth's CORE! | partial | inferred | 8 | 8 | 7 | 5 | 5 | 7 | 6.7 | **6.5** |
| Pet Simulator 99 (benchmark) | partial | inferred | 9 | 9 | 7 | 6 | 1 | 8 | 6.7 | **6.5** |
| Climb For Animals Eggs | partial | inferred | 8 | 9† | 7 | 7 | 4 | 5 | 6.7 | **6.5** |
| Throw Food For Animals | partial | missing | 9 | ? | 4 | 6 | 6 | 8 | 6.6 (5 marks) | **6.5** |
| Steal An Egg | partial | inferred | 8 | 9† | 3 | 8 | 4 | 7 | 6.5 | **6.5** |
| Fish It! | partial | inferred | 7 | 9 | 6 | 5 | 4 | 8 | 6.5 | **6.5** |
| Drill for Eggs (new) | partial | seen (small frames) | 8 | 9† | 4 | 8 | 3 | 6 | 6.3 | **6.5** |
| Grow a Garden | partial | inferred | 8 | 7 | 3 | 9 | 5 | 5 | 6.2 | **6** |
| Dig For Eggs | partial | inferred | 7 | 9† | 3 | 7 | 3 | 4 | 5.5 | **5.5** |
| Dig DEEPER for Brainrots! | partial | inferred (HUD only) | 6 | ? | 5 | 7 | 4 | 5 | 5.4 (5 marks) | **5.5** |
| Dig for Dinos! | partial | seen | 6 | 7 | 5 | 5 | 2 | 5 | 5.0 | **5** |

**Ties.** Three maps tie at 7.2 (Break and Steal an Egg, Throw a Seed, Plants & Brainrots). Three tie at 6.7, and two at 6.5. Section 5 orders the tie at 7.2 by evidence confidence. Max's reference game (7.25) is not ranked: it has four marks from four images. 7.25 is exactly halfway between 7 and 7.5; it is held at 7 because two marks are missing.

**Tally.** Images: good for 4 maps, partial for 15. Spawn view: seen for 5, inferred for 11, missing for 3. Landmark mark of 7 or more: 6 maps. Of 5 or less: 12 maps.

Scores come from images only. Expect them to move by up to 1 point once Max's screenshots arrive.

### No asterisks any more

v001 marked three scores with * because they sat more than half a point below their average. With the rule above, no score departs from its average. What happened to the three:
- **Max's reference game:** still 7. Its average is now 7.25, over four marks.
- **Climb For Animals Eggs:** still 6.5. Its average fell from 7.3 to 6.7, because its store art earns a 4, not an 8. v001's reason for the gap ("the store art promises floating islands the game does not show") was wrong: the platforms in the sky are real, and only the styling differs (section 8, E1).
- **Dig For Eggs:** now 5.5, equal to its average. v001 held it at 5.

### What moved, and why

Scores that changed: Throw a Seed 8 → 7 · Plants & Brainrots 8 → 7 · Throw Food For Animals 8 → 6.5 · Break and Steal an Egg 7.5 → 7 · Steal An Egg 7 → 6.5 · Dig to Earth's CORE! 7 → 6.5 · Pet Simulator 99 7 → 6.5 · Grow a Garden 6.5 → 6 · Dig DEEPER for Brainrots! 6 → 5.5 · Dig For Eggs 5 → 5.5. Unchanged: Steal a Brainrot, Adopt Me!, Escape Tsunami For Brainrots!, Max's reference game, Drill to Earth's Core, Fish It!, Climb For Animals Eggs, Dig for Dinos!.

The 29 marks that changed (v001 → v002):

| Game | Mark | v001 | v002 | Why |
|---|---|---|---|---|
| Plants & Brainrots | First action | 9 | 7 | Its own row estimates 5-10 s (walk to the seed stall, a shop screen, then plant). The only spawn frame is from 2025-10-14. |
| Throw Food For Animals | First action | 8 | ? | The spawn is not captured and the time is a guess. |
| Adopt Me! | First action | 7 | ? | The spawn is inside the house (wiki text). No image shows it, and both timings are guesses. |
| Pet Simulator 99 | First action | 10 | 9 | 1-5 s is an estimate, and the exact spawn point is not confirmed. |
| Fish It! | First action | 10 | 9 | 2-4 s is an estimate, and the frame is not the first frame. |
| Grow a Garden | First action | 8 | 7 | 1-2 s is only the jump to the seed stall. Planting needs buy, jump back, plant: about 6-10 s. |
| Dig DEEPER for Brainrots! | First action | 7 | ? | The time is a guess, and the only spawn frame shows no layout. |
| Dig for Dinos! | First action | 5 | 7 | True first frames show the mine field 30-60 studs ahead (5-10 s). The old 5 punished the walk on later trips, which this mark does not measure. |
| Throw a Seed | Landmark | 7 | 4 | Its own row says there is no tall built landmark. What is left is the canyon (the axis, from the shared kit) and pull-up bars that repeat in every garden. |
| Plants & Brainrots | Landmark | 8 | 5 | The gate is big and shows live timers, but all six are the same, so you cannot steer by it. |
| Throw Food For Animals | Landmark | 8 | 4 | "The lane itself" is the axis, not a shape. Nothing tall stands in the base area. |
| Escape Tsunami For Brainrots! | Landmark | 6 | 5 | Nothing built. The wave is a moving threat, and no saved game frame clearly shows one. |
| Steal An Egg | Landmark | 5 | 3 | No built landmark: only players' giant pets, the same case that earns Grow a Garden a 3. |
| Max's reference game | Landmark | 7 | 5 | A glowing strip with a small pad at its far end. Nothing tall or one-of-a-kind. |
| Dig for Dinos! | Landmark | 6 | 5 | The stone arches are tall but repeat along the paths. |
| Throw a Seed | Thumbnail (map) | 9 | 6 | All five gallery images are Throw Food's with the projectile and target swapped. Two show flat walls, not the terraced canyon or the garden. One is a diagram. |
| Plants & Brainrots | Thumbnail (map) | 7 | 6 | Only one image lifts the camera over a corner of a plot. The island never appears. |
| Throw Food For Animals | Thumbnail (map) | 9 | 6 | One image looks down the real axis with the real kit, but staged bare. Another is a diagram of zone order, not a view. |
| Break and Steal an Egg | Thumbnail (map) | 5 | 4 | Painted arenas, or only stud grass, a wall strip and one guardian. No corridor, safe line or base row. |
| Steal An Egg | Thumbnail (map) | 5 | 4 | Painted guardians on plain floors in all five images. Never the map. |
| Max's reference game | Thumbnail (map) | 7 | ? | The four images are game screenshots, not store art. |
| Drill to Earth's Core | Thumbnail (map) | 7 | 5 | The drill in a generic cave, and a symbolic Earth. The lobby, portal and settlements never appear. |
| Dig to Earth's CORE! | Thumbnail (map) | 7 | 5 | A pit on a flat green baseplate: the right idea, none of the real surroundings. |
| Pet Simulator 99 | Thumbnail (map) | 3 | 1 | Flat pet illustrations on plain backgrounds. No world at all. |
| Grow a Garden | Thumbnail (map) | 7 | 5 | One plot's beds and fences under giant crops. The island, stalls and other gardens never appear. |
| Climb For Animals Eggs | Thumbnail (map) | 8 | 4 | The idea is true, but drawn in a kit the game does not use. The base is never shown. |
| Dig DEEPER for Brainrots! | Thumbnail (map) | 6 | 4 | Tunnels and one cross-section. The lobby, bases and mine entrance never appear. |
| Dig For Eggs | Thumbnail (map) | 6 | 3 | Illustrated dirt mounds and a burrow. Neither the plot nor the dig site appears. |
| Dig for Dinos! | Thumbnail (map) | 6 | 2 | Realistic caves and cliffs that the game does not have. |

What the re-score changes overall:
- **Landmark.** v001 gave 10 of 18 maps a 7 or more while its summary said almost none had a landmark. Now 6 of 19 do, and the summary says the same thing.
- **The three-way tie at the top is gone.** v001 had Throw a Seed, Plants & Brainrots and Steal a Brainrot all at 8.2, in an order it never explained. Steal a Brainrot now stands alone at 8.2. It is also the only one of the three with a good image set.
- **Marks kept on purpose.** Steal a Brainrot: first action 9 (a new player with chevrons to the carpet, yt_05), landmark 5 (the carpet and a low cave), thumbnail 7 (the real carpet and bases, never the whole arena). Escape Tsunami: thumbnail 9 (thumb_03 matches the real corridor). Adopt Me!: landmark 10 (the balloon is the tallest shape in two overviews). Drill to Earth's Core: landmark 9 (the portal in the hill closes the road). Break and Steal an Egg: landmark 7 (the countdown board spans the corridor). Climb: landmark 7 (the tall climbing wall at the edge of the base field). Dig to Earth's CORE!: landmark 7 (the waterfall arch on the horizon).

---

## 5. The top 3 maps, and why

### How the order is set

- Maps are ranked by the average of their six marks (section 4). Benchmarks and Max's unnamed reference game are not ranked.
- Ties are stated. Tied maps are ordered by **evidence confidence**: how sure the images make me. Four things count: the spawn view tag, whether the plot arrangement is seen, how old the frames are, and whether the evidence is the game's own.
- **"Layout not seen" is applied evenly.** v001 used an unseen plot layout as a reason against Throw Food For Animals, but not against Throw a Seed, which has the same gap. In v002 a gap in the evidence never moves a map up or down by itself. It only orders maps that are tied.

| Rank | Map | Average | Images | Spawn view | Plot arrangement | Frames |
|---|---|---|---|---|---|---|
| 1 | Steal a Brainrot | 8.2 | good (15) | inferred | Seen: two rows across the carpet (yt_01). "4 per side" is a guess. | Dates unknown; one frame is from an account with building tools |
| 2 | Escape Tsunami For Brainrots! | 7.7 | good (20) | inferred | Seen in part: a row at the start of the corridor. All 8 bases never in one frame. | All from advanced accounts; none clearly shows a wave |
| 3= | Break and Steal an Egg | 7.2 | partial (13) | inferred | Seen: a row behind the safe line, facing the corridor (yt_01, yt_02). All 7 never in one frame. | All under three months old |
| 3= | Throw a Seed | 7.2 | partial (21) | seen | **Not seen:** 1 of 5 gardens. | November 2026. Store art and wall kit are not its own. |
| 3= | Plants & Brainrots | 7.2 | partial (26) | seen, in a 2025 frame | **Not seen:** one island is seen well; how the 6 sit is unknown. | Spawn and neighbour frames are 13 months old, from before the rename |

### 1. Steal a Brainrot — 8/10

Readability 10 · first action 9 · landmark 5 · social 10 · thumbnail 7 · cohesion 8 (average 8.2). The template of the steal wave (25.8 M peak).

Why it is a top map:
- **One shared spine that every base faces.** A red carpet runs down the middle and the bases face it from both sides (yt_01, yt_02). Every trip passes every door, and every base is visible from every other.
- **The source sits at one end.** Creatures walk out of a cave at the end of the carpet (wiki), so the street has a direction and a focal point.
- **Services live between the bases and the spine,** never in a far-off hub.
- **Progress shows from across the map:** bases gain floors with rebirths (thumb_04, yt_03; wiki).
- **Defence and income are public:** the laser lock and the collect pad sit at the door, facing the carpet (yt_07).
- **It is cheap to run:** flat light, few unique props, simple parts. A game that peaked at 25.8 M players very likely runs on low-end phones. That is an inference; nothing was measured.
- **Its store art shows real map pieces** (the carpet and the bases), which only one other game here does.

What it gets wrong: grey boxes on default stud grass; nothing built that you would steer by except the carpet and a low cave; the bases look alike; nameplates are small at a distance.

What is not proven: the true first frame (the only new-player frame has the camera turned), and the number of bases per side.

### 2. Escape Tsunami For Brainrots! — 7.5/10

Readability 10 · first action 9 · landmark 5 · social 8 · thumbnail 9 · cohesion 5 (average 7.7). Created 2025-12-15; a 4.99 M peak; quiet now (2,644 playing). It ranks high for how its layout works, not for how it looks.

Why it is a top map:
- **One straight axis, and farther means rarer.** Bases and stalls stand at the start. Rarity areas follow one after another, away from the base (wiki; thumb_03).
- **The homes form a starting line that faces the action.** Bases stand side by side at the head of the corridor, so everyone sees everyone's base (yt_02_f3, yt_05_f3).
- **The run has a rhythm of risk and rest.** Gaps between the areas let players hide from the waves (wiki).
- **The first action is close.** The first area starts right past the stalls, 20-40 studs away (estimate).
- **Progress adds height.** A base grows by levels and floors (yt_04; wiki).
- **One store image is the real map.** thumb_03 looks down the corridor from high up, and it matches the game frames: the same stepped green floor, orange stud walls and green caps (yt_02_f3, yt_03_f3, yt_04_f3). No other game in this study does that.
- **Probably the cheapest map studied:** flat lanes, plain walls, no foliage.

What it gets wrong: bare default parts and empty floors (cohesion 5); nothing built to remember (landmark 5); bases that differ only by paid skins; a long, slow run at starting speed.

What is not proven: that the wave can be seen from the base (the wave is clear only in store art; no saved game frame shows one); the true first frame; all 8 bases in one view. The shot list now asks for these.

### 3. A three-way tie at 7/10 (average 7.2)

In order of evidence confidence.

#### 3a. Break and Steal an Egg

Readability 9 · first action 8 · landmark 7 · social 8 · thumbnail 4 · cohesion 7. Created 2026-09-05; 41,628 playing.

Why it is in the top group:
- **Every base looks down the one axis of progress.** From the base strip you see straight down the corridor, over the safe line, to the first zone's eggs and guardian, with farther zone colours behind (yt_01).
- **A landmark that is also an appointment.** A board spans the corridor at the safe line and counts down to a rare egg (yt_01). Among the wave's plot games, only this board and Climb's wall earn a landmark mark of 7.
- **Shops stand on the line players cross most,** and the safety rule is written on the ground there.
- **Zones follow end to end, each with one colour and one giant guardian** (yt_04 to yt_07).
- **The first action is close:** a new player hits an egg just past the line (yt_04).

What it gets wrong: tall, plain brick walls; a flat base strip with no framing; painted store art that never shows the corridor, the line or the bases (thumbnail 4); name tags piling up over the pens.

Why it comes first in the tie: its plot arrangement is seen, and every frame is under three months old. Only the direction you face at spawn is inferred.

#### 3b. Throw a Seed

Readability 9 · first action 9† · landmark 4 · social 6 · thumbnail 6 · cohesion 9. Created 2026-11-07 and rising (27,264 playing). v001 ranked it first.

**What is not its own.** Throw a Seed reuses Throw Food For Animals' thumbnail template and wall kit.
- All five gallery images are Throw Food's five with only the projectile and the target swapped. thumb_02 is Throw Food's thumb_01: the same avatar in the same pose on the same grass block, the same stepped blocks in the same order, the same yellow arc, gold ring and price card. Only the seed and the tree differ from the burger and the phoenix. thumb_03 is Throw Food's thumb_03, thumb_01 its thumb_04, thumb_04 its thumb_02, thumb_05 its thumb_05. The two icons share one composition.
- In game, the terraced checker walls with grass-drip caps and trees on the ledges are the same construction in both (Throw Food's yt_01; Throw a Seed's yt_05_f1, yt_04_f1, yt_04_f2). So are the pull-up trainer on a round yellow pad, the striped stalls with a floor ring, the HUD layout and the capacity sign.
- Throw Food was created 2026-09-18 and Throw a Seed 2026-11-07, so the kit is Throw Food's or a shared supplier's. Max's ref_04 shows the same kit again.

**What is its own**, as far as the saved frames show. It is ranked only on these:
1. **The spawn view is the progression.** You appear in a spawn bubble at the canyon head. A stall on the left and the training bar on the right frame a gateway, and the throw strip and the canyon run straight ahead to the horizon (yt_05_f1; a new player at the same spot in yt_04_f1). No Throw Food spawn frame exists, so this is evidenced only here, not proven unique.
2. **The garden is a pocket whose walls are the plot.** Empty-plot markers and placed plants sit on the terraces (yt_04_f2, yt_02_f3). In Throw Food the collection stands in fenced pens on the open floor.
3. **Denser, more ordered dressing:** flowers, mushrooms and block trees at steady spacing on the ledges, lanterns, picket fences, softer light with cast shadows.
4. A hub corner with three leaderboards beside a training station (yt_02_f1), and a grey stone ramp (yt_03_f2).

**Three of v001's reasons do not hold:**
- *"Distance reads as colour … without a single sign."* Not shown in game. At normal size the canyon reads as all green (yt_05_f1, yt_04_f1). Enlarged, one change shows far away: a pale sand strip about 30-50 pixels wide. No frame shows an orange, lava or purple band. The coloured blocks are in the store art, which is Throw Food's diagram. In Throw Food's own flight footage the zone's name is shown on screen, so neither game supports "without a sign".
- *"The walls work" and "one voxel kit".* True, but it is the shared kit, so it is no extra credit for this game.
- *"One image explains the game."* That image is Throw Food's.

What it gets wrong: nothing tall marks the hub or a garden; gardens are hard to tell apart. Not seen: how the 5 gardens sit.

Of the 18 maps, this kit family is the closest to our Candy look, and Throw a Seed's dressing is the tidiest version of it.

#### 3c. Plants & Brainrots

Readability 8 · first action 7 · landmark 5 · social 9 · thumbnail 6 · cohesion 8. A 2025 mega-hit (8.76 M peak), quiet now (1,907 playing). v001 ranked it second.

Why it is in the top group:
- **Every plot is a complete loop.** Spawn, seed stall, planting rows, earning podiums and sell stall are all on your own island, a few seconds apart (yt_01, yt_04, yt_09).
- **Every plot has its own focal point with live information.** Your lane ends at a tall gate with a billboard showing boss and luck timers (yt_01, yt_02). It gives the eye a target and a reason to look down your lane. It is not a landmark: all six gates look the same. (v001 called it one.)
- **Plots are separated by open water, not walls.** Ownership is obvious, and a neighbour's collection stays readable across the gap by its silhouettes, colour and number (yt_07, yt_11). Its labels are not legible at that distance. (v001 said they were.)
- **One colour per job.** Green lawn, dark lane, cream walkway, sand podium platform, brown unbought rows. The plot reads at a glance.
- **Progress is physical.** Unbought rows and slots are dull tiles with a green price pad. Buying fills the plot.
- **You spawn facing the action,** with one short line on screen telling you what to do first (yt_01, dated 2025-10-14, build v3636).
- **Huge, simple mesas close every long view,** so the world never ends in empty space.

What it gets wrong: every gate looks the same, so you can't find your own island from afar; late-game clutter buries the colour zoning; the shared central island is behind a paid unlock.

Why it comes last in the tie: the 6-island arrangement is not seen, and the two reasons that rest on the spawn frame (the gate with live timers, spawning facing the action) rest on one frame that is 13 months old. Treat both as unconfirmed for today's build until Max's shot 1 for this game arrives.

### The benchmark: Adopt Me! — 8/10

Readability 8 · first action ? · landmark 10 · social 8 · thumbnail 5 · cohesion 9 (average 8.0 on five marks).

It does what none of the ranked maps do. Its arrival view is designed: from the tunnel exit, one straight path frames the red bridge with the Nursery behind it (wiki_map_03). Its tallest landmark also does a job: the striped balloon is a ride, and it shows above the trees from most of the map. Its buildings are shaped like what they do (a giant bone on the Nursery roof, a mug-shaped building that is probably the coffee shop). A ring of mountains closes every view and hides distant geometry. It is a town, not a plot game, so it is the bar for our landmark and hub rather than a layout to compare.

### Not in the top group: Throw Food For Animals — 6.5/10

Readability 9 · first action ? · landmark 4 · social 6 · thumbnail 6 · cohesion 8 (average 6.6 on five marks). The biggest game of the wave (2.42 M peak, 136,779 playing). It did not start the wave: section 3 lists six older places with an "X for Animals" title. Its loop is ours on a flat axis.

v001 gave it 8 and called it "close behind". Three marks changed: its spawn is not seen, so the first action has no mark; nothing built stands out (landmark 4); and its store art shows a bare, staged lane (thumbnail 6). Its base area is also boxed in by plain walls.

Two ideas still matter most:
- **The camera travels the distance.** It follows the thrown food down the lane and shows every zone in seconds (yt_01, yt_02). Our dive camera does the same job.
- **One picture explains the whole loop** (thumb_01). But that picture is now a taken template, used unchanged by Throw a Seed (section 6).

### One kit family

Throw Food For Animals, Throw a Seed and Max's reference game are one kit family, not three independent maps. Shared, as far as the images show: the terraced checker wall with a grass-drip cap, the trainer on a round pad, the striped stall with a floor ring, the capacity sign, the HUD layout, and (for the first two) the whole set of store images. So a principle "shown by" two or three of them is shown once.

---

## 6. Common mistakes to avoid

**How the game is sold**
1. **The store art never shows the world.** Only 2 of the 18 games clearly show their real map in store art. (v001 said 4 of 17.)
   - **Yes:** Escape Tsunami For Brainrots!. One image shows the whole corridor as it looks in game (thumb_03).
   - **Yes, in pieces:** Steal a Brainrot. The carpet and the bases appear, but never the whole arena (thumb_04, thumb_05, icon).
   - **Only simplified:** Throw Food For Animals. One image looks down the real lane, but with flat, bare walls (thumb_03). Another is a diagram of the zone order (thumb_01).
   - **Not counted separately:** Throw a Seed. Its five images are Throw Food's five with the projectile and target swapped.
   - **A corner or a blurred backdrop:** Plants & Brainrots (thumb_09), Grow a Garden (one plot's beds), Dig to Earth's CORE! (a pit on a flat baseplate), Adopt Me! (buildings as soft backdrop).
   - **No map at all:** the other 10, among them Drill for Eggs.

   Our map is the pitch, so at least one thumbnail must be the world.
2. **Store art that shows a look or a world the game does not have.** Dig for Dinos! (realistic caves and cliffs), Break and Steal an Egg (painted arenas), Dig For Eggs (polished art over a default baseplate), Drill for Eggs (its October art and loading screen drew a tunnel cross-section; the game has open pits). A milder case is Climb For Animals Eggs: its platforms in the sky are real, but the art restyles them as a yellow lattice tower and an earthy floating island. The vault's thumbnail note flags this too. Render our thumbnail from the real kit.

**Identity**
3. **No landmark.** 12 of the 19 scored maps get a landmark mark of 5 or less.
   - Nothing built to remember (marks 3-4): Steal An Egg, Grow a Garden, Dig For Eggs, Throw Food For Animals, Throw a Seed, Drill for Eggs. They have only the axis, repeated plot pieces or players' collections.
   - Something unique, but small, moving or repeated (mark 5): Steal a Brainrot (the carpet and a low cave), Escape Tsunami (the wave), Plants & Brainrots (six identical gates), Dig DEEPER (a timer board), Dig for Dinos! (repeated arches), Max's reference game (a glowing strip).

   Players' collections end up as the only landmarks.
4. **Plots that all look the same.** Plants & Brainrots' gates, Steal a Brainrot's grey boxes, Escape Tsunami's shelf frames, Dig DEEPER's bases, Dig For Eggs' yards, Drill for Eggs' pens. You cannot find your own plot from afar.
5. **Untreated default surfaces and flat light.** Grow a Garden, Dig For Eggs and Escape Tsunami look unfinished. Studs are not the problem: Throw a Seed is all studs and looks designed. Defaults with no framing or variation are.

**Layout**
6. **The goal is hidden from home.** In every vertical game here the goal is not a view from home: Drill to Earth's Core (a depth gauge), Dig to Earth's CORE! (from above, the pit is a flat brown square), Dig For Eggs (a flat dig field), Climb For Animals Eggs (no saved frame shows the zones from the base), Drill for Eggs (neither the drill strips nor the pits are in the spawn view, and no view of the whole descent was found).
7. **Bases boxed in by tall, plain walls.** Steal An Egg, Throw Food's base area, Break and Steal's corridor, Drill for Eggs' farm row, Pet Simulator 99's walls of trees. There is no view out and no skyline.
8. **Long walks before the first action or between stops.** Dig for Dinos! (plot to mine on every trip), Drill to Earth's Core (party wait plus cutscene, about 25-40 s), Adopt Me! (house, tunnel, then town), Grow a Garden (wide empty fields).
9. **Teleport buttons instead of a readable space.** Dig For Eggs and Grow a Garden lean on them, so players never learn the map.
10. **Dead space and scattered services.** Wide, empty floors between rows (Steal a Brainrot, Max's reference game, Grow a Garden). Stalls that are small, far apart and unframed (Drill for Eggs).
11. **The busiest social space behind a paywall** (Plants & Brainrots' central island).

**Readability on a phone**
12. **Collections bury the layout.** Giant glowing animals and crops hide fences, pads and signs (Steal An Egg yt_01, Throw Food yt_04, Plants & Brainrots late game, Grow a Garden, Drill for Eggs yt_11_f3 and yt_06_sb6, where they also bury the owner labels).
13. **Labels pile up.** Name tags and income labels overlap at a distance (Break and Steal an Egg, Max's ref_04). Steal a Brainrot's nameplates are too small.
14. **Dark nights, heavy colour grading and clashing colours.** Fish It! and Throw Food at night, Drill for Eggs at night and in events (the floor turns almost black, yt_10_sb12, yt_09_sb17), Adopt Me!'s Halloween grade, Dig for Dinos!'s muted grade, Dig DEEPER's lime floor with neon green walls and grey studs.
15. **A HUD that covers the phone screen** (Fish It!, Dig to Earth's CORE! yt_04). Keep the key world view clear of the HUD's corners.

**Originality (ours in particular)**
16. **Our pitch is less unique than v001 said.** Our title, one layer name, our stat name, our top creature and the obvious thumbnail all exist on Roblox already. The Originality watch below lists them in order. Our dens and thumbnail must read differently, for example as dens in the walls of each player's own shaft in the cliff, not one tunnel and a pocket.

### Originality watch (for CP1)

This list replaces two claims in v001 that contradicted each other: that Dig for Dinos! is "the closest concept to ours on paper" (D4 and the shot list), and that a dead Dig for Pets is "the nearest concept to ours on paper" (section 10). It also corrects a third: that Drill Blocks For Animals has "the title closest to ours" (section 9).

**How it was made.** Store text and store art only, read on 2026-11-27 between 01:00 and 01:40 UTC:
- the names and descriptions of 411 games (every game returned by 41 Roblox search queries, plus this study's dig games), read through the Roblox games API;
- the saved images in `refs/`;
- four third-party pages for layer and creature names (section 12).

No game was played, so names used only inside a game are not covered. Our own names come from the game's config (`src/Shared/GameConfig.luau`): layers 1 to 7 are Grass Roots, Clay Burrows, Stone Caves, Hidden Lake, Crystal Caverns, Dino Valley and Magma Core.

#### A. Flags, most serious first

1. **Our exact title is used twice.**
   - Dig For Animals (TimaSisera): created 2026-07-24, last updated 2026-10-13, 0 playing, peak 47.
   - Dig for Animals (Karpath Games): created 2026-10-19, last updated 2026-10-30, 0 playing, peak 112. It is a re-titled Dig for Pets: its description still welcomes players to Dig for Pets, and one gallery image still shows that title (`refs/dig-for-animals-karpath/thumb_01.png`). Its text copies Dig to Earth's CORE! with pets swapped in for treasures.
   - Both are dead, but a Roblox search for "Dig for Animals" returns both, so our title is not unique.
   - Six more titles are close: Dig Down For Animals (the only one still being updated: 2026-11-26), Dig For Animals Eggs, Dig & Hatch Animals!, Dig and Hatch Animals, Dig Fossils & Revive Animals and Mine For Animals!. None has more than 11 players. Drill Blocks For Animals is live (2,884 playing) and close too. v001 called it the closest; it is not.
2. **Our layer 5, Crystal Caverns, is an exact match**, and it is in the game with our exact title. TimaSisera's description names its layers: Topsoil, Clay, Granite, Crystal Caverns, the Molten Frontier, then Outer Space and Heaven. The same list touches two more of ours: Clay (our layer 2 is Clay Burrows) and a molten last earth layer (ours is Magma Core). A dead game is also simply titled Crystal Caverns.
3. **"Seven layers down to a lava core" is another game's pitch, almost word for word.** Dig for Pets (Santito Games; dead, 0 playing, peak 1,813) promises 7 layers down to a lava core in its description. Same count, same end point as ours. Relatives: Dig Tycoon (10 layers to the core; created 2026-11-12, 5 playing), Dig to Earth's CORE! and Drill to Earth's Core.
4. **Our stat name, Dig Power, is shared.**
   - Dig For Eggs (live, 1,051 playing): the task line at the top of its screen reads Train Dig Power (`refs/dig-for-eggs/yt_01.jpg`).
   - Dig Down For Animals: its description tells players to train their Dig Power to go deeper.
   - +1 Dig Per Click (3 playing, peak 257): Dig Power in its description.
   - Relatives: Drill Power (Drill Blocks For Animals), Shovel Power (Shovel Snow For Eggs), Power (Drill for Eggs).
5. **The obvious thumbnails are taken.** See B below.
6. **Our layer themes are the stock sequence.** Drill to Earth's Core (live, 7,330 playing) has these layers according to a third-party wiki (not checked in game): Grass, Dirt, Stone, Clay, Fossil, Crystal, Toxic, Frozen, The Abyss, Void, Glowing Core, Heart of the Earth. Grass, clay, stone, crystal and a core match five of our seven themes, and its Fossil layer matches our Dino Valley. The order is close to ours but not the same. Only Hidden Lake has no counterpart. More crystal and lava zones: Drill for Eggs names crystal, volcanic and snow biomes in its event banners (`refs/drill-for-eggs/yt_10_sb2.jpg`, `yt_08_f3.jpg`, `yt_07_sb4.jpg`), and Dig an Egg (167 playing) lists a crystal level and an inferno level among 15 underground levels.
   - **Not found:** Grass Roots, Clay Burrows, Stone Caves, Dino Valley and Magma Core appear in none of the 411 names and descriptions. "Hidden lake" appears once, in an unrelated animal-survival game. Searching Roblox for each of our seven layer names as a title found only the dead Crystal Caverns game.
7. **Our top creatures are stock.**
   - **Phoenix** (our Magma Core mythic). Throw Food For Animals' store image shows a golden phoenix with a price card as the far target (`refs/throw-food-for-animals/thumb_01.png`). Drill for Eggs has a Fire Phoenix on a farm and a Void Phoenix Egg label (`refs/drill-for-eggs/yt_11_f3.jpg`). Fish an Animal! (13 playing) lists phoenixes among its animals. Third-party lists put a phoenix at the top of one Throw Food area (not of the whole game) and among the rarest creatures in Raise Animals.
   - **Dinosaurs** (our Dino Valley; our config also lists a T-Rex as a showpiece). A T-Rex with a price is the prize in TimaSisera's store art and in Bike For Egg!'s. Dig for Dinos! is built on dinosaurs, and a Roblox search found five more dig titles that are (Dig And Revive Dinos, Dig and Steal Dinosaurs, a second Dig For Dinos, Dig Up the T-Rex, Dig Up Dinosaurs).
   - **Dragons** (our config lists a Core Dragon as the Magma Core secret). Dragons fill Karpath's store art; Drill for Eggs' old key art shows a Dragon Egg; Climb For Animals Eggs' art shows a dragon or a T-Rex guarding the top island.
8. **Our loop is described in nearly our words elsewhere.** Dig down, find animals, keep them at home for cash:
   - TimaSisera's Dig For Animals: dig down a pit, hatch animals, place them in your base to earn; every layer hides one top egg, and the whole server sees who finds it.
   - Dig Down For Animals: dig down as far as you can, collect animals from different areas, earn from them.
   - Drill for Eggs: go down, bring eggs home, animals earn (also offline).
   - Dig for Dinos!: find baby dinos in caves without waking the dangerous ones.
   - Fall for Animals (dead): fall deeper into a shaft and steal eggs from sleeping animals.
9. **Two neighbours of our verbs are taken.** Luring with food belongs to the throw games (Throw Food For Animals; Throw Traps for Animals, 171 playing, uses food to lure rarer animals). Sleeping guardians are stock (Hike For Eggs, Steal an Entity Egg!, Steal A Pet And Ride It!, Bike For Egg!).

#### B. Store-art templates that are taken

Ranked by how close each is to what our map would naturally produce.

1. **The tunnel and the pocket.** A side-on cut through dirt: the avatar digs in one pocket, a rare creature or egg waits in another. Used by Dig For Animals (TimaSisera: icon, thumb_01), Drill for Eggs (its October key art and loading screen: yt_03_f1, yt_06, yt_08_sb0), Dig For Animals Eggs (icon), Dig for Dinos!, Dig DEEPER for Brainrots! (thumb_02) and, as a burrow, Dig For Eggs.
2. **A shaft from the grass into a purple crystal cave with a giant creature.** Dig Down For Animals (thumb_02). Close to our Crystal Caverns.
3. **A water creature rising from a pool in a dug hole.** Dig Down For Animals (thumb_06). Close to our Hidden Lake.
4. **The throw template.** A side-on row of stepped zone blocks, a throw arc, a rare creature in a gold ring, and a name and price card. Throw Food For Animals (thumb_01), reused unchanged by Throw a Seed (thumb_02). Its creature is a phoenix. v001 praised this image as a model for our thumbnail; it is a template to avoid.
5. **A crystal creature at a glowing cave mouth,** and **a shared mine field split into zones** (Dig for Dinos!).
6. **Before-and-after comparisons:** day 1 against day 100, a small hole against a huge pit, a cheap tool against a costly one (Karpath's Dig for Animals, Dig for Dinos!, Dig to Earth's CORE!).

#### C. Games, closest to our pitch first

The order is my judgement.

| Rank | Game | Why it is close | State on 2026-11-27 |
|---|---|---|---|
| 1 | Dig For Animals (TimaSisera) | Our exact title. Named layers, among them Crystal Caverns. Animals earn in a base. Tunnel-and-pocket store art. | Dead: 0 playing, peak 47 |
| 2 | Dig Down For Animals (YSALP GAMES) | Near title. Dig Power. Animals from different areas earn. Crystal-cave and pool store art. | Tiny but updated 2026-11-26: 2 playing, peak 124 |
| 3 | Dig for Pets (Santito Games) | Seven layers down to a lava core, with hatchable pets. | Dead: 0 playing, peak 1,813 |
| 4 | Dig for Dinos! (Nibblebyte) | Animals in caves that must not be woken. | 12 playing, peak 8,218 |
| 5 | Drill for Eggs | Go down, carry eggs home, animals earn offline. | Faded: 94 playing, peak 29,175 |
| 6 | Dig For Eggs | A plot, digging and pets; trains Dig Power. | Live: 1,051 playing, peak 29,393 |
| 7 | Dig for Animals (Karpath Games) | Our exact title, but pets boost digging and there is no earning base. | Dead: 0 playing, peak 112 |
| 8 | Fall for Animals | A shaft, and sleeping animals at depth. | Dead: 0 playing, peak 1,197 |

#### D. What still looks ours, in this sample

- The words "coax" and "den" appear in none of the 411 descriptions. "Burrow" appears only in an unrelated horror game and in a carrot-farm game with 4 players.
- No description or image shows a side-on cliff that players stand in front of.
- Drill for Eggs, the only game near our pitch that ever drew a crowd, shows depth as open steps going down. Its own store art once drew a cross-section, and the game never built one. That supports gap 3 in the summary. It is also a caution: even that game avoided a real vertical shaft.
- This is a sample of store text and images. Roblox search hides some games. It is not proof that no such game exists.

#### E. If the newer world brief is used

`art/WORLD_BRIEF.md` (2026-11-27) swaps the seven earth layers for stacked biomes with working titles such as Blossom Valley, Crystal Falls, Candy, Neon Grid, Lava Wasteland, Space and Void Isles. **Those titles were not searched.** The themes are stock in this sample too:
- crystal, candy, snow, neon and galaxy worlds in Drill for Eggs;
- candy and desert worlds in Dig to Earth's CORE!;
- a void layer in Drill to Earth's Core;
- outer space in TimaSisera's Dig For Animals;
- crystal and lava zones in Break and Steal an Egg and Climb For Animals Eggs.

So the same care applies. The brief itself says ours must look clearly different.

#### For Max at CP1

Six things to decide or confirm:
1. **The title.** Two dead games already carry it, and six more are close. Keep it knowingly, or change it.
2. **Crystal Caverns.** An exact match in the game with our title. Rename layer 5, or accept it.
3. **Dig Power.** Shared with a live game and two small ones. Keep it, or pick our own word.
4. **The pitch line.** Do not describe the game as seven layers down to a lava core.
5. **The top creatures.** A phoenix, a T-Rex and a dragon are the wave's stock prizes. Ours need a look or a role of their own.
6. **The thumbnail.** Not the tunnel and the pocket, not the throw template, not a shaft into a purple crystal cave, not a creature rising from an underground pool.

---

## 7. What this means for Dig for Animals

These are principles, not a layout. Phase 2 turns them into concepts and tests them in Studio. Each one says what must be true and which games show it. P1 to P21 are numbered so CP1 can refer to them.

**Three notes before reading**
- **Evidence tags.** Where an example rests on a spawn view, it carries that view's tag: seen, inferred or missing (section 2).
- **One kit family.** Throw Food For Animals, Throw a Seed and Max's reference game share one kit (section 5). Where a principle cites two or three of them, count it as shown once.
- **A newer brief.** This section was written for the map idea in `art/ART_BRIEF.md`: a cliff cross-section with a shaft and a burrow for each player. `art/WORLD_BRIEF.md` (saved 2026-11-27) replaces that idea with one shared pit, biomes stacked downward and fenced plots on the surface. v002 does not re-target this section: that is Max's call, and the task here was to apply the critic's fixes. What it means:
  - Sections 3 to 6 and 8 to 12 do not depend on the map idea.
  - Worded for the old idea, so they need a re-read: "The one problem" below, P1, P2, P4, P5, P6, P8, P9, P10, P17, P18 and two rows of the numbers table (six plots in a row; today's shafts).
  - Carry over as they stand: P3, P7, P11 to P16 and P19 to P21.

### The one problem the genre never had to solve

Every game with a flat axis (lane, canyon, corridor, carpet) shows its progress from spawn for free: you stand at one end and look down it. Every game with a vertical axis (Climb For Animals Eggs, Drill to Earth's Core, Drill for Eggs and the four dig games) hides that axis from home. Most show a meter instead; Drill for Eggs steps its pits down out of sight of the farms. Our cross-section is the chance to show a vertical axis as a place.

But a cross-section can only be seen from in front. Standing on the cliff top, you look over the face, not at it. So "spawn on your own plot" (the genre's fastest first action) and "see the deepest layers from spawn" pull apart on a single cliff. Today's build shows the cliff only at the first dig press, through the dive camera (project note "First 60 Seconds", decision Q10). Phase 2 has to meet both requirements at once and prove it with timed walks.

### Show the depth (the deepest layers visible from spawn)

- **P1. Face the axis at spawn.** The maps whose spawn view is seen spawn you looking down the axis you will use: Throw a Seed (seen: two near objects frame the canyon ahead), Dig for Dinos! (seen: the path to the mine field), Drill to Earth's Core (seen: one road to the portal) and Plants & Brainrots (seen in a 2025 frame: your gate dead ahead). Break and Steal an Egg probably does too (inferred: in its one early frame the avatar faces the camera). For us, the first frame must hold the cross-section with Dino Valley and Magma Core in it. Vault: never spawn facing a wall, always the centrepiece ("Level Design for Roblox"); the first frame shows the main action ("Lobby and Hub Design").
- **P2. From afar, show bands and glow; save the detail for the dive camera.** A landmark needs 3 to 5 degrees of view to orient players, and under 2 degrees it is a speck on a phone (a rule of thumb from the vault note "Level Design Principles - Flow Sightlines and Landmarks"). At 400 studs, a 64-stud layer band covers about 9 degrees, but a 6-stud den opening covers under 1 degree. So the spawn and hub views should read as colour bands, shaft lines and glow; dens and animals are for close views. Throw Food does the same: far zones are only seen in camera flight.
- **P3. One colour per layer, two cues at each boundary.** Zone games give each zone a signature colour. Seen in game frames: Break and Steal an Egg (the zones of its corridor), Climb (one floor colour per zone), Drill for Eggs (one floor colour per pit), Dig to Earth's CORE! (one colour per layer underground) and Throw Food (the floor colour changes by zone in flight, yt_01). Throw a Seed's colour bands appear only in store art. No game here proves that colour alone is enough: Throw Food also shows the zone's name on screen, and Drill for Eggs paints each pit's reward level on its floor. So change at least two cues at each boundary: colour plus light, or colour plus silhouette (vault: thresholds). Let light tell depth, as Drill to Earth's Core does: each deeper layer glows in its own colour.
- **P4. Let the camera travel the distance.** Throw Food's camera follows the food down the lane. In Throw a Seed the seed travels, not the player. Our dive camera is the same tool, so build the cross-section to be seen from the side-on dive path, not only from spawn.

### Six shafts, all readable from the hub

- **P5. One shared face that every plot uses.** The best plot layouts give all plots one shared thing to face, so every trip shows every rival: Steal a Brainrot's carpet, Break and Steal's corridor, Escape Tsunami's track, and Drill for Eggs' farm row above pits that everyone shares. (Throw a Seed's canyon probably works the same way, but only one garden is seen.) For us that thing is the cross-section itself. Six shafts in one face would be the most visible "base row" in the genre. Keep all six in one frame from the hub and the viewing spot, and let players see rivals from where they spend most time (their own plot), not only from the hub.
- **P6. Separate plots with gaps, not walls.** Plants & Brainrots uses open water; Steal a Brainrot uses the carpet. Gaps keep ownership clear and neighbours in view. On a cliff, a plot edge must read as a gap or a colour change, never as a wall that hides a neighbour's shaft. Spacing must also leave room for the Tunnel Raid's sideways passage (project note "Open Questions and Risks").
- **P7. Make each plot findable from afar.** Identical plots fail across the genre (mistake 4). The job: each plot's tallest element carries the owner's identity, and it reads from the hub. Several games put the owner's name or picture on the plot, and in Drill for Eggs the owner labels read from two levels down. None of their signs, arches or boards is a model: the form must be our own.
- **P8. Make progress physical and public.** Progress should change the world where others can see it. Seen here: bases that gain height (Steal a Brainrot, Escape Tsunami), unbought places that show their price and fill up when bought (Plants & Brainrots), income shown above each home (Climb, Drill for Eggs). For us the job is: **every player's depth is visible at a glance**, in the world first and readable from the hub. One idea of our own to test in Phase 2: a depth line per shaft, and burrow rooms that light up as they fill. Phones that stream out distant detail need a backup on screen. Dig to Earth's CORE!, Dig DEEPER and Climb all draw that backup the same way (a vertical bar in zone colours with player headshots), so ours needs an original form.
- **P9. Put events and threats on the shared face.** Steal a Brainrot's carpet changes colour or multiplies during events (wiki). Escape Tsunami's wave runs down the shared corridor toward the bases (inferred: store art and wiki text; no saved game frame shows a wave from a base). Gold Rush (one layer's dens glow gold) and raids should read on the cliff from the hub. The game brief already asks for raids to show on the cliff.
- **P10. Frame the collection so it cannot bury the layout.** Giant glowing animals hide fences, pads and signs in Steal An Egg, Throw Food, Plants & Brainrots and Drill for Eggs (where they also bury the owner labels late in the game), and crops can cover Grow a Garden's whole map. Burrow rooms in the cutaway are a natural frame. Give them a size and glow budget, and keep labels above the tallest animal.

### First dig in seconds, short walks

- **P11. Put the first action on the plot, a few studs from spawn.** The leaders put a first step 0-2 s away:
  - Throw a Seed's training bar: about 10 studs (spawn seen).
  - Drill for Eggs' training rock: at the spawn spot (seen in small frames).
  - Steal An Egg's treadmill: 10-15 studs (spawn inferred, measured from the pen).
  - Climb's treadmill (spawn inferred).
  - Dig For Eggs' training bed: 10-15 studs (spawn inferred).

  All five are training or starter steps, not the core action. The first throw, drill, steal or dig comes later: about 3-5 s in Throw a Seed, 10-25 s in Drill for Eggs. Max's stopwatch times will show the core action. Treat 10 seconds to the first real dig as the ceiling, not the target.
- **P12. Mark the first action with light, ground marks and one short line.** Fish It! uses a light beam, floor chevrons and a signpost; Break and Steal and Drill for Eggs use chevrons. Light and motion beat text (vault: "Level Design Principles").
- **P13. Put the hub where players already walk.** Most games here have no separate hub: the stalls stand between the plots and the axis (Steal An Egg, Break and Steal, Steal a Brainrot, Escape Tsunami, Climb). Drill for Eggs shows the weak version: small stalls, far apart, with nothing to frame them. Put the core spend (gear shop, snack stand) on the path between surfacing and the next dive. Put the loiter spots (leaderboards, codes board, event sign) beside the viewing spot, off the spawn line ("Lobby and Hub Design").
- **P14. Measure walks against the budgets; teleports are only a backup.** Hub to any plot: 128 studs or less (8 s at 16 studs/s). Any station to any other: under 10 s (vault note; a rule of thumb). Genre numbers: pen to safe line 50-70 studs (Steal An Egg), door to carpet 30-50 studs (Steal a Brainrot), farm to first drill strip 80-110 studs (Drill for Eggs). Grow a Garden and Dig For Eggs needed teleport buttons because their walks were long. We can offer one on phones, but the map must not depend on it.

### One landmark people remember

- **P15. One tall, unique silhouette that does a job.** Adopt Me!'s balloon is also a ride. Break and Steal's countdown board spans the path and works as an appointment. Drill to Earth's Core's portal closes its one road. (Plants & Brainrots' gates carry live timers and give each plot a focal point. But all six look the same, so they are not a landmark.) Only 6 of the 19 scored maps get a landmark mark of 7 or more, and only 2 of those are plot games of the wave, so this is the cheapest way to stand out. It must break the skyline from spawn (silhouettes against the sky still read at low graphics settings, vault note) and cover 3-5 degrees of view from where players need it (vault note; a rule of thumb).
- **P16. The goal can be the landmark.** Drill to Earth's Core draws the core itself as the goal in its store art. The glow at the deepest point can be both the goal and the thing players remember.

### The thumbnail is the map

- **P17. One frame must show the whole idea, rendered from the real world.** The job: a single image that shows the real layout as it looks in game. Only one game in this study has one (Escape Tsunami's high view down its corridor). A cross-section map can make such a frame natively, so reserve the camera spot in the layout. **Two templates are taken and must be avoided:**
  1. The dig niche's tunnel and pocket: one tunnel in a side-on cut, with a rare creature or egg in a side pocket (six games; section 6, B1).
  2. The throw games' diagram: a side-on row of stepped zone blocks, a throw arc, a rare creature in a gold ring and a name and price card (Throw Food For Animals, reused unchanged by Throw a Seed; section 6, B4). Its creature is a phoenix, which is also our Magma Core mythic. v001 held this image up as a model; it is not one.

  Never promise a look the game lacks ("Cross-Game Patterns - Thumbnails Icons and Titles That Get Clicks").
- **P18. Make the viewing spot, the hub view and the thumbnail one sightline.** Adopt Me! designs its arrival view; Throw a Seed's spawn is its best view. If the view of all six shafts is also the thumbnail angle and the viewing spot, one composition does three jobs.

### Mobile first

- **P19. Build from a small, repeated kit; no Terrain for the main shapes.** None of the 18 maps uses Terrain for its main shapes; only the water in Fish It! and Plants & Brainrots might be Terrain. The leaders repeat a few modules: stud bricks, block trees, terrace segments. Copies of one mesh draw cheaply together, and draw calls matter more than triangles ("Art Budgets - Triangles Draw Calls Memory").
- **P20. Close the long views without boxing players in.** Adopt Me!'s mountain ring, Plants & Brainrots' mesas and the corridor games' walls hide distant geometry. But tall plain walls (Steal An Egg, Throw Food's base, Break and Steal, Drill for Eggs) make bases feel boxed in. Let the cliff and the backdrop close the views, and keep the hub open toward the face.
- **P21. Budget glow and night.** Bloom and glowing creatures wash out labels (Max's ref_02). Dark nights hurt readability (Fish It! and Throw Food at night; in Drill for Eggs the floor turns almost black). Keep glow to a modest share of each object (vault note: about a sixth of its pixels, a rule of thumb). Keep the cross-section readable in every lighting state. Never rely on shadows: the vault note says they switch off entirely below graphics quality level 4 (it credits Roblox's docs but names no page; not traced).

### Numbers to carry into Phase 2

"Confirmed" means read on a public Roblox page on 2026-11-27 (section 12). "Vault rule of thumb" means the figure is in the vault note but has no public source.

| What | Number | Source | Status |
|---|---|---|---|
| Walking speed | 16 studs/s by default | Roblox docs, `Humanoid.WalkSpeed` | Confirmed |
| Hub to any plot | 128 studs or less (8 s) | Art brief, section 4.2 | A brief requirement |
| Spawn to first dig | under 10 s; the leaders put a training step 0-2 s from spawn | Art brief; this study | Estimates from images |
| Hub stations | any to any under 10 s; prompt points 20+ studs apart (10-stud range) | vault "Lobby and Hub Design" | Vault rules of thumb. Only the 10-stud prompt range is a Roblox default (confirmed) |
| Camera | 70 degrees vertical view; a landscape phone (19.5:9) sees about 113 degrees across | Roblox docs, `Camera.FieldOfView`; the 113 is arithmetic | 70 confirmed; 113 recalculated |
| Readable landmark | 3-5 degrees of view or more; under 2 degrees is a speck on a phone; angle = 2 × atan(height ÷ (2 × distance)) | vault "Level Design Principles" | Vault rule of thumb; the formula is geometry |
| Worked example | 64-stud band at 400 studs: about 9.2 degrees. 6-stud den at 400 studs: about 0.9 degrees | calculation | Recalculated |
| Plot width in the genre | 30-50 studs | this study | Estimates from images |
| Six plots in one straight row | a central hub reaches all six within 128 studs (straight line) only if each plot plus its gap is about 45-49 studs wide or less, with the hub 40-60 studs back | calculation, not a design | Not re-checked |
| Streaming | default target radius 1,024 studs | Roblox docs, `Workspace.StreamingTargetRadius` | Confirmed |
| Camera zoom | default maximum 400 studs | Roblox API reference history, `StarterPlayer.CameraMaxZoomDistance` | Confirmed. A place file can save another value, so read it in our own place before relying on 400 |
| Phone triangle budgets | visible scene 300k-600k; hero prop 5k-10k; gate or landmark 6k-12k plus LOD; repeated prop 200-2k | vault "Art Budgets - Triangles Draw Calls Memory" | Vault rules of thumb |
| Shadows and glow | shadows off below graphics quality 4; small and neon parts cast none; glow at most about a sixth of an object's pixels | vault "Art Budgets - Triangles Draw Calls Memory" | In the vault note; not traced to a public page |
| Today's shafts | 6 shafts of 28 segments × 16 studs: a 448-stud face, 672 parts | project note "Shaft Technology" | Not re-checked |

### Open choices the research raises for Phase 2

- **Spawn on the plot or in front of the face?** See "The one problem" above. Both requirements are hard rules in the brief.
- **Floor rings under stalls or not?** The genre marks stalls with glowing floor rings (Steal An Egg, Throw Food, Break and Steal, Max's game). One production game in the vault removed its rings because players read the object, not the floor ("Level Design for Roblox", "Lobby and Hub Design"). Test both on a phone.
- **A real hub or a service strip?** The brief asks for a hub with seven services and a viewing spot. Most games here use a strip instead. A hub that sits on the dive-return path could be both.
- **A cross-section or steps?** New in v002. Drill for Eggs, whose loop is close to ours, shows depth as open steps that you look back up, and its players read the homes' labels from below. No game shows a cross-section as a place. The research cannot say which reads better; a greybox can.

---

## 8. Map notes per game

Grouped by type. Image names refer to files in `refs/<folder>/`. "Estimate" means measured against a 5-stud avatar in an image; "guess" means not visible.

How to read each block:
- **Marks** are the six marks from section 4. A † means the first action mark times a training or starter step.
- **Spawn view** rows start with a tag: **Seen**, **Inferred** or **Missing** (section 2).
- **Principle** lines (called "Take" in v001) name the job a thing does, never the thing itself. Nothing here is to be copied.
- Where v001 made a claim that did not hold, the row says so.
- "Wiki" means the game's Fandom wiki unless another site is named. Pages and dates are in section 12.

### A. Lanes and canyons with plots (our loop on a flat axis)

#### A1. Throw Food For Animals — 6.5/10

**Why it matters:** the biggest game of the "X For Animals" wave. It did not start it: section 3 lists six older places with such a title. Its loop is ours on a flat axis: throw food to lure animals out of zones, keep them on your plot for cash, train throw power. Distance does the job that depth does for us.
**Numbers:** 136,779 playing · peak 2,420,128 (RoTrends) · created 2026-09-18 · 5 per server · 94.0%.
**Marks:** readability 9 · first action ? · landmark 4 · social 6 · thumbnail (map) 6 · cohesion 8 (average 6.6 on five marks).
**Images:** partial. 14 in `refs/throw-food-for-animals/` (icon, 5 gallery, 8 video images). The lane and the plots are visible. Not visible: how the plots sit, the spawn, and the view from the throw line on the ground.
**One kit family:** Throw a Seed (A2) and Max's reference game (A3) use this game's wall kit, plot furniture and HUD layout, and Throw a Seed's store art reuses this game's five gallery images (section 5). Where the three agree, count it once.

| Checklist | What the images show |
|---|---|
| Plots | 5 (server size). Square plots with chunky stud-brick fences, giant animals inside, an entry gate with two posts, and a capacity upgrade sign on the fence (yt_06). |
| Arrangement | Two parts. A base area on lime checker floor, walled by a tall brown checker cliff with a grass-drip top, holds the plots, pull-up trainers and stalls (yt_03, yt_05, yt_07). One long straight throwing lane runs between tall checker cliffs from a dashed throw line (thumb_03, store art). **Areas:** the wiki's Areas page has 17 rows with distances and names 2 newer areas without one, so 19; a guide dated 2026-11-24 says 20. (v001 said 17.) A video card says 15 zones (yt_01, undated; that it is an older version is not proven). **Distances** on the wiki: 5 studs for the first area, then 173, 341, 509, 677 and 845 (168 apart), then wider steps out to 6.2K studs for area 17. The two newest areas have no distance yet, so the lane now runs farther. How the plots sit next to the throw line is not shown (guess: the base area wraps the start of the lane). |
| Hub | None. A SELL stall with a red dashed floor ring, a shop stall, trainers and a coin pad stand among the plots (yt_03). |
| Spawn view | **Missing.** No saved frame shows a spawn. yt_03, yt_05, yt_06 and yt_07 are base-area frames from advanced accounts; yt_01 and yt_02 are in flight. |
| Spawn to first action | Unknown, so no mark. If spawn is near the throw line, about 3-6 s to the first throw (guess). The first area's distance is 5 studs (wiki; that this means "past the line" is my reading). |
| Landmarks | Nothing built that you would steer by (mark 4). The lane is the axis, not a shape: two cliff walls and a white centre line pointing at the horizon. Giant animals stand above the fences. Each zone has its own dressing (block trees, palms and water, a castle district later, yt_08), but players only pass it in camera flight. Nothing tall stands in the base area (yt_03, yt_06). |
| Sightlines | Down the lane the walls meet at one vanishing point and the zones stack down the middle. This is known only from store art (thumb_03, which shows flat, bare walls) and from flight footage (yt_01, which shows terraces, trees and zone floors). No saved frame is taken from the throw line on the ground (shot list, shot 3). In flight the floor colour changes by zone (orange-yellow, then green, then paler), and the zone's name is shown on screen (yt_01). In the base area the cliff wall closes the view. |
| Thumbnail angle | thumb_01 is a diagram, not a view: a side-on row of stepped zone blocks (grass with a block tree, sand with a cactus and a skull, a red-topped black block with spikes, a purple checker block), the avatar on the first block, a yellow arc, a gold target ring, and a name card with a rainbow price over a golden phoenix. thumb_03 looks over the shoulder down the real axis from the real throw strip, with the real wall kit, but staged bare (mark 6). The rest are throws at big animals on a checker field. Throw a Seed's five gallery images are these five with the projectile and target swapped. |
| Scale and walking | Plots about 40 studs wide; lane about 40-60 studs wide (estimates). The lane is never walked: the camera follows the food (yt_01, yt_02). |
| Props | Base area low to medium (fences, stalls, trainers, animals). Lane medium (block trees, cacti, rocks, palms along the edges), denser in later zones. |
| Terrain or meshes | Parts with stud and checker textures; voxel meshes for animals. No Terrain seen. |
| Light, sky, grade | Bright day, blue sky, very saturated lime, brown and yellow. A night look exists (navy sky, lanterns, glowing gate posts; yt_05, yt_06), and an event sky tints the lane pink-purple (yt_02). |
| Mobile performance | Inferred: simple Parts and repeated trees and cliff pieces. The far lane is only seen in flight, so it can stream in or use simpler models. 5-player servers keep plot counts low. |
| Social layout | No stealing seen. Neighbours' plots full of giant animals and name tags with cash per second do the showing off (yt_03). The wiki speaks of one throwing lane, in the singular, but does not say whether players share it (guess: they do). |

**Principle:** progress runs along one readable axis, and each step has a stated distance · the camera, not the player, travels the long distance · the first reward sits right at the action point · each plot shows its own capacity and its next upgrade where the owner stands · a boundary wall can carry a second meaning (here it reads as layers of earth) · one picture should explain the whole loop.
**Avoid:** plots and services on one floor with no focal point · a base boxed in by plain walls · night lighting that darkens the palette · a look so generic that another game reuses its store art unchanged. v001 also said that clones of this map are sold openly and that two videos of a clone were left out: unverified (it named no page or video, and a search on 2026-11-27 found no listing).

#### A2. Throw a Seed — 7/10

**Why it matters:** rising fast. Throw a seed down a canyon; every zone it passes raises luck; plants earn in your garden; train on pull-up bars. Its canyon is the nearest thing to our Twin Canyon idea.
**Numbers:** 27,264 playing · peak 170,852 (RoTrends) · created 2026-11-07 · 5 per server · 93.9%.
**Marks:** readability 9 · first action 9† · landmark 4 · social 6 · thumbnail (map) 6 · cohesion 9 (average 7.2). † The 9 times the training bar, not the first throw.
**Images:** partial. 21 in `refs/throw-a-seed/` (icon, 5 gallery, 5 video thumbnails, 10 frames). Spawn view and canyon seen; only one garden seen. One of the 10 frames (yt_03_f1) is the video maker's own cartoon art laid over the game, not a game view.
**Not its own:** the store art and the wall kit. All five gallery images are Throw Food For Animals' five with the projectile and the target swapped (thumb_02 is Throw Food's thumb_01, thumb_03 its thumb_03, thumb_01 its thumb_04, thumb_04 its thumb_02, thumb_05 its thumb_05). In game, the terraced checker walls with grass-drip caps, the trainer on a round yellow pad, the striped stalls with a floor ring, the HUD layout and the capacity sign match Throw Food's (compare yt_05_f1 and yt_04_f2 here with Throw Food's yt_01, yt_03 and yt_06). Throw Food was created 2026-09-18 and this game 2026-11-07, so the kit is Throw Food's or a shared supplier's.
**Its own, as far as the frames show:** the spawn composition, the garden pocket whose terraces are the plot, and denser, more ordered dressing with softer light.

| Checklist | What the images show |
|---|---|
| Plots | 5 expected (server size), one seen. Each garden looks like a walled pocket at the canyon head: checker-dirt terraces on three sides, a pull-up bar on a yellow pad, an upgrade board and wooden fences (yt_04_f2). The terraces are the plot: empty-plot markers and a placed tree with its income sit on the ledges (yt_04_f2, yt_02_f3). Garden count and borders not visible. |
| Arrangement | One long, straight canyon is the spine: green floor, terraced checker-dirt walls with blocky grass caps, running to the horizon (yt_05_f1, yt_04_f1). 15 zones, from the Meadow to Starlight Glade (game page). **Zone colours:** the store art draws the zones as coloured blocks (thumb_02, Throw Food's diagram). In game, no saved frame shows colour bands at a readable size. At normal size yt_05_f1 and yt_04_f1 read as all green. Enlarged, both show one change far down the canyon: the green floor gives way to a pale sand strip, the far walls turn orange-tan, and a dark block sits at the vanishing point. That strip is about 30-50 pixels wide in a 1280-pixel frame. v001 listed five bands (meadow green, autumn orange, sand, lava, crystal purple): not supported, and no image shows an orange band at all. Gardens and stalls sit at the canyon head facing down it (inferred from yt_05_f1). Side by side or along the rims: not visible. |
| Hub | Shared stalls at the canyon head: a seed stall, a sell stall with a dashed ring, three leaderboards (strength, earnings, luck) beside a pull-up station, picket fences, lanterns (yt_02_f1, yt_02_f3, yt_04_f2). A stone ramp leads up out of it (purpose unknown). Stalls about 20-40 studs apart (estimate). |
| Spawn view | **Seen** (yt_05_f1). A forcefield bubble at the canyon head: a wooden stall on the left, the purple pull-up bar and its yellow pad on the right, the throw strip and the canyon straight ahead to the horizon, with one other player and ordinary block trees along it. That account is advanced, so the frame is a rejoin. yt_04_f1 shows a new player (no cash yet) at the same spot with guide chevrons. v001 also saw giant plants along the canyon here: there are none in either frame. |
| Spawn to first action | About 1 s to the training bar: its pad is about 10 studs from the spawn bubble (a training step). First throw about 2-4 s more (estimate): the throw strip is a short walk ahead (yt_05_f1). |
| Landmarks | No tall built landmark (mark 4). The canyon is the axis, and it comes from the kit shared with Throw Food. Tiered pull-up bars (wood, purple stone, blue crystal, gold, obsidian) are colourful mid-height markers, but they repeat in every garden. Giant trees standing where seeds landed appear only in store art and video thumbnails (thumb_03, thumb_04, yt_04): unverified in game. |
| Sightlines | Strong one-point perspective: two stalls frame a gateway into the canyon (yt_05_f1). The terraces hide the outside world. Red ground chevrons and a waypoint guide new players forward (yt_04_f1). |
| Thumbnail angle | Not its own: every gallery image is a Throw Food image with the projectile and target swapped. thumb_02 is the side-on diagram of zone blocks, with the seed's arc landing on a crowned tree and its price card. thumb_03 and thumb_04 look over the shoulder and from a ledge, but their walls are flat: they show neither the terraced canyon (yt_05_f1) nor the garden pocket (yt_04_f2). Two others show a flat checker field. Mark 6: a staged version of the real kit. |
| Scale and walking | The garden pocket is compact: stalls, bar and board within about 20-40 studs. The canyon is very long but never walked; the seed travels it. Floor about 60-100 studs wide (guess). |
| Props | Medium-high on the walls (block trees, mushrooms, flowers in a steady rhythm); low on the floor, which stays open for throws and grown plants. |
| Terrain or meshes | Parts and meshes in a voxel style. No Terrain. |
| Light, sky, grade | Bright midday, pale blue sky, saturated lime against warm brown checker dirt, soft shadows, light bloom on glowing bars and pads. No fog. |
| Mobile performance | Not checkable from images. Helpful: repeated chunky modules, an open floor, few lights. Phone footage runs (yt_03_f2, yt_03_f3). A canyon this long needs streaming or simpler distant terraces (guess). |
| Social layout | Leaderboards stand in the shared hub. No stealing found. What the frames show is plants placed on the garden's terrace plots (yt_04_f2). v001 said everyone throws down the same canyon and each giant plant is public: unverified (one other player is visible in the canyon in yt_05_f1; no giant plant is). Whether you can see other gardens from yours: not visible. |

**Principle:** the axis of progress is the main sightline from spawn · two near objects frame the first view, so the eye goes down the axis · the first action is a few steps from spawn and marked on the ground · the plot's walls hold the collection, so the boundary is also the display · short walks, long payoff: the projectile travels, the player stays · one small kit used with a steady rhythm reads as designed. (v001 also listed colour bands along the axis and a cutaway thumbnail. The bands are not shown in game, and the thumbnail is another game's template.)
**Avoid:** nothing tall marks the hub or a garden · store art taken from another game's template, which says nothing about this place · garden ownership is hard to read.

#### A3. Max's reference game (unnamed) — 7/10

**Why it matters:** Max's own pick, in the look we call our Candy look (section 2).
**Marks:** readability 8 · first action ? · landmark 5 · social 7 · thumbnail (map) ? · cohesion 9 (average 7.25 on four marks). Not ranked: four images, two marks missing.
**Images:** partial. 4 screenshots from Max in `refs/max-supplied/`. ref_03 is shop UI, not world.
**Which game?** Unknown. The UI matches Throw Food For Animals closely (basket shop button, book index, muscle stat, fence capacity sign, SELL stall with a dashed ring). In ref_04 the HUD has a Monsters button, a claim pad mentions a bigger friend, and a player on the glowing strip holds a red rope. So it may be Throw a Friend for Monsters, which I dropped from the deep study as a duplicate format (guess; Max can confirm). ref_04 also shows the kit of Throw Food and Throw a Seed again (the same capacity sign format, the same training pad label, the same terraces), so the three are one kit family.

| Checklist | What the images show |
|---|---|
| Plots | Fenced pens (brown rail fences on lime checker) with tall glowing voxel creatures and name and cash labels, a capacity sign on the fence, and a glowing claim pad with a yellow mat in front (ref_02, ref_04). At least 3 in a row along one side; total unknown. |
| Arrangement | A rectangular basin with a lime checker floor, walled on every side by stepped checker-dirt terraces with grass tops and block trees on each rim (ref_04). Pens along one long side; a glowing orange-yellow checker strip along the other, leading to a pink and blue pad or portal at the far end (purpose not visible; maybe the throw runway, guess). Open grass between. |
| Hub | Not seen as a hub. A red-white SELL stall with a dashed floor ring (ref_01); a blue-white friends stall with a cyan ring and pad (ref_02). |
| Spawn view | **Missing.** ref_01 to ref_04 are mid-session shots (ref_04 shows a very large cash total). |
| Spawn to first action | Unknown, so no mark. |
| Landmarks | A glowing strip (the strongest line in view) with a small pink and blue pad at its far end, giant glowing creatures, rows of block trees on the rims (ref_04). Nothing tall or one-of-a-kind breaks the skyline (mark 5). |
| Sightlines | Looking down the basin, the glowing strip leads the eye to the far end, and the terraces stack into a skyline of trees. A leading-lines composition. |
| Thumbnail angle | No store art seen, so no mark (v001 gave a 7 for a screenshot). ref_04 (camera behind the avatar, looking down the basin) is a strong hero angle to study. |
| Scale and walking | Basin about 150-250 studs wide, pens about 40-60 studs wide, strip about 15-20 studs wide (estimates). |
| Props | Low on the floor; medium on the rims. |
| Terrain or meshes | Parts with stud and checker textures, voxel creatures. No Terrain seen. |
| Light, sky, grade | A deep navy night sky over a brightly lit scene: high ambient light keeps the floor bright, with strong bloom on creatures and pads and a saturated candy palette (ref_04). ref_01 and ref_02 look day-bright. |
| Mobile performance | Inferred: repeated trees and wall pieces draw cheaply; bloom and many glowing creatures could cost frames on phones. |
| Social layout | Other players' names and cash tags float over their creatures (ref_04); a friends cash bonus button. Plots sit in one visible row. No stealing cue. |

**Principle:** a stepped boundary gives the map a skyline instead of a flat wall · one bright line on the ground leads the eye to the far goal · a dark sky can stay readable if the ground stays brightly lit · each plot shows its capacity and its uncollected income at the point where the owner walks in · each service point is marked by an object and on the ground.
**Avoid:** heavy bloom washes out labels (ref_02) · tags overlap at a distance (ref_04) · open grass that looks unused (guess).

### B. Plots facing a shared spine (steal and run-out games)

#### B1. Steal a Brainrot — 8/10

**Why it matters:** the template of the steal wave: buy creatures, steal them from other players' bases, rebirth. The mature reference for rows of plots.
**Numbers:** 39,166 playing · peak 25,800,128 (RoTrends) · created 2025-05-16 · 8 per server · 85.1%.
**Marks:** readability 10 · first action 9 · landmark 5 · social 10 · thumbnail (map) 7 · cohesion 8 (average 8.2). No mark changed in v002.
**Images:** good. 15 in `refs/steal-a-brainrot/` (icon, 6 gallery, 8 video frames).

| Checklist | What the images show |
|---|---|
| Plots | 8 bases (server size; a guide from 2025-09-05 also says eight per server). Grey garage-like buildings with white window bands and 1 to 3 floors: 1 floor up to rebirth 1, 2 floors from rebirth 2, 3 floors from rebirth 10 (wiki, Base page). A wooden nameplate on the roof edge, red laser bars across the door as the lock, and a green collect pad in front (yt_01, yt_03, yt_07). The lock lasts 60 s at the start and gains 10 s per rebirth (wiki). Skins recolour the building (thumb_04, thumb_05). |
| Arrangement | A long rectangular arena. A red carpet (the wiki also calls it the conveyor belt) runs down the middle from a cave at one end; most creatures walk out of the cave and down the carpet (wiki, Red Carpet page). The bases face each other across the carpet in two rows (yt_01); 4 per side is a guess. A low dirt wall with a grass top encloses the arena. |
| Hub | None. The strips between each row and the carpet hold a coin shop stall, a colour machine, a top-steals board, a free spin wheel, a Robux shop stall and event stations (yt_02 to yt_06). |
| Spawn view | **Inferred.** yt_05 shows a new player (starting cash, a first task line, chevrons to the carpet), but already moving, with the camera turned back toward the base. yt_03 is the standing view across the carpet, from an advanced account with build tools in the hotbar. Together: your base front behind you, the carpet ahead with creatures walking along it, the opposite row beyond. |
| Spawn to first action | About 3-5 s (estimate): the carpet is 30-50 studs from your door, and the first goal is to buy the cheapest creature (yt_05). |
| Landmarks | The carpet (a bright stripe down the middle) and the low cave at its end: unique, but small (mark 5). Multi-floor bases with nameplates, the spin wheel. Events can recolour or multiply the carpet (wiki, Red Carpet page). |
| Sightlines | From any door you see the carpet and the opposite row. Along the carpet you see the cave, the shops and every base (yt_01). Every base is visible from every other. |
| Thumbnail angle | A creature at ground level on the carpet with its name, rarity and cash in big text, a player beside it, base fronts behind. Two show a red three-floor base with its nameplate and pad. Real map pieces appear in the store art. |
| Scale and walking | Base fronts about 40-50 studs; carpet 16-20 studs wide; door to carpet 30-50 studs; across to the opposite base 120-180 studs (8-11 s); arena about 350-450 studs long (estimates). |
| Props | Very low: open stud grass, the carpet, the bases and a few service props in the middle strips. |
| Terrain or meshes | Parts with stud textures; voxel creatures. No Terrain. |
| Light, sky, grade | Flat bright daylight, cyan sky, simple cartoon clouds, almost no shadows, plain saturated colours. Events change the mood (an event countdown banner in yt_05). |
| Mobile performance | Inferred: few unique props, flat lighting, simple Parts, an enclosed arena; walking creatures are the main cost. A game that peaked at 25.8 M players very likely runs on low-end phones, but that is an inference: nothing was measured. |
| Social layout | Built for theft. All bases face one carpet, so you pass every door on every trip and can see who is home. The lock and its timer make defence visible. Taller bases show wealth across the arena. Another player can buy a creature while it walks to your base, for 150% of its price (wiki, Red Carpet page). That happens on the carpet, in public. |

**Principle:** every plot faces one shared spine, so every trip passes every rival · progress adds height, so wealth shows from across the map · defence and income sit at the plot's front, in public view · services stand on the path players already walk · the source of new creatures sits at one end, which gives the spine a direction · events change the shared spine, so everyone sees them at once.
**Avoid:** bland, generic grey boxes · small nameplates · identical buildings · empty floor between the rows (guess).

#### B2. Steal An Egg — 6.5/10

**Why it matters:** the biggest game in the wave right now. Steal eggs from guardians and other players, hatch them into pets that earn in your pen, train speed on a treadmill. The top reference for pens and visible theft.
**Numbers:** 499,184 playing · peak 14,293,524 (RoTrends) · created 2026-07-25 · 7 per server · 91.2%.
**Marks:** readability 8 · first action 9† · landmark 3 · social 8 · thumbnail (map) 4 · cohesion 7 (average 6.5). † The 9 times the starter egg and the treadmill, not the first steal.
**Images:** partial. 13 in `refs/steal-an-egg/` (icon, 4 gallery, 8 video frames). No image shows more than about 3 pens at once. The wiki's biome images were refused to scripted requests (HTTP 403).

| Checklist | What the images show |
|---|---|
| Plots | 7 pens (server size). Open square pens with orange-brown rail fences on lime stud grass, a hatch pedestal, pets inside (many of them giant), and a treadmill just outside the fence with a floating upgrade sign (yt_04, yt_06). Neighbours share fence lines (yt_02, yt_03). Full count and order unconfirmed. |
| Arrangement | Pens side by side along a tall tan checker wall with a lime top band (yt_01, yt_02). In front of them: an open strip of grass with the shops, then a red line with the words SAFE ZONE painted on the ground (yt_04, yt_05). The wiki's Biomes page lists 15 biomes, from Forest to Alien Planet, and says each lies farther from the base than the last, so the speed-gated biomes run outward past the line. That they form one track is a guess. |
| Hub | No plaza. Services along the strip: a trails shop table on a glowing yellow ring, a striped SELL stall, a fuse machine, a free chest and a money leaderboard on the wall (yt_05, yt_06, yt_08). A service strip, not a place. |
| Spawn view | **Inferred** (v001 said "not captured"). yt_03 shows a new player (no cash, starting speed) standing in an empty pen beside a starter egg that is ready to hatch, with neighbours' giant pets and the wall behind. That supports the spawn spot. The first frame and the direction you face are not saved. |
| Spawn to first action | Treadmill about 1-2 s (10-15 studs from the pen, yt_04), and a starter egg stands ready in the pen (yt_03). Both are starter steps. First stolen egg about 5-10 s (guess): the safe line is about 50-70 studs from the pen (yt_04). |
| Landmarks | No built landmark (mark 3). The collection stands in for one: giant voxel pets tower over the fences and the wall and mark rich players' pens from far away (yt_01, yt_03). |
| Sightlines | From a pen you look across the strip to the safe line, with pens and pets on both sides; the wall closes the view behind. Whether the far biomes are visible from the base: not shown. |
| Thumbnail angle | Icon and all 4 gallery images are painted character art: a player carrying a giant egg past a sleeping or chasing guardian on plain biome floors (sand, desert, grass, snow, purple). Never the map (mark 4). |
| Scale and walking | Pen about 35-45 studs wide; pen to treadmill 10-15 studs; pen to safe line 50-70 studs (3-4.5 s). Biome distances unknown. |
| Props | Low: flat grass, fences, treadmills, a few stalls. The pets are the dressing. |
| Terrain or meshes | Parts with stud and checker textures; voxel meshes for pets and machines. No Terrain. |
| Light, sky, grade | Bright midday, saturated blue sky, very saturated lime ground, warm tan walls, soft shadows, no fog. A moon icon with a countdown in the HUD suggests a night or weather cycle (guess). |
| Mobile performance | Inferred: flat floors, few unique props, tall walls that cut long views. The risk is many large animated pets per pen; the vault's teardown note suggests capping visible pets and using simpler far models (a third-party note, not checked against a public page). |
| Social layout | Built for theft. Open, adjacent pens; giant pets act as wealth billboards; the safe line separates the base strip from the guardians' biomes. 7-player servers keep every pen within one screen of travel (vault teardown note). Other bases are visible from yours. |

**Principle:** the first action is inside the plot · the rule that matters most (where you are safe) is marked on the ground where it applies · the collection itself shows status · progress is distance from home · services stand in the strip players already cross · each station shows the next purchase and its price.
**Avoid:** no skyline landmark · store art that never shows the world · pens clogged by giant glowing pets · long, uniform walls.

#### B3. Break and Steal an Egg — 7/10

**Why it matters:** the nearest steal variant to digging. Break eggs with an upgradable pickaxe to free animals, escape the guards, place them in your base for cash.
**Numbers:** 41,628 playing · peak 1,306,712 (RoTrends) · created 2026-09-05 · 7 per server · 96.8%.
**Marks:** readability 9 · first action 8 · landmark 7 · social 8 · thumbnail (map) 4 · cohesion 7 (average 7.2).
**Images:** partial. 13 in `refs/break-and-steal-an-egg/` (icon, 4 gallery, 8 video frames). All frames are under three months old (the game was created 2026-09-05). A Fandom wiki with about 620 articles exists (`break-and-steal-an-egg.fandom.com`); this study has not used it yet.

| Checklist | What the images show |
|---|---|
| Plots | 7 bases (server size). Fenced pens with a treadmill on a raised wooden platform, an upgrade sign, animals inside, and a floating house marker over your own pen (yt_01, yt_02, yt_03, yt_08). |
| Arrangement | Bases in a row at the back of the map, just behind a red line with the word Safe lettered on the grass (yt_01, yt_02). Past the line, one long corridor between tall pink-red brick walls runs straight out through difficulty zones: Easy (rows of eggs, a giant chicken), Desert (a giant sphinx), Snowy, then lavender crystal zones and Inferno (yt_04 to yt_07; names from the HUD). From the base strip the corridor is visible far into the distance. |
| Hub | No plaza. Services stand on the safe line: pickaxe and trails stalls with striped awnings on glowing rings, a merge machine and a free chest. A wooden board spans the corridor at the line with a countdown to a rare egg (yt_01). |
| Spawn view | **Inferred** (yt_03). A new player (starting speed, little cash) with the first task on screen (break an egg), arrows to the pickaxe shop and the countdown board at the top left. The avatar faces the camera, so the direction you start in is unknown. Likely view: lime floor, the pickaxe shop on the left, neighbours' pens on the right, the brick wall and the countdown board ahead. |
| Spawn to first action | About 4-8 s (estimate). Arrows lead to the pickaxe shop (yt_03). yt_04 shows a new player on a phone (little cash, starting speed) hitting an egg just past the red line. Pen to line about 40-60 studs. |
| Landmarks | The countdown board across the corridor (the one built landmark: mark 7), giant guardians visible down the corridor, the tall brick walls, colourful zone dressing in the distance. |
| Sightlines | Strong. From your pen you look straight down the corridor, over the safe line, at the first zone's eggs and guardian, with farther zone colours behind (yt_01). The shops sit on the same line of sight. |
| Thumbnail angle | Painted art: a player swinging an oversized pickaxe at a giant egg next to a guardian. Two images are painted arenas that do not match the in-game look; two show only stud grass, a wall strip and the chicken guardian. No corridor, safe line or base row (mark 4). |
| Scale and walking | Pen about 30-40 studs; pen to line 40-60 studs (3-4 s); corridor about 120-200 studs wide, walls 30-50 studs tall (estimates). Zone lengths unknown. |
| Props | Low in the base strip; medium in the zones (rows of eggs, trees, cacti, crystals, guardians). |
| Terrain or meshes | Parts with stud textures; voxel meshes. No Terrain. |
| Light, sky, grade | Bright midday. **Sky:** clear, saturated blue with white cumulus clouds (yt_03, yt_05, yt_08); two rainbows arc over the Easy zone (yt_06); the far end of the corridor fades into a pale pink-lavender haze (yt_01, yt_06). Saturated lime floor, warm brick walls. Later zones shift the palette (lavender floor, purple crystals, snow). All 8 frames are daytime; no night frame is saved. The HUD shows an event countdown in every frame, so the look may be event-tinted. The store art's skies are painted and say nothing about the game. |
| Mobile performance | Inferred: a flat floor, plain walls, few unique props, and one corridor that limits the view to one direction. The footage includes phone play (touch buttons in yt_04, yt_05). |
| Social layout | Open bases side by side behind one safe line, so every steal happens in full view of the row. The base marker and the countdown board pull everyone to the same spot; guards chase you back toward the line. |

**Principle:** every base looks down the one axis of progress · shops stand on the line players cross most · a landmark can also be an appointment: it tells everyone when to come back · the safety rule is marked on the ground · zones follow end to end, each with one colour and one large marker you can see from the zone before · the training spot stands out inside the plot, so new players find it.
**Avoid:** tall plain brick walls · a flat base strip with no framing · painted store art that does not match the game · name tags piling up over the pens.

#### B4. Escape Tsunami For Brainrots! — 7.5/10

**Why it matters:** the same out-and-back shape as our trip down the shaft and back up: run out for creatures and back to base before the wave, then buy more base slots.
**Numbers:** 2,644 playing · peak 4,985,942 (RoTrends) · created 2025-12-15 · 8 per server · 83.1%.
**Marks:** readability 10 · first action 9 · landmark 5 · social 8 · thumbnail (map) 9 · cohesion 5 (average 7.7). The first action mark rests on an inferred spawn.
**Images:** good. 20 in `refs/escape-tsunami-for-brainrots/` (icon, 5 gallery, 5 video thumbnails, 9 frames). All 9 game frames come from advanced accounts. None is a first frame, and none clearly shows a wave.

| Checklist | What the images show |
|---|---|
| Plots | 8 bases expected (server size); several seen. Multi-floor open shelf frames with ladders, rows of slot pads and creatures with income labels, lined up at the start of the corridor (yt_02_f3, yt_05_f3, yt_03, yt_04). A sign in front of each base upgrades it and adds slots, up to 40 levels (wiki, Upgrades page; v001's "button" is not on that page). One base is 3 floors tall (yt_04). Base skins change the look (wiki, Base Skins page). |
| Arrangement | One long, straight corridor: green floor, salmon and orange stud walls with green caps (thumb_03). Bases and stalls at the start. Rarity areas follow one after another, away from the base. The wiki's Areas page prints no total; counting its tabs gives 12 areas with spawns, from Common to Celestial (two Cosmic, three Secret), plus one unnamed area without spawns. Two guides count 9 zones instead. A tower stands at the end of the Celestial area (wiki). Between areas there are gaps where players hide from the waves, and spaces in the walls that only VIP players can use (wiki). Waves come from the far end toward the bases. |
| Hub | Between the bases and the first area: an upgrade shop, a merchant, a wave machine and spawn machines (yt_02_f3, yt_03_f2; wiki pages Shops, Wave Machine and Machines). v001 also put a trading plaza here: wrong. The wiki describes the Trade Plaza as a separate realm reached through a portal. A raised step and an orange strip separate the hub from the first area. |
| Spawn view | **Inferred.** Pieced together from frames that look back at the bases from the first area (yt_02_f3, yt_05_f3) and frames of base fronts (yt_02_f2, yt_03_f2), all from advanced accounts. Likely view: your base and the neighbours, the stalls in front, then the step down into the first area and the corridor beyond. No spawn moment is saved. |
| Spawn to first action | About 2-3 s: the first area starts right past the stalls (20-40 studs, estimate). v001 said guides disagree on that distance: unverified (only one guide gives distances, and it starts at a later zone). |
| Landmarks | Nothing built (mark 5). The wave, a huge coloured wall with a face, is the game's icon, but it is a moving threat, and it is clear only in the store art (thumb_01 to thumb_05). No saved game frame clearly shows one; a purple surface at the right edge of yt_03_f2 may be a wave. Neon-trimmed upgraded bases stand out in the row. |
| Sightlines | One axis: from the base you look down the corridor toward where the waves come from (inferred: no saved frame shows a wave from a base). The step edges show the safe gaps one after another (thumb_03). |
| Thumbnail angle | A player running at the camera holding a creature overhead, with the wave behind, inside the corridor. thumb_03 looks straight down the corridor from high up: steps, side walls and three waves in a row. The whole map in one image, and it matches the game: the same stepped green floor, orange stud walls and green caps as in yt_02_f3, yt_03_f3 and yt_04_f3 (mark 9). |
| Scale and walking | The corridor is very long; farther means rarer; speed upgrades shorten the run. The base row and hub are compact. One unofficial guide (Gamically, updated 2026-01-29) says the zones stretch over 700 m from the base, while its own table puts the last zone at 600 m or more. The unit is the guide's, not studs. |
| Props | Very low: bare floors and walls and a few stalls. The detail lives in the bases and creatures. |
| Terrain or meshes | Parts with the default stud texture; voxel creatures. No Terrain. |
| Light, sky, grade | Flat bright daylight, minimal shadows, saturated primary colours; neon trims on upgraded bases. **Sky:** partly visible, because the tall walls hide most of it. Where it shows it is a plain flat blue with no clouds (yt_03_f2, yt_03_f1), fading to a pale haze at the far end of the corridor (yt_02_f1). yt_05_f3 has a flat dark-red band behind the bases: the wall under heavy grading or an event sky, I cannot tell which. The store art paints a cyan sky with soft clouds. During an event the map changes its look and its music (wiki, Survival Guide); "recolour everything" in v001 was my wording. |
| Mobile performance | Probably the cheapest map studied: flat lanes, plain walls, no foliage. The wave is the main moving geometry. |
| Social layout | Bases side by side facing one corridor, so everyone sees everyone's base. All players share one lane and one wave. A carried creature drops at the spot where you die (wiki, Survival Guide); whether others can pick it up is unconfirmed. Base skins drive showing off. Trading happens in a separate realm (wiki), out of sight of the bases. |

**Principle:** farther means rarer, along one straight axis · safe spots at regular intervals give a rhythm of risk and rest · the homes form a starting line that faces the action · the shared threat should be visible from home (inferred here: store art and wiki text, not a game frame) · one store image shows the real layout as it looks in game · upgrades add height.
**Avoid:** bare default parts and empty floors · no landmark apart from the wave · a long, slow run at starting speed · a row of similar shelf frames whose identity comes only from paid skins.

### C. Plot showcases

#### C1. Plants & Brainrots — 7/10

**Why it matters:** Plants vs Brainrots under its new title (TechWiser's codes guide, updated 2026-10-02, states the rename). Plants on your island fight walking creatures, which then join your collection and earn cash. The second huge plot-layout reference next to Grow a Garden.
**Numbers:** 1,907 playing · peak 8,755,332 (RoTrends) · created 2025-08-01 · 5 per server · 94.8%.
**Marks:** readability 8 · first action 7 · landmark 5 · social 9 · thumbnail (map) 6 · cohesion 8 (average 7.2).
**Images:** partial. 26 in `refs/plants-and-brainrots/` (icon, 10 gallery, 15 video images). Many island views; no view of the whole server. **Key frames are old:** the spawn frame yt_01 shows a PC clock dated 2025-10-14 and build v3636, and the neighbour frame yt_11 shows build v3458, which is older still. Both are from before the rename. The wiki's map images were refused (HTTP 403).

| Checklist | What the images show |
|---|---|
| Plots | 6 islands per server, but a server holds 5 players, so one island is always empty (wiki, Player Island page; server size 5). Each island holds the whole loop: a lawn of 7 rows and 63 tiles, so 9 per row (wiki; the first row has no price, rows 2 to 7 cost from 25K to 10M), a creature lane that starts at a gate building, a sand platform of podiums where creatures earn (more slots on green price pads), and the island's own seed, gear and sell stalls with restock timers (yt_04, yt_05, yt_09, yt_10, yt_12). |
| Arrangement | Open water channels separate the islands. From your podium row you look across the water at a neighbour's (yt_07, yt_11), and a video caption mentions a bridge near your island (yt_13). A central island sits in the middle (wiki). Ring or two facing rows: not confirmed (guess: a ring). On an island the axis runs: gate, lanes over the lawn, a walkway with one red lawnmower per row, then the podium platform, with the stalls at the walkway ends (yt_02, yt_03, yt_04). |
| Hub | The central island, reached through a portal you pay to unlock. The wiki says entry costs 10,000,000 in-game cash (page edited 2026-05-09); a Beebom guide from 2025-10-04 says 1,000,000. The wiki figure is the newer one; neither was checked in game. The island is the main place for events and holds daily rewards and the fuse and mutation machines (wiki). Early play needs no hub: every island has its own shops, and HUD buttons jump to seeds, garden and sell. |
| Spawn view | **Seen, in an old frame** (yt_01: 2025-10-14, build v3636). Starting cash and a first task line are on screen, and the camera sits behind the avatar on the centre strip. Your empty tilled rows underfoot. A centre strip and a dark checker lane lead to the gate with a boss countdown billboard about 60-80 studs ahead (estimate). A display case on the left, a grow-all machine on the right, neighbour islands and mesas beyond. Unconfirmed for today's build until Max's shot 1 for this game arrives. |
| Spawn to first action | About 5-10 s (estimate, mark 7). An on-screen line tells you to buy your first plant. The seed stall is 15-35 studs away (1-2 s), then the shop screen and planting on a nearby tile. |
| Landmarks | Each island's gate: a dark arch with a big billboard (boss and luck timers), later with two glowing portal doors (yt_01, yt_02, yt_04, yt_06). It is big and carries live information, but all six gates look the same, so it is a focal point for each plot, not a landmark you can steer by (mark 5). Giant stepped mesas frame the horizon as a backdrop (yt_05, yt_08, yt_09). Smaller anchors: stalls with floating timers, the lawnmower column, wheelbarrows, picket fences. Biome skins add themed dressing (yt_14). |
| Sightlines | From spawn and the walkway you look straight down the lanes to the gate, which closes the axis and shows live information. From the podium platform you look across the water at a neighbour's collection. It reads by silhouette, colour and number (a row of about 8-10 large red winged creatures in yt_11), not by labels: none is legible at that distance. (v001 said "readable thanks to their labels".) The mesas close every long view. |
| Thumbnail angle | Rendered key art: one creature facing one plant on a lavender podium, low and close, with an HP bar or a huge cash number. Only thumb_09 raises the camera to show a corner of a plot: the walkway, lawn and lane. The other nine use the lane and gate wall as a backdrop. The store art sells creatures and fights, never the island (mark 6). |
| Scale and walking | Rows about 8-10 studs wide (7 rows: 60-70 studs); walkway to gate 60-75 studs; gate 30-40 studs tall; island about 100-150 studs long (6-9 s); water channel to a neighbour about 75-125 studs (low confidence). |
| Props | Medium to high on the island (plants in every tile, podiums, stalls, lawnmowers, fences, machines), rising sharply late in the game. Almost none between islands. A few huge mesas at the edges. |
| Terrain or meshes | Parts with stud textures; voxel creatures and plants. The mesas are stepped blocks, not Terrain. The water is a flat surface (Terrain or a part: unclear). |
| Light, sky, grade | Bright midday, saturated cyan sky, big white clouds, no visible fog. Local colour does the zoning: green lawn, brown unbought rows, lavender and navy lane and podiums, cream walkway, sand platform, cyan water. Biome skins swap the palette per island. |
| Mobile performance | Not measurable. Signs: a 5-player cap, flat stud materials, no visible fog or post effects, a compact HUD. A phone capture runs the same world (yt_10). |
| Social layout | No stealing; it is player against the world. Neighbours' podium rows and plants face you across the water, so collections are shown off passively, by silhouette and colour (see Sightlines). Five players over six islands keeps plots apart. The central island gathers players for events. You see other bases all the time. |

**Principle:** every plot holds the whole loop within a few seconds' walk · each plot's axis ends at a tall focal point that shows live information · plots are separated by open gaps, not walls · one colour per job · what is not yet bought is visible as an empty place with its price, and buying fills it · the first view faces the action, with one short line of text (seen only in a 2025 frame) · a few huge, simple shapes hide the world's edge cheaply.
**Avoid:** late-game clutter that buries the zoning · identical gates, so you cannot find your own plot · the busiest social space behind a paid unlock · store art that never shows the island.

#### C2. Grow a Garden — 6/10

**Why it matters:** the former number one (22.3 M peak), now fading. It is barely on Roblox's charts: number 98 on Top Playing Now at 23:02 UTC on 2026-11-26 (absent five minutes earlier), and on 2026-11-27 only number 35 on the genre chart Trending in Simulation. (v001 said "on none of Roblox's charts".) Each player has a farm plot that earns while offline. The best-known plot layout in the genre.
**Numbers:** 13,030 playing · peak 22,346,725 (RoTrends) · created 2025-03-25 · 4 per server · 89.9%.
**Marks:** readability 8 · first action 7 · landmark 3 · social 9 · thumbnail (map) 5 · cohesion 5 (average 6.2).
**Images:** partial. 34 in `refs/grow-a-garden/` (icon, 10 gallery, 7 video thumbnails, 16 frames). No overhead image: the wiki's aerial images were refused (HTTP 403).

| Checklist | What the images show |
|---|---|
| Plots | 4 gardens (wiki, Map page: 4, formerly 6 until the server size changed; server size 4). That page was last edited 2025-11-27. Each garden is a large rectangle with two long soil beds and a green walkway between, a wooden or chain-link fence and a nameplate sign (yt_04_f3). Expansions add farmland at the back and on both sides (wiki, Expansions page; v001 said only the back). |
| Arrangement | One large island (the wiki's word; "flat" is mine). Nothing lies under the map, and a player who falls off respawns at their own garden (wiki). The wiki puts an event hub in the middle and shops at the sides. Garden positions are not visible in any image (guess: two pairs facing each other across the central field). |
| Hub | A round raised stage in the middle with a wooden rim, event signs and a timer (yt_02_f1). Shops are open-air stalls, each with one awning colour and a big sign: seeds, sell, pet eggs, gear, mutations (yt_01_f2, yt_03_f2, yt_03_f3, yt_04_f3). Buttons at the top of the screen jump to seeds, garden and sell, which replaces most walking. |
| Spawn view | **Inferred.** v001 said you spawn at your own garden (wiki): unverified. The wiki only says that a player who falls off respawns there; no page says where you appear on joining. yt_04_f3 shows the view from beside a garden: beds, neighbours' gardens with giant crops, and the flat field with the stall row in the distance. (v001 also cited yt_06. It is a composed video thumbnail, not a game frame.) |
| Spawn to first action | About 6-10 s to the first planted seed (estimate, mark 7): jump to the seed stall with the seed button (1-2 s), buy, jump back, plant. On foot the stalls are well over 100 studs away (yt_04_f3, estimate). |
| Landmarks | Nothing built. Players' giant crops become the landmarks (several times avatar height: thumb_08, thumb_10, yt_05), plus temporary event builds (yt_04, yt_06_f2). |
| Sightlines | Completely open: flat ground and low fences, so you see every garden and the stall row from anywhere (yt_04_f3). Stall signs read from far away. No framing: the eye goes to whichever crop is biggest. |
| Thumbnail angle | Eye-level close-ups of one giant crop on a soil bed with an avatar for scale; one before/after split; one trading shot. They show one plot's beds and fences (thumb_01, thumb_04, thumb_05). The island, the stalls and the other gardens never appear (mark 5). |
| Scale and walking | Gardens about 60-80 studs long (guess); a wide, empty field between the gardens and the shops. |
| Props | Very low on shared ground; extremely high inside gardens (crops, sprinklers, decorations), so the density is player-made. |
| Terrain or meshes | A flat baseplate with the default stud texture, simple stalls and fences, blocky crops. No Terrain. |
| Light, sky, grade | Bright midday, light cyan sky, very saturated green, mild shadows. Weather and events change the grade (wiki, Weather page; one weather type turns the sky yellow-gold). |
| Mobile performance | Minimal shared geometry leaves the budget to player crops; 4-player servers cap how many gardens draw. Risk (wiki trivia): crops can grow large enough to cover the map. |
| Social layout | Every garden is visible and walkable from everywhere, so giant crops are public flexes. The event stage gathers players; there is a friend boost and trading stalls. No base stealing in the core loop. |

**Principle:** every plot is in view from every other · phones get shortcuts for the core stops, as a backup and not as the layout · each service point reads from far away by one colour and one big sign · shared ground is cheap, so the budget goes to what players own · store art shows scale: a small avatar next to a giant reward · the shared event spot is in view of every plot.
**Avoid:** no landmark · a default baseplate that looks unfinished · long empty walks (the reason the shortcut buttons exist) · player clutter that swamps the map · store art that builds no sense of place.

### D. Dig and drill games

#### D1. Dig For Eggs — 5.5/10

**Why it matters:** the live "Dig for..." game of the egg wave, and rank 6 in the Originality watch (section 6): a plot, digging and pets, and it trains a stat called Dig Power, as ours does. Dig up buried eggs, hatch pets that earn, train strength for better shovels, expand your plot.
**Numbers:** 1,019 playing · peak 29,393 (RoTrends) · created 2026-09-03 · 6 per server · 90.8%.
**Marks:** readability 7 · first action 9† · landmark 3 · social 7 · thumbnail (map) 3 · cohesion 4 (average 5.5). † The 9 times the training bed, not the first dig at the dig site.
**Images:** partial. 13 in `refs/dig-for-eggs/` (icon, 3 gallery, 9 video images). No Fandom wiki found (the likely addresses returned 404 on 2026-11-27).

| Checklist | What the images show |
|---|---|
| Plots | 6 (server size). A fenced yard of green studs with a low wooden rail fence. A big yellow name arch with the owner's avatar headshot spans the entrance; a dirt bed with a yellow border sits just inside; dark-blue upgrade boards stand by the entrance; pets roam loose with income labels (yt_01-03, yt_05, yt_06). The plot levels up (yt_04). |
| Arrangement | Plots side by side, entrances and boards facing a shared path (yt_07, with a floating house marker over your own plot). Plot signboards line the far edge of a flat brown dig field (yt_04), so the plots probably face the dig site (guess). The sea is close behind the plots (yt_03). Plot count and exact layout not visible. |
| Hub | None seen. Three HUD buttons teleport to the stops: plot, sell and dig site; underground, the dig site button becomes a surface button (yt_08). The dig site is a flat brown studded field where each player digs a rectangular pit (yt_04). Underground, the shaft passes named block layers with hit-point counters (yt_08, yt_09). The sell area was not seen. |
| Spawn view | **Inferred.** yt_01 is a first-minute frame at the plot entrance (dig power 1, a little cash, a task line to train Dig Power, a badge toast), but the camera stands outside, looking at the name arch. Likely view: your name arch overhead, the dirt bed with a pink guide arrow, upgrade boards on both sides, neighbours' fences and the sea (yt_01-03). |
| Spawn to first action | About 1-3 s (estimate) to the training bed: a pink arrow points at the bed 10-15 studs inside the entrance, at dig power 1 (yt_01). This is a training step. The dig site is one teleport away; the walking distance is unknown. |
| Landmarks | Only the per-plot name arch and the floating house marker. No landmark at world scale. |
| Sightlines | From the entrance you look past the arch along the plot row and out to sea. Nothing on the surface pulls the eye toward the dig site; the teleport replaces a sightline. |
| Thumbnail angle | Key art only: an avatar shovelling toward a glowing crowned egg; a cross-section burrow with the avatar and the egg in separate pockets; a first-person shovel breaking a voxel dirt wall. Neither the plot nor the dig site appears (mark 3). |
| Scale and walking | The name arch is about 15 studs tall and 20 wide; the bed about 20 × 10 studs; fences about one avatar tall. Plot size and plot-to-dig-site distance not visible. |
| Props | Low: fences, the arch, 2-4 boards, a bed, roaming pets. The dig field is empty. |
| Terrain or meshes | Parts on a studded baseplate. Digging removes stud-textured cubes in a grid. No Terrain. |
| Light, sky, grade | Plain daylight, a pale sky gradient, flat low-contrast light, default stud textures. The yellow and dark-blue boards give most of the colour. Underground layers switch to strong colours (purple and gold crystal tunnels, yt_08, yt_09). |
| Mobile performance | A very light scene: few props, default materials, teleports instead of long walks. A portrait phone stream runs it (yt_07-09). |
| Social layout | No stealing seen. Low fences show neighbours' pets and names; the shared dig field shows other players digging. Other bases are visible but you cannot interact with them. |

**Principle:** the owner's identity is the largest thing on each plot · upgrades are offered where players return with loot · a few named shortcuts cover the core stops, and underground the way back up is always one press away · low boundaries keep the collection in view of neighbours · each layer has a name and a stated strength, so depth reads as progress.
**Avoid:** a default baseplate, flat light and no landmark (it looks nothing like its thumbnails) · a flat, featureless dig field that hides the layers · teleports instead of a readable path · plots identical except for the name.

#### D2. Dig to Earth's CORE! — 6.5/10

**Why it matters:** a seed game, now faded. Dig down through layers, upgrade pickaxes, hatch pets that boost digging, travel between worlds. The biggest layered dig-down game here by visits. A dead game with our exact title copies this game's description (section 6).
**Numbers:** 148 playing · peak 60,068 (RoTrends) · created 2025-03-31 · 12 per server · 95.5%.
**Marks:** readability 8 · first action 8 · landmark 7 · social 5 · thumbnail (map) 5 · cohesion 7 (average 6.7). The first action mark has low confidence.
**Images:** partial. 20 in `refs/dig-to-earths-core/` (icon, 6 gallery, 13 video frames). No Fandom wiki found.

| Checklist | What the images show |
|---|---|
| Plots | None. 12-player servers share one hub plaza and one giant dig pit per world. |
| Arrangement | The hub plaza (spawn) on one side, and a giant square dirt pit right beside it, bordered by a grey stone path (yt_01 near top-down, yt_02). Further worlds sit behind portal rings that need a number of wins (yt_08). |
| Hub | A grey stone plaza with booths: pickaxe shop, pack booth, an NPC helper, eggs on blue pads, and the pay-out spot where you land after reaching the bottom (yt_03-05, yt_12). A later crystal-cavern hub has a leaderboard and index and machine booths (yt_10). Pine trees and stepped orange-green hills surround it. |
| Spawn view | **Inferred** (yt_02). Every counter is at 0 on the spawn path: a grey stone path with an arrow sign and a big wooden sign about digging to the bottom, the pit, the World 2 portal ring, booths, pines, stepped hills, and a rock arch with a blue waterfall far away. The avatar faces the camera, so the starting direction is not proven; the signs face the camera, which suggests this is close to the true view. yt_03 shows the plaza a little later. |
| Spawn to first action | About 3-6 s (low confidence). The sign and the pit edge are 40-80 studs away (yt_01, yt_02); digging starts on the first click. |
| Landmarks | The big sign at the spawn path. The rock arch with a waterfall on the horizon (yt_02, yt_03). The World 2 portal: an icy blue-white ring on a pile of ice at the far edge of the pit, with its requirement shown under the label (yt_01, yt_02). v001 counted this ring twice, once as "an ice statue". Later worlds have more portal rings (yt_08). |
| Sightlines | The spawn path points at the sign and the pit; the waterfall arch anchors the far view. Underground, an on-screen depth ruler (layer colour bands and other players' heads) replaces sightlines. |
| Thumbnail angle | Key art about the action: a giant hole in a flat green baseplate seen from high up (icon, thumb_01, thumb_03); first-person tool shots; before/after money comparisons. The right idea, but none of the real surroundings: never the hub (mark 5). |
| Scale and walking | Pit edge about 100-200 studs from spawn (low confidence). Depth is counted in "M", a game unit, not studs. Plaza about 60-100 studs across (guess). |
| Props | Medium in the hub; low around the pit; themed props per world (cacti, candy trees, crystals). |
| Terrain or meshes | The diggable volume is a grid of textured cubes (yt_11, yt_13). Hills, trees and the arch are low-poly meshes. No Terrain. |
| Light, sky, grade | Bright daylight, cartoon clouds, very saturated greens and oranges. Underground, each layer is one saturated colour: red-brown dirt, grey stone, blue, lava near the bottom (yt_13, yt_06, yt_07). Worlds re-skin the palette (desert, candy). |
| Mobile performance | Phone captures show a heavy HUD over a light scene (yt_04). Per-player shafts in a cube grid and separate worlds limit what is loaded (inference). |
| Social layout | No bases and no stealing. Social play happens in the shared plaza (pets following players, a trophy shower on a win, yt_05) and in the shared pit, where the depth ruler shows everyone's depth as a race. A trade button. |

**Principle:** the dig zone is right beside spawn, and the first view points at it · one signature colour per layer · every player's depth is visible to all, which turns digging into a race · finishing a run returns you to the shared space, so success is seen · the next big goal stands in view with its requirement shown.
**Avoid:** no personal plot to own or show off · from the surface the pit is a flat brown square; the layers stay invisible until you are inside · booths crowding the plaza · a phone HUD that covers much of the screen · thumbnails that never show the world.

#### D3. Dig DEEPER for Brainrots! — 5.5/10

**Why it matters:** a seed game and a spring 2026 hit, now faded. Dig down into mines, find creatures in caves, upgrade power for bigger holes. A past hit built on "dig down and find creatures".
**Numbers:** 81 playing · peak 56,912 (RoTrends) · created 2026-02-25 · 6 per server · 85.5%.
**Marks:** readability 6 · first action ? · landmark 5 · social 7 · thumbnail (map) 4 · cohesion 5 (average 5.4 on five marks).
**Images:** partial. 19 in `refs/dig-deeper-for-brainrots/` (icon, 3 gallery, 15 video frames; yt_15 was added in v002). No Fandom wiki found.

| Checklist | What the images show |
|---|---|
| Plots | 6 (server size). Each base has a grey stud floor with two rows of white octagonal pedestals holding creatures. In front of each pedestal: a green collect pad with the cash and a yellow upgrade price pad. A runway down the centre; steel scaffold frames overhead, with ladders and blue stairs to an upper level; a cash multiplier pad on the floor (yt_01-04, yt_07, yt_10, yt_11, yt_14). Plot count not visible. |
| Arrangement | Bases side by side in a lobby zone (other bases' pedestal rows show in yt_01), next to the mine entrance (a dirt mound beside the upgrades stall, yt_12). Row or ring: not visible. |
| Hub | The lobby zone: pickaxe and upgrade stalls, a big black board with the mine-collapse countdown, a server-luck board, a machine booth (yt_06, yt_04, yt_10). The mine collapses and resets about every 10 minutes; a 30-second warning sends everyone back (yt_03). |
| Spawn view | **Inferred, from the HUD only** (yt_15, saved in v002: it is the opening frame that v001 cited without saving). It is a close-up of the avatar's face. It shows that a new player starts in the Lobby Zone with every counter at 0, a line telling you to equip your pickaxe, the collapse countdown at the top and a depth bar on the right. Of the world it shows only the lime floor, a strip of orange-brown checker wall and one distant row of pedestals. It shows no layout. None of the other 14 frames is a spawn view. |
| Spawn to first action | Unknown, so no mark. About 3-8 s is a guess. The stalls and the mine edge sit beside the bases (yt_12). |
| Landmarks | Steel scaffolds over the bases, the black timer board, neon green walls. Underground, the on-screen depth bar takes over. No distant landmark. |
| Sightlines | Down each base runway between the pedestal rows; across to neighbouring bases; toward the timer board. Scaffolds and big creatures block longer views. |
| Thumbnail angle | All underground key art: a first-person golden pickaxe uncovering a creature in a dirt shaft or a stone tunnel; a cross-section of two dug tunnels with a rare creature in a side pocket. The lobby, the bases and the mine entrance never appear (mark 4). |
| Scale and walking | Pedestals about 8 studs apart; runway about 12-15 studs wide; a base about 60-80 studs long (guess). |
| Props | Medium to high inside bases (pedestals, pads, signs, frames, stairs); stalls and boards in the lobby; the mine is empty until dug. |
| Terrain or meshes | Stud floors and a block-grid mine; steel frames from parts or meshes. No Terrain. |
| Light, sky, grade | Daylight over a lime-green floor, neon green accents, grey studs, black steel. **Sky:** almost never visible. 13 of the 14 frames from the first pass show none: they look down on the bases, or the tall orange-brown wall fills the top of the frame. yt_12 shows one sliver of plain light-blue sky above the wall's green cap. No clouds, sun or shadows to read. The floor is lit bright and even, so it is daytime. The store images are all underground. Deep layers turn red and purple crystal (yt_13). Busy, high-contrast and somewhat harsh. |
| Mobile performance | The timed collapse resets the dug volume, which keeps the part count bounded (inference). The HUD has auto and slow toggles. |
| Social layout | Stealing exists: a steal prompt appears on another player's creature, while your own show a grab prompt (yt_05). Bases are open and next to each other and the mine. The timed collapse brings everyone back to the lobby at once. |

**Principle:** one shared timer gathers everyone at the same moment and also keeps the dug space small · income and the next upgrade price are shown at each slot, where the owner stands · a base grows upward, not outward · homes, shops and the dig entrance share one zone.
**Avoid:** a lime floor, neon green walls and grey studs that clash · scaffolds and huge creatures blocking sightlines · thumbnails that never show the surface · every base alike.

#### D4. Dig for Dinos! — 5/10

**Why it matters:** a seed game, nearly dead. Dig down through terrain to find baby dinos in caves without waking the dangerous ones. Rank 4 in the Originality watch (section 6), so it matters for originality as much as layout. (v001 called it "the closest concept to ours on paper", and said the same of another game in section 10. The ranked list replaces both claims.)
**Numbers:** 9 playing · peak 8,218 (RoTrends) · created 2026-04-26 · 5 per server · 93.7%.
**Marks:** readability 6 · first action 7 · landmark 5 · social 5 · thumbnail (map) 2 · cohesion 5 (average 5.0).
**Images:** partial. 23 in `refs/dig-for-dinos/` (icon, 9 gallery, 13 video frames). No Fandom wiki found.

| Checklist | What the images show |
|---|---|
| Plots | 5 (server size). The plot is a long lane: a grey path with a dark chevron strip, lined with fenced dino enclosures. Each enclosure unlocks on a green pad that shows a price and a rebirth requirement; empty pens carry empty-slot signs; dark stone arches span the path (yt_04, yt_05, yt_08, yt_09). Plot count not visible. |
| Arrangement | The plots seem to run side by side under a dark, arena-like wall (yt_04, yt_10). The mine is a large brown field at the end of a straight path; the tutorial sends you there (yt_01, yt_02). Exact layout not visible. |
| Hub | A strip with a daily spin wheel, a sell stall and an upgrade stall under striped awnings, a mutate sign and a yellow machine, on dark grey paving (yt_07, yt_12). HUD buttons for home, store and worlds. |
| Spawn view | **Seen** (yt_02, then yt_01). A new player with no cash and no gems, a first task line pointing to the mine, the camera behind the avatar on the plot path. Ahead: the straight route to the mine field, and tall stone arches on the horizon. On the left: spin and sell stalls. |
| Spawn to first action | About 5-10 s (estimate, mark 7). The mine field starts 30-60 studs ahead; the yellow target marker is 60-120 studs away (yt_01). v001 gave a 5 because of the long walk on every later trip, which this mark does not measure. |
| Landmarks | Tall dark stone arches over the paths and on the horizon. They are tall but they repeat, so they are not unique (mark 5). Arena walls, the brown mine field with a target marker, floating icons that call you to feed dinos or boost cash. |
| Sightlines | The main axis is the straight path from plot to mine, framed by the arches (yt_01). The mine surface is a flat green field marked with bullseye rings (yt_03). |
| Thumbnail angle | Realistic rendered key art: a first-person pickaxe in a blue crystal cave facing a crystal-skeleton T-Rex; avatars at glowing cave mouths in rock cliffs; cross-section tunnels with a rare dino in a pocket; day-1 vs day-99 growth; a small hole vs a huge pit; a robot T-Rex behind a laser fence. No in-game map, and the art shows caves and cliffs the game does not have (mark 2). |
| Scale and walking | Plot lane about 150-250 studs long (10-15 s end to end); enclosures about 30-40 studs wide; path 3-4 avatars wide. All low confidence. |
| Props | Medium: fences, signposts, pads, arches, flat-topped trees, floating icons; stalls in the hub; an empty mine field. |
| Terrain or meshes | Stone arches and walls from parts and meshes; a mine of block cubes (red blocks being dug in yt_11). No Terrain. |
| Light, sky, grade | Daylight with a hazy pale sky and a darker, more muted grade than the genre leaders: dark grey stone against greens. The mine zone looks overexposed (yt_11). |
| Mobile performance | The shared mine resets about once a minute (yt_03), which bounds the dug blocks (inference); an auto-dig toggle; 5-player servers. |
| Social layout | No stealing seen. Enclosures face a shared path, so passing players see neighbours' dinos and signs (yt_09). The shared mine reset brings players together. A likes-goal sign stands on the plot (yt_06). |

**Principle:** the first steps come one short line at a time, each with a target in the world · every locked part of the plot shows its price and its requirement at the spot where it will appear · repeated shapes along a path give rhythm and a sense of distance · calls to action sit in the world, above the thing they concern.
**Avoid:** a long walk from plot to mine on every trip · key art in a style the game cannot deliver · dark, heavy stone and a muted grade · the taken motifs listed in the Originality watch (a crystal creature at a cave mouth, a shared mine field with zones, the tunnel-and-pocket thumbnail).

#### D5. Drill to Earth's Core — 7/10

**Why it matters:** the most-played live dig-down game. Drill down through layers in an upgradable vehicle, fight monsters and loot dungeons. No plots. The main reference for descending through themed depths. Its layer list is the stock sequence that ours also follows (section 6).
**Numbers:** 6,319 playing · peak 30,484 (RoTrends) · created 2026-02-25 · 20 per server · 92.2%.
**Marks:** readability 9 · first action 5 · landmark 9 · social 6 · thumbnail (map) 5 · cohesion 8 (average 7.0).
**Images:** good. 23 in `refs/drill-to-earths-core/` (icon, 4 gallery, 5 video thumbnails, 13 frames). The wiki's lobby and layer images were refused (HTTP 403).

| Checklist | What the images show |
|---|---|
| Plots | None. 20-player servers. The lobby has 4 party pads under the play banner, each for up to 4 players: every pad's label reads 0 / 4 (yt_05_f1; yt_02_f1 shows the same on three pads). The wiki's Lobby page says a party takes 1 to 8 people. The images do not support that, so it is unverified (an older version or another queue, perhaps). Each party has a drill machine behind it (wiki). |
| Arrangement | Hub and run. The lobby is a small town plaza with one straight stone road to a cave mouth in a grassy hill. Runs happen in a separate long, straight tunnel (wiki, Layers page): the first is 100 km with 11 layers from grass to a glowing core (the page's table adds a 12th, far deeper), an arrow-shaped dirt track down the middle, small and large walls every 700 m to 1 km, a boss wall at the end of each layer and a settlement at the start of each. A refreshed tunnel has 4 layers of 25 km. |
| Hub | The lobby. From the wiki's Lobby page: you spawn in front of the leaderboard; the Classes shop fills the left side; a chest shop stands by the leaderboard and restocks every 5 minutes; ranking boards stand on both sides of the drill station. **The bank:** v001 put it on the right as seen from spawn, and the frames show it there. The wiki now puts it at the bottom-left and notes that it stood on the right in the old lobby, so the saved frames may show an older lobby. **The shop wagon** stands near the portal in the frames (yt_02_f1, yt_05_f1); v001 credited its restock timer to the wiki, but the page does not mention the wagon (unverified). Party pads with name and rank boards; a windmill on the hill. |
| Spawn view | **Seen** (yt_05_f1: a toast for the first class you receive is on screen, so it is a first join, and the camera is behind the avatar). A straight stone road to the play banner and its purple portal, the classes house on the left, the shop wagon and bank on the right, a windmill on the hill, low-poly trees; other players wear depth titles. yt_02_f1 shows the same view from a guide video. |
| Spawn to first action | About 4-6 s to a party pad (60-90 studs, estimate). Then a party setup window of 15 s and a join window of another 15 s (wiki), so the wait can reach about 30 s, plus a drive-in cutscene. First drilling about 25-40 s after joining (estimate, mark 5). |
| Landmarks | The play banner over a purple-swirl cave mouth in a big green hill, dead centre at the end of the road, with a windmill on the hill as a second marker. In runs, a boss wall closes each layer and a settlement opens the next (the lava-lit town in yt_01_f1). |
| Sightlines | One axis: the road leads the eye straight to the portal; the buildings frame it like a street; the hill closes the view so nothing competes. In runs, the tunnel is a straight corridor and the drill always faces forward. |
| Thumbnail angle | Hero shots of the drill in a generic dark blue cave lit by its own orange glow (icon, thumb_02, thumb_04); the Earth drawn as a monster with a track leading into its open mouth (thumb_03), so the goal itself is the picture; one armour and loot shot. The lobby, the portal and the layer settlements never appear (mark 5). |
| Scale and walking | Lobby plaza about 100 × 100 studs (guess). Runs are vehicle travel over kilometres of tunnel (depth readouts of 23-32 km in frames); players walk only on the drill deck, in rest stops and in side dungeons. |
| Props | Lobby medium (houses, stalls, boards, flower pots, trees). Runs: a random structure about every 7 km on average, and the first dungeon at 3 km (wiki, Structures page). "Sparse, dense at settlements" is my reading of that. |
| Terrain or meshes | Smooth low-poly meshes and parts in a storybook style rather than voxel. No Terrain recognisable. |
| Light, sky, grade | Lobby: bright midday, blue sky, saturated greens, warm roofs. Runs: dark caves with one strong coloured light per layer (lava orange-red, void purple, crystal cyan) and high contrast, so depth is told by light colour. |
| Mobile performance | After each 100 km boss wall the old tunnel is refreshed to save memory and sealed by a collapsed wall (wiki), so runs stream in segments. Dark caves hide the draw distance. Modest lobby geometry. |
| Social layout | Depth titles over players' heads in the lobby, leaderboards for depth, ranked points and speed runs, ranking boards by the party pads. Co-op in one shared vehicle. No bases, no stealing. |

**Principle:** one path leads to one goal, with nothing competing for the eye · each player's best depth is shown in the shared space · one light colour per layer tells depth without text · each layer opens with a rest and ends with a test, which gives the descent a rhythm · the goal itself is the picture that sells the game · space the player has left behind is recycled to save memory.
**Avoid:** a slow first action (party wait and cutscene) · depth invisible from the hub · thumbnails that sell the vehicle, not the world · a long straight corridor that risks repetition (inferred).

#### D6. Drill for Eggs — 6.5/10 (new in v002)

**Why it matters:** rank 5 in the Originality watch (section 6), and the only game in its top five that ever had more than 10,000 players at once. Train Power on your farm, drill through a floor strip, drop into guarded egg pits that step down zone by zone, carry eggs home past giant animal guards, hatch animals that earn on your farm (also offline). It shows depth as an open staircase of pits, never as a cross-section. It has faded: 94 playing against a 29,175 peak, and no update since 2026-10-25.
**Numbers:** 94 playing · peak 29,175 (RoTrends) · created 2026-09-16 · 5 per server · 93.9% · checked 2026-11-27.
**Marks:** readability 8 · first action 9† · landmark 4 · social 8 · thumbnail (map) 3 · cohesion 6 (average 6.3). † The 9 times the first training click, not the first drill. It is not a 10 because the spawn is seen only in small frames.
**Why this score:** the floor explains everything, and the first action is at spawn. But nothing is built to remember, the store art shows no map, and plain walls plus giant animals make it look unfinished.
**Images:** partial. 55 in `refs/drill-for-eggs/` (icon, 2 gallery, 3 video thumbnails, 33 video frames, 16 storyboard sheets of 9 small frames each), from 13 videos published 2026-10-01 to 2026-10-30. The store art shows no map, and most layout evidence comes from small frames. No Fandom wiki found (3 addresses tried, all 404). Text: two allthings.how guides (updated 2026-10-02 and 2026-10-10). Three frames (yt_11_f1 to yt_11_f3) include the video maker's face; they are study material only.

| Checklist | What the images show |
|---|---|
| Plots | 5 farms (server size). Thin orange stud rail-fence pens about 40-50 studs wide (estimate, yt_03_f2), open toward the field. Eggs are set on the grass and hatch on a timer; animals stand in the pen and earn. Each farm has free floor buttons (walk speed, power, equip slots), a paid starter-pack pad and an auto-train spot: a grey rock in a yellow dashed square 15-20 studs away (yt_05_f1, yt_06_f1). |
| Arrangement | Farms side by side in one row along a tall tan wall with a lime stepped cap (yt_03_f2, yt_12_f1). Four owner labels are seen in one row (yt_11_f1, yt_12_f3). In front lies an open lime stud field with a few stalls, then long bright-green floor strips: the drill zones (yt_11_f3). Past the field, the egg zones step down like a staircase, open to the sky. The game calls them pits (an Index card says where an animal is found, yt_04_f2). Pit 1 is lime, pit 2 sand, pit 3 dark maroon with glowing orange cracks (probably the volcanic biome named in an event banner), then snow (yt_09_sb9, yt_09_f3, yt_11_f2). Purple, charcoal and candy-coloured pits appear deeper or in other worlds; their order was not seen. **The staircase is inferred from frames: no image shows it whole.** There is no shaft, no tunnel and no cross-section anywhere in the game. |
| Hub | None. A loose strip of small stalls between the farms and the field: a drill-upgrade stall under a striped awning, a yellow Worlds sign over a pink swirl portal, a purple-yellow game stall and an event stall (yt_08_sb0, yt_10_sb2, yt_10). A guide also names a carry-upgrade stand (not identified in frames). The stalls are small, far apart and unframed. |
| Spawn view | **Seen, in small frames only** (the opening frames of three first runs: yt_01_sb0, yt_02_sb0, yt_09_sb0). You stand on your own farm: orange fence beside you, the training rock and a green free-upgrade button in front, a neighbour's giant animal, the tan wall behind. A task line asks you to click to gain Power (0 of 150). Neither the strips nor the pits are in that view. |
| Spawn to first action | 0 s to the first training click (a training step). First drill after about 10-25 s: a 150 Power gate, then about 6 s of walking along white floor chevrons (three samples, one on a phone). First egg back home after about 30-35 s. Video edits may shorten these. |
| Landmarks | Nothing built (mark 4). The biggest shapes are the guards, one giant blocky animal per pit (a white chicken several avatars tall in pit 1, then pink, red and brown beasts), and players' giant animals on the farms. |
| Sightlines | The floor leads. Chevrons run from farm to strip. The Power you need is painted beside each strip (150, then 750K, then 37.5M). Each pit has its luck bonus painted on the floor (x1, x10, x10K). Looking back from a pit, you see the grey wall you must climb, with the farms' owner labels on the rim (yt_01_f2, yt_09, yt_13_f3). From pit 2, four labels show in a row (yt_11_f1). From pit 3, the higher steps stack above the wall (yt_11_f2). Looking forward, the next strip sits at the far edge and the next zone shows past it (yt_08_f2, yt_09_f3). A view of the whole descent from the top was not found. |
| Thumbnail angle | Key art only (mark 3). Today: a drill pushed into a dirt slope toward a glowing egg, and a rainbow egg in broken rocks on a flat green baseplate. In October the art and the loading screen were a side-on cross-section, with the avatar and drill in one pocket and a dragon egg in another (yt_03_f1, yt_06, yt_08_sb0). The game has no such tunnel. Farm, strips and pits never appear. |
| Scale and walking | Farm to first strip about 80-110 studs (estimate from 6 s of walking). Walls between levels about 30-40 studs tall (estimate), climbed on a grey lattice in about 4 s. Pit 1 about 150-250 studs long (guess). From deep pits you walk back through every pit and climb every wall with a guard chasing, or press a teleport-to-base button (cost not visible). |
| Props | Very low. Farm: fence, animals, 2-3 floor buttons, a rock. Field: strips, chevrons, a white line, 3-5 stalls. Pit: 4-8 twig nests with rarity labels, one guard, a few block trees, mushrooms or cacti. Stepped terraces with small trees close the long views. |
| Terrain or meshes | Parts with stud textures, flat plain walls, voxel animals, eggs and guards. No Terrain seen. |
| Light, sky, grade | Bright midday, blue sky, saturated lime, tan and orange. One floor colour per pit does the zoning. Events tint the whole scene (a dark red state, a green-black one), and at night the floor turns almost black (yt_10_sb12, yt_09_sb17). |
| Mobile performance | Phone and tablet captures run it (yt_09, yt_08_f1, yt_13_f1). The phone HUD fills both side columns and the bottom centre, but leaves the middle clear. Scenes are cheap: flat floors, few props, 5 players. Giant animals are the main cost; the HUD has a pet-size toggle. Nothing was measured. |
| Social layout | All farms in one row. Owner name, headshot and income per second float above each farm and read from two levels down. Everyone shares the same pits, nests and guards, so runs are a race. Eggs are taken from guards, not from players (no steal prompt on players seen). A friend boost button. Late in the game, giant animals bury the farms and their labels (yt_11_f3, yt_06_sb6). Whether each green strip belongs to one player is not visible. |

**Principle:** the price of the next level is shown at the spot where it is paid · each zone states its reward level inside the zone · every home's owner and income stay readable from the dig zones · the trip home is physical, with a visible way up · each zone has one large marker that tells it apart · the player can look back and up at the steps already passed.
**Avoid:** store art that promises a cross-section the game lacks · plain walls and no landmark · stalls scattered with no hub · farms buried under giant animals · night and event states that black out the floor.
**What it means for our idea:** it supports gap 3 in the summary (no game makes a cross-section a place). It also adds a caution: even this game, whose loop is so close to ours, avoided a real vertical shaft.

### E. Vertical progression

#### E1. Climb For Animals Eggs — 6.5/10

**Why it matters:** our loop turned upside down, an early hit of the wave that is cooling now. Climb up through biomes, take eggs, hatch them into animals that earn at your base. The vertical-progression map to compare with digging down.
**Numbers:** 4,855 playing · peak 167,349 (RoTrends) · created 2026-09-06 · 5 per server · 98.5%.
**Marks:** readability 8 · first action 9† · landmark 7 · social 7 · thumbnail (map) 4 · cohesion 5 (average 6.7). † The 9 times the treadmill; the climb itself is not timed.
**Images:** partial. 24 in `refs/climb-for-animals-eggs/` (icon, 5 gallery, 5 video thumbnails, 13 frames). No Fandom wiki found; a third-party wiki exists (Bloxodes).

| Checklist | What the images show |
|---|---|
| Plots | 5 expected (server size); 3 or more seen. Fenced pens (orange-red fences) in a row along a central lane, each with the owner's name and an income billboard above (yt_02_f3), animals inside (yt_04_f3, yt_05_f1). A treadmill with an upgrade sign stands at the base (yt_01, yt_04_f1). Bases can be expanded (game page). |
| Arrangement | Bases in a line on a flat green stud field, enclosed by orange stud terraces and grey stone walls (yt_04_f1); shared machines in the middle of the field; a tall, dark studded climbing wall rising beside the base row (yt_02_f3, yt_01). **Zones** are stacked upward: flat stud platforms high in the sky (a wide cyan one in yt_02_f2, a grey-blue one beside a tall pink wall in yt_05_f3). In both frames the platform's far edge meets open sky with clouds at eye level. Neither shows an underside, the wall or the base, so "high in the sky" is read from the horizon. Snow, ocean, desert and pink zones are seen. **Zone count:** Bloxodes lists 12 known zones (updated 2026-10-18) and logs two new biomes since; another guide says 11, with different names (v001 said 11). A height meter with about 11 colour segments on the right of the HUD shows each player's height. |
| Hub | Shared objects within about 20-30 studs: a mutate machine, a group-reward chest, a sell stall, a limited egg display, a trails shop, leaderboards, and the words Safe Zone painted on the ground (yt_01_f3, yt_04 frames, yt_02_f3). |
| Spawn view | **Inferred.** yt_01 (a tutorial line about stepping onto your treadmill) and yt_01_f1 (an arrow to the climb) are from the first minute or two, with the camera already moved; yt_02_f3 and yt_04_f1 are later base views. Likely view: your fenced pen, the treadmill and its sign, the machines and the sell stall, orange terraces behind, the climbing wall to one side. |
| Spawn to first action | About 1-2 s: the tutorial's first step is the treadmill at your base (10-20 studs, estimate). Then an arrow leads to the climb (not timed). |
| Landmarks | The tall dark climbing wall at the edge of the base field (yt_02_f3, yt_01; mark 7). Signs at zone entrances show the stamina you need (yt_02_f1). The yellow lattice tower and the earthy floating island with a red dinosaur or dragon exist only in the store art. |
| Sightlines | The wall rises over the field, but no saved frame shows the zones from the base. The height meter stands in for a view of the top. |
| Thumbnail angle | Low-angle hero shots of a yellow lattice tower rising to an earthy floating island with a voxel T-Rex or dragon and a glowing egg in a nest, a panicked avatar in front, falling players for drama. The idea is true (a climb to a platform in the sky with a guarded egg), but the art uses a kit the game does not: in game the wall is dark studs and the zones are flat slabs. The base is never shown (mark 4). v001 said the art "promises floating islands the game does not show". That was wrong: the platforms in the sky are real, and the gap is one of styling. |
| Scale and walking | A compact base area (machines within about 20-30 studs); a long vertical climb with stamina gates; zones are wide stud platforms. |
| Props | Base medium (machines, stalls, fences, boards, animals); zones low (a few themed props each). |
| Terrain or meshes | Parts with stud textures on floors and walls; voxel animals. No Terrain. |
| Light, sky, grade | Flat bright daylight, light blue sky, little shading, maximum-saturation green and orange. Each zone switches the floor colour (white ice, cyan water, yellow sand, pink). |
| Mobile performance | Simple flat parts and few props per zone; most footage found is mobile and runs. Stacking zones upward keeps only nearby zones in view (guess). |
| Social layout | Bases side by side with names and income billboards, so earnings are public. The height meter shows everyone's climb. Eggs are taken on the climb (yt_03_f1; Bloxodes' wiki, updated 2026-11-17, says most eggs are stolen on the climb, carried back and hatched at the base). Stealing from other bases: not confirmed. |

**Principle:** the vertical goal should be visible from home (this game misses it: no saved frame shows the zones from the base) · every player's height is visible to all, which shows progress and rivalry (the form must be our own; see P8) · the first training action is beside spawn · each zone entrance tells players whether they are ready · each home shows its income in public · one floor colour per zone is the cheapest zone identity.
**Avoid:** store art that restyles the game into a kit it does not use, and never shows the base · stud texture on every surface, which flattens depth · zones above that no frame shows from the base · machines scattered on an open field with no framing.

### F. Open worlds and benchmarks

#### F1. Fish It! — 6.5/10

**Why it matters:** the biggest live fishing game: a shared world of islands, 20 players per server, no plots. Useful for zone progression, landmarks and marking the first action; less so for plot layout.
**Numbers:** 66,487 playing · peak 2,712,152 (RoTrends) · created 2024-10-21 · 20 per server · 82.8%.
**Marks:** readability 7 · first action 9 · landmark 6 · social 5 · thumbnail (map) 4 · cohesion 8 (average 6.5).
**Images:** partial. 20 in `refs/fish-it/` (icon, 9 gallery, 10 video images). No overview or map image found.

| Checklist | What the images show |
|---|---|
| Plots | None: a 20-player shared world (server size; vault "Teardown - Fish It"). |
| Arrangement | A cluster of islands over open sea, reached by boat. The wiki's Locations page (last edited 2025-11-29) lists the spawn island, seven other areas and event islands; its Areas page (2025-12-23) says 11 areas and a sub-area. Both pages are a year old, and the game page now advertises a new sky island. Frames show the spawn island's docks and cobbled shop street (yt_01, yt_02), a dock with a waterwheel house (yt_04), a pier at night (yt_05), a lava cave (yt_07) and a green temple (yt_10). Island positions unknown. |
| Hub | The spawn island: a cobbled street of timber shop fronts (general shop, fish merchant, pet store, rod and bobber shops), lamp posts and a round tree planter, just behind the spawn docks (yt_02, yt_09). Glowing arrows on the ground lead to the next quest stop. |
| Spawn view | **Inferred** (yt_01, dusk). The end of a wooden dock over dark water; a green light beam and a hex marker ahead with a signpost telling you to click to cast; a telescope on a tripod; a stone building on the right. The frame shows some coins and a half-done quest counter, so it is early but not the first frame. |
| Spawn to first action | About 2-4 s (estimate, mark 9): the rod is already equipped (vault teardown note) and the cast marker is 15-20 studs down the dock. |
| Landmarks | A tall green beam over the first fishing spot, the waterwheel house, the red lava cave, green temple pillars, island silhouettes across the water (yt_04). No single skyline landmark seen. |
| Sightlines | Docks face the open sea toward neighbouring islands, so the next destination is in view while you fish (yt_04, yt_05); that this holds on every island is a guess. The shop street is a short lane facing the docks. |
| Thumbnail angle | Icon and all 9 gallery images use one template: a crying angler leaning back on a dock while a sea monster bursts out of the water. It shows the action and the sea, never the islands. |
| Scale and walking | Spawn to first cast about 15-20 studs; shop street about 60-100 studs long (estimates). Islands are crossed by boat or jet ski (yt_08); distances unknown. |
| Props | High for the genre: barrels, nets, posters, lamp posts, life rings, crates, shop interiors, awnings, bunting (yt_02, yt_05, yt_09). |
| Terrain or meshes | Modelled timber buildings, docks and cobbles with realistic textures. The sea looks like Terrain water from its waves and colour (guess, yt_04). |
| Light, sky, grade | A full day/night cycle with an in-game clock and weather. Teal water, warm wood, semi-realistic materials. Nights are navy and purple, lit by warm lamps and neon shop signs. |
| Mobile performance | Islands separated by water cull each other naturally. The vault teardown says 20-player water servers need simple boats and fish shown small or in the UI. More detail than the steal games, so streaming is likely (guess). |
| Social layout | Parallel play on shared docks: up to 20 anglers fish side by side. No theft, no plots. Rare catches are announced to the whole server (vault teardown). Other players are always in view. |

**Principle:** the first action is marked three ways at once (light, ground marks, one short line of text), with no tutorial screen · the shops are right behind spawn · the next zone is in view across a gap, and faster travel is itself a reward · one strong colour per zone · time of day and weather keep one map fresh (but nights must stay readable: see Avoid).
**Avoid:** store art that never shows the world, with one template used nine times · nights dark enough to hurt readability on small screens · a HUD that covers much of a phone screen · more props than the loop needs (guess: costly on low-end phones).

#### F2. Adopt Me! — 8/10 (benchmark)

**Why it matters:** a quality benchmark outside the wave. Raise and trade pets in a shared town with 35-player servers. The bar for creature appeal and a polished, readable world.
**Numbers:** 151,429 playing · peak 1,875,291 (RoTrends; Uplift's own post reports 1.92 M in April 2021, see section 3) · created 2017-07-14 · 35 per server · 86.4%.
**Marks:** readability 8 · first action ? · landmark 10 · social 8 · thumbnail (map) 5 · cohesion 9 (average 8.0 on five marks).
**Images:** good. 18 in `refs/adopt-me/` (icon, 6 gallery, 10 wiki map images, 1 video thumbnail).

| Checklist | What the images show |
|---|---|
| Plots | No farm plots and no stealing. Each player owns one house, placed on a large lot in a separate Neighborhood: a road grid around a central tunnel mound. wiki_map_04, 09 and 10 show about 8-10 lots per view, all empty, because houses only appear for players in the server. A paid game pass gives access to 5 premium plots: 4 on the town island and 1 in the Neighborhood, right in front of its entrance (wiki, Premium Plots page; the page does not call them rentable, as v001 did). Each player has a pet pen next to their house (wiki, Pet Pens page). |
| Arrangement | Two zones joined by a tunnel. The town island is a bowl ringed by faceted low-poly mountains, open to the sea on one side (wiki_map_01). Inside the bowl, a river loops around a central island with a roundabout. Bridges cross the river at 3-4 points (a red suspension bridge, a long plank bridge, a stone bridge). A ring road circles the river; shops and needs buildings stand around it facing inward; forest fills the gaps to the mountains (wiki_map_02 from 2022; wiki_map_06 from 2026). The Neighborhood is a flat grid of big lots in its own mountain valley, with the tunnel mound in the middle. |
| Hub | The town is the hub. The central island and the ring road form one loop, so every building sits on the same circuit and nobody gets lost. The Nursery (adopt babies, buy eggs) is in the centre of the island (wiki, Nursery page). Needs buildings (school, hospital, playground, campsite, pizza shop, salon and more) and shops sit around the loop. A Trading Hub opened on 2026-07-31, reached from a button on a phone item. It is a listings hub across servers; ordinary player-to-player trading still exists (wiki, Trading Hub page). |
| Spawn view | **Missing.** Text only: a first-time player spawns in a free starter home; a house can be chosen as the spawn point in settings; the original spawn point was the Nursery (wiki, Houses page; the page does not say "default", as v001 did). Outside the door is the Neighborhood grid, with the billboard and the tunnel mound at its centre (wiki_map_04, from above). No image shows the interior or the view from the door. wiki_map_03 is the arrival view from the tunnel, not a spawn view. |
| Spawn to first action | No mark: the spawn is not seen and both timings are guesses. A first join gives a starter egg that takes three tasks to hatch (wiki, Starter Egg page). Needs that can be done inside the house can start within about 5-15 s if the furniture is there (guess). Town needs take about 30-60 s: leave the house, walk 50-150 studs to the tunnel, go through, then walk 100-300 studs (scale guesses; vehicles and flying pets shorten this). |
| Landmarks | 1) A huge blue-white striped hot-air balloon that is also the ride to a castle on a cloud: the tallest, most recognisable shape in every elevated shot (wiki_map_01, 06, 08). 2) The red suspension bridge (wiki_map_02, 03, 06). 3) Buildings shaped like what they do: the red and blue Nursery with a giant bone on its roof (wiki_map_07), a giant mug-shaped building (probably the coffee shop), a striped circus tent, a red-white lighthouse in the bay. 4) A snow-capped mountain ring as boundary and backdrop. 5) In the Neighborhood, a giant billboard above the tunnel mound with glowing arrows pointing into it (wiki_map_04, 05, 09, 10). |
| Sightlines | The arrival view is designed. From the town-side tunnel exit, a straight, wide path runs downhill and frames the red suspension bridge with the Nursery just behind it, with the mug building and pines framing the sides (wiki_map_03). The balloon shows above the tree line, so it works as a compass from most of the bowl. The mountain ring closes every view. Inside the town, pine clusters break up views, so you see the next one or two stops, not the whole town. |
| Thumbnail angle | Icon and all 6 gallery images are hero-pet key art: eye-level close-ups, the pet filling most of the frame, the title at the bottom. The world appears only as a soft, blurred backdrop (signature buildings, mountains in thumb_02, 03, 06). Never the map from above. |
| Scale and walking | Roads about 25-30 studs wide (an avatar is about a sixth of the path width in wiki_map_03, guess). The river loop is roughly 250-350 studs across and the whole bowl 800-1,200 studs (guesses). At 16 studs/s a lap of the loop takes about a minute. Buildings are oversized (3-5 storeys) so they read across the valley. |
| Props | Medium-high in town (pine clusters, fences, benches, docks, bunting, seasonal props), with open lawns and wide roads kept clear for crowds and vehicles. Very low in an empty Neighborhood. Seasonal versions add a lot of clutter (wiki_map_06, 08). |
| Terrain or meshes | Flat-shaded, faceted low-poly meshes and parts: mountains, cone and blob trees, chunky buildings with thick dark roof trim and white window frames (wiki_map_07). No Terrain visible. Water looks like flat planes (guess). |
| Light, sky, grade | Default: a bright clear day, cyan-to-white sky, high ambient light, soft shadows, saturated primary colours against white trim. Strong distance haze (wiki_map_01). A dusk or night state with glowing windows and lamps (wiki_map_03, 10). Events regrade the whole map (warm gold for a summer event, deep blue with neon for Halloween), and once a month, for 36 hours, weather shops arrive and the island gets new decorations, then it reverts (wiki, Adoption Island page). So each weather is a 36-hour visit, not a month-long state, as v001 implied. |
| Mobile performance | The style does most of the work: almost untextured flat-shaded meshes and big simple silhouettes. The mountain bowl hides long views and the haze fades the rest. Houses only exist for players in the server. Interiors are separate spaces behind doors (known game behaviour, not visible in these images). |
| Social layout | No stealing. 35 players share one town and every needs building is public, so players keep crossing paths on the ring road, bridges and lawns. Houses are the display, and others can visit. The 4 premium plots in town let paying players put their house in the busiest place. |

**Principle:** enclose the play space, so the boundary is also the backdrop in every view and hides far geometry · one loop connects every stop, with clear gateways · the arrival view is designed · one tall, unique landmark also does a job and shows above everything else · a building's shape says what it does · the way between home and the shared space is heavily signed · the same layout is re-dressed for each season · the busiest place has a few spots where players can show off · paths and open ground are wide enough for crowds.
**Avoid:** store art that never shows the world · spawning at home, which adds a walk and a tunnel before the first town visit · empty plots that look unfinished in quiet servers · heavy haze and grading that flatten values · dense pines and seasonal clutter that hide buildings from each other.

#### F3. Pet Simulator 99 — 6.5/10 (benchmark)

**Why it matters:** a quality benchmark outside the wave. Build a pet army across zone-based worlds (10 players per server; the game page says 3,000+ pets). The bar for rarity presentation and zone progression.
**Numbers:** 48,586 playing · peak 480,972 (RoTrends) · created 2022-02-05 · 10 per server · 94.7%.
**Marks:** readability 9 · first action 9 · landmark 7 · social 6 · thumbnail (map) 1 · cohesion 8 (average 6.7).
**Images:** partial. 16 in `refs/pet-simulator-99/` (icon, 4 gallery, 8 wiki map images, 3 video thumbnails). No image of the whole world plan.

| Checklist | What the images show |
|---|---|
| Plots | No plots or bases, no stealing. The world is a chain of shared, gated areas: 99 in the first world (wiki page last edited 2024-10-01) and 274 across 4 worlds and 8 sub-worlds (wiki list last edited 2025-12-19; Bloxodes listed 279 on 2026-11-17, so the wiki figure may be stale). A separate trading plaza server lets up to 50 players trade around a ring of player booths (wiki, Trading Plaza page; wiki_map_08). |
| Arrangement | One template, repeated. Each area is a rectangular field of breakable coins and crates inside a dashed white border, ringed by a light-blue hex-cobble path, with exits leading to the next area (wiki_map_02 to 07). Only the dressing around it changes: pastel trees, a castle wall and drawbridge, autumn colours, sand and palms. Gates with a buy prompt separate the areas (yt_01). Area 5 exits sideways, so the chain seems to turn (guess). |
| Hub | Area 1 is the hub: an axial plaza with the coin field in the middle. Colourful 4-storey townhouses run down one side; grassy terraces with gift boxes and waterfalls down the other. At one end, a stepped amphitheatre of egg statues (locked ones dark) sits under a huge SHOP arch, with a gold pet statue on a glowing base in front (wiki_map_01, 02). Other services per the wiki: mailbox, rewards, VIP zone, index machine, leaderboards. |
| Spawn view | **Inferred.** The exact spawn point is not confirmed. The best ground view (wiki_map_01, a wiki screenshot with no HUD and no avatar) stands at one end of the coin field: coins in front, townhouses on the left, terraces on the right, the SHOP arch, egg wall and gold statue at the far end, balloons in the sky. |
| Spawn to first action | About 1-5 s (estimate, mark 9; a 10 needs the action at a spawn spot that is seen): the coin field is the centre of the spawn plaza, so pets start breaking coins almost at once. The next steps (the next gate, hatching eggs) are at the plaza edge, about 5-10 s on foot (guess). |
| Landmarks | The SHOP arch above the egg amphitheatre: a wall showing the whole egg collection, with locked eggs as dark silhouettes. Around it, the gold statue, balloons and waterfalls. Later areas have no unique landmarks; they rely on feature machines with two-line floating labels and on biome dressing (wiki_map_05 to 07). |
| Sightlines | The spawn plaza is axial: the field leads the eye straight to the SHOP arch and egg wall at the end of the axis, framed by buildings and terraces. In each area the path makes a loop and the exit runs straight out of it. High walls of blocky trees and pale cliffs hide the neighbouring areas. |
| Thumbnail angle | Flat 2D illustrations of single pets or crowds of pets on plain bright backgrounds, in all five images. No world at all (mark 1). |
| Scale and walking | Each field roughly 60-90 by 70-100 studs; each area about 110-140 studs long including the path (guesses). Crossing a field about 5-6 s; area to area about 8-12 s. Teleporting between areas unlocks with the first rebirth (wiki, Rebirth page; five guides agree). v001 said the second rebirth: wrong. |
| Props | Very high inside the field (the breakables are the gameplay); paths kept completely clear; a dense wall of trees, buildings or cliffs around each area; machines on the path ring, never in the field. |
| Terrain or meshes | Parts and meshes only: field parts with a dotted grass texture, a hex-cobble path texture, blocky trees, faceted cliffs, boxy buildings. No Terrain. |
| Light, sky, grade | Always bright pastel midday: very high ambient light, almost no shadows, a candy palette, bloom on glowing objects, a pale blue sky. Each biome changes the ground and foliage colour, so a signature colour per area does the identifying. |
| Mobile performance | Cheap by design: cube-shaped pets and tree tops, flat colours, two tiling textures, one reused template, and tree walls that block the view between areas. The trading plaza is a separate server (wiki). Streaming is a guess. |
| Social layout | No stealing and no bases. Up to 10 players' pet swarms compete for the same coins, so you always see other players' pets and their rarity up close. Lasting display lives in the trading plaza: booths around an open floor, an auction board and leaderboards mounted high on the back wall. Plaza access needs the first rebirth (wiki). |

**Principle:** the first action is inside the spawn space · one area template is re-dressed per biome, so new zones are cheap · the spawn space has one axis with the big goal at its end · the whole collection is shown in the world, including what is still locked, so players see what is left to find · service points stand beside the path, never in the play field, and each says its name and its action · every exit states its price · the big boards are mounted high, above the crowd.
**Avoid:** 99 near-identical rectangles with little sense of place · a corridor walled by trees that hides everyone else's progress · generic pale cliffs · store art that never shows the world · floating labels that may crowd a phone screen (guess).

---

## 9. Games not studied deeply

One line each for games 1 to 10 (first pass). Games 11 and 12 were added in v002 and got a light look at their images. Numbers are from the tables in section 3.

1. **Fish For Sea Animals** (23,067 playing, created 2026-10-31): the biggest November "For Animals" fishing clone. Cast farther for rarer sea animals and keep them in your base; distance equals rarity, as depth does for us.
2. **Shoot Arrows For Animals!** (19,713, created 2026-11-05, 98.7%): Max's chosen style reference, the Throw Food loop with bows and bench presses. Its look is broken down in the project note "Dig for Animals - Style Study (bright stud simulator look)"; its map layout was not studied here.
3. **Wake Up An Animal** (10,494, created 2026-11-11, on Roblox's Up-and-Coming chart): play instruments to wake animals across 8 zones; waking is the nearest verb to our coaxing.
4. **Kick a Lucky Block** (8,208, peak 1.69 M): kick a lucky block to roll a creature, survive the tsunami it triggers, place it on your plot, train your legs to kick farther.
5. **+1 Melt Ice for Dinos!** (7,712, 99.1%): melt ice to free trapped dinos and carry them home; deeper zones hide rarer dinos. Small but mechanically close.
6. **Catch A Pet And Ride it!** (4,547, 97.4%): lasso pets, escape a guardian, ride them; animal theme, no digging.
7. **Harpoon a Fish** (4,114, 97.1%): get heavier to sink deeper for rarer sea monsters and harpoon other players' fish; the closest fishing parallel to digging down.
8. **Steal A Pet And Ride It!** (3,783, peak 126,260): steal cages from sleeping bosses and run home; sleeping guardians are close to our animals in dens.
9. **Drill Blocks For Animals** (3,190, peak 3,645; 2,884 playing at 01:00 UTC on 2026-11-27): a title close to ours. Drill through blocks to unlock eggs and raise drill power for new zones; tiny, never charted, near its peak now. v001 called it "the title closest to ours": wrong. Two dead games carry our exact title (section 6).
10. **Jump for Animals!** (70, peak 375,037): the earliest big "X for Animals" title found (created 2026-08-12), nearly empty now. It shows how fast the wave fades. Section 3 lists five more such places that are older than Throw Food For Animals.
11. **Fake an Egg** (4,908 playing, peak 163,873, created 2026-10-04, 88.1%, 10 per server): disguise yourself as an egg on a shared plaza, get bought, then steal the buyer's pets; real eggs hatch into pets that earn in your pen. GGRecon ranked it number 8 among the fastest-growing new games (article of 2026-11-02). It teaches social layout, not progression: it has no travel axis and no zones. Light look, 8 images in `refs/fake-an-egg/`:
    - **Layout:** one large orange checker plaza is the whole map. White picket-fence pens line its edge. Above each pen float the owner's headshot, the pen's name and a label naming the egg that owner wants (yt_01_f1, yt_01_sb0).
    - **Services** stand at the plaza edge: a sell stall, a fuse machine, top-steals boards and timer boards for rare eggs (yt_01_f3, yt_01_sb0). Progress is the pets in the pen, not distance.
    - **Principle:** the shared floor is the game. Every player crosses and watches the same space, and every home shows in public what its owner wants.
    - **Look:** one strong floor colour (orange) against green pens and a cyan sky; an event turns the sky dark red. Few props.
    - **Store art:** the joke only (a face peeking out of an egg, and two plain photos of a hen's egg). No map. Spawn view: missing. No overhead view.
12. **Bike For Egg!** (3,262 playing, peak 148,486, created 2026-09-15, 94.2%, 7 per server): Steal An Egg on a bike. Ride out through guarded biomes, steal eggs from sleeping guardians and from other players, hatch pets that earn in your pen, train speed on a treadmill. It reuses the pen row, safe line and zone corridor already studied in Steal An Egg and Break and Steal an Egg. Light look, 10 images in `refs/bike-for-egg/`:
    - **Layout:** pens with rail fences on lime studs sit behind a safe-zone line. Stalls stand at the line (a bike shop, a trails stall). Past it, one corridor of biome zones runs between orange checker terraces; each zone has twig nests and a giant sleeping guardian (yt_01_sb0, yt_01_f1).
    - **Spawn and first action:** you start already on a bike, with red chevrons on the floor and a task line telling you to steal an egg (small storyboard frames only). First egg in roughly 10-20 s (estimate).
    - **Sightline:** from the first nest you look down the corridor at the next zones in a row: desert pyramids, rocks and a waterfall, snow, a dark red zone (yt_01_f1).
    - **Pen:** lantern posts, a pen-upgrade board at the fence and a treadmill ramp beside it (yt_01_f2).
    - **Store art:** one guardian per biome, with the avatar on a bike holding an egg. Only thumb_02 shows map pieces (checker walls with green caps). No overhead view.

---

## 10. Checked and dropped

### A. Dropped in the first pass

Stats from 2026-11-26 (Roblox APIs; peaks from RoTrends).

1. **Throw Food For Clowns** (universe 10775218094): a direct reskin of Throw Food For Animals. 8,739 playing, 3.48 M visits, 92.0%, created 2026-11-07, peak 18,403.
2. **Throw a Friend for Monsters** (10774497765): the Throw Food loop with a friend as the projectile; its social twist is worth this line. 8,368 playing, 3.94 M visits, 96.7%, created 2026-11-03, peak 17,124. Possibly the game in Max's screenshots (see A3).
3. **Summon a Pet Army** (10772133952): a punch-and-summon pet army game; Pet Simulator 99 covers that ground. 7,977 playing, 5.70 M visits, 88.1%, created 2026-10-20, peak 17,460.
4. **Fish for Secret Animals!** (10774303559, formerly Catch Rare Fish): a fishing clone covered by Fish For Sea Animals. 13,373 playing, 8.99 M visits, 93.9%, created 2026-11-02, peak 42,444.
5. **Cast For Fish!** (10775759810): a cast-for-distance fishing clone with a pond base. 11,052 playing, 4.11 M visits, 93.6%, created 2026-11-10, peak 22,866.
6. **Net a Fish!** (10771053183): fishing outside the "For Animals" pattern (pool base, crews, rebirth; owned by a user account). 10,640 playing, 26.2 M visits, 92.4%, created 2026-10-15, peak 49,349.
7. **Dig Deep [UNLIMITED]** (10771159260): off-genre, a round-based party word game where rarer answers dig deeper; weak rating. It was number 7 on Roblox's Top Trending on 2026-11-26 and number 8 on 2026-11-27, so a glance at its tunnel visuals is fine. 5,220 playing, 7.93 M visits, 60.3%, created 2026-10-16, peak 15,224.
8. **Dig to Escape** (9145063979): off-genre, a prison-escape tunnel game (14 per server) with no creatures or plots. 2,726 playing, 626 M visits, 97.8%, created 2025-11-10, peak 84,600.
9. **Dig for Pets** (Santito Games, 9715537241): dead (0 playing, 87,113 visits, 47.5%, created 2026-02-12, peak 1,813). Its description promises seven layers down to a lava core with hatchable pets. v001 called it "the nearest concept to ours on paper"; the Originality watch (section 6) now ranks it third. Nothing to study.
10. **Dig for Pets** (SneezyBadger Games, 6650338127): dead (0 playing, 1.45 M visits, 77.6%, created 2024-10-08, peak 428). Dig dirt for fossils and revive them as pets.
11. **[UPD!] Dig for Pets** (He did WHAT?, 10638182638): dead (0 playing, 61,514 visits, 73.1%, created 2026-08-05, peak 129). A detector finds dig sites; dig up eggs; build a zoo.

### B. Added in v002 and dropped

Stats from 2026-11-27, 01:00 to 01:08 UTC (Roblox APIs; peaks from RoTrends). Section 12 says why the first pass never recorded them.

12. **Fisch** (5750914919): the older fishing hit (created 2024-03-13). Open-world fishing on shared 20-player servers: cast, play a reel minigame, explore for rarer fish. It has no plots and no dig or distance axis (from its store text and general knowledge of the game; not checked in images), and Fish It! already covers the shared fishing world. 56,064 playing, 5.18 B visits, 90.9%, peak 1,257,353. Number 18 on Top Playing Now.
13. **Catch a Monster** (9141743926): a "Catch…" title, a pattern the brief names. Fight wild monsters, capture and collect them, hatch eggs for companions; 12 per server. Its store text mentions no plot, base or distance axis (not checked in images), and Pet Simulator 99 already covers the collector benchmark. 2,103 playing, 474 M visits, 97.8%, created 2025-11-10, peak 73,748.
14. **Break a Brainrot Egg!** (9491545867): smash eggs, a creature pops out, carry it home to earn, level it up, rebirth. The same break-and-carry-home loop as Break and Steal an Egg (studied), with a weaker rating. 3,707 playing, 170 M visits, 81.9%, created 2026-01-02, peak 46,848, 5 per server.
15. **Backflip for Animals!** (10764839604): backflip to reach new biomes, steal eggs from guardians, hatch pets that earn at your base, train speed on a treadmill. A Steal An Egg variant with a movement gimmick. Kept for the timeline: created 2026-09-02, before Throw Food For Animals. 905 playing, 21.7 M visits, 97.7%, peak 35,774, 6 per server.
16. **Skate for Animals!** (10765629147): roller-blade up through stages over lava and bring animals back to your base, which also earns offline. An obby-style climb with a base; Climb For Animals Eggs already covers vertical progression, and the rating is low for the wave. Created 2026-09-08. 778 playing, 22.7 M visits, 83.8%, peak 20,500, 5 per server.
17. **Climb and Steal an Egg** (10766777819): climb to higher zones, steal eggs from nests, hatch animals that earn. The same loop as Climb For Animals Eggs (studied). Worth one glance later, only to compare how much of the climb it shows from the base. 2,780 playing, 15.1 M visits, 94.9%, created 2026-09-17, peak 20,487, 6 per server.
18. **Fall for Animals** (10763812743; an extra find): train fall speed, fall deeper into a shaft, steal eggs from sleeping animals, escape to keep them. Dead (0 playing, 363 K visits, 87.7%, created 2026-08-28, last updated 2026-09-30, peak 1,197). It is the only description found that pairs a vertical shaft with sleeping animals at depth, so it is in the Originality watch.

### C. Our title, or close to it

All dead or tiny, so there is nothing to study. They matter for originality (section 6). Stats from 2026-11-27. No public map images were found for any of them; the saved images are store art.

19. **Dig For Animals** (TimaSisera, 10557813547): **our exact title.** Dig down a pit with a pickaxe, find eggs inside ores, hatch animals, place them in your base to earn; named layers down to a molten one, then space and heaven. 0 playing, 38.1 K visits, 66.7% (24 votes), created 2026-07-24, last updated 2026-10-13, peak 47, 7 per server. Store art (4 images in `refs/dig-for-animals-timasisera/`): a side-on cross-section with the avatar in one pocket and a golden T-Rex with a price in the other; creatures hatching on a dirt mound.
20. **Dig for Animals** (Karpath Games, 10771935780): **our exact title** (lower-case "for"). A re-titled pets digger: dig through layers, upgrade the pickaxe, hatch pets that boost digging, travel between worlds. Its text copies Dig to Earth's CORE! with pets swapped in, and one gallery image still shows the old title. 0 playing, 50.2 K visits, 66.7% (18 votes), created 2026-10-19, last updated 2026-10-30, peak 112, 8 per server. Store art (6 images in `refs/dig-for-animals-karpath/`): an empty plot against a pit full of voxel dragons; a cheap pickaxe against a costly drill; first-person dig shots.
21. **Dig Down For Animals** (YSALP GAMES, 10774777178): near title, 22 days old, updated the day before this check. Dig down as far as you can, collect animals from different areas, earn from them, buy better tools, train Dig Power. 2 playing, 23.5 K visits, 75.0% (52 votes), created 2026-11-05, last updated 2026-11-26, peak 124, 5 per server. Store art (7 images in `refs/dig-down-for-animals/`): a shaft from the grass into a purple crystal cave with a giant axolotl; a kraken silhouette rising from a pool in a dug hole; one giant animal per biome rising from the ground.
22. **Dig For Animals Eggs** (Digging Some CCU, 10767117463): near title. Dig to find eggs, hatch them, pets earn (also offline), a treadmill for speed. A mix of Dig For Eggs and Steal An Egg. 0 playing, 78.0 K visits, 88.9% (27 votes), created 2026-09-19, last updated 2026-11-21, peak 77, 7 per server. Store art (2 images in `refs/dig-for-animals-eggs/`): the avatar digging toward a mystery egg in a dirt pocket.
23. **Dig & Hatch Animals!** (Stick by stick, 10766565939; an extra find): dig for animal eggs, carry them to your base, collect money from hatched animals, buy shovels. 0 playing, 124 K visits, 83.7% (399 votes), created 2026-09-15, last updated 2026-09-26, peak 298, 6 per server.
24. **Dig and Hatch Animals** (Buy me LV, 10766594827; an extra find): near-identical text to the game above, and created the same day. 0 playing, 21.7 K visits, 81.7% (82 votes), last updated 2026-10-23, peak 32, 6 per server.
25. **Dig Fossils & Revive Animals** (Feiyu Studio, 10769710740; an extra find): alive but tiny. Dig up fossils, clean them, revive them as pets that earn, show them in your own zoo. A different fantasy from ours. 11 playing, 279 K visits, 87.4% (428 votes), created 2026-10-07, last updated 2026-11-26, peak 341, 6 per server.
26. **Mine For Animals!** (Solid_Games, 10769217063; an extra find): mine rocks to find eggs, hatch pets, place them on your plot, outrun a giant wall. 0 playing, 13.5 K visits, 89.5% (19 votes), created 2026-10-03, last updated 2026-11-10, peak 20, 5 per server.

Also seen in the title search, with no row: +1 Drill Blocks for animals (universe 10734982355, 0 playing, peak 1,353) and Throw A Drill For Animals (10774300847, 0 playing, peak 16).

How far this search goes: 41 Roblox search queries (up to 120 results each) and 3 web searches. No game with our title is live at any size; the largest close title has 11 players. Roblox search hides some games, so this means none surfaced, not none exists. A web search for the exact title found nothing.

---

## 11. Limits of this research

- **Images only, no play.** I cannot run the Roblox client. Everything comes from still images: store art, video frames, wiki images and Max's screenshots. Feel, sound, timing and real walking times are not covered.
- **Timings and distances are estimates.** They are measured against a 5-stud avatar in images and marked "estimate" or "guess". Of the 19 scored maps, the spawn view is **seen for 5** (Throw a Seed, Plants & Brainrots in a 2025 frame, Dig for Dinos!, Drill to Earth's Core, Drill for Eggs in small frames), **inferred for 11** and **missing for 3** (Throw Food For Animals, Max's reference game, Adopt Me!). v001 said 7, 7 and 4; that count could not be reproduced. Each Spawn view row in section 8 carries its tag and its evidence.
- **Five first-action marks time a training step,** not the core action (section 4). Only Max's stopwatch times can fix that.
- **Coverage is uneven.** 4 maps have good images, 15 partial. Most have no full overhead view, so plot arrangements are often guesses. Drill for Eggs rests mostly on small storyboard frames, and its staircase of pits is inferred.
- **Some evidence is not independent.** Throw Food For Animals, Throw a Seed and Max's reference game are one kit family. Their agreement counts once.
- **Video frames can mislead.** Some may come from private or modded servers (one Steal a Brainrot frame shows building tools). Some are old: the two key Plants & Brainrots frames are 13 months old and from before the rename, and the Drill to Earth's Core frames may show an older lobby. Escape Tsunami's frames all come from advanced accounts. v001 said two Throw Food videos were left out because they show a resold clone of the map: that claim is unverified.
- **Wiki images were partly blocked.** The Fandom image host refused scripted requests (HTTP 403) for Steal An Egg, Grow a Garden, Drill to Earth's Core, Escape Tsunami For Brainrots! and Plants & Brainrots. I did not retry with a disguised client. The Adopt Me! and Pet Simulator 99 wiki images did download. Break and Steal an Egg has a wiki of about 620 articles that this study has not used.
- **Text sources were read, not saved.** The pages in section 12 were read on 2026-11-27 and kept only as notes. Several wiki pages are a year old (the dates are in the table). Guides and third-party wikis were not checked in game. 6 claims could not be verified; they are marked where they stand.
- **The game list has known holes.** The first pass ranked games by players at that minute, so faded hits fell out (section 12). v002 adds the ones the critic and the logs name. Others may still be missing: the pattern "… for Egg(s)" was never searched on its own, no title pattern was searched on a tracker, and section 12 lists live games that were returned by searches but never looked at.
- **The originality check is a sample.** It covers the store text of 411 games and the saved store art. Names used only inside games were not checked, and Roblox search hides some games.
- **Stats are two snapshots.** Thursday 2026-11-26 at 23:18 UTC (US Thanksgiving evening) and Friday 2026-11-27 at about 01:00 UTC, so "playing now" may differ from a normal day. Trackers disagree (RoTrends, RoWatcher and Uplift's own number for Adopt Me!).
- **Mobile performance is inferred** from what the scenes contain. Nothing was measured on a device.
- **Scores follow one rule** (the average of the marks, rounded to the nearest half point), and the marks are my judgement from images. Expect changes of up to 1 point once screenshots arrive.
- **Names change often.** Titles are as of the check.
- **Dates.** All dates here are UTC, and since v002 so is every `date_fetched` in `sources.csv`. In v001, 100 rows (Plants & Brainrots and four dig games) carried the local date 2026-11-27 for files written between 23:31 and 23:57 UTC on 2026-11-26; they now read 2026-11-26. The small per-game logs inside ten first-pass `refs/` folders (`sources.csv` or `_sources_maps.csv`) still use the local date 2026-11-27 for those downloads; they were not edited.
- **A newer brief.** Section 7 was written for the cliff-and-shafts map idea. `art/WORLD_BRIEF.md` (saved 2026-11-27) replaces that idea. Section 7 has not been re-targeted (see its opening note).
- **The first pass's raw search results sit in a temporary folder** that can be cleared at any time (paths in section 12). The counts in section 12 come from them.
- **Study material only.** All images stay in `refs/`. They are never shipped and never go in a public repo. A few of the new video frames include a video maker's face.

---

## 12. Method, sources and notes used

### 12.1 Stats

- **First pass.** Roblox public APIs, read in one batch at 2026-11-26 23:18 UTC: universes v1 (place ID to universe ID, each one matched), games v1 (title, creator, created date, players now, visits, favourites, server size) and games v1 votes. Peak CCU: the all-time peak field on each game's RoTrends page, read at the same time.
- **Second pass.** The same APIs on 2026-11-27: 11 named games at 01:00:59 UTC, 2 at 01:03:17, the extra finds at 01:07. Peaks from each game's RoTrends page between 01:02 and 01:39 UTC. All 13 peaks the critic quoted match exactly.
- Two universe IDs were not known when the second pass began and were found with Roblox's own game search: Skate for Animals! and Climb and Steal an Egg. That search endpoint (`apis.roblox.com/search-api/omni-search`) is public and read-only. It is not on the brief's list of endpoints. It was called with a random session ID and no personal data.
- Other trackers are named where used.

### 12.2 How the game list was built

Reconstructed on 2026-11-27 from the first run's journal, its two discovery transcripts and the raw files they left behind. Nothing was re-run.

Two automated helpers worked side by side on 2026-11-26 from 22:57 to 23:13 UTC. Below, the "charts helper" read charts and trackers, and the "seed helper" checked the brief's seed list and title patterns.

1. **Roblox's own charts.** The data behind `roblox.com/charts` was read at 22:57:55 UTC (computer and phone) and again at 23:02 UTC. It returned five lists: Top Trending (96 games), Up-and-Coming (97), Top Playing Now (98), Fun with Friends (88) and Top Revisited (87). That is 325 different games.
   - Wave games on the lists: Steal An Egg (Top Playing Now 1), Adopt Me! (4), Throw Food For Animals (7), Fish It! (13), Fisch (18), Pet Simulator 99 (20), Break and Steal an Egg (24-25), Steal a Brainrot (26), Throw a Seed (41; Top Trending 9), Fish For Sea Animals (51; Up-and-Coming 12), Shoot Arrows For Animals! (60; Top Trending 24), Grow a Garden (98 in the second pull, absent in the first), Dig Deep [UNLIMITED] (Top Trending 7), Wake Up An Animal (Up-and-Coming 11).
2. **Title searches on Roblox.** Roblox's public game search was queried 111 times between 22:58:33 and 23:09:03 UTC (71 by the charts helper, 40 by the seed helper). All 11 title patterns of brief 3.1 were searched, with variants.
   - One batch of 42 queries kept the first 120 results per query: 2,071 different games.
   - 39 queries kept the first 40 results each.
   - 28 exact-title checks kept the first 10 to 12.
   - These are results kept, not total matches. Roblox pads each result list with popular unrelated games.
3. **Trackers.**
   - **RoTrends** was the only tracker that gave data. Read between 23:01 and 23:13 UTC: its top 50 by players, three sub-genre top-50 lists (Animal Sim, Pet Care, Tycoon) and the pages of 57 games for their all-time peak. Its home page held a stale snapshot from 2026-10-31 and was not used. Its keyword search did not work without a browser (it ignored the keyword and returned the unfiltered top 50), so **no title pattern was searched on any tracker.**
   - **RoMonitor** was not used. Its home page was fetched once (23:01 UTC) and is an empty shell without JavaScript.
   - **RoStats** was not used. No such site was found: a guessed address did not resolve, and two web searches found nothing by that name.
   - **RoWatcher** was read for 7 game pages as a cross-check.
4. **Web search.** 28 queries between 22:57 and 23:11 UTC, almost all for seed titles or the phrase "For Animals", plus two GGRecon chart articles (2026-11-02 and 2026-11-19).
5. **Selection: where the misses happened.**
   - Each helper was told to prefer games that are live and popular now, and to return 20 to 30.
   - Both ranked what they found by players online at that minute. The seed helper's screen showed only games with 1,000 or more players.
   - Peak CCU was read only for games already shortlisted: 57 of about 2,570 different games returned.
   - The workflow merged the two lists into 37 candidates and passed only those to the stats step. That step kept 27 and dropped 11 with reasons (section 10, part A). The log does not explain why 27 plus 11 is one more than 37.
   - The helpers' side notes held the runner-ups and their peaks. They were not passed on.

**What that lost**
- Found, peak read, then left in the notes: Fisch (1,257,353), Fake an Egg (163,873), Bike For Egg! (148,486), Catch a Monster (73,748), Backflip for Animals! (35,774), Drill for Eggs (29,175), Skate for Animals! (20,500).
- Returned by searches, stats never read: Break a Brainrot Egg!, Climb and Steal an Egg.
- Returned by the "Dig for Animals" searches at 23:00 UTC with 0 to 4 players each, and never written down: Dig For Animals, Dig for Animals, Dig Down For Animals, Dig For Animals Eggs.

v002 adds all of them (sections 3, 8, 9 and 10).

**Second pass, for titles like ours (2026-11-27, 01:00 to 01:40 UTC).** 41 Roblox search queries (up to 120 results each) and 3 web searches. Every game returned, plus this study's dig games, had its name and description read through the games API at 01:07 UTC: 411 games. They were checked for our seven layer names, our stat name and our key words.

### 12.3 One line per title pattern

Roblox search results are given as "kept, of which with 1,000 or more players". Times are UTC on 2026-11-26. "Notes only" means a helper noted the game but it was not passed on. "Never written down" means it came back in results and nobody recorded it.

| Pattern | Searched | Kept | Dropped, or lost |
|---|---|---|---|
| Throw a… | Seed helper: "Throw a" (40, 21) and "Throw an" (40, 18) at 22:59:43; "Throw a Seed" (40, 17) at 23:08:57. Charts helper: "throw a" (120, 41) in the 22:58:50 to 23:00:17 batch; "Throw a Pet" (top 10) at 23:05:02. Web: one search for the seed title. 40 different titles came back; 5 had 1,000+ players. | Throw a Seed (deep). Kick a Lucky Block came back here too (line). | Dropped with a reason: Throw a Friend for Monsters. Notes only: a small same-name clone of Throw a Seed. Never written down: Throw a Coin (1.7K players), Throw A Frisbee (1.4K), Throw A Spear For Fish (1.2K), Throw A Friend For Animals! (about 950), about 33 smaller. |
| Throw … For Animals | Seed helper: "Throw For Animals" (40, 14) and "for Animals" (40, 19) at 22:59:43. Charts helper: "throw food for animals" (120, 31) and "for animals" (120, 44). Web: five searches, 22:57:41 to 23:06:21. RoTrends keyword "for animals" at 23:02:41: ignored by the site. 27 different titles; 3 had 1,000+. | Throw Food For Animals (deep). | Dropped with a reason: Throw Food For Clowns. Notes only: Throw Food For Spooky Animals (2.3K), Throw Lucky Block For Animals (1.9K), Throw Food for Chiikawas (4.5K), Throw Food For Baddies (4.2K, peak 5,241), Throw Brains For Zombies (4.2K, peak 5,941). Never written down: 24 small titles, such as Throw Traps for Animals (984). |
| Shoot … For Animals | Seed helper: "Shoot Arrows For Animals" (test at 22:59:28; again at 23:08:57: 40, 20) and "Shoot For Animals" (40, 15). Charts helper: "shoot arrows for animals" (120, 39) and "shoot for animals" (120, 32). Web: four searches; none found the game. It was found only through Roblox's own search and charts. 5 different titles; 1 had 1,000+. | Shoot Arrows For Animals! (line). | Notes only: Snipe For Animals (2.8K players, created 2026-11-14) and a 1-player clone. Never written down: Shoot to Steal an Egg (2.7K) and three tiny titles. Shoot For Eggs appeared only in a web answer and was not followed up. |
| Steal a/an… | Seed helper: "Steal a" (40, 14) and "Steal an" (40, 20) at 23:00:06. Charts helper: "steal a" (120, 28), "steal an egg" (120, 40), "steal a brainrot" (120, 17), "steal a pet" (120, 27), "break and steal" (120, 30); one exact title at 23:00:45. Web: five searches. 199 different titles; 22 had 1,000+. | Steal An Egg, Break and Steal an Egg, Steal a Brainrot (deep). Steal A Pet And Ride It! (line). | Notes only: Steal an Anime Pack (16K players, peak 54,841; left out as anime packs, not creatures), Dig and Steal an Egg (peak 5,474). Never written down: Steal a Superpower! (4.7K), Steal A Dumpling (4.4K), Steal a Wild Horse (3.6K), Steal A Scooter (3.4K), Steal A Sanrio Egg (3.2K), Shoot to Steal an Egg (2.7K), Climb and Steal an Egg (2.6K; now in section 10), about 186 smaller. |
| Dig for… | Charts helper: "dig for" (120, 18), "dig deeper" (120, 7), "dig for pets" (120, 29), "dig for dinos" (120, 12), "dig for brainrots" (120, 13), "dig for animals" (120, 37); 8 exact titles (top 12 each) at 23:00:45; 3 more (top 10) at 23:05:02. Seed helper at 22:59:55: "Dig for" (40, 8), "Dig" (40, 8), "Drill" (40, 8), "Mine for" (40, 6), "Dig for Animals" (40, 14); 3 seed titles at 23:08:57. Web: three seed-title searches. 33 different "Dig … for" titles; only Dig For Eggs had 1,000+. | Dig For Eggs, Dig DEEPER for Brainrots!, Dig for Dinos! (deep). Drill Blocks For Animals (line). | Dropped with a reason: three games called Dig for Pets. Notes only: Drill for Eggs (about 140 players, peak 29,175; now deep study D6), Dig and Steal an Egg, Drill Blocks for Brainrots (peak 43,929), +1 Dig For Brainrot. Never written down: the four games with our title or near it (now in section 10), and Dig A Pet!, Dig Down for Brainrots, Dig and Hatch a Brainrot, a second Dig For Dinos, Dig A Dino, Dig Up Dinosaurs. |
| Dig to… | Seed helper: "Dig to" (40, 5) at 22:59:55; "Dig to Earth's CORE" (40, 3) at 23:08:57. Charts helper: "dig to" (120, 8); two exact titles. Web: one search. 27 different titles; only Dig to Escape had 1,000+. | Dig to Earth's CORE! (deep). Drill to Earth's Core was found through these searches (deep). | Dropped with a reason: Dig to Escape, Dig Deep [UNLIMITED]. Never written down: Dig to the Sea (about 200), Dig To Rescue 67 (99), Dig to Treasure (53), Dig to Bedrock! (24), about 21 smaller. |
| Grow a… | Seed helper: "Grow a" (40, 4) at 23:00:06. Charts helper: "grow a" (120, 9), "grow a garden" (120, 16); one exact title. Web: none. 65 different titles; 2 had 1,000+. | Grow a Garden (deep). Plants & Brainrots was tagged here too (deep). | Notes only: Grow And Build Giants (about 1.8K). Never written down: Grow a Chicken Fighter (1.2K), Grow a Garden 2 (590), Grow A K-IDOL (550), about 61 smaller. |
| Catch… | Seed helper: "Catch" (40, 14), "Catch a" (40, 12) at 23:00:06; "Catch and Tame" (40, 7) at 23:00:30. Charts helper: "catch a" (120, 27), "catch animals" (120, 40), "catch pets" (120, 29), "lasso animals" (120, 33), "tame animals" (120, 46); two exact titles. Web: none. 93 different titles; 3 had 1,000+. | Catch A Pet And Ride it! (line). | Notes only: Catch a Monster (2.0K players, peak 73,748). It was in the first stats batch, was swapped out, and stayed in the notes; now in section 10. Never written down: Catch a Human (3.6K), Catch And Tame! (about 400), Fly and Catch Animals (about 500), about 88 smaller. |
| Hatch… | Seed helper: "Hatch" (40, 6) at 23:00:06; "Hatch an Animal" (40, 9) at 23:00:30. Charts helper: "hatch a" (120, 22), "hatch eggs" (120, 34). Web: none. 81 different titles; 2 had 1,000+. | Nothing. Both helpers concluded that hatching lives inside the egg games. | Notes only: Hatch and Raise an Animal (about 1.5K players, peak 1,883). Never written down: ARCHANGEL HATCHERY! (1.9K), Hatch a Titan (949), HATCHING MUTANTS! (910), about 77 smaller. The "hatch eggs" search also returned Fake an Egg (rank 4), Climb and Steal an Egg (11), Break a Brainrot Egg! (16), Bike For Egg! (47) and Drill for Eggs (57). |
| Fish… | Seed helper: "Fish" (40, 13), "Fish a" (40, 15) at 23:00:16. Charts helper: "fish for" (120, 24), "fish it" (120, 19), "net a fish" (120, 18), "cast for fish" (120, 17); one exact title. Web: one search. 186 different titles; 15 had 1,000+. | Fish It! (deep). Fish For Sea Animals, Harpoon a Fish (lines). | Dropped with a reason: Fish for Secret Animals!, Cast For Fish!, Net a Fish!. Notes only, then lost at the merge: Fisch (58K players, peak 1,257,353; now in section 10). Never written down: Deep Fishing (6.1K), Heavyweight Fishing (4.2K), Giant Fish Chef (2.6K), Ice Fishing Simulator (2.2K), Fish A Pirate (1.7K), Pull a Lucky Fish (1.7K), about 174 smaller. |
| …Brainrot(s) | Seed helper: "Brainrot" (40, 7), "Brainrots" (40, 6), "for Brainrots" (40, 2) at 23:00:16; "Plants vs Brainrots" (40, 7) at 23:00:30; one seed title. Charts helper: "brainrot" (120, 8), "brainrots" (120, 6), "dig for brainrots" (120, 13), "steal a brainrot" (120, 17); two exact titles. Web: one seed-title search, and three checks of the Plants vs Brainrots rename that night (none confirmed it; the TechWiser page did on 2026-11-27). 231 different titles; 5 had 1,000+. | Steal a Brainrot, Escape Tsunami For Brainrots!, Plants & Brainrots, Dig DEEPER for Brainrots! (deep). Kick a Lucky Block (line). | Notes only: Drill Blocks for Brainrots (peak 43,929), +1 Dig For Brainrot (peak 203). Never written down: Break a Brainrot Egg! (3.8K-4.0K players, rank 5 for "brainrot" in both helpers' searches; now in section 10), Escape Waves For Lucky Blocks (2.5K), Brainrot Evolution (1.2K), about 223 smaller. |
| … for Egg(s) (not a pattern in the brief) | **Never searched as a pattern, on any source.** The nearest queries were the bare word "egg" (seed helper: 40, 21; charts helper: 120, 36), "steal an egg", "hatch eggs" and one exact title, "Dig for Eggs". Even so, 69 different "… for Egg(s)" titles came back as by-catch; 6 had 1,000+. | Dig For Eggs, Climb For Animals Eggs (deep), both found under other patterns. | Notes only, then lost at the merge: Fake an Egg (4.6K players, peak 163,873), Bike For Egg! (3.2K, peak 148,486), Drill for Eggs (about 140, peak 29,175). All three are now in this study. Never written down: Hike For Eggs (2.5K), Be An Animal For Eggs (1.6K), Train Pets for Eggs (1.3K), Run For Eggs (about 950), Dive for Eggs (777), Swing For Eggs (654), Swim For Eggs! (about 360), Jump For Eggs (346), Race for Eggs (307), Cross Rivers for Eggs (130), about 55 smaller. |

**Never searched**
- "… for Egg(s)": never searched as a pattern on Roblox search, on a tracker or on the web.
- On trackers: none of the 12 patterns. The one attempt was ignored by the site.
- On the web: "Grow a…", "Catch…" and "Hatch…" got no web search at all. "Throw a…", "Steal a/an…", "Dig for…", "Dig to…", "Fish…" and "…Brainrot(s)" were searched only through one to three seed titles, never as a pattern. Only "… For Animals" and "Shoot … For Animals" were searched as phrases.
- All 11 patterns in brief 3.1 were searched on Roblox's own search by both helpers. The misses came from the selection step, not from a missing search.

**Live games that came back and were never looked at** (1,000 or more players on 2026-11-26; no peak read): Deep Fishing, Steal a Superpower!, Steal A Dumpling, Heavyweight Fishing, Catch a Human, Steal a Wild Horse, Steal A Scooter, Steal A Sanrio Egg, Shoot to Steal an Egg, Giant Fish Chef, Hike For Eggs, Escape Waves For Lucky Blocks, Ice Fishing Simulator, ARCHANGEL HATCHERY!, Throw a Coin, Fish A Pirate, Pull a Lucky Fish, Be An Animal For Eggs, Throw A Frisbee, Train Pets for Eggs, Grow a Chicken Fighter, Throw A Spear For Fish, Brainrot Evolution. Most are probably off-genre or clones, but nobody checked.

**Where the records are**
- Journal (no timestamps; all times come from the transcripts): `C:/Users/Bruh/.claude/projects/D--roblox-obs-roblox/4fc11c65-551f-49b3-845b-1a37a3c0db23/subagents/workflows/wf_c7c6e9ff-178/journal.jsonl`
- Transcripts, in the same folder: `agent-ad612a240a860648e.jsonl` (charts helper), `agent-a901ecf52329cdb32.jsonl` (seed helper) and `agent-a4d0587f1bef5331c.jsonl` (the stats step; its task text shows that only the 37 merged candidates were passed on).
- Raw result files, in a temporary folder that can be cleared at any time: `C:/Users/Bruh/AppData/Local/Temp/claude/75e86c5ecf393e74/4fc11c65-551f-49b3-845b-1a37a3c0db23/scratchpad/` (`data/search_hits.json`, `data/exact1.txt`, `data/exact2.txt`, `data/charts_games.json`, `data/rt_games.json`, `omni1.json` to `omni6.json`, `final30.json`, `extras.json`). Copy them into `research/` if the evidence should be kept. I did not copy them.
- One time in the first run's own summary is wrong: the seed helper's result says it checked from 22:45 UTC. Its transcript starts at 22:57:15. Use 22:57 to 23:11.

### 12.4 Text sources

v001 named its text sources only as "the wiki", "a guide" or "a third-party site". This table names each page. All were read on 2026-11-27; the time is UTC. Pages were read, not saved.

- **Status** is one of three words. **Confirmed:** the page says what the study says. **Differs:** the page says something else, and the study is corrected in place. **Unverified:** no page was found, and the claim is marked in place.
- Rows 1 to 83 are the claims v001 made: 69 confirmed, 8 differ, 6 unverified. Rows 84 to 89 are pages first used in v002.
- "Wiki" in section 8 always means the Fandom page named here.

| # | Claim (where) | Page | Read | Status | What the page says |
|---|---|---|---|---|---|
| 1 | RoWatcher gives Steal An Egg a 14.3 M peak on 2026-09-19 (§3) | https://rowatcher.com/games/10563114921/steal-an-egg/dying | 01:12 | Confirmed | An all-time peak of 14.3M on 2026-09-19. |
| 2 | RoWatcher gives Jump for Animals! about 380 K in September 2026 (§3) | https://rowatcher.com/games/10690360998/jump-for-animals | 01:12 | Confirmed | All-time peak 380K, September 2026. |
| 3 | Uplift Games reported 1.92 M concurrent for an April 2021 update (§3, F2) | https://www.uplift.games/blog/uplift-games-launch-release | 01:09 | Confirmed | Post dated 2021-05-11: a record of 1.92 million concurrent players in April 2021, with the Ocean Egg update. A press release on mynewsdesk.com carries the same text. The site's own homepage data showed a peak of 1,884,171 today. |
| 4 | Plants & Brainrots is Plants vs Brainrots renamed (§3, C1) | https://techwiser.com/roblox-plants-vs-brainrots-codes/ | 01:10 | Confirmed | A codes guide by Karan Singh, updated 2026-10-02, notes the name change. The Fandom wiki also has a page under the new title with the same place ID. |
| 5 | Throw Food: the wiki lists 17 areas (A1) | https://throw-food-for-animals.fandom.com/wiki/Areas | 01:02 | Differs | 19. The table has 17 rows, and the page names two more areas from Update 3 without distances. Last edited 2026-11-22. Bloxodes' wiki (updated 2026-11-17) also says 19. An Of Zen and Computing guide (2026-11-24) says 20. |
| 6 | Throw Food: a video card says 15, "probably an older version" (A1) | https://i.ytimg.com/vi/1PRhAbHB8ek/maxres1.jpg (saved as yt_01) | 01:13 | Confirmed | The card says 15 zones. The frame is undated. "Older version" is not proven: the wiki's update history implies 14, 16, 17 and 19 areas, never 15. |
| 7 | Throw Food: the first area starts 5 studs past the line (A1) | https://throw-food-for-animals.fandom.com/wiki/Areas | 01:02 | Confirmed | Forest: distance 5 studs, level 1. "Past the line" is the study's reading. |
| 8 | Throw Food: a new area every 168 studs at first, wider later (A1) | same page | 01:02 | Confirmed | 5, 173, 341, 509, 677, 845, then 1K to 6.2K. A second guide (Of Zen and Computing, 2026-11-24) agrees. |
| 9 | Throw Food: out to about 6,200 studs (A1) | same page | 01:02 | Confirmed | Area 17: 6.2K studs. The two newer areas have no distance, so the lane now runs farther. |
| 10 | Throw Food: the wiki speaks of one lane (A1) | same page | 01:02 | Confirmed | Singular. It does not say whether players share it. |
| 11 | Throw Food: clones of the map are sold openly; two clone videos left out (A1, §11) | not found | 01:15 | Unverified | v001 named no page or video. A web search found no listing. |
| 12 | Throw a Seed: 15 zones per the game page (A2) | https://www.roblox.com/games/129081220403721 | 01:10 | Confirmed | The description says 15 zones, from the Meadow to Starlight Glade (read through the games API). |
| 13 | Steal a Brainrot: 8 bases; a guide agrees (B1) | https://allthings.how/steal-a-brainrot-roblox-efficient-stealing-events-and-rebirths | 01:11 | Confirmed | Guide dated 2025-09-05: eight bases per server. The API server size is 8. |
| 14 | Steal a Brainrot: 1-3 floors by rebirth (B1) | https://stealabrainrot.fandom.com/wiki/Base | 01:02 | Confirmed | 1 floor at rebirth 0-1, 2 floors at 2-9, 3 floors at 10-19. |
| 15 | Steal a Brainrot: the lock lasts 60 s (B1) | same page | 01:02 | Confirmed | 60 s is the starting value: 10 s more per rebirth, and 10 s more with a VIP pass. Last edited 2026-11-27. |
| 16 | Steal a Brainrot: creatures walk out of a cave and down a red carpet (B1) | https://stealabrainrot.fandom.com/wiki/Red_Carpet | 01:03 | Confirmed | Also called the conveyor belt. Most creatures come out of the cave. Last edited 2026-11-08. |
| 17 | Steal a Brainrot: events recolour or multiply the carpet (B1) | same page | 01:03 | Confirmed | It can change colour and multiply during events. |
| 18 | Steal a Brainrot: outbidding costs 150% (B1) | same page | 01:03 | Confirmed | Others can buy a creature while it walks to your base, for 150% of its base cost. |
| 19 | Steal An Egg: each biome lies farther from the base (B2) | https://stealanegg.fandom.com/wiki/Biomes | 01:07 | Confirmed | 15 biomes, Forest to Alien Planet. Last edited 2026-11-26. |
| 20 | Escape Tsunami: a sign with a button next to each base buys slots (B4) | https://escape-tsunami-for-brainrots.fandom.com/wiki/Upgrades | 01:03 | Confirmed | A sign in front of the base upgrades it, up to 40 levels. The page mentions no button. Last edited 2026-05-13. |
| 21 | Escape Tsunami: skins change the look of a base (B4) | https://escape-tsunami-for-brainrots.fandom.com/wiki/Base_Skins | 01:03 | Confirmed | Last edited 2026-03-20. |
| 22 | Escape Tsunami: 12 areas, Common to Celestial, a tower at the end (B4) | https://escape-tsunami-for-brainrots.fandom.com/wiki/Areas | 01:03 | Confirmed | The page prints no total; 12 is a count of its tabs, plus one area without spawns. Guides count 9 zones (MuMuPlayer 2026-03-24, Gamically 2026-01-29). A tower stands at the end of the Celestial area. Last edited 2026-03-11. |
| 23 | Escape Tsunami: gaps between areas to hide in; VIP pockets in the walls (B4) | same page | 01:03 | Confirmed | Both are stated. |
| 24 | Escape Tsunami: the hub holds a shop, a merchant, a wave machine, spawn machines and a trading plaza (B4) | https://escape-tsunami-for-brainrots.fandom.com/wiki/Trade_Plaza | 01:03 | Differs | The Trade Plaza is a separate realm reached through a portal, not part of the hub. The other four are confirmed on the Shops, Wave Machine and Machines pages. |
| 25 | Escape Tsunami: guides disagree on the distance to the first area (B4) | not found | 01:11 | Unverified | Only one guide gives distances (Gamically), and it starts at the Epic zone. Four other guides give none. |
| 26 | Escape Tsunami: guides claim about 700 m to the last area (B4) | https://gamically.pages.dev/escape-tsunami-for-brainrots-zones-guide | 01:11 | Confirmed | Updated 2026-01-29: nine zones over more than 700 m; its own table puts Celestial at 600 m or more. One unofficial guide, and the unit is the guide's. |
| 27 | Escape Tsunami: event maps recolour everything (B4) | https://escape-tsunami-for-brainrots.fandom.com/wiki/Survival_Guide | 01:04 | Confirmed | During an event the map changes its look and the music changes. "Recolour everything" is the study's wording. |
| 28 | Escape Tsunami: a carried creature drops where you are caught (B4) | same page | 01:04 | Confirmed | It drops at the spot where you die. Last edited 2026-03-11. |
| 29 | Plants & Brainrots: 6 islands, 5 players (C1) | https://plants-vs-brainrots.fandom.com/wiki/Player_Island | 01:04 | Confirmed | Last edited 2026-03-24. |
| 30 | Plants & Brainrots: 7 rows of 9 tiles; first row free (C1) | same page | 01:04 | Confirmed | 7 rows and 63 tiles (9 per row is the study's division). Prices for rows 2 to 7 (25K to 10M); none for row 1. |
| 31 | Plants & Brainrots: a central island in the middle (C1) | https://plants-vs-brainrots.fandom.com/wiki/Central_Island | 01:04 | Confirmed | At the centre of the map, reached after unlocking the portal. |
| 32 | Plants & Brainrots: the portal costs 10,000,000 (C1) | same page | 01:04 | Confirmed | Last edited 2026-05-09. |
| 33 | Plants & Brainrots: a guide says 1,000,000 (C1) | https://beebom.com/plants-vs-brainrots-wardens-prison-guide | 01:11 | Confirmed | Published 2025-10-04. It is seven months older than the wiki edit, so 10,000,000 is the newer figure. Neither was checked in game. |
| 34 | Plants & Brainrots: the central island holds event machines and daily rewards (C1) | https://plants-vs-brainrots.fandom.com/wiki/Central_Island | 01:04 | Confirmed | The main place for events; daily rewards, a fuse machine, a mutation machine and more. |
| 35 | Grow a Garden: on none of Roblox's charts (C2) | https://www.roblox.com/charts | 01:14 | Differs | Number 35 on the genre chart Trending in Simulation. Absent from the main charts. (Read through the charts' data feed, 26 charts.) |
| 36 | Grow a Garden: 4 gardens, formerly 6 (C2) | https://growagarden.fandom.com/wiki/Map | 01:04 | Confirmed | Last edited 2025-11-27, a year ago. |
| 37 | Grow a Garden: expansions add soil at the back (C2) | https://growagarden.fandom.com/wiki/Expansions | 01:04 | Differs | At the back and on both sides. Last edited 2026-11-25. |
| 38 | Grow a Garden: one large flat island; falling off respawns you at your garden; event hub in the middle, shops at the sides (C2) | https://growagarden.fandom.com/wiki/Map | 01:04 | Confirmed | The page says "large island"; "flat" is the study's word. |
| 39 | Grow a Garden: you spawn at your own garden (C2) | https://growagarden.fandom.com/wiki/Map | 01:05 | Unverified | The wiki only says a player who falls off respawns there. No page found on where you spawn when joining (four pages checked). |
| 40 | Grow a Garden: weather and events change the grade (C2) | https://growagarden.fandom.com/wiki/Weather | 01:05 | Confirmed | The page lists weather types; one turns the sky yellow-gold. Last edited 2026-11-14. |
| 41 | Grow a Garden: crops can cover the map (C2) | https://growagarden.fandom.com/wiki/Map | 01:04 | Confirmed | Stated as trivia. |
| 42 | No Fandom wiki exists for five games (D1, D2, D3, D4, E1) | https://dig-for-eggs.fandom.com/api.php and 12 other likely addresses | 01:07 | Confirmed | As far as a negative can be shown: all 13 returned HTTP 404, and three searches limited to fandom.com found nothing. Third-party wikis exist (Bloxodes has one for Climb). Break and Steal an Egg has a Fandom wiki with about 620 articles that the study does not use. |
| 43 | Dig DEEPER: the spawn view is the opening frame of video cnq1QT4r1Z8, "not saved" (D3) | https://i.ytimg.com/vi/cnq1QT4r1Z8/maxres1.jpg | 01:56 | Unverified in v001; now saved | Saved in v002 as `refs/dig-deeper-for-brainrots/yt_15.jpg`. It shows the HUD of a first join, but it is a face close-up with no layout. |
| 44 | Drill to Earth's Core: 4 party stations, each for 1-8 players (D5) | https://drill-to-earths-core.fandom.com/wiki/Lobby | 01:01 | Confirmed | The page says 4 parties and 1 to 8 people. The saved frames show 0 / 4 on every pad, so the study marks 1-8 as unverified. Last edited 2026-11-23. |
| 45 | Drill to Earth's Core: first tunnel 100 km, 11 layers (D5) | https://drill-to-earths-core.fandom.com/wiki/Layers | 01:01 | Confirmed | The table adds a 12th layer from 1,000,000 m. Last edited 2026-11-21. |
| 46 | Drill to Earth's Core: a track down the middle; walls every 700 m to 1 km (D5) | same page | 01:01 | Confirmed | An arrow-shaped dirt track; small and large walls. |
| 47 | Drill to Earth's Core: a boss wall ends each layer, a settlement starts each (D5) | same page | 01:01 | Confirmed | The Settlement page calls it a rest stop. |
| 48 | Drill to Earth's Core: later tunnels are 4 layers of 25 km (D5) | same page | 01:01 | Confirmed | |
| 49 | Drill to Earth's Core: spawn in front of the leaderboard; classes house left, bank right (D5) | https://drill-to-earths-core.fandom.com/wiki/Lobby | 01:01 | Differs | The bank is at the bottom-left now; a note says it stood on the right in the old lobby. The spawn point and the Classes shop on the left are confirmed. |
| 50 | Drill to Earth's Core: a chest shop by the leaderboard; ranking boards by the drill station (D5) | same page | 01:01 | Confirmed | |
| 51 | Drill to Earth's Core: a shop wagon with a restock timer near the portal (D5) | same page | 01:01 | Unverified | Not on the page. The only restock it describes is the chest shop's, every 5 minutes. |
| 52 | Drill to Earth's Core: up to 15 s of party setup (D5) | same page | 01:01 | Confirmed | 15 s to create the party, then a second 15 s for others to join. |
| 53 | Drill to Earth's Core: runs are sparse, dense at settlements and structures (D5) | https://drill-to-earths-core.fandom.com/wiki/Structures | 01:02 | Confirmed | A random structure about every 7 km on average; the first dungeon at 3 km. "Sparse" is the study's word. Last edited 2026-11-03. |
| 54 | Drill to Earth's Core: the old tunnel is refreshed to save memory (D5) | https://drill-to-earths-core.fandom.com/wiki/Layers | 01:01 | Confirmed | A collapsed wall seals the old tunnel from the new one. |
| 55 | Climb: bases can be expanded (E1) | https://www.roblox.com/games/85738654635245 | 01:10 | Confirmed | Game description, read through the games API. |
| 56 | Climb: 11 zones per a third-party site (E1) | https://bloxodes.com/wiki/climb-for-animals-eggs/zones | 01:10 | Differs | 12 known zones (updated 2026-10-18), and two new-biome updates logged since. Another site does say 11, with different names (ofzenandcomputing.com, 2026-10-15). |
| 57 | Climb: most eggs are stolen on the climb and hatched at the base (E1) | https://bloxodes.com/wiki/climb-for-animals-eggs | 01:10 | Confirmed | Updated 2026-11-17. |
| 58 | Fish It!: the spawn island, seven other areas and event islands (F1) | https://fish-it.fandom.com/wiki/Locations | 01:07 | Confirmed | Last edited 2025-11-29. The Areas page (2025-12-23) says 11 areas and a sub-area. Both are a year old. |
| 59 | Adopt Me!: 5 premium plots, 4 in town and 1 at the Neighborhood entrance (F2) | https://adoptme.fandom.com/wiki/Premium_Plots | 01:05 | Confirmed | A 379-Robux game pass. The page does not call the plots rentable. Last edited 2026-06-30. |
| 60 | Adopt Me!: a pet pen beside each house (F2) | https://adoptme.fandom.com/wiki/Pet_Pens | 01:05 | Confirmed | Released 2025-09-12. |
| 61 | Adopt Me!: the Nursery is in the centre (F2) | https://adoptme.fandom.com/wiki/Nursery | 01:05 | Confirmed | Centre of Adoption Island. |
| 62 | Adopt Me!: since July 2026 trading has its own space (F2) | https://adoptme.fandom.com/wiki/Trading_Hub | 01:05 | Confirmed | Released 2026-07-31. A cross-server listings hub; ordinary trading still exists. |
| 63 | Adopt Me!: by default you spawn inside your own house (F2) | https://adoptme.fandom.com/wiki/Houses | 01:06 | Confirmed | A first join spawns in a free starter home; a house can be set as the spawn point; the original spawn was the Nursery. The page does not use the word "default". |
| 64 | Adopt Me!: a starter egg hatches after 3 needs (F2) | https://adoptme.fandom.com/wiki/Starter_Egg | 01:05 | Confirmed | Three tasks. Last edited 2025-12-23. |
| 65 | Adopt Me!: weather rotates monthly with its own props (F2) | https://adoptme.fandom.com/wiki/Adoption_Island | 01:06 | Confirmed | Once a month, for 36 hours. Each weather is a 36-hour visit, not a month-long state. |
| 66 | Pet Simulator 99: 3,000+ pets (F3) | https://www.roblox.com/games/8737899170 | 01:14 | Confirmed | Game description. Bloxodes' wiki lists 3,360. |
| 67 | Pet Simulator 99: 99 areas in the first world (F3) | https://pet-simulator.fandom.com/wiki/Spawn_World_(Pet_Simulator_99) | 01:06 | Confirmed | Last edited 2024-10-01. |
| 68 | Pet Simulator 99: 274 areas across 4 worlds and 8 sub-worlds (F3) | https://pet-simulator.fandom.com/wiki/List_of_Areas_(Pet_Simulator_99) | 01:06 | Confirmed | Last edited 2025-12-19, so it may be stale: Bloxodes (2026-11-17) lists 279. |
| 69 | Pet Simulator 99: the trading plaza server holds up to 50 (F3) | https://pet-simulator.fandom.com/wiki/Trading_Plaza_(Pet_Simulator_99) | 01:06 | Confirmed | Last edited 2026-07-20. |
| 70 | Pet Simulator 99: mailbox, rewards, VIP zone, index machine, leaderboards at spawn (F3) | https://pet-simulator.fandom.com/wiki/List_of_Areas_(Pet_Simulator_99) | 01:06 | Confirmed | Listed for area 1. |
| 71 | Pet Simulator 99: teleporting unlocks after the second rebirth (F3) | https://pet-simulator.fandom.com/wiki/Rebirth_(Pet_Simulator_99) | 01:07 | Differs | The first rebirth. Five guides agree. No page says the second. |
| 72 | Pet Simulator 99: plaza access needs the first rebirth (F3) | https://pet-simulator.fandom.com/wiki/Trading_Plaza_(Pet_Simulator_99) | 01:06 | Confirmed | |
| 73 | Wake Up An Animal is on Up-and-Coming (§9) | https://www.roblox.com/charts | 01:14 | Confirmed | Number 11 on Up-and-Coming; also on Top Trending (41). |
| 74 | Wake Up An Animal: 8 zones (§9) | https://www.roblox.com/games/122281262593872 | 01:10 | Confirmed | Game description. |
| 75 | Fish for Secret Animals! was Catch Rare Fish (§10) | https://games.roblox.com/v1/games?universeIds=10774303559 | 01:10 | Confirmed | Its description states the rename. |
| 76 | Dig Deep [UNLIMITED] is number 7 on Top Trending (§10) | https://www.roblox.com/charts | 01:14 | Differs | Number 8 today. Charts move daily, and the first pass did read number 7 on 2026-11-26. |
| 77 | Dig for Pets (Santito) promises seven layers down to a lava core (§6, §10) | https://games.roblox.com/v1/games?universeIds=9715537241 | 01:10 | Confirmed | Its description says so, with hatchable pets. |
| 78 | Walking speed is 16 studs/s by default (§7) | https://create.roblox.com/docs/reference/engine/classes/Humanoid#WalkSpeed | 01:15 | Confirmed | Read from the docs' source file on GitHub (Roblox/creator-docs), because the docs site returned HTTP 502. |
| 79 | Camera: 70 degrees vertical view (§7) | https://create.roblox.com/docs/reference/engine/classes/Camera#FieldOfView | 01:15 | Confirmed | Same route. |
| 80 | Streaming: default target radius 1,024 studs (§7) | https://create.roblox.com/docs/reference/engine/classes/Workspace#StreamingTargetRadius | 01:15 | Confirmed | Same route. |
| 81 | Camera zoom: default maximum 400 studs (§7) | https://robloxapi.github.io/ref/class/StarterPlayer.html | 01:15 | Confirmed | From the API reference's change history. Roblox's docs pages state no number. A place file can save another value. |
| 82 | Prompt points 20+ studs apart, 10-stud range (§7) | https://robloxapi.github.io/ref/class/ProximityPrompt.html | 01:16 | Confirmed | Only the 10-stud default range. The 20-stud spacing is the vault's rule of thumb. |
| 83 | Figures credited only to vault notes: landmark 3-5 degrees; hub stations under 10 s; phone triangle budgets; shadows off below graphics quality 4; glow about a sixth of an object; teardown facts for Steal An Egg and Fish It! (§7, §8) | no public page | 02:05 | Unverified | The figures are in the vault notes named in 12.6 (the lines were read on 2026-11-27, except the two teardown notes). The notes give no public page, so they are rules of thumb, not Roblox facts. |
| 84 | Fake an Egg was number 8 among the fastest-growing new games (§9) | https://ggrecon.com/articles/fastest-growing-new-roblox-games-november-2026/ | 01:33 | Confirmed | Article of 2026-11-02: number 8, with 54.1 million visits and 19,106 playing at the time. It names Bike For Egg! (14,734 playing). It does not mention Drill for Eggs. |
| 85 | Drill for Eggs: how the loop works; a carry-upgrade stand (D6) | https://allthings.how/how-to-play-drill-for-eggs-on-roblox/ and https://allthings.how/drill-for-eggs-explained-how-rebirths-and-drill-upgrades-build-income/ | 01:09 | Third-party | Guides updated 2026-10-02 and 2026-10-10. Not checked in game. |
| 86 | Drill to Earth's Core: the 12 layer names (§6) | https://bloxodes.com/wiki/drill-to-earths-core/layers | 01:36 | Third-party | Not checked in game. The Fandom page (row 45) gives the same first and last names. |
| 87 | A phoenix tops one area of Throw Food For Animals (§6) | https://beebom.com/all-animals-in-throw-food-for-animals/ and https://axeetech.com/throw-food-for-animals-tier-list/ | 01:32 | Third-party | It ends one area's list, not the whole game. Only the label in the store image was seen directly. The second page names 17 areas. |
| 88 | A phoenix is among the rarest creatures in Raise Animals (§6) | https://stealthygaming.com/phoenix-in-raise-animals/ | 01:32 | Third-party | Dated 2025-10-30. |
| 89 | Names, descriptions and update dates of the games in the Originality watch (§6, §10) | Roblox games API (`games.roblox.com/v1/games`) and Roblox game search | 01:00 to 01:07 | Read directly | 411 names and descriptions. |

### 12.5 Images (428)

- **Where they come from.** Game icons and gallery thumbnails from Roblox's thumbnails API (`tr.rbxcdn.com`); YouTube video thumbnails, in-video frames and storyboard sheets (`i.ytimg.com`); Fandom wiki map images for Adopt Me! and Pet Simulator 99 (`static.wikia.nocookie.net`); 4 screenshots from Max.
- **The log.** Every image has exactly one row in `sources.csv` (image, game, source URL, date fetched in UTC, notes). Paths are relative to `art/`. Some `refs/` folders also hold a per-game log with video titles.
- **v001:** 335 images. All were re-checked by file signature when v001 was written.
- **Added in v002:** 93 images.
  - 92 from the second pass, in 7 new folders: `drill-for-eggs` (55), `bike-for-egg` (10), `fake-an-egg` (8), `dig-down-for-animals` (7), `dig-for-animals-karpath` (6), `dig-for-animals-timasisera` (4), `dig-for-animals-eggs` (2). Each was saved only after its Content-Type was checked, and its file signature was checked again afterwards.
  - 1 more: `dig-deeper-for-brainrots/yt_15.jpg`, the opening frame v001 cited without saving (fetched 2026-11-27 01:56 UTC; image/jpeg; signature checked).
- **Looked at again in v002:** the images behind every claim the critic disputed, the store art of all 18 deep-studied games (for the "real map" count), and all saved frames of the three games whose sky was missing.
- **Notes corrected in `sources.csv`:** `throw-a-seed/yt_03_f1` is the video maker's cartoon art, not a game view. `grow-a-garden/yt_06` is a composed video thumbnail. Four more notes now carry what the second look found (the World 2 portal, the 0 / 4 party pads, the dates of two Plants & Brainrots frames).

### 12.6 LihFolk vault notes used

The vault is a third-party Roblox knowledge base installed on this machine (source: `github.com/lihfolk-cy/v2-vault`). Its figures are rules of thumb unless section 12.4 confirms them on a Roblox page.

- Level Design Principles - Flow Sightlines and Landmarks (camera numbers, landmark size, thresholds, reading order of light, motion, skyline, openings and text)
- Lobby and Hub Design (hub jobs, time budgets, station spacing, loiter spots off the spawn line)
- Level Design for Roblox (spawn facing the centrepiece, one colour and one landmark per zone, prompts on the object rather than on floor pads)
- World Composition and Set Dressing - Designed, Not Scattered (one hero per zone, framed from the spawn)
- Art Budgets - Triangles Draw Calls Memory (draw calls over triangles, triangle rules of thumb, shadows, glow share)
- Mobile and Low-End Optimization (summary only)
- Cross-Game Patterns - Thumbnails Icons and Titles That Get Clicks (art that promises a look the game lacks)
- Teardown - Steal An Egg; Teardown - Plants vs Brainrots; Teardown - Escape Tsunami for Brainrots; Teardown - Fish It

### 12.7 Project files used

- Obsidian vault, `Projects/Dig for Animals/`: Dig for Animals - Style Study (bright stud simulator look); Dig for Animals - First 60 Seconds; Dig for Animals - Shaft Technology; Dig for Animals - Brief (Tunnel Raid, Gold Rush); Dig for Animals - Open Questions and Risks (raid spacing).
- New in v002, from the game's repository: `src/Shared/GameConfig.luau` (our layer names and their order, our top creatures), `src/Shared/ArtConfig.luau` (`ArtConfig.Look = "Candy"`, the showpiece list), `art/ART_BRIEF.md` (section 3, the research brief) and `art/WORLD_BRIEF.md` (the newer world brief; read only to flag it).
