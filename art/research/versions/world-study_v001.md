# World study: how the genre's best maps work

Phase 1 of the art brief (section 3) for **Dig for Animals**. Written for checkpoint CP1.

- **Checked:** 2026-11-26. Stats read at 23:18 UTC.
- **Evidence:** 335 still images (331 downloaded, 4 from Max), one row each in `sources.csv`. No game was played.
- **Rule:** study principles, never designs. Nothing in this file is to be copied into the game.
- **Status:** first draft, not yet reviewed by Max.

## Contents

1. Summary
2. Words used here
3. The games
4. Scores at a glance
5. The top 3 maps, and why
6. Common mistakes to avoid
7. What this means for Dig for Animals
8. Map notes per game
9. Games not studied deeply
10. Checked and dropped
11. Limits of this research
12. Method, sources and notes used

---

## 1. Summary

- **What I checked.** 27 current games: 25 from the "do an action for animals" wave and 2 quality benchmarks (Adopt Me!, Pet Simulator 99). I studied 17 maps in depth, plus the 4 screenshots Max sent. 10 more games get one line each. 11 were checked and dropped.
- **The genre's maps share one skeleton.** A row of small plots faces one shared line of progress: a lane, a canyon, a corridor or a carpet. Stalls stand in the strip between the plots and that line. Farther (or higher) means rarer, and each zone has its own colour.
- **Top 3 maps:** Throw a Seed, Plants & Brainrots and Steal a Brainrot (all 8/10). Adopt Me! (8/10) is the benchmark for what all three lack: a landmark and a designed arrival view.
- **Three gaps in the genre are our openings.**
  1. Only 4 of the 17 games show their real map in their store art.
  2. Almost none has a landmark you would remember.
  3. Every game with a vertical goal (the dig games, the drill game, the climb game) hides that goal from home and shows a meter on screen instead. The genre draws cross-sections only in thumbnails. No game here makes one a place you can stand in front of. Our cliff cross-section can.
- **The catch.** A cross-section can only be seen from in front of it. Spawning on your own plot (the genre's fastest first action) and seeing the deepest layers from spawn pull against each other on one cliff. Phase 2 must solve both at once and time it (section 7).
- **Image quality:** good for 4 games, partial for 14 (including Max's reference game). The shot list for Max is in `screenshot-shot-list.md`, most important first.

## 2. Words used here

| Word | Meaning |
|---|---|
| CCU | Concurrent users: players online at the same moment. Peak CCU is the record. |
| Plot, base, pen | The player's own space, where their creatures earn money. |
| Axis, spine | The one line the game's progress runs along: a lane, canyon, corridor or carpet. For us it is depth. |
| Hub | The shared area with shops and boards. |
| Sightline | What you can see from a spot. |
| Landmark | A big, unique shape that people remember and steer by. |
| Stud | Roblox's unit of length. An avatar is about 5 studs tall. Default walking speed is 16 studs per second. |
| HUD | The buttons and numbers drawn over the game view. |
| Terrain | Roblox's built-in sculpted landscape, as opposed to Parts and meshes. |
| Streaming | The device loads only the part of the map near the player. |
| LOD | Level of detail: simpler versions of models used far away. |
| Bloom | A glow effect around bright things. |

---

## 3. The games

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

**How to read the table**
- **Study:** "Deep" games have full map notes in section 8. "Line" games get one line in section 9.
- **Per server:** the most players one server holds (Roblox games API). In plot games this is also the plot count.
- **Rating:** up votes divided by all votes. Visits and vote counts are rounded to 3 figures.
- **Source:** "API" means the Roblox public APIs (universes v1, games v1, games v1 votes), read in one batch at 23:18 UTC. Each place ID was matched to its universe ID. "RT" means the all-time peak field on the game's RoTrends page (`rotrends.com/game/<universe ID>`), read at the same time.

**Notes**
- **Other trackers.** Steal An Egg: RoWatcher gave 14.3 M (2026-09-19, from an earlier web search, not re-checked). Jump for Animals!: RoWatcher gave about 380 K (September 2026, not re-checked). Adopt Me!: Uplift Games' own news post reported 1.92 M concurrent for an April 2021 update, so RoTrends probably undercounts that early record.
- **Names.** Steal An Egg is the brief's "Steal An Egg and Collect Rare Pets"; the second half is now the owner group's name. Plants & Brainrots is Plants vs Brainrots under a new title (TechWiser's codes guide, web search 2026-11-26); the owner group and the August 2025 place match that game's launch. Title tags in brackets and emoji are left out of the table.
- **Favourites are not used.** Seven small games have favourites equal to 1.4-6.4% of visits (Fish For Sea Animals 6.4%, Shoot Arrows For Animals! 5.6%, Drill Blocks For Animals 3.7%, Harpoon a Fish 2.8%, +1 Melt Ice for Dinos! 2.4%, Kick a Lucky Block 1.4%, Drill to Earth's Core 1.4%). The big hits are under 0.2%. These games probably ask players to favourite in game.
- **One snapshot.** 2026-11-26 was a Thursday and US Thanksgiving; 23:18 UTC is early evening in the US. "Playing now" can swing a lot from day to day.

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
- **First action:** how fast can you do the core action after spawning?
- **Landmark:** is there a shape you would remember and steer by?
- **Social:** can you see other players' plots and progress?
- **Thumbnail (map):** does the store art show the map and sell the idea?
- **Cohesion:** does it look designed, in one consistent style?

The score is my overall judgement and stays close to the average. Three games differ from the average by more than half a point (marked *); the reasons are below the table.

| Game | Images | Readability | First action | Landmark | Social | Thumbnail (map) | Cohesion | Average | Score |
|---|---|---|---|---|---|---|---|---|---|
| Throw a Seed | partial | 9 | 9 | 7 | 6 | 9 | 9 | 8.2 | **8** |
| Plants & Brainrots | partial | 8 | 9 | 8 | 9 | 7 | 8 | 8.2 | **8** |
| Steal a Brainrot | good | 10 | 9 | 5 | 10 | 7 | 8 | 8.2 | **8** |
| Throw Food For Animals | partial | 9 | 8 | 8 | 6 | 9 | 8 | 8.0 | **8** |
| Adopt Me! | good | 8 | 7 | 10 | 8 | 5 | 9 | 7.8 | **8** |
| Escape Tsunami For Brainrots! | good | 10 | 9 | 6 | 8 | 9 | 5 | 7.8 | **7.5** |
| Break and Steal an Egg | partial | 9 | 8 | 7 | 8 | 5 | 7 | 7.3 | **7.5** |
| Steal An Egg | partial | 8 | 9 | 5 | 8 | 5 | 7 | 7.0 | **7** |
| Max's reference game (unnamed) | partial | 8 | ? | 7 | 7 | 7 | 9 | 7.6 | **7** * |
| Drill to Earth's Core | good | 9 | 5 | 9 | 6 | 7 | 8 | 7.3 | **7** |
| Dig to Earth's CORE! | partial | 8 | 8 | 7 | 5 | 7 | 7 | 7.0 | **7** |
| Pet Simulator 99 | partial | 9 | 10 | 7 | 6 | 3 | 8 | 7.2 | **7** |
| Fish It! | partial | 7 | 10 | 6 | 5 | 4 | 8 | 6.7 | **6.5** |
| Grow a Garden | partial | 8 | 8 | 3 | 9 | 7 | 5 | 6.7 | **6.5** |
| Climb For Animals Eggs | partial | 8 | 9 | 7 | 7 | 8 | 5 | 7.3 | **6.5** * |
| Dig DEEPER for Brainrots! | partial | 6 | 7 | 5 | 7 | 6 | 5 | 6.0 | **6** |
| Dig For Eggs | partial | 7 | 9 | 3 | 7 | 6 | 4 | 6.0 | **5** * |
| Dig for Dinos! | partial | 6 | 5 | 6 | 5 | 6 | 5 | 5.5 | **5** |

\* **Why three scores sit below their average**
- **Max's reference game (7, average 7.6 of five marks):** the spawn and the first action are not seen, and there are only 4 images. Held at 7 until more is visible.
- **Climb For Animals Eggs (6.5, average 7.3):** the store art promises floating islands the game does not show, and the zones above cannot be seen from the base. The goal is a meter, not a view.
- **Dig For Eggs (5, average 6.0):** the layout leans on teleport buttons instead of designed space, and nothing on the surface links the plots to the dig site.

Scores come from images only. Expect them to move by up to 1 point once Max's screenshots arrive.

---

## 5. The top 3 maps, and why

### 1. Throw a Seed — 8/10

Readability 9 · first action 9 · landmark 7 · social 6 · thumbnail 9 · cohesion 9. Created 2026-11-07 and rising (27,264 playing).

Why it is a top map:
- **The progression is the spawn view.** You appear at your garden's mouth. A stall on the left and the training bar on the right frame a gateway, and the canyon runs straight to the horizon (yt_05_f1). You see where your throw goes, and the zones you will reach, before you do anything.
- **Distance reads as colour.** The zones are colour bands along the canyon: meadow green, autumn orange, sand, lava, crystal purple (thumb_02, thumb_03). Rarity is readable without a single sign.
- **The walls work.** Terraced checker-dirt walls with blocky grass caps frame the lane. They hold props and grown plants like display shelves, and they read as stylised earth layers.
- **One image explains the game.** thumb_02 is a side-on cutaway: every zone as a coloured block, and the seed's arc landing on a giant tree. A cross-section map can produce this shot in the engine.
- **The first action is about 1 second away.** The training bar's pad is about 10 studs from the spawn bubble.
- **It looks designed.** One voxel kit, a steady rhythm of props on the walls, an open floor. Of all 17 maps it is the closest to our Candy look.

What it gets wrong: nothing tall marks the hub or a garden from far away; gardens are hard to tell apart; how the 5 gardens sit is not seen yet (shot list).

### 2. Plants & Brainrots — 8/10

Readability 8 · first action 9 · landmark 8 · social 9 · thumbnail 7 · cohesion 8. A 2025 mega-hit (8.76 M peak), quiet now (1,907 playing).

Why it is a top map:
- **Every plot is a complete loop.** Spawn, seed stall, planting rows, earning podiums and sell stall are all on your own island, a few seconds apart (yt_01, yt_04, yt_09).
- **Every plot has its own landmark with live information.** Your lane ends at a tall gate with a billboard showing boss and luck timers (yt_01, yt_02). It gives the eye a target and a reason to look down your lane.
- **Plots are separated by open water, not walls.** Ownership is obvious, and neighbours' collections stay readable across the gap (yt_07, yt_11).
- **One colour per job.** Green lawn, dark lane, cream walkway, sand podium platform, brown unbought rows. The plot reads at a glance.
- **Progress is physical.** Unbought rows and slots are dull tiles with a green price pad. Buying fills the plot.
- **You spawn facing the action,** with one short line on screen telling you what to do first.
- **Huge, simple mesas close every long view,** so the world never ends in empty space.

What it gets wrong: every gate looks the same, so you can't find your own island from afar; late-game clutter buries the colour zoning; the shared central island is behind a paid unlock; the full 6-island arrangement is not seen yet.

### 3. Steal a Brainrot — 8/10

Readability 10 · first action 9 · landmark 5 · social 10 · thumbnail 7 · cohesion 8. The template of the steal wave (25.8 M peak).

Why it is a top map:
- **One shared spine that every base faces.** A red carpet runs down the middle and the bases face it from both sides (yt_01, yt_02). Every trip passes every door, and every base is visible from every other.
- **The source sits at one end.** Creatures walk out of a cave at the end of the carpet, so the street has a direction and a focal point.
- **Services live between the bases and the spine,** never in a far-off hub.
- **Progress shows from across the map:** bases gain floors with rebirths (thumb_04, yt_03).
- **Defence and income are public:** the laser lock and the collect pad sit at the door, facing the carpet (yt_07).
- **It is cheap to run:** flat light, few unique props, simple parts. It held a 25.8 M peak, so it runs on low-end phones.
- **Its store art shows real map pieces** (the carpet and the bases), which few games here do.

What it gets wrong: grey boxes on default stud grass; no landmark; the bases look alike; nameplates are small at a distance.

### The benchmark: Adopt Me! — 8/10

Readability 8 · first action 7 · landmark 10 · social 8 · thumbnail 5 · cohesion 9.

It does what none of the three do. Its arrival view is designed: from the tunnel exit, one straight path frames the red bridge with the Nursery behind it (wiki_map_03). Its tallest landmark also does a job: the striped balloon is a ride, and it shows above the trees from most of the map. Its buildings are shaped like what they do (a giant bone on the Nursery roof, a mug-shaped building that is probably the coffee shop). A ring of mountains closes every view and hides distant geometry. It is a town, not a plot game, so it is the bar for our landmark and hub rather than a layout to compare.

### Close behind: Throw Food For Animals — 8/10

The closest loop to ours, and the game that started the wave. Two ideas matter most. The camera follows the thrown food down the lane and shows every zone in seconds; our dive camera does the same job. And a side-on cross-section thumbnail explains the whole loop. It is not in the top 3 because Throw a Seed does the same lane idea better from spawn, its base area is boxed in by plain walls, and its plot layout is not seen yet.

---

## 6. Common mistakes to avoid

**How the game is sold**
1. **The store art never shows the world.** Only 4 of the 17 games show their real map in store art (Steal a Brainrot, Throw Food For Animals, Throw a Seed, Escape Tsunami For Brainrots!). Plants & Brainrots shows a corner of it once. Our map is the pitch, so at least one thumbnail must be the world.
2. **Store art that promises a world the game does not have.** Climb For Animals Eggs (floating islands), Dig for Dinos! (realistic caves), Break and Steal an Egg (painted arenas), Dig For Eggs (polished art over a default baseplate). The vault's thumbnail note flags this too. Render our thumbnail from the real kit.

**Identity**
3. **No landmark.** Steal An Egg, Steal a Brainrot, Grow a Garden, Dig For Eggs and Escape Tsunami have nothing built to remember. Throw a Seed's hub has nothing tall. Players' collections end up as the only landmarks.
4. **Plots that all look the same.** Plants & Brainrots' gates, Steal a Brainrot's grey boxes, Escape Tsunami's shelf frames, Dig DEEPER's bases, Dig For Eggs' yards. You cannot find your own plot from afar.
5. **Untreated default surfaces and flat light.** Grow a Garden, Dig For Eggs and Escape Tsunami look unfinished. Studs are not the problem: Throw a Seed is all studs and looks designed. Defaults with no framing or variation are.

**Layout**
6. **The goal is hidden from home.** In every vertical game here the goal is a meter, not a view: Drill to Earth's Core (depth gauge), Dig to Earth's CORE! (from above, the pit is a flat brown square), Dig For Eggs (a flat dig field), Climb For Animals Eggs (zones above not visible from the base).
7. **Bases boxed in by tall, plain walls.** Steal An Egg, Throw Food's base area, Break and Steal's corridor, Pet Simulator 99's walls of trees. There is no view out and no skyline.
8. **Long walks before the first action or between stops.** Dig for Dinos! (plot to mine on every trip), Drill to Earth's Core (party wait plus cutscene, about 25-40 s), Adopt Me! (house, tunnel, then town), Grow a Garden (wide empty fields).
9. **Teleport buttons instead of a readable space.** Dig For Eggs and Grow a Garden lean on them, so players never learn the map.
10. **Dead space.** Wide, empty floors between rows (Steal a Brainrot, Max's reference game, Grow a Garden).
11. **The busiest social space behind a paywall** (Plants & Brainrots' central island).

**Readability on a phone**
12. **Collections bury the layout.** Giant glowing animals and crops hide fences, pads and signs (Steal An Egg yt_01, Throw Food yt_04, Plants & Brainrots late game, Grow a Garden).
13. **Labels pile up.** Name tags and income labels overlap at a distance (Break and Steal an Egg, Max's ref_04). Steal a Brainrot's nameplates are too small.
14. **Dark nights, heavy colour grading and clashing colours.** Fish It! and Throw Food at night, Adopt Me!'s Halloween grade, Dig for Dinos!'s muted grade, Dig DEEPER's lime floor with neon green walls and grey studs.
15. **A HUD that covers the phone screen** (Fish It!, Dig to Earth's CORE! yt_04). Keep the key world view clear of the HUD's corners.

**Originality (ours in particular)**
16. **Motifs already taken in the dig niche:** a crystal creature at a glowing cave mouth, a shared mine field split into zones, and the single-tunnel cross-section with a rare creature in a side pocket (Dig for Dinos!, Dig DEEPER for Brainrots!, a similar burrow in Dig For Eggs). A dead "Dig for Pets" (Santito Games) promised seven layers down to a lava core with pets; the risk is low, but note it. Our dens and thumbnail must read differently, for example as dens in the walls of each player's own shaft in the cliff, not one tunnel and a pocket.

---

## 7. What this means for Dig for Animals

These are principles, not a layout. Phase 2 turns them into concepts and tests them in Studio. Each one says what must be true and which games show it. P1 to P21 are numbered so CP1 can refer to them.

### The one problem the genre never had to solve

Every game with a flat axis (lane, canyon, corridor, carpet) shows its progress from spawn for free: you stand at one end and look down it. Every game with a vertical axis (Climb For Animals Eggs, Drill to Earth's Core and the four dig games) hides that axis from home and shows a meter instead. Our cross-section is the chance to show a vertical axis as a place.

But a cross-section can only be seen from in front. Standing on the cliff top, you look over the face, not at it. So "spawn on your own plot" (the genre's fastest first action) and "see the deepest layers from spawn" pull apart on a single cliff. Today's build shows the cliff only at the first dig press, through the dive camera (project note "First 60 Seconds", decision Q10). Phase 2 has to meet both requirements at once and prove it with timed walks.

### Show the depth (the deepest layers visible from spawn)

- **P1. Face the axis at spawn.** The best games spawn you looking down the axis you will use: Throw a Seed (a gateway framed by two stalls), Plants & Brainrots (your gate dead ahead), Break and Steal an Egg (the corridor past the safe line). For us, the first frame must hold the cross-section with Dino Valley and Magma Core in it. Vault: never spawn facing a wall, always the centrepiece ("Level Design for Roblox"); the first frame shows the main action ("Lobby and Hub Design").
- **P2. From afar, show bands and glow; save the detail for the dive camera.** A landmark needs 3 to 5 degrees of view to orient players, and under 2 degrees it is a speck on a phone ("Level Design Principles - Flow Sightlines and Landmarks"). At 400 studs, a 64-stud layer band covers about 9 degrees, but a 6-stud den opening covers under 1 degree. So the spawn and hub views should read as colour bands, shaft lines and glow; dens and animals are for close views. Throw Food does the same: far zones are only seen in camera flight.
- **P3. One colour per layer, two cues at each boundary.** Every zone game gives each zone a signature colour (Throw a Seed, Throw Food, Escape Tsunami, Climb). Change at least two cues at each boundary: colour plus light, or colour plus silhouette (vault: thresholds). Let light tell depth, as Drill to Earth's Core does: each deeper layer glows in its own colour.
- **P4. Let the camera travel the distance.** Throw Food's camera follows the food down the lane. In Throw a Seed the seed travels, not the player. Our dive camera is the same tool, so build the cross-section to be seen from the side-on dive path, not only from spawn.

### Six shafts, all readable from the hub

- **P5. One shared face that every plot uses.** The best plot layouts give all plots one shared thing to face, so every trip shows every rival: Steal a Brainrot's carpet, Throw a Seed's canyon, Break and Steal's corridor, Escape Tsunami's track. For us that thing is the cross-section itself. Six shafts in one face would be the most visible "base row" in the genre. Keep all six in one frame from the hub and the viewing spot, and let players see rivals from where they spend most time (their own plot), not only from the hub.
- **P6. Separate plots with gaps, not walls.** Plants & Brainrots uses open water; Steal a Brainrot uses the carpet. Gaps keep ownership clear and neighbours in view. On a cliff, a plot edge must read as a gap or a colour change, never as a wall that hides a neighbour's shaft. Spacing must also leave room for the Tunnel Raid's sideways passage (project note "Open Questions and Risks").
- **P7. Make each plot findable from afar.** Identical plots fail across the genre. Dig For Eggs' name arch with the owner's avatar is the right idea, made bigger: an owner colour and name on each plot's tallest element.
- **P8. Make progress physical and public.** Taller bases (Steal a Brainrot), dull unbought tiles with price pads (Plants & Brainrots), income billboards (Climb). For us: a depth line per shaft and burrow rooms that light up as they fill, readable from the hub. Back it up with an on-screen depth ruler that shows every player (Dig to Earth's CORE!, Climb), for phones that stream out distant detail.
- **P9. Put events and threats on the shared face.** Escape Tsunami shows the wave coming from the base; Steal a Brainrot recolours its carpet for events. Gold Rush (one layer's dens glow gold) and raids should read on the cliff from the hub. The game brief already asks for raids to show on the cliff.
- **P10. Frame the collection so it cannot bury the layout.** Giant glowing animals hide fences, pads and signs in Steal An Egg, Throw Food and Plants & Brainrots, and crops can cover Grow a Garden's whole map. Burrow rooms in the cutaway are a natural frame. Give them a size and glow budget, and keep labels above the tallest animal.

### First dig in seconds, short walks

- **P11. Put the first action on the plot, a few studs from spawn.** The leaders put it 1-2 s away: Throw a Seed's bar (about 10 studs), Steal An Egg's treadmill (10-15 studs), Climb's treadmill, Dig For Eggs' bed (10-15 studs). Treat 10 seconds as the ceiling, not the target.
- **P12. Mark the first action with light, ground marks and one short line.** Fish It! uses a light beam, floor chevrons and a signpost; Break and Steal uses chevrons. Light and motion beat text (vault: "Level Design Principles").
- **P13. Put the hub where players already walk.** Most games here have no separate hub: the stalls stand between the plots and the axis (Steal An Egg, Break and Steal, Steal a Brainrot, Escape Tsunami, Climb). Put the core spend (gear shop, snack stand) on the path between surfacing and the next dive. Put the loiter spots (leaderboards, codes board, event sign) beside the viewing spot, off the spawn line ("Lobby and Hub Design").
- **P14. Measure walks against the budgets; teleports are only a backup.** Hub to any plot: 128 studs or less (8 s at 16 studs/s). Any station to any other: under 10 s (vault). Genre numbers: pen to safe line 50-70 studs (Steal An Egg), door to carpet 30-50 studs (Steal a Brainrot). Grow a Garden and Dig For Eggs needed teleport buttons because their walks were long. We can offer one on phones, but the map must not depend on it.

### One landmark people remember

- **P15. One tall, unique silhouette that does a job.** Adopt Me!'s balloon is also a ride. Break and Steal's countdown board spans the path and works as an appointment. Plants & Brainrots' gates carry live timers. Few games in the genre have any landmark, so this is the cheapest way to stand out. It must break the skyline from spawn (silhouettes against the sky still read at low graphics settings, vault) and cover 3-5 degrees of view from where players need it.
- **P16. The goal can be the landmark.** Drill to Earth's Core draws the core itself as the goal in its store art. The glow at the deepest point can be both the goal and the thing players remember.

### The thumbnail is the map

- **P17. One frame must show the whole idea, rendered from the real world.** The best map thumbnails here are a cutaway or a view down the axis (Throw a Seed thumb_02, Throw Food thumb_01, Escape Tsunami thumb_03). A cross-section map can make this shot natively. Reserve the camera spot in the layout. Avoid the dig niche's taken template (one tunnel and a rare creature in a side pocket), and never promise a look the game lacks ("Cross-Game Patterns - Thumbnails Icons and Titles That Get Clicks").
- **P18. Make the viewing spot, the hub view and the thumbnail one sightline.** Adopt Me! designs its arrival view; Throw a Seed's spawn is its best view. If the view of all six shafts is also the thumbnail angle and the viewing spot, one composition does three jobs.

### Mobile first

- **P19. Build from a small, repeated kit; no Terrain for the main shapes.** None of the 17 maps uses Terrain for its main shapes; only the water in Fish It! and Plants & Brainrots might be Terrain. The leaders repeat a few modules: stud bricks, block trees, terrace segments. Copies of one mesh draw cheaply together, and draw calls matter more than triangles ("Art Budgets - Triangles Draw Calls Memory").
- **P20. Close the long views without boxing players in.** Adopt Me!'s mountain ring, Plants & Brainrots' mesas and the corridor games' walls hide distant geometry. But tall plain walls (Steal An Egg, Throw Food's base, Break and Steal) make bases feel boxed in. Let the cliff and the backdrop close the views, and keep the hub open toward the face.
- **P21. Budget glow and night.** Bloom and glowing creatures wash out labels (Max's ref_02). Dark nights hurt readability (Fish It!, Throw Food at night). Keep glow to a modest share of each object (vault: about a sixth of its pixels), keep the cross-section readable in every lighting state, and never rely on shadows: they switch off entirely below graphics quality level 4 (vault).

### Numbers to carry into Phase 2

| What | Number | Source |
|---|---|---|
| Walking speed | 16 studs/s by default | Roblox docs, via vault "Lobby and Hub Design" |
| Hub to any plot | 128 studs or less (8 s) | Art brief, section 4.2 |
| Spawn to first dig | under 10 s; the leaders manage 1-2 s | Art brief; this study (estimates) |
| Hub stations | any to any under 10 s; prompt points 20+ studs apart (10-stud range) | vault "Lobby and Hub Design" |
| Camera | 70 degrees vertical view; a landscape phone sees about 113 degrees across | vault "Level Design Principles" |
| Readable landmark | 3-5 degrees of view or more; under 2 degrees is a speck on a phone; angle = 2 × atan(height ÷ (2 × distance)) | vault "Level Design Principles" |
| Worked example | 64-stud band at 400 studs: about 9.2 degrees. 6-stud den at 400 studs: about 0.9 degrees | calculation |
| Plot width in the genre | 30-50 studs | this study (estimates from images) |
| Six plots in one straight row | a central hub reaches all six within 128 studs (straight line) only if each plot plus its gap is about 45-49 studs wide or less, with the hub 40-60 studs back | calculation, not a design |
| Streaming | default target radius 1,024 studs | vault "Level Design Principles" |
| Camera zoom | default maximum 400 studs | vault "Level Design Principles" |
| Phone triangle budgets (rules of thumb) | visible scene 300k-600k; hero prop 5k-10k; gate or landmark 6k-12k plus LOD; repeated prop 200-2k | vault "Art Budgets - Triangles Draw Calls Memory" |
| Shadows and glow | shadows off below graphics quality 4; small and neon parts cast none; glow at most about a sixth of an object's pixels | vault "Art Budgets - Triangles Draw Calls Memory" |
| Today's shafts | 6 shafts of 28 segments × 16 studs: a 448-stud face, 672 parts | project note "Shaft Technology" |

### Open choices the research raises for Phase 2

- **Spawn on the plot or in front of the face?** See "The one problem" above. Both requirements are hard rules in the brief.
- **Floor rings under stalls or not?** The genre marks stalls with glowing floor rings (Steal An Egg, Throw Food, Break and Steal, Max's game). One production game in the vault removed its rings because players read the object, not the floor ("Level Design for Roblox", "Lobby and Hub Design"). Test both on a phone.
- **A real hub or a service strip?** The brief asks for a hub with seven services and a viewing spot. Most games here use a strip instead. A hub that sits on the dive-return path could be both.

---

## 8. Map notes per game

Grouped by type. Image names refer to files in `refs/<folder>/`. "Estimate" means measured against a 5-stud avatar in an image; "guess" means not visible.

### A. Lanes and canyons with plots (the closest loops)

#### A1. Throw Food For Animals — 8/10

**Why it matters:** the closest loop to ours, and the game that started the "X For Animals" wave. Throw food to lure animals out of zones, keep them on your plot for cash, train throw power. Distance does the job that depth does for us.
**Numbers:** 136,779 playing · peak 2,420,128 (RoTrends) · created 2026-09-18 · 5 per server · 94.0%.
**Images:** partial. 14 in `refs/throw-food-for-animals/` (icon, 5 gallery, 8 video images). The lane and the plots are visible; how the plots sit and what you see at spawn are not.

| Checklist | What the images show |
|---|---|
| Plots | 5 (server size). Square plots with chunky stud-brick fences, giant animals inside, an entry gate with two posts, and a capacity upgrade sign on the fence (yt_06). |
| Arrangement | Two parts. A base area on lime checker floor, walled by a tall brown checker cliff with a grass-drip top, holds the plots, pull-up trainers and stalls (yt_03, yt_05, yt_07). One long straight throwing lane runs between tall checker cliffs from a dashed throw line (thumb_03). The wiki lists 17 areas (a video card says 15, probably an older version): the first starts 5 studs past the line, then a new area every 168 studs at first, with wider steps later, out to about 6,200 studs. How the plots sit next to the throw line is not shown (guess: the base area wraps the start of the lane). |
| Hub | None. A SELL stall with a red dashed floor ring, a shop stall, trainers and a coin pad stand among the plots (yt_03). |
| Spawn view | Not captured. |
| Spawn to first action | Unknown. If spawn is near the throw line, about 3-6 s to the first throw (guess). The first area starts 5 studs past the line (wiki). |
| Landmarks | The lane itself: two cliff walls and a white centre line pointing at the horizon. Giant animals above the fences. Each zone has its own dressing (block trees, palms and water, a castle district later, yt_08). |
| Sightlines | From the throw line the walls meet at one vanishing point and every zone stacks down the middle (thumb_03, yt_01). The long view promises rarer zones. In the base area the cliff wall closes the view. |
| Thumbnail angle | thumb_01 is a side-on cross-section of stepped zone blocks (grass, sand, lava, purple) with the food's arc landing by a rare animal: one image explains the loop. thumb_03 looks over the shoulder down the lane. The rest are throws at big animals on a checker field. |
| Scale and walking | Plots about 40 studs wide; lane about 40-60 studs wide (estimates). The lane is never walked: the camera follows the food (yt_01, yt_02). |
| Props | Base area low to medium (fences, stalls, trainers, animals). Lane medium (block trees, cacti, rocks, palms along the edges), denser in later zones. |
| Terrain or meshes | Parts with stud and checker textures; voxel meshes for animals. No Terrain seen. |
| Light, sky, grade | Bright day, blue sky, very saturated lime, brown and yellow. A night look exists (navy sky, lanterns, glowing gate posts; yt_05, yt_06), and an event sky tints the lane pink-purple (yt_02). |
| Mobile performance | Inferred: simple Parts and repeated trees and cliff pieces. The far lane is only seen in flight, so it can stream in or use simpler models. 5-player servers keep plot counts low. |
| Social layout | No stealing seen. Neighbours' plots full of giant animals and name tags with cash per second do the showing off (yt_03). The wiki speaks of one lane, so players probably share it (guess). |

**Take:** progress on one readable axis, with stated distances · the camera travels the distance (our dive camera) · the first reward zone right at the action point · the capacity sign on the plot fence · grass-drip cliff tops read as stylised strata · a side-on cross-section explains the loop in one picture.
**Avoid:** plots and services on one floor with no focal point · a base boxed in by plain walls · night lighting that darkens the palette · a generic look (clones of this map are sold openly; two videos of a clone were left out of this study).

#### A2. Throw a Seed — 8/10

**Why it matters:** rising fast. Throw a seed down a canyon; every zone it passes raises luck; plants earn in your garden; train on pull-up bars. Its canyon is the nearest thing to our Twin Canyon idea.
**Numbers:** 27,264 playing · peak 170,852 (RoTrends) · created 2026-11-07 · 5 per server · 93.9%.
**Images:** partial. 21 in `refs/throw-a-seed/` (icon, 5 gallery, 5 video thumbnails, 10 frames). Spawn view and canyon seen; only one garden seen.

| Checklist | What the images show |
|---|---|
| Plots | 5 expected (server size), one seen. Each garden looks like a walled pocket at the canyon head: checker-dirt terraces on three sides with planting spots on them, a pull-up bar on a yellow pad, an upgrade board and wooden fences (yt_04_f2). Garden count and borders not visible. |
| Arrangement | One long, straight canyon is the spine: green floor, terraced checker-dirt walls with blocky grass caps, running to the horizon, in colour bands by zone (meadow green, autumn orange, sand, lava, crystal purple; 15 zones per the game page). Gardens and stalls sit at the canyon head facing down it (inferred from yt_05_f1). Side by side or along the rims: not visible. |
| Hub | Shared stalls at the canyon head: a seed stall, a sell stall with a dashed ring, three leaderboards (strength, earnings, luck) beside a pull-up station, picket fences, lanterns (yt_02_f1, yt_02_f3, yt_04_f2). A stone ramp leads up out of it (purpose unknown). Stalls about 20-40 studs apart (estimate). |
| Spawn view | A forcefield bubble at your garden mouth: a wooden stall on the left, the purple pull-up bar and its yellow pad on the right, and the canyon straight ahead to the horizon with other players and giant plants along it (yt_05_f1). |
| Spawn to first action | About 1 s: the bar's pad is about 10 studs from the spawn bubble. First throw about 2-4 s more (estimate; the throw spot is not seen). |
| Landmarks | The canyon itself, with giant voxel trees standing where seeds landed. Tiered pull-up bars (wood, purple stone, blue crystal, gold, obsidian) are colourful mid-height markers. No tall built landmark. |
| Sightlines | Strong one-point perspective: two stalls frame a gateway into the canyon (yt_05_f1). The terraces hide the outside world. Red ground chevrons and a waypoint guide new players forward (yt_04_f1). |
| Thumbnail angle | thumb_02 is a side-on cutaway: the zones as coloured blocks in a row, the seed's arc landing on a giant tree with its cash per second. One image explains the whole progression. thumb_03 and thumb_04 look over the shoulder down the canyon. Two others show a flat checker field. |
| Scale and walking | The garden pocket is compact: stalls, bar and board within about 20-40 studs. The canyon is very long but never walked; the seed travels it. Floor about 60-100 studs wide (guess). |
| Props | Medium-high on the walls (block trees, mushrooms, flowers in a steady rhythm); low on the floor, which stays open for throws and grown plants. |
| Terrain or meshes | Parts and meshes in a voxel style. No Terrain. |
| Light, sky, grade | Bright midday, pale blue sky, saturated lime against warm brown checker dirt, soft shadows, light bloom on glowing bars and pads. No fog. |
| Mobile performance | Not checkable from images. Helpful: repeated chunky modules, an open floor, few lights. Phone footage runs (yt_03 frames). A canyon this long needs streaming or simpler distant terraces (guess). |
| Social layout | Everyone throws down the same canyon, so each giant plant is public. Leaderboards stand in the shared hub. No stealing found. Whether you can see other gardens from yours: not visible. |

**Take:** the progression axis is the main sightline · colour bands along the axis · terraced walls as display shelves · a spawn framed by two near objects · a cutaway thumbnail · the first action a few studs from spawn on a coloured pad · short walks, long payoff · one voxel kit, read as designed.
**Avoid:** nothing tall marks the hub or a garden · giant plants could clutter the shared lane (guess) · flat-field thumbnails that say nothing about the place · garden ownership is hard to read.

#### A3. Max's reference game (unnamed) — 7/10

**Why it matters:** Max's own pick, in the same look as our Candy style.
**Images:** partial. 4 screenshots from Max in `refs/max-supplied/`. ref_03 is shop UI, not world.
**Which game?** Unknown. The UI matches Throw Food For Animals closely (basket shop button, book index, muscle stat, fence capacity sign, SELL stall with a dashed ring). In ref_04 the HUD has a Monsters button, a claim pad mentions a bigger friend, and a player on the glowing strip holds a red rope. So it may be Throw a Friend for Monsters, which I dropped from the deep study as a duplicate format (guess; Max can confirm).

| Checklist | What the images show |
|---|---|
| Plots | Fenced pens (brown rail fences on lime checker) with tall glowing voxel creatures and name and cash labels, a capacity sign on the fence, and a glowing claim pad with a yellow mat in front (ref_02, ref_04). At least 3 in a row along one side; total unknown. |
| Arrangement | A rectangular basin with a lime checker floor, walled on every side by stepped checker-dirt terraces with grass tops and block trees on each rim (ref_04). Pens along one long side; a glowing orange-yellow checker strip along the other, leading to a pink and blue pad or portal at the far end (purpose not visible; maybe the throw runway, guess). Open grass between. |
| Hub | Not seen as a hub. A red-white SELL stall with a dashed floor ring (ref_01); a blue-white friends stall with a cyan ring and pad (ref_02). |
| Spawn view | Not captured. |
| Spawn to first action | Unknown. |
| Landmarks | The glowing strip (the strongest line in view), the far pad, giant glowing creatures, rows of block trees on the rims. |
| Sightlines | Looking down the basin, the glowing strip leads the eye to the far end, and the terraces stack into a skyline of trees. A leading-lines composition. |
| Thumbnail angle | Not a store image. ref_04 (camera behind the avatar, looking down the basin) is a strong hero angle to study. |
| Scale and walking | Basin about 150-250 studs wide, pens about 40-60 studs wide, strip about 15-20 studs wide (estimates). |
| Props | Low on the floor; medium on the rims. |
| Terrain or meshes | Parts with stud and checker textures, voxel creatures. No Terrain seen. |
| Light, sky, grade | A deep navy night sky over a brightly lit scene: high ambient light keeps the floor bright, with strong bloom on creatures and pads and a saturated candy palette (ref_04). ref_01 and ref_02 look day-bright. |
| Mobile performance | Inferred: repeated trees and wall pieces draw cheaply; bloom and many glowing creatures could cost frames on phones. |
| Social layout | Other players' names and cash tags float over their creatures (ref_04); a friends cash bonus button. Plots sit in one visible row. No stealing cue. |

**Take:** stepped terrace walls turn a boundary into a skyline and read as strata · a glowing path as the leading line · a night sky with high ambient light and bloom stays readable · a capacity sign and claim pad per plot · stall-and-ring service points.
**Avoid:** heavy bloom washes out labels (ref_02) · tags overlap at a distance (ref_04) · open grass that looks unused (guess).

### B. Plots facing a shared spine (steal and run-out games)

#### B1. Steal a Brainrot — 8/10

**Why it matters:** the template of the steal wave: buy creatures, steal them from other players' bases, rebirth. The mature reference for rows of plots.
**Numbers:** 39,166 playing · peak 25,800,128 (RoTrends) · created 2025-05-16 · 8 per server · 85.1%.
**Images:** good. 15 in `refs/steal-a-brainrot/` (icon, 6 gallery, 8 video frames).

| Checklist | What the images show |
|---|---|
| Plots | 8 bases (server size; a guide agrees). Grey garage-like buildings with white window bands and 1-3 floors unlocked by rebirth (wiki). A wooden nameplate on the roof edge, red laser bars across the door as the lock (60 s, wiki), and a green collect pad in front (yt_01, yt_03, yt_07). Skins recolour the building (thumb_04, thumb_05). |
| Arrangement | A long rectangular arena. A red carpet (the conveyor) runs down the middle from a cave at one end; creatures walk out of the cave and down the carpet (wiki). The bases face each other across the carpet in two rows (yt_01); 4 per side is a guess. A low dirt wall with a grass top encloses the arena. |
| Hub | None. The strips between each row and the carpet hold a coin shop stall, a colour machine, a top-steals board, a free spin wheel, a Robux shop stall and event stations (yt_02 to yt_06). |
| Spawn view | Your base front behind you, the carpet ahead with creatures walking along it, the opposite row beyond (yt_03, yt_05). |
| Spawn to first action | About 3-5 s (estimate): the carpet is 30-50 studs from your door, and the first goal is to buy the cheapest creature (yt_05). |
| Landmarks | The carpet (a bright stripe down the middle), the cave at its end, multi-floor bases with nameplates, the spin wheel. Events recolour or multiply the carpet (wiki). |
| Sightlines | From any door you see the carpet and the opposite row. Along the carpet you see the cave, the shops and every base (yt_01). Every base is visible from every other. |
| Thumbnail angle | A creature at ground level on the carpet with its name, rarity and cash in big text, a player beside it, base fronts behind. Two show a red three-floor base with its nameplate and pad. Real map pieces appear in the store art. |
| Scale and walking | Base fronts about 40-50 studs; carpet 16-20 studs wide; door to carpet 30-50 studs; across to the opposite base 120-180 studs (8-11 s); arena about 350-450 studs long (estimates). |
| Props | Very low: open stud grass, the carpet, the bases and a few service props in the middle strips. |
| Terrain or meshes | Parts with stud textures; voxel creatures. No Terrain. |
| Light, sky, grade | Flat bright daylight, cyan sky, simple cartoon clouds, almost no shadows, plain saturated colours. Events change the mood (an event countdown banner in yt_05). |
| Mobile performance | Inferred: few unique props, flat lighting, simple Parts, an enclosed arena; walking creatures are the main cost. The 25.8 M peak suggests it runs on low-end phones. |
| Social layout | Built for theft. All bases face one carpet, so you pass every door on every trip and can see who is home. The lock and its timer make defence visible. Taller bases show wealth across the arena. Outbidding a creature on its way to someone's base (at 150% of its price, wiki) happens on the carpet, in public. |

**Take:** one shared spine that every plot faces · bases that grow taller · the lock and collect pad at the door, facing the spine · services between the plots and the spine · the source at one end of the spine · recolour the spine for events.
**Avoid:** bland, generic grey boxes · small nameplates · identical buildings · empty floor between the rows (guess).

#### B2. Steal An Egg — 7/10

**Why it matters:** the biggest game in the wave right now. Steal eggs from guardians and other players, hatch them into pets that earn in your pen, train speed on a treadmill. The top reference for pens and visible theft.
**Numbers:** 499,184 playing · peak 14,293,524 (RoTrends) · created 2026-07-25 · 7 per server · 91.2%.
**Images:** partial. 13 in `refs/steal-an-egg/` (icon, 4 gallery, 8 video frames). No image shows more than about 3 pens at once. The wiki's biome images were refused to scripted requests (HTTP 403).

| Checklist | What the images show |
|---|---|
| Plots | 7 pens (server size). Open square pens with orange-brown rail fences on lime stud grass, a hatch pedestal, pets inside (many of them giant), and a treadmill just outside the fence with a floating upgrade sign (yt_04, yt_06). Neighbours share fence lines (yt_02, yt_03). Full count and order unconfirmed. |
| Arrangement | Pens side by side along a tall tan checker wall with a lime top band (yt_01, yt_02). In front of them: an open strip of grass with the shops, then a red line with the words SAFE ZONE painted on the ground (yt_04, yt_05). The wiki says each biome lies farther from the base than the last, so the speed-gated biomes run outward past the line. That they form one track is a guess. |
| Hub | No plaza. Services along the strip: a trails shop table on a glowing yellow ring, a striped SELL stall, a fuse machine, a free chest and a money leaderboard on the wall (yt_05, yt_06, yt_08). A service strip, not a place. |
| Spawn view | Not captured. The vault teardown and early frames suggest your empty pen, the treadmill, neighbours' giant pets and the wall (yt_03). |
| Spawn to first action | Treadmill about 1-2 s (10-15 studs from the pen). First egg about 5-10 s (guess): the safe line is about 50-70 studs from the pen (yt_04). |
| Landmarks | The collection: giant voxel pets tower over the fences and the wall and mark rich players' pens from far away (yt_01, yt_03). No built landmark. |
| Sightlines | From a pen you look across the strip to the safe line, with pens and pets on both sides; the wall closes the view behind. Whether the far biomes are visible from the base: not shown. |
| Thumbnail angle | Icon and all 4 gallery images are painted character art: a player carrying a giant egg past a sleeping or chasing guardian on biome floors (sand, desert, grass, snow, purple). Never the map. |
| Scale and walking | Pen about 35-45 studs wide; pen to treadmill 10-15 studs; pen to safe line 50-70 studs (3-4.5 s). Biome distances unknown. |
| Props | Low: flat grass, fences, treadmills, a few stalls. The pets are the dressing. |
| Terrain or meshes | Parts with stud and checker textures; voxel meshes for pets and machines. No Terrain. |
| Light, sky, grade | Bright midday, saturated blue sky, very saturated lime ground, warm tan walls, soft shadows, no fog. A moon icon with a countdown in the HUD suggests a night or weather cycle (guess). |
| Mobile performance | Inferred: flat floors, few unique props, tall walls that cut long views. The risk is many large animated pets per pen; the vault teardown suggests capping visible pets and using simpler far models. |
| Social layout | Built for theft. Open, adjacent pens; giant pets act as wealth billboards; the safe line separates the base strip from the guardians' biomes. 7-player servers keep every pen within one screen of travel (vault teardown). Other bases are visible from yours. |

**Take:** the first action inside the plot · rules written on the ground · the collection as a status billboard · progress as distance from home · services as open stalls in the strip players already cross · the next purchase shown at the station.
**Avoid:** no skyline landmark · store art that never shows the world · pens clogged by giant glowing pets · long, uniform walls.

#### B3. Break and Steal an Egg — 7.5/10

**Why it matters:** the nearest steal variant to digging. Break eggs with an upgradable pickaxe to free animals, escape the guards, place them in your base for cash.
**Numbers:** 41,628 playing · peak 1,306,712 (RoTrends) · created 2026-09-05 · 7 per server · 96.8%.
**Images:** partial. 13 in `refs/break-and-steal-an-egg/` (icon, 4 gallery, 8 video frames).

| Checklist | What the images show |
|---|---|
| Plots | 7 bases (server size). Fenced pens with a treadmill on a raised wooden platform, an upgrade sign, animals inside, and a floating house marker over your own pen (yt_01, yt_02, yt_03, yt_08). |
| Arrangement | Bases in a row at the back of the map, just behind a red line with the word Safe lettered on the grass (yt_01, yt_02). Past the line, one long corridor between tall pink-red brick walls runs straight out through difficulty zones: Easy (rows of eggs, a giant chicken), Desert (a giant sphinx), Snowy, then lavender crystal zones and Inferno (yt_04 to yt_07; names from the HUD). From the base strip the corridor is visible far into the distance. |
| Hub | No plaza. Services stand on the safe line: pickaxe and trails stalls with striped awnings on glowing rings, a merge machine and a free chest. A wooden board spans the corridor at the line with a countdown to a rare egg (yt_01). |
| Spawn view | Probably the early-game frame (guess): lime floor, the pickaxe shop on the left with arrows, neighbours' pens on the right, the brick wall and the countdown board ahead (yt_03). |
| Spawn to first action | About 4-8 s (guess). Arrows lead to the pickaxe shop (yt_03); a phone player hits an egg just past the red line (yt_04). Pen to line about 40-60 studs. |
| Landmarks | The countdown board across the corridor, giant guardians visible down the corridor, the tall brick walls, colourful zone dressing in the distance. |
| Sightlines | Strong. From your pen you look straight down the corridor, over the safe line, at the first zone's eggs and guardian, with farther zone colours behind (yt_01). The shops sit on the same line of sight. |
| Thumbnail angle | Painted art: a player swinging an oversized pickaxe at a giant egg next to a guardian, in painted arenas that do not match the in-game look. |
| Scale and walking | Pen about 30-40 studs; pen to line 40-60 studs (3-4 s); corridor about 120-200 studs wide, walls 30-50 studs tall (estimates). Zone lengths unknown. |
| Props | Low in the base strip; medium in the zones (rows of eggs, trees, cacti, crystals, guardians). |
| Terrain or meshes | Parts with stud textures; voxel meshes. No Terrain. |
| Light, sky, grade | Bright day, saturated lime floor, warm brick walls. Later zones shift the palette (lavender floor, purple crystals, snow). An event icon with a countdown in the HUD (guess: Halloween). |
| Mobile performance | Inferred: a flat floor, plain walls, few unique props, and one corridor that limits the view to one direction. The footage includes phone play (touch buttons in yt_04, yt_05). |
| Social layout | Open bases side by side behind one safe line, so every steal happens in full view of the row. The base marker and the countdown board pull everyone to the same spot; guards chase you back toward the line. |

**Take:** face every base down one corridor · put shops on the line players cross most · a countdown board across the path works as a landmark and an appointment · rules on the ground · zones end to end, each with its own colour and a giant guardian · the treadmill raised on a platform in the pen.
**Avoid:** tall plain brick walls · a flat base strip with no framing · painted store art that does not match the game · name tags piling up over the pens.

#### B4. Escape Tsunami For Brainrots! — 7.5/10

**Why it matters:** the same out-and-back shape as our trip down the shaft and back up: run out for creatures and back to base before the wave, then buy more base slots.
**Numbers:** 2,644 playing · peak 4,985,942 (RoTrends) · created 2025-12-15 · 8 per server · 83.1%.
**Images:** good. 20 in `refs/escape-tsunami-for-brainrots/` (icon, 5 gallery, 5 video thumbnails, 9 frames).

| Checklist | What the images show |
|---|---|
| Plots | 8 bases expected (server size); several seen. Multi-floor open shelf frames with ladders, rows of slot pads and creatures with income labels, lined up at the start of the corridor (yt_02_f3, yt_05_f3, yt_03, yt_04). A sign with a button next to each base buys more slots (wiki); one base is 3 floors tall (yt_04); skins change the look (wiki). |
| Arrangement | One long, straight corridor: green floor, salmon and orange stud walls with green caps (thumb_03). Bases and stalls at the start. Rarity areas follow one after another away from the base (wiki: 12 areas, Common to Celestial, with a tower at the end), separated by sunken gaps where players hide from waves, plus VIP pockets in the walls. Waves come from the far end toward the bases. |
| Hub | Between the bases and the first area: an upgrade shop, a merchant, a wave machine, spawn machines and a trading plaza (yt_02_f3, yt_03_f2; wiki). A raised step and an orange strip separate the hub from the first area. |
| Spawn view | Assembled from frames that look back at the bases (not seen directly): your base and the neighbours, the stalls in front, then the step down into the first area and the corridor beyond. |
| Spawn to first action | About 2-3 s: the first area starts right past the stalls (20-40 studs, estimate). Guides disagree on the exact distance. |
| Landmarks | The wave itself, a huge coloured wall with a face, is both landmark and icon. Neon-trimmed upgraded bases stand out in the row. No tall built landmark. |
| Sightlines | One axis: from the base you look down the whole corridor toward the incoming waves. The step edges show the safe gaps one after another (thumb_03). |
| Thumbnail angle | A player running at the camera holding a creature overhead, with the wave behind, inside the corridor. thumb_03 looks straight down the corridor from high up: steps, side walls and three waves in a row. The whole map in one image. |
| Scale and walking | The corridor is very long (12 areas; farther means rarer); speed upgrades shorten the run. The base row and hub are compact. Guides claim about 700 m from base to the last area (unverified). |
| Props | Very low: bare floors and walls and a few stalls. The detail lives in the bases and creatures. |
| Terrain or meshes | Parts with the default stud texture; voxel creatures. No Terrain. |
| Light, sky, grade | Flat bright daylight, minimal shadows, saturated primary colours; neon trims on upgraded bases. Event maps recolour everything (wiki). |
| Mobile performance | Probably the cheapest map studied: flat lanes, plain walls, no foliage. The wave is the main moving geometry. |
| Social layout | Bases side by side facing one corridor, so everyone sees everyone's base. All players share one lane and one wave. A carried creature drops where you are caught (wiki); whether others can pick it up is unconfirmed. A trading plaza and base skins drive showing off. |

**Take:** farther means rarer, along one straight axis · safe gaps at regular intervals give a rhythm of risk and rest (for us: ledges or den alcoves) · bases form a starting line facing the action · the threat is visible from the base · one high-angle thumbnail down the lane shows the whole game · base upgrades add height.
**Avoid:** bare default parts and empty floors · no landmark apart from the wave · a long, slow run at starting speed · a row of similar shelf frames whose identity comes only from paid skins.

### C. Plot showcases

#### C1. Plants & Brainrots — 8/10

**Why it matters:** Plants vs Brainrots under its new title. Plants on your island fight walking creatures, which then join your collection and earn cash. The second huge plot-layout reference next to Grow a Garden.
**Numbers:** 1,907 playing · peak 8,755,332 (RoTrends) · created 2025-08-01 · 5 per server · 94.8%.
**Images:** partial. 26 in `refs/plants-and-brainrots/` (icon, 10 gallery, 15 video images). Many island views; no view of the whole server. Some frames are old (one shows a PC clock dated 2025-10-14). The wiki's map images were refused (HTTP 403).

| Checklist | What the images show |
|---|---|
| Plots | 6 islands per server, but a server holds 5 players, so one island is always empty (wiki "Player Island" page; server size 5). Each island holds the whole loop: a lawn of 7 rows of 9 tiles (the first row is free, the rest are bought, wiki), a creature lane that starts at a gate building, a sand platform of podiums where creatures earn (more slots on green price pads), and the island's own seed, gear and sell stalls with restock timers (yt_04, yt_05, yt_09, yt_10, yt_12). |
| Arrangement | Open water channels separate the islands. From your podium row you look across the water at a neighbour's (yt_07, yt_11), and a video caption mentions a bridge near your island (yt_13). A central island sits in the middle (wiki). Ring or two facing rows: not confirmed (guess: a ring). On an island the axis runs: gate, lanes over the lawn, a walkway with one red lawnmower per row, then the podium platform, with the stalls at the walkway ends (yt_02, yt_03, yt_04). |
| Hub | The central island, reached through a portal you pay to unlock (the wiki says 10,000,000 in-game cash, a guide says 1,000,000; unconfirmed). It holds the event machines and daily rewards. Early play needs no hub: every island has its own shops, and HUD buttons jump to seeds, garden and sell. |
| Spawn view | Your empty tilled rows underfoot. A centre strip and a dark checker lane lead to the gate with a boss countdown billboard about 60-80 studs ahead (estimate). A display case on the left, a grow-all machine on the right, neighbour islands and mesas beyond (yt_01). |
| Spawn to first action | About 5-10 s (estimate). An on-screen line tells you to buy your first plant. The seed stall is 15-35 studs away (1-2 s), then the shop screen and planting on a nearby tile. |
| Landmarks | Each island's gate: a dark arch with a big billboard (boss and luck timers), later with two glowing portal doors (yt_01, yt_02, yt_04, yt_06). Giant stepped mesas frame the horizon (yt_05, yt_08, yt_09). Smaller anchors: stalls with floating timers, the lawnmower column, wheelbarrows, picket fences. Biome skins add themed dressing (yt_14). |
| Sightlines | From spawn and the walkway you look straight down the lanes to the gate, which closes the axis and shows live information. From the podium platform you look across the water at neighbours' collections, readable thanks to their labels (yt_11). The mesas close every long view. |
| Thumbnail angle | Rendered key art: one creature facing one plant on a lavender podium, low and close, with an HP bar or a huge cash number. Only thumb_09 raises the camera to show the walkway, lawn and lane. The store art sells creatures and fights, never the island. |
| Scale and walking | Rows about 8-10 studs wide (7 rows: 60-70 studs); walkway to gate 60-75 studs; gate 30-40 studs tall; island about 100-150 studs long (6-9 s); water channel to a neighbour about 75-125 studs (low confidence). |
| Props | Medium to high on the island (plants in every tile, podiums, stalls, lawnmowers, fences, machines), rising sharply late in the game. Almost none between islands. A few huge mesas at the edges. |
| Terrain or meshes | Parts with stud textures; voxel creatures and plants. The mesas are stepped blocks, not Terrain. The water is a flat surface (Terrain or a part: unclear). |
| Light, sky, grade | Bright midday, saturated cyan sky, big white clouds, no visible fog. Local colour does the zoning: green lawn, brown unbought rows, lavender and navy lane and podiums, cream walkway, sand platform, cyan water. Biome skins swap the palette per island. |
| Mobile performance | Not measurable. Signs: a 5-player cap, flat stud materials, no visible fog or post effects, a compact HUD. A phone capture runs the same world (yt_10). |
| Social layout | No stealing; it is player against the world. Neighbours' podium rows and plants face you across narrow water, with labels, so collections are shown off passively. Five players over six islands keeps plots apart. The central island gathers players for events. You see other bases all the time. |

**Take:** every plot is a complete loop within a few seconds' walk · the plot's axis ends at its own tall landmark with live information · plots separated by open gaps · one colour per job · progress shown as dull tiles with price pads that fill up · spawn facing the action with one short line · huge, simple silhouettes hide the world's edge cheaply.
**Avoid:** late-game clutter that buries the zoning · identical gates, so you cannot find your own plot · the busiest social space behind a paid unlock · store art that never shows the island.

#### C2. Grow a Garden — 6.5/10

**Why it matters:** the former number one (22.3 M peak), now fading and on none of Roblox's charts. Each player has a farm plot that earns while offline. The best-known plot layout in the genre.
**Numbers:** 13,030 playing · peak 22,346,725 (RoTrends) · created 2025-03-25 · 4 per server · 89.9%.
**Images:** partial. 34 in `refs/grow-a-garden/` (icon, 10 gallery, 7 video thumbnails, 16 frames). No overhead image: the wiki's aerial images were refused (HTTP 403).

| Checklist | What the images show |
|---|---|
| Plots | 4 gardens (wiki: 4, formerly 6 until the server size changed; server size 4). Each is a large rectangle with two long soil beds and a green walkway between, a wooden or chain-link fence and a nameplate sign (yt_04_f3). Expansions add soil at the back (wiki). |
| Arrangement | One large flat island; falling off respawns you at your garden (wiki). The wiki puts an event hub in the middle and shops at the sides. Garden positions are not visible in any image (guess: two pairs facing each other across the central field). |
| Hub | A round raised stage in the middle with a wooden rim, event signs and a timer (yt_02_f1). Shops are open-air stalls, each with one awning colour and a big sign: seeds, sell, pet eggs, gear, mutations (yt_01_f2, yt_03_f2, yt_03_f3, yt_04_f3). Buttons at the top of the screen jump to seeds, garden and sell, which replaces most walking. |
| Spawn view | Your own garden (wiki): your empty beds, neighbours' gardens with giant crops, and the flat field with the stall row in the distance (yt_06, yt_04_f3). |
| Spawn to first action | 1-2 s with the seed button. On foot about 6-8 s: garden to stalls looks like well over 100 studs (yt_04_f3, estimate). |
| Landmarks | Nothing built. Players' giant crops become the landmarks (several times avatar height: thumb_08, thumb_10, yt_05), plus temporary event builds (yt_04, yt_06_f2). |
| Sightlines | Completely open: flat ground and low fences, so you see every garden and the stall row from anywhere (yt_04_f3). Stall signs read from far away. No framing: the eye goes to whichever crop is biggest. |
| Thumbnail angle | Eye-level close-ups of one giant crop on a soil bed with an avatar for scale; one before/after split; one trading shot. The map never appears. |
| Scale and walking | Gardens about 60-80 studs long (guess); a wide, empty field between the gardens and the shops. |
| Props | Very low on shared ground; extremely high inside gardens (crops, sprinklers, decorations), so the density is player-made. |
| Terrain or meshes | A flat baseplate with the default stud texture, simple stalls and fences, blocky crops. No Terrain. |
| Light, sky, grade | Bright midday, light cyan sky, very saturated green, mild shadows. Weather and events change the grade (wiki). |
| Mobile performance | Minimal shared geometry leaves the budget to player crops; 4-player servers cap how many gardens draw. Risk (wiki trivia): crops can grow large enough to cover the map. |
| Social layout | Every garden is visible and walkable from everywhere, so giant crops are public flexes. The event stage gathers players; there is a friend boost and trading stalls. No base stealing in the core loop. |

**Take:** an open sightline to every plot · shortcut buttons for the three core stops, for phones · stalls readable by one awning colour and one big sign · cheap shared geometry · a small avatar next to a giant reward in every thumbnail · a central event stage in view of every plot.
**Avoid:** no landmark · a default baseplate that looks unfinished · long empty walks (the reason the shortcut buttons exist) · player clutter that swamps the map · store art that builds no sense of place.

### D. Dig and drill games

#### D1. Dig For Eggs — 5/10

**Why it matters:** the live "Dig for..." game of the egg wave. Dig up buried eggs, hatch pets that earn, train strength for better shovels, expand your plot. Its mix of plot, digging and pets is the closest to ours.
**Numbers:** 1,019 playing · peak 29,393 (RoTrends) · created 2026-09-03 · 6 per server · 90.8%.
**Images:** partial. 13 in `refs/dig-for-eggs/` (icon, 3 gallery, 9 video images). No Fandom wiki exists.

| Checklist | What the images show |
|---|---|
| Plots | 6 (server size). A fenced yard of green studs with a low wooden rail fence. A big yellow name arch with the owner's avatar headshot spans the entrance; a dirt bed with a yellow border sits just inside; dark-blue upgrade boards stand by the entrance; pets roam loose with income labels (yt_01-03, yt_05, yt_06). The plot levels up (yt_04). |
| Arrangement | Plots side by side, entrances and boards facing a shared path (yt_07, with a floating house marker over your own plot). Plot signboards line the far edge of a flat brown dig field (yt_04), so the plots probably face the dig site (guess). The sea is close behind the plots (yt_03). Plot count and exact layout not visible. |
| Hub | None seen. Three HUD buttons teleport to the stops: plot, sell and dig site; underground, the dig site button becomes a surface button (yt_08). The dig site is a flat brown studded field where each player digs a rectangular pit (yt_04). Underground, the shaft passes named block layers with hit-point counters (yt_08, yt_09). The sell area was not seen. |
| Spawn view | Probably your own plot entrance (guess): your name arch overhead, the dirt bed with a pink guide arrow, upgrade boards on both sides, neighbours' fences and the sea (yt_01-03). |
| Spawn to first action | About 1-3 s (estimate): a pink arrow points at the bed 10-15 studs inside the entrance (yt_01). The dig site is one teleport away; the walking distance is unknown. |
| Landmarks | Only the per-plot name arch and the floating house marker. No landmark at world scale. |
| Sightlines | From the entrance you look past the arch along the plot row and out to sea. Nothing on the surface pulls the eye toward the dig site; the teleport replaces a sightline. |
| Thumbnail angle | Key art only: an avatar shovelling toward a glowing crowned egg; a cross-section burrow with the avatar and the egg in separate pockets; a first-person shovel breaking a voxel dirt wall. Neither the plot nor the dig site appears. |
| Scale and walking | The name arch is about 15 studs tall and 20 wide; the bed about 20 × 10 studs; fences about one avatar tall. Plot size and plot-to-dig-site distance not visible. |
| Props | Low: fences, the arch, 2-4 boards, a bed, roaming pets. The dig field is empty. |
| Terrain or meshes | Parts on a studded baseplate. Digging removes stud-textured cubes in a grid. No Terrain. |
| Light, sky, grade | Plain daylight, a pale sky gradient, flat low-contrast light, default stud textures. The yellow and dark-blue boards give most of the colour. Underground layers switch to strong colours (purple and gold crystal tunnels, yt_08, yt_09). |
| Mobile performance | A very light scene: few props, default materials, teleports instead of long walks. A portrait phone stream runs it (yt_07-09). |
| Social layout | No stealing seen. Low fences show neighbours' pets and names; the shared dig field shows other players digging. Other bases are visible but you cannot interact with them. |

**Take:** the owner's name and avatar on a big arch over each plot · upgrade boards at the plot entrance, where players return with loot · 2-3 named shortcut buttons, with the dig button turning into a way back up underground · pets roaming inside low fences · a name and block strength for each layer, so depth reads as progress.
**Avoid:** a default baseplate, flat light and no landmark (it looks nothing like its thumbnails) · a flat, featureless dig field that hides the layers · teleports instead of a readable path · plots identical except for the name.

#### D2. Dig to Earth's CORE! — 7/10

**Why it matters:** a seed game, now faded. Dig down through layers, upgrade pickaxes, hatch pets that boost digging, travel between worlds. The biggest layered dig-down game here by visits.
**Numbers:** 148 playing · peak 60,068 (RoTrends) · created 2025-03-31 · 12 per server · 95.5%.
**Images:** partial. 20 in `refs/dig-to-earths-core/` (icon, 6 gallery, 13 video frames). No Fandom wiki exists.

| Checklist | What the images show |
|---|---|
| Plots | None. 12-player servers share one hub plaza and one giant dig pit per world. |
| Arrangement | The hub plaza (spawn) on one side, and a giant square dirt pit right beside it, bordered by a grey stone path (yt_01 near top-down, yt_02). Further worlds sit behind portal rings that need a number of wins (yt_08). |
| Hub | A grey stone plaza with booths: pickaxe shop, pack booth, an NPC helper, eggs on blue pads, and the pay-out spot where you land after reaching the bottom (yt_03-05, yt_12). A later crystal-cavern hub has a leaderboard and index and machine booths (yt_10). Pine trees and stepped orange-green hills surround it. |
| Spawn view | A grey stone path with an arrow and a big wooden sign about digging to the bottom, booths, pines, stepped hills, and a rock arch with a blue waterfall far away (yt_02); the plaza with booths (yt_03). |
| Spawn to first action | About 3-6 s (low confidence). The sign and the pit edge are 40-80 studs away (yt_01, yt_02); digging starts on the first click. |
| Landmarks | The big sign at the spawn path, the rock arch with a waterfall on the horizon, the world portal rings, an ice statue at the pit edge (yt_01). |
| Sightlines | The spawn path points at the sign and the pit; the waterfall arch anchors the far view. Underground, an on-screen depth ruler (layer colour bands and other players' heads) replaces sightlines. |
| Thumbnail angle | Key art about the action: a giant hole in a flat green baseplate seen from high up; first-person tool shots; before/after money comparisons. Never the hub. |
| Scale and walking | Pit edge about 100-200 studs from spawn (low confidence). Depth is counted in "M", a game unit, not studs. Plaza about 60-100 studs across (guess). |
| Props | Medium in the hub; low around the pit; themed props per world (cacti, candy trees, crystals). |
| Terrain or meshes | The diggable volume is a grid of textured cubes (yt_11, yt_13). Hills, trees and the arch are low-poly meshes. No Terrain. |
| Light, sky, grade | Bright daylight, cartoon clouds, very saturated greens and oranges. Underground, each layer is one saturated colour: red-brown dirt, grey stone, blue, lava near the bottom (yt_13, yt_06, yt_07). Worlds re-skin the palette (desert, candy). |
| Mobile performance | Phone captures show a heavy HUD over a light scene (yt_04). Per-player shafts in a cube grid and separate worlds limit what is loaded (inference). |
| Social layout | No bases and no stealing. Social play happens in the shared plaza (pets following players, a trophy shower on a win, yt_05) and in the shared pit, where the depth ruler shows everyone's depth as a race. A trade button. |

**Take:** the dig zone right beside spawn, pointed at by a giant sign · one signature colour per layer · a depth ruler with every player's head turns digging into a visible race · reaching the bottom pays out and returns you to the hub, a social moment · world portals with a visible requirement as goals you can see.
**Avoid:** no personal plot to own or show off · from the surface the pit is a flat brown square; the layers stay invisible until you are inside · booths crowding the plaza · a phone HUD that covers much of the screen · thumbnails that never show the world.

#### D3. Dig DEEPER for Brainrots! — 6/10

**Why it matters:** a seed game and a spring 2026 hit, now faded. Dig down into mines, find creatures in caves, upgrade power for bigger holes. The closest past hit to "dig down and find creatures".
**Numbers:** 81 playing · peak 56,912 (RoTrends) · created 2026-02-25 · 6 per server · 85.5%.
**Images:** partial. 18 in `refs/dig-deeper-for-brainrots/` (icon, 3 gallery, 14 video frames). No Fandom wiki exists.

| Checklist | What the images show |
|---|---|
| Plots | 6 (server size). Each base has a grey stud floor with two rows of white octagonal pedestals holding creatures. In front of each pedestal: a green collect pad with the cash and a yellow upgrade price pad. A runway down the centre; steel scaffold frames overhead, with ladders and blue stairs to an upper level; a cash multiplier pad on the floor (yt_01-04, yt_07, yt_10, yt_11, yt_14). Plot count not visible. |
| Arrangement | Bases side by side in a lobby zone (other bases' pedestal rows show in yt_01), next to the mine entrance (a dirt mound beside the upgrades stall, yt_12). Row or ring: not visible. |
| Hub | The lobby zone: pickaxe and upgrade stalls, a big black board with the mine-collapse countdown, a server-luck board, a machine booth (yt_06, yt_04, yt_10). The mine collapses and resets about every 10 minutes; a 30-second warning sends everyone back (yt_03). |
| Spawn view | The lobby near the bases, with an on-screen line telling you to equip your pickaxe and the collapse countdown at the top (opening frame of video cnq1QT4r1Z8, not saved). |
| Spawn to first action | Unknown; about 3-8 s (guess). The stalls and the mine edge sit beside the bases (yt_12). |
| Landmarks | Steel scaffolds over the bases, the black timer board, neon green walls. Underground, the on-screen depth bar takes over. No distant landmark. |
| Sightlines | Down each base runway between the pedestal rows; across to neighbouring bases; toward the timer board. Scaffolds and big creatures block longer views. |
| Thumbnail angle | All underground key art: a first-person golden pickaxe uncovering a creature in a dirt shaft or a stone tunnel; a cross-section of two dug tunnels with a rare creature in a side pocket. Neither the surface nor a base appears. |
| Scale and walking | Pedestals about 8 studs apart; runway about 12-15 studs wide; a base about 60-80 studs long (guess). |
| Props | Medium to high inside bases (pedestals, pads, signs, frames, stairs); stalls and boards in the lobby; the mine is empty until dug. |
| Terrain or meshes | Stud floors and a block-grid mine; steel frames from parts or meshes. No Terrain. |
| Light, sky, grade | Daylight over a lime-green floor, neon green accents, grey studs, black steel. Deep layers turn red and purple crystal (yt_13). Busy, high-contrast and somewhat harsh. |
| Mobile performance | The timed collapse resets the dug volume, which keeps the part count bounded (inference). The HUD has auto and slow toggles. |
| Social layout | Stealing exists: a steal prompt appears on another player's creature, while your own show a grab prompt (yt_05). Bases are open and next to each other and the mine. The timed collapse brings everyone back to the lobby at once. |

**Take:** a server-wide mine reset timer is a social beat and a performance tool in one · the money flow on the floor (a collect pad and an upgrade price in front of every slot) · slots stacked upward so a base grows without spreading · bases, shops and the mine entrance in one zone.
**Avoid:** a lime floor, neon green walls and grey studs that clash · scaffolds and huge creatures blocking sightlines · thumbnails that never show the surface · every base alike.

#### D4. Dig for Dinos! — 5/10

**Why it matters:** a seed game, nearly dead. Dig down through terrain to find baby dinos in caves without waking the dangerous ones. The closest concept to ours on paper, so it matters for originality as much as layout.
**Numbers:** 9 playing · peak 8,218 (RoTrends) · created 2026-04-26 · 5 per server · 93.7%.
**Images:** partial. 23 in `refs/dig-for-dinos/` (icon, 9 gallery, 13 video frames). No Fandom wiki exists.

| Checklist | What the images show |
|---|---|
| Plots | 5 (server size). The plot is a long lane: a grey path with a dark chevron strip, lined with fenced dino enclosures. Each enclosure unlocks on a green pad that shows a price and a rebirth requirement; empty pens carry empty-slot signs; dark stone arches span the path (yt_04, yt_05, yt_08, yt_09). Plot count not visible. |
| Arrangement | The plots seem to run side by side under a dark, arena-like wall (yt_04, yt_10). The mine is a large brown field at the end of a straight path; the tutorial sends you there (yt_01, yt_02). Exact layout not visible. |
| Hub | A strip with a daily spin wheel, a sell stall and an upgrade stall under striped awnings, a mutate sign and a yellow machine, on dark grey paving (yt_07, yt_12). HUD buttons for home, store and worlds. |
| Spawn view | The plot path with the straight route to the mine field ahead, tall stone arches on the horizon, spin and sell signs on the left (yt_01, yt_02). |
| Spawn to first action | About 5-10 s (guess). The mine field starts 30-60 studs ahead; the yellow target marker is 60-120 studs away (yt_01). |
| Landmarks | Tall dark stone arches over the paths and on the horizon, arena walls, the brown mine field with a target marker, floating icons that call you to feed dinos or boost cash. |
| Sightlines | The main axis is the straight path from plot to mine, framed by the arches (yt_01). The mine surface is a flat green field marked with bullseye rings (yt_03). |
| Thumbnail angle | Realistic rendered key art: a first-person pickaxe in a blue crystal cave facing a crystal-skeleton T-Rex; avatars at glowing cave mouths in rock cliffs; cross-section tunnels with a rare dino in a pocket; day-1 vs day-99 growth; a small hole vs a huge pit; a robot T-Rex behind a laser fence. No in-game map, and the art style does not match the game. |
| Scale and walking | Plot lane about 150-250 studs long (10-15 s end to end); enclosures about 30-40 studs wide; path 3-4 avatars wide. All low confidence. |
| Props | Medium: fences, signposts, pads, arches, flat-topped trees, floating icons; stalls in the hub; an empty mine field. |
| Terrain or meshes | Stone arches and walls from parts and meshes; a mine of block cubes (red blocks being dug in yt_11). No Terrain. |
| Light, sky, grade | Daylight with a hazy pale sky and a darker, more muted grade than the genre leaders: dark grey stone against greens. The mine zone looks overexposed (yt_11). |
| Mobile performance | The shared mine resets about once a minute (yt_03), which bounds the dug blocks (inference); an auto-dig toggle; 5-player servers. |
| Social layout | No stealing seen. Enclosures face a shared path, so passing players see neighbours' dinos and signs (yt_09). The shared mine reset brings players together. A likes-goal sign stands on the plot (yt_06). |

**Take:** first steps spelled out one short line at a time, always with a target · physical unlock pads along the plot, showing price and rebirth requirement · repeated arches over a path give rhythm and distance cues · floating world icons as calls to action.
**Avoid:** a long walk from plot to mine on every trip · key art in a style the game cannot deliver · dark, heavy stone and a muted grade · the originality traps listed in section 6 (crystal creature at a cave mouth, a shared mine field with zones, the cross-section "secret pocket" thumbnail).

#### D5. Drill to Earth's Core — 7/10

**Why it matters:** the most-played live dig-down game. Drill down through layers in an upgradable vehicle, fight monsters and loot dungeons. No plots. The main reference for descending through themed depths.
**Numbers:** 6,319 playing · peak 30,484 (RoTrends) · created 2026-02-25 · 20 per server · 92.2%.
**Images:** good. 23 in `refs/drill-to-earths-core/` (icon, 4 gallery, 5 video thumbnails, 13 frames). The wiki's lobby and layer images were refused (HTTP 403).

| Checklist | What the images show |
|---|---|
| Plots | None. 20-player servers. The lobby has 4 party stations: four pads under the play banner (yt_05_f1). Each party has a drill machine behind it and takes 1-8 players (wiki). |
| Arrangement | Hub and run. The lobby is a small town plaza with one straight stone road to a cave mouth in a grassy hill. Runs happen in a separate long, straight tunnel (wiki): the first is 100 km with 11 layers from grass to a glowing core, a track down the middle for the drill, small walls every 700 m to 1 km, a boss wall at the end of each layer and a rest-stop settlement at the start of each; later tunnels are 4 layers of 25 km. |
| Hub | The lobby: spawn in front of the leaderboard; a classes house on the left and a bank on the right as seen from spawn; a shop wagon with a restock timer near the portal; a chest shop by the leaderboard and ranking boards by the drill station (wiki); party pads with name and rank boards; a windmill on the hill. |
| Spawn view | A straight stone road to the play banner and its purple portal, the classes house on the left, the shop wagon and bank on the right, a windmill on the hill, low-poly trees; other players wear depth titles (yt_02_f1, yt_05_f1). |
| Spawn to first action | About 4-6 s to a party pad (60-90 studs, estimate), then up to 15 s of party setup (wiki) and a drive-in cutscene. First drilling about 25-40 s after joining (estimate). |
| Landmarks | The play banner over a purple-swirl cave mouth in a big green hill, dead centre at the end of the road, with a windmill on the hill as a second marker. In runs, a boss wall closes each layer and a settlement opens the next (the lava-lit town in yt_01_f1). |
| Sightlines | One axis: the road leads the eye straight to the portal; the buildings frame it like a street; the hill closes the view so nothing competes. In runs, the tunnel is a straight corridor and the drill always faces forward. |
| Thumbnail angle | Hero shots of the drill in a dark blue cave lit by its own orange glow; the Earth drawn as a monster with a track leading into its open mouth, so the goal itself is the landmark; one armour and loot shot. The lobby never appears. |
| Scale and walking | Lobby plaza about 100 × 100 studs (guess). Runs are vehicle travel over kilometres of tunnel (depth readouts of 23-32 km in frames); players walk only on the drill deck, in rest stops and in side dungeons. |
| Props | Lobby medium (houses, stalls, boards, flower pots, trees). Runs sparse, dense at settlements and structures (wiki). |
| Terrain or meshes | Smooth low-poly meshes and parts in a storybook style rather than voxel. No Terrain recognisable. |
| Light, sky, grade | Lobby: bright midday, blue sky, saturated greens, warm roofs. Runs: dark caves with one strong coloured light per layer (lava orange-red, void purple, crystal cyan) and high contrast, so depth is told by light colour. |
| Mobile performance | After each 100 km boss wall the old tunnel is refreshed to save memory and sealed by a collapsed wall (wiki), so runs stream in segments. Dark caves hide the draw distance. Modest lobby geometry. |
| Social layout | Depth titles over players' heads in the lobby, leaderboards for depth, ranked points and speed runs, ranking boards by the party pads. Co-op in one shared vehicle. No bases, no stealing. |

**Take:** one road, one portal · status shown in the hub (depth titles, depth leaderboard) · one light colour per layer · a rest stop at the start and a boss wall at the end of each layer give the descent a rhythm · the goal itself as a thumbnail landmark · recycle tunnel segments to save memory.
**Avoid:** a slow first action (party wait and cutscene) · depth invisible from the hub · thumbnails that sell the vehicle, not the world · a long straight corridor that risks repetition (inferred).

### E. Vertical progression

#### E1. Climb For Animals Eggs — 6.5/10

**Why it matters:** our loop turned upside down, an early hit of the wave that is cooling now. Climb up through biomes, take eggs, hatch them into animals that earn at your base. The vertical-progression map to compare with digging down.
**Numbers:** 4,855 playing · peak 167,349 (RoTrends) · created 2026-09-06 · 5 per server · 98.5%.
**Images:** partial. 24 in `refs/climb-for-animals-eggs/` (icon, 5 gallery, 5 video thumbnails, 13 frames). No Fandom wiki exists.

| Checklist | What the images show |
|---|---|
| Plots | 5 expected (server size); 3 or more seen. Fenced pens (orange-red fences) in a row along a central lane, each with the owner's name and an income billboard above (yt_02_f3), animals inside (yt_04_f3, yt_05_f1). A treadmill with an upgrade sign stands at the base (yt_01, yt_04_f1). Bases can be expanded (game page). |
| Arrangement | Bases in a line on a flat green stud field, enclosed by orange stud terraces and grey stone walls (yt_04_f1); shared machines in the middle of the field; a tall climbing structure rising beside the base row (a dark lattice wall in yt_02_f3; yellow lattice towers in the thumbnails). Zones are stacked upward (snow, ocean, desert and pink seen; 11 zones per a third-party site). A colour-segmented height meter on the right of the HUD shows each player's height. |
| Hub | Shared objects within about 20-30 studs: a mutate machine, a group-reward chest, a sell stall, a limited egg display, a trails shop, leaderboards, and the words Safe Zone painted on the ground (yt_01_f3, yt_04 frames, yt_02_f3). |
| Spawn view | Your fenced pen, the treadmill and its sign, the machines and the sell stall, orange terraces behind, the climbing structure to one side (yt_01, yt_04_f1, yt_02_f3). |
| Spawn to first action | About 1-2 s: the tutorial's first step is the treadmill at your base (10-20 studs, estimate). Then an arrow leads to the climb (not timed). |
| Landmarks | The tall climbing structure next to the bases. In the thumbnails, a yellow lattice tower topped by a floating island with a red dinosaur or dragon. Signs at zone entrances show the stamina you need (yt_02_f1). |
| Sightlines | The structure rises over the field, but the zones above are not visible in any frame. The height meter stands in for a view of the top. |
| Thumbnail angle | Low-angle hero shots of a lattice tower rising to a floating island with a voxel T-Rex or dragon and a glowing egg in a nest, a panicked avatar in front, falling players for drama. The base is never shown. |
| Scale and walking | A compact base area (machines within about 20-30 studs); a long vertical climb with stamina gates; zones are wide stud platforms. |
| Props | Base medium (machines, stalls, fences, boards, animals); zones low (a few themed props each). |
| Terrain or meshes | Parts with stud textures on floors and walls; voxel animals. No Terrain. |
| Light, sky, grade | Flat bright daylight, light blue sky, little shading, maximum-saturation green and orange. Each zone switches the floor colour (white ice, cyan water, yellow sand, pink). |
| Mobile performance | Simple flat parts and few props per zone; most footage found is mobile and runs. Stacking zones upward keeps only nearby zones in view (guess). |
| Social layout | Bases side by side with names and income billboards, so earnings are public. The height meter shows everyone's climb. Eggs are taken off the climb (yt_03_f1; a third-party wiki says most eggs are stolen there and hatched at the base). Stealing from other bases: not confirmed. |

**Take:** make the vertical goal visible from the base · an on-screen meter with one colour per zone and every player's marker shows progress and rivalry (our dig can show every player's depth the same way) · the first training action beside spawn · signs at zone entrances that tell players when they are ready · public income billboards · one floor colour per zone is the cheapest zone identity.
**Avoid:** thumbnails that promise floating islands and dragons the game does not show · stud texture on every surface, which flattens depth · zones above invisible from the base · machines scattered on an open field with no framing.

### F. Open worlds and benchmarks

#### F1. Fish It! — 6.5/10

**Why it matters:** the biggest live fishing game: a shared world of islands, 20 players per server, no plots. Useful for zone progression, landmarks and marking the first action; less so for plot layout.
**Numbers:** 66,487 playing · peak 2,712,152 (RoTrends) · created 2024-10-21 · 20 per server · 82.8%.
**Images:** partial. 20 in `refs/fish-it/` (icon, 9 gallery, 10 video images). No overview or map image found.

| Checklist | What the images show |
|---|---|
| Plots | None: a 20-player shared world (server size; vault "Teardown - Fish It"). |
| Arrangement | A cluster of islands over open sea, reached by boat. The wiki lists the spawn island, seven other areas and event islands. Frames show the spawn island's docks and cobbled shop street (yt_01, yt_02), a dock with a waterwheel house (yt_04), a pier at night (yt_05), a lava cave (yt_07) and a green temple (yt_10). Island positions unknown. |
| Hub | The spawn island: a cobbled street of timber shop fronts (general shop, fish merchant, pet store, rod and bobber shops), lamp posts and a round tree planter, just behind the spawn docks (yt_02, yt_09). Glowing arrows on the ground lead to the next quest stop. |
| Spawn view | The end of a wooden dock over dark water; a green light beam and a hex marker ahead with a signpost telling you to click to cast; a telescope on a tripod; a stone building on the right (yt_01, dusk). |
| Spawn to first action | About 2-4 s (estimate): the rod is already equipped (vault teardown) and the cast marker is 15-20 studs down the dock. |
| Landmarks | A tall green beam over the first fishing spot, the waterwheel house, the red lava cave, green temple pillars, island silhouettes across the water (yt_04). No single skyline landmark seen. |
| Sightlines | Docks face the open sea toward neighbouring islands, so the next destination is in view while you fish (yt_04, yt_05); that this holds on every island is a guess. The shop street is a short lane facing the docks. |
| Thumbnail angle | Icon and all 9 gallery images use one template: a crying angler leaning back on a dock while a sea monster bursts out of the water. It shows the action and the sea, never the islands. |
| Scale and walking | Spawn to first cast about 15-20 studs; shop street about 60-100 studs long (estimates). Islands are crossed by boat or jet ski (yt_08); distances unknown. |
| Props | High for the genre: barrels, nets, posters, lamp posts, life rings, crates, shop interiors, awnings, bunting (yt_02, yt_05, yt_09). |
| Terrain or meshes | Modelled timber buildings, docks and cobbles with realistic textures. The sea looks like Terrain water from its waves and colour (guess, yt_04). |
| Light, sky, grade | A full day/night cycle with an in-game clock and weather. Teal water, warm wood, semi-realistic materials. Nights are navy and purple, lit by warm lamps and neon shop signs. |
| Mobile performance | Islands separated by water cull each other naturally. The vault teardown says 20-player water servers need simple boats and fish shown small or in the UI. More detail than the steal games, so streaming is likely (guess). |
| Social layout | Parallel play on shared docks: up to 20 anglers fish side by side. No theft, no plots. Rare catches are announced to the whole server (vault teardown). Other players are always in view. |

**Take:** mark the first action three ways (a light beam, floor chevrons, one short sign), with no tutorial screen · the hub street right behind spawn · the next zone visible across a gap, with travel itself as an upgrade · one strong colour per zone (lava red, temple green, reef teal) · a day/night clock and weather keep one map fresh.
**Avoid:** store art that never shows the world, with one template used nine times · nights dark enough to hurt readability on small screens · a HUD that covers much of a phone screen · more props than the loop needs (guess: costly on low-end phones).

#### F2. Adopt Me! — 8/10 (benchmark)

**Why it matters:** a quality benchmark outside the wave. Raise and trade pets in a shared town with 35-player servers. The bar for creature appeal and a polished, readable world.
**Numbers:** 151,429 playing · peak 1,875,291 (RoTrends; see the note on Uplift's own number in section 3) · created 2017-07-14 · 35 per server · 86.4%.
**Images:** good. 18 in `refs/adopt-me/` (icon, 6 gallery, 10 wiki map images, 1 video thumbnail).

| Checklist | What the images show |
|---|---|
| Plots | No farm plots and no stealing. Each player owns one house, placed on a large lot in a separate Neighborhood: a road grid around a central tunnel mound. wiki_map_04, 09 and 10 show about 8-10 lots per view, all empty, because houses only appear for players in the server. A paid pass gives 5 glowing rentable plots: 4 inside the town and 1 at the Neighborhood entrance (wiki). Each house has a pet pen beside it (wiki). |
| Arrangement | Two zones joined by a tunnel. The town island is a bowl ringed by faceted low-poly mountains, open to the sea on one side (wiki_map_01). Inside the bowl, a river loops around a central island with a roundabout. Bridges cross the river at 3-4 points (a red suspension bridge, a long plank bridge, a stone bridge). A ring road circles the river; shops and needs buildings stand around it facing inward; forest fills the gaps to the mountains (wiki_map_02 from 2022; wiki_map_06 from 2026). The Neighborhood is a flat grid of big lots in its own mountain valley, with the tunnel mound in the middle. |
| Hub | The town is the hub. The central island and the ring road form one loop, so every building sits on the same circuit and nobody gets lost. The Nursery (egg shop and adoption services) is in the centre (wiki). Needs buildings (school, hospital, playground, campsite, pizza shop, salon and more) and shops sit around the loop. Since July 2026 trading has its own space, reached from a button (wiki). |
| Spawn view | By default you spawn inside your own house (wiki; changeable in settings; the original spawn was the Nursery). Outside the door is the Neighborhood grid, with the billboard and the tunnel mound at its centre. No image shows the view from the door itself. |
| Spawn to first action | A first join gives a starter egg that hatches after 3 needs are done (wiki). Needs that can be done inside the house can start within about 5-15 s if the furniture is there (guess). Town needs take about 30-60 s: leave the house, walk 50-150 studs to the tunnel, go through, then walk 100-300 studs (scale guesses; vehicles and flying pets shorten this). |
| Landmarks | 1) A huge blue-white striped hot-air balloon that is also the ride to a castle on a cloud: the tallest, most recognisable shape in every elevated shot (wiki_map_01, 06, 08). 2) The red suspension bridge (wiki_map_02, 03, 06). 3) Buildings shaped like what they do: the red and blue Nursery with a giant bone on its roof (wiki_map_07), a giant mug-shaped building (probably the coffee shop), a striped circus tent, a red-white lighthouse in the bay. 4) A snow-capped mountain ring as boundary and backdrop. 5) In the Neighborhood, a giant billboard above the tunnel mound with glowing arrows pointing into it (wiki_map_04, 05, 09, 10). |
| Sightlines | The arrival view is designed. From the town-side tunnel exit, a straight, wide path runs downhill and frames the red suspension bridge with the Nursery just behind it, with the mug building and pines framing the sides (wiki_map_03). The balloon shows above the tree line, so it works as a compass from most of the bowl. The mountain ring closes every view. Inside the town, pine clusters break up views, so you see the next one or two stops, not the whole town. |
| Thumbnail angle | Icon and all 6 gallery images are hero-pet key art: eye-level close-ups, the pet filling most of the frame, the title at the bottom. The world appears only as a soft, blurred backdrop (signature buildings, mountains in thumb_02, 03, 06). Never the map from above. |
| Scale and walking | Roads about 25-30 studs wide (an avatar is about a sixth of the path width in wiki_map_03, guess). The river loop is roughly 250-350 studs across and the whole bowl 800-1,200 studs (guesses). At 16 studs/s a lap of the loop takes about a minute. Buildings are oversized (3-5 storeys) so they read across the valley. |
| Props | Medium-high in town (pine clusters, fences, benches, docks, bunting, seasonal props), with open lawns and wide roads kept clear for crowds and vehicles. Very low in an empty Neighborhood. Seasonal versions add a lot of clutter (wiki_map_06, 08). |
| Terrain or meshes | Flat-shaded, faceted low-poly meshes and parts: mountains, cone and blob trees, chunky buildings with thick dark roof trim and white window frames (wiki_map_07). No Terrain visible. Water looks like flat planes (guess). |
| Light, sky, grade | Default: a bright clear day, cyan-to-white sky, high ambient light, soft shadows, saturated primary colours against white trim. Strong distance haze (wiki_map_01). A dusk or night state with glowing windows and lamps (wiki_map_03, 10). Events regrade the whole map (warm gold for a summer event, deep blue with neon for Halloween), and weather rotates monthly with its own props (wiki). |
| Mobile performance | The style does most of the work: almost untextured flat-shaded meshes and big simple silhouettes. The mountain bowl hides long views and the haze fades the rest. Houses only exist for players in the server. Interiors are separate spaces behind doors (known game behaviour, not visible in these images). |
| Social layout | No stealing. 35 players share one town and every needs building is public, so players keep crossing paths on the ring road, bridges and lawns. Houses are the display, and others can visit. The 4 premium plots in town let paying players put their house in the busiest place. |

**Take:** enclose the play space in a bowl or cliff ring (a boundary, a backdrop in every shot, and cheaper rendering on phones) · one loop with bridges as gateways · design the arrival view · one tall, unique landmark that also does something, visible above the trees · let the building be the sign · separate home from town with a heavily signed portal · reskin the same layout for each season · a few showcase plots in the busiest place · wide roads and open lawns.
**Avoid:** store art that never shows the world · spawning at home, which adds a walk and a tunnel before the first town visit · empty plots that look unfinished in quiet servers · heavy haze and grading that flatten values · dense pines and seasonal clutter that hide buildings from each other.

#### F3. Pet Simulator 99 — 7/10 (benchmark)

**Why it matters:** a quality benchmark outside the wave. Build a pet army across zone-based worlds (10 players per server, 3,000+ pets). The bar for rarity presentation and zone progression.
**Numbers:** 48,586 playing · peak 480,972 (RoTrends) · created 2022-02-05 · 10 per server · 94.7%.
**Images:** partial. 16 in `refs/pet-simulator-99/` (icon, 4 gallery, 8 wiki map images, 3 video thumbnails). No image of the whole world plan.

| Checklist | What the images show |
|---|---|
| Plots | No plots or bases, no stealing. The world is a chain of shared, gated areas: 99 in the first world and 274 across 4 worlds and 8 sub-worlds (wiki). A separate trading plaza server holds up to 50 players around a ring of player booths (wiki; wiki_map_08). |
| Arrangement | One template, repeated. Each area is a rectangular field of breakable coins and crates inside a dashed white border, ringed by a light-blue hex-cobble path, with exits leading to the next area (wiki_map_02 to 07). Only the dressing around it changes: pastel trees, a castle wall and drawbridge, autumn colours, sand and palms. Gates with a buy prompt separate the areas (yt_01). Area 5 exits sideways, so the chain seems to turn (guess). |
| Hub | Area 1 is the hub: an axial plaza with the coin field in the middle. Colourful 4-storey townhouses run down one side; grassy terraces with gift boxes and waterfalls down the other. At one end, a stepped amphitheatre of egg statues (locked ones dark) sits under a huge SHOP arch, with a gold pet statue on a glowing base in front (wiki_map_01, 02). Other services per the wiki: mailbox, rewards, VIP zone, index machine, leaderboards. |
| Spawn view | The exact spawn point is not confirmed. The best ground view (wiki_map_01) stands at one end of the coin field: coins in front, townhouses on the left, terraces on the right, the SHOP arch, egg wall and gold statue at the far end, balloons in the sky. |
| Spawn to first action | About 1-5 s (estimate): the coin field is the centre of the spawn plaza, so pets start breaking coins almost at once. The next steps (the next gate, hatching eggs) are at the plaza edge, about 5-10 s on foot (guess). |
| Landmarks | The SHOP arch above the egg amphitheatre: a wall showing the whole egg collection, with locked eggs as dark silhouettes. Around it, the gold statue, balloons and waterfalls. Later areas have no unique landmarks; they rely on feature machines with two-line floating labels and on biome dressing (wiki_map_05 to 07). |
| Sightlines | The spawn plaza is axial: the field leads the eye straight to the SHOP arch and egg wall at the end of the axis, framed by buildings and terraces. In each area the path makes a loop and the exit runs straight out of it. High walls of blocky trees and pale cliffs hide the neighbouring areas. |
| Thumbnail angle | Flat 2D illustrations of single pets or crowds of pets on bright backgrounds. No world. |
| Scale and walking | Each field roughly 60-90 by 70-100 studs; each area about 110-140 studs long including the path (guesses). Crossing a field about 5-6 s; area to area about 8-12 s. A guide says teleporting between areas unlocks after the second rebirth (unverified). |
| Props | Very high inside the field (the breakables are the gameplay); paths kept completely clear; a dense wall of trees, buildings or cliffs around each area; machines on the path ring, never in the field. |
| Terrain or meshes | Parts and meshes only: field parts with a dotted grass texture, a hex-cobble path texture, blocky trees, faceted cliffs, boxy buildings. No Terrain. |
| Light, sky, grade | Always bright pastel midday: very high ambient light, almost no shadows, a candy palette, bloom on glowing objects, a pale blue sky. Each biome changes the ground and foliage colour, so a signature colour per area does the identifying. |
| Mobile performance | Cheap by design: cube-shaped pets and tree tops, flat colours, two tiling textures, one reused template, and tree walls that block the view between areas. The trading plaza is a separate server (wiki). Streaming is a guess. |
| Social layout | No stealing and no bases. Up to 10 players' pet swarms compete for the same coins, so you always see other players' pets and their rarity up close. Lasting display lives in the trading plaza: booths around an open floor, an auction board and leaderboards mounted high on the back wall. Plaza access needs the first rebirth (wiki). |

**Take:** the first action inside the spawn plaza · one modular area template reskinned per biome (for us: one shaft-and-den template per layer, each in its own colour) · an axial spawn with the big goal at the end of the axis · the whole collection shown as a physical wall, locked items as dark silhouettes (fits an animal index wall) · machines on the path ring with two-line labels (name, then the action) · a priced gate at every exit · one booth ring with the big boards mounted high.
**Avoid:** 99 near-identical rectangles with little sense of place · a corridor walled by trees that hides everyone else's progress · generic pale cliffs · store art that never shows the world · floating labels that may crowd a phone screen (guess).

---

## 9. Games not studied deeply

One line each. Numbers are from the table in section 3.

1. **Fish For Sea Animals** (23,067 playing, created 2026-10-31): the biggest November "For Animals" fishing clone. Cast farther for rarer sea animals and keep them in your base; distance equals rarity, as depth does for us.
2. **Shoot Arrows For Animals!** (19,713, created 2026-11-05, 98.7%): Max's chosen style reference, the Throw Food loop with bows and bench presses. Its look is broken down in the project note "Dig for Animals - Style Study (bright stud simulator look)"; its map layout was not studied here.
3. **Wake Up An Animal** (10,494, created 2026-11-11, on Roblox's Up-and-Coming chart): play instruments to wake animals across 8 zones; waking is the nearest verb to our coaxing.
4. **Kick a Lucky Block** (8,208, peak 1.69 M): kick a lucky block to roll a creature, survive the tsunami it triggers, place it on your plot, train your legs to kick farther.
5. **+1 Melt Ice for Dinos!** (7,712, 99.1%): melt ice to free trapped dinos and carry them home; deeper zones hide rarer dinos. Small but mechanically close.
6. **Catch A Pet And Ride it!** (4,547, 97.4%): lasso pets, escape a guardian, ride them; animal theme, no digging.
7. **Harpoon a Fish** (4,114, 97.1%): get heavier to sink deeper for rarer sea monsters and harpoon other players' fish; the closest fishing parallel to digging down.
8. **Steal A Pet And Ride It!** (3,783, peak 126,260): steal cages from sleeping bosses and run home; sleeping guardians are close to our animals in dens.
9. **Drill Blocks For Animals** (3,190, peak 3,645): the title closest to ours. Drill through blocks to unlock eggs and raise drill power for new zones; tiny, never charted, near its peak now.
10. **Jump for Animals!** (70, peak 375,037): the earliest "X for Animals" title found (created 2026-08-12), nearly empty now. It shows how fast the wave fades.

---

## 10. Checked and dropped

Stats from 2026-11-26 (Roblox APIs; peaks from RoTrends).

1. **Throw Food For Clowns** (universe 10775218094): a direct reskin of Throw Food For Animals. 8,739 playing, 3.48 M visits, 92.0%, created 2026-11-07, peak 18,403.
2. **Throw a Friend for Monsters** (10774497765): the Throw Food loop with a friend as the projectile; its social twist is worth this line. 8,368 playing, 3.94 M visits, 96.7%, created 2026-11-03, peak 17,124. Possibly the game in Max's screenshots (see A3).
3. **Summon a Pet Army** (10772133952): a punch-and-summon pet army game; Pet Simulator 99 covers that ground. 7,977 playing, 5.70 M visits, 88.1%, created 2026-10-20, peak 17,460.
4. **Fish for Secret Animals!** (10774303559, formerly Catch Rare Fish): a fishing clone covered by Fish For Sea Animals. 13,373 playing, 8.99 M visits, 93.9%, created 2026-11-02, peak 42,444.
5. **Cast For Fish!** (10775759810): a cast-for-distance fishing clone with a pond base. 11,052 playing, 4.11 M visits, 93.6%, created 2026-11-10, peak 22,866.
6. **Net a Fish!** (10771053183): fishing outside the "For Animals" pattern (pool base, crews, rebirth; owned by a user account). 10,640 playing, 26.2 M visits, 92.4%, created 2026-10-15, peak 49,349.
7. **Dig Deep [UNLIMITED]** (10771159260): off-genre, a round-based party word game where rarer answers dig deeper; weak rating. It is number 7 on Roblox's Top Trending, so a glance at its tunnel visuals is fine. 5,220 playing, 7.93 M visits, 60.3%, created 2026-10-16, peak 15,224.
8. **Dig to Escape** (9145063979): off-genre, a prison-escape tunnel game (14 per server) with no creatures or plots. 2,726 playing, 626 M visits, 97.8%, created 2025-11-10, peak 84,600.
9. **Dig for Pets** (Santito Games, 9715537241): dead (0 playing, 87,113 visits, 47.5%, created 2026-02-12, peak 1,813). Its description promises seven layers down to a lava core with hatchable pets: the nearest concept to ours on paper. Noted for the originality check; nothing to study.
10. **Dig for Pets** (SneezyBadger Games, 6650338127): dead (0 playing, 1.45 M visits, 77.6%, created 2024-10-08, peak 428). Dig dirt for fossils and revive them as pets.
11. **[UPD!] Dig for Pets** (He did WHAT?, 10638182638): dead (0 playing, 61,514 visits, 73.1%, created 2026-08-05, peak 129). A detector finds dig sites; dig up eggs; build a zoo.

---

## 11. Limits of this research

- **Images only, no play.** I cannot run the Roblox client. Everything comes from still images: store art, video frames, wiki images and Max's screenshots. Feel, sound, timing and real walking times are not covered.
- **Timings and distances are estimates.** They are measured against a 5-stud avatar in images and marked "estimate" or "guess". Spawn views are seen directly for 7 of the 18 maps, inferred for 7 and missing for 4 (Steal An Egg, Throw Food For Animals, Max's reference game, Adopt Me!).
- **Coverage is uneven.** 4 games have good images, 14 partial. Most have no full overhead view, so plot arrangements are often guesses.
- **Video frames can mislead.** Some may come from private or modded servers (one Steal a Brainrot frame shows building tools), old versions (one Plants & Brainrots frame shows a PC clock dated 2025-10-14) or clones (two Throw Food videos were left out because they show a resold clone of the map).
- **Wiki images were partly blocked.** The Fandom image host refused scripted requests (HTTP 403) for Steal An Egg, Grow a Garden, Drill to Earth's Core, Escape Tsunami For Brainrots! and Plants & Brainrots. I did not retry with a disguised client. The Adopt Me! and Pet Simulator 99 wiki images did download.
- **Stats are one snapshot.** Thursday 2026-11-26 at 23:18 UTC, which was US Thanksgiving evening, so "playing now" may differ from a normal day. Trackers disagree (RoTrends, RoWatcher and Uplift's own number for Adopt Me!). Claims from guides and third-party wikis are unverified.
- **Mobile performance is inferred** from what the scenes contain. Nothing was measured on a device.
- **Scores are my judgement** from images. Expect changes of up to 1 point once screenshots arrive.
- **Names change often.** Titles are as of the check.
- **Dates.** All dates here are UTC. Some per-game logs and older rows in `sources.csv` use the local date 2026-11-27 for the same night's downloads.
- **Study material only.** All images stay in `refs/`. They are never shipped and never go in a public repo.

---

## 12. Method, sources and notes used

**Stats.** Roblox public APIs, read in one batch at 2026-11-26 23:18 UTC: universes v1 (place ID to universe ID, each one matched), games v1 (title, creator, created date, players now, visits, favourites, server size) and games v1 votes. Peak CCU: the all-time peak field on each game's RoTrends page, read at the same time. Other trackers are named where used.

**Images (335).** Game icons and gallery thumbnails from Roblox's thumbnails API (`tr.rbxcdn.com`); YouTube video thumbnails and in-video frames (`i.ytimg.com`); Fandom wiki map images for Adopt Me! and Pet Simulator 99 (`static.wikia.nocookie.net`); 4 screenshots from Max. Every image has exactly one row in `sources.csv` (image, game, source URL, date, notes). Some `refs/` folders also hold a per-game log with video titles (`sources.csv` or `_sources_maps.csv`). While writing this study I re-checked all 335 files by their file signature: every one is a real PNG, JPEG or WebP, and every file on disk is logged.

**LihFolk vault notes used**
- Level Design Principles - Flow Sightlines and Landmarks (camera numbers, landmark size, thresholds, reading order of light, motion, skyline, openings and text)
- Lobby and Hub Design (hub jobs, time budgets, station spacing, loiter spots off the spawn line)
- Level Design for Roblox (spawn facing the centrepiece, one colour and one landmark per zone, prompts on the object rather than on floor pads)
- World Composition and Set Dressing - Designed, Not Scattered (one hero per zone, framed from the spawn)
- Art Budgets - Triangles Draw Calls Memory (draw calls over triangles, triangle rules of thumb, shadows, glow share)
- Mobile and Low-End Optimization (summary only)
- Cross-Game Patterns - Thumbnails Icons and Titles That Get Clicks (art that promises a look the game lacks)
- Teardown - Steal An Egg; Teardown - Plants vs Brainrots; Teardown - Escape Tsunami for Brainrots; Teardown - Fish It

**Project notes used** (Obsidian vault, `Projects/Dig for Animals/`): Dig for Animals - Style Study (bright stud simulator look); Dig for Animals - First 60 Seconds; Dig for Animals - Shaft Technology; Dig for Animals - Brief (Tunnel Raid, Gold Rush); Dig for Animals - Open Questions and Risks (raid spacing).
