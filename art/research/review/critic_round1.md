# Critic, round 1 (2026-11-27)

Verdict: The research is not complete enough for CP1 yet, though most of it holds up. The stats are solid. All 27 table rows match the Roblox APIs (re-read 2026-11-27, drifting only by a day). All 10 RoTrends peaks I sampled match exactly. The 335 images match the 335 rows in sources.csv folder by folder, and the score averages add up. I opened 25 images, and most claims match them. Five do not: the Climb islands, the DtEC 'statue', the Drill party size, the P&B labels, and Throw a Seed's colour bands. Must fix: (1) wave games with big peaks are missing (Fake an Egg 163,873, Bike For Egg! 148,486, Drill for Eggs 29,175, plus Fisch). (2) Four games already titled 'Dig For/for Animals' or close to it are not recorded, and one lists a 'Crystal Caverns' layer. (3) Throw a Seed reuses Throw Food's thumbnail template and wall kit. This double-counts the evidence behind the #1 pick, the '4 of 17' figure and P17. (4) Scores contradict the doc's own definitions and summary. (5) Wiki, guide and third-party numbers have no URL or date. Section 7 is mostly principles, but P7, P8 and P17 need rewording. Files were not edited.

## Problem 1

**Where:** D:/roblox obs/dig-for-animals/art/research/world-study.md §3 table, §9, §10 (and screenshot-shot-list.md)

**Problem:** Important wave games are absent from the table, §9 and §10. Checked 2026-11-27 (Roblox games API; peaks are RoTrends all-time). Fake an Egg (universe 10769384180): created 2026-10-04, peak 163,873, 91.7 M visits, #8 on GGRecon's fastest-growing list of 2026-11-02 (ggrecon.com/articles/fastest-growing-new-roblox-games-november-2026/). Bike For Egg! (10766620257): 2026-09-15, peak 148,486, 81.8 M. Catch a Monster (9141743926): a 'Catch…' title the brief names, peak 73,748, 474 M. Break a Brainrot Egg! (9491545867): peak 46,848, 170 M. Backflip for Animals! (10764839604): peak 35,774. Drill for Eggs (10766721625): peak 29,175, 32.7 M. Its description is 'dig down, bring eggs to your farm, hatch, animals earn offline', the closest live loop to ours. Skate for Animals!: peak 20,500. Climb and Steal an Egg: peak 20,487. Fisch (5750914919): peak 1,257,353, 56 K playing, #18 on Roblox Top Playing Now. Fake an Egg and Bike For Egg! peaked in the same range as two deep-studied games (Throw a Seed 170,852, Climb 167,349). Drill for Eggs equals Dig For Eggs (29,393), which got a deep study.

**Fix:** Add each game with its API and RoTrends numbers and the date checked. At minimum: Drill for Eggs as a deep study (or a line) in group D, Fake an Egg and Bike For Egg! as lines in §9, and Fisch, Catch a Monster and Break a Brainrot Egg! in §10 with the reason each was dropped. Any game that goes deep also gets a shot-list entry.

## Problem 2

**Where:** world-study.md §9 #9 (L828), §10 #9 (L845), D4 (L656), §6 mistake 16 (L250); screenshot-shot-list.md #9

**Problem:** Games with our exact title or close to it were never recorded. 'Dig For Animals' (TimaSisera, 10557813547, created 2026-07-24, peak 47): its description lists layers 'Topsoil, Clay, Granite, Crystal Caverns, the Molten Frontier'. Crystal Caverns is also our layer 5. 'Dig for Animals' (Karpath Games, 10771935780, 2026-10-19, peak 112). 'Dig Down For Animals' (YSALP GAMES, 10774777178, 2026-11-05, peak 124): its description says 'Train your Dig Power'. 'Dig For Animals Eggs' (10767117463, peak 77). So the claim that Drill Blocks For Animals is 'the title closest to ours' is false. Separately, two different games are each called the closest or nearest concept to ours on paper: Dig for Dinos! (D4 and the shot list) and Dig for Pets by Santito (§10).

**Fix:** Add all four to §10 with their stats. Replace the two 'closest' claims with one ranked originality list in mistake 16. Flag for Max at CP1 that the exact title is used by two dead games and that the layer name 'Crystal Caverns' overlaps. Note that Dig For Eggs' HUD shows 'Train Dig Power' (refs/dig-for-eggs/yt_01.jpg), so our Dig Power stat name is shared.

## Problem 3

**Where:** world-study.md §5 Throw a Seed (L172-180), §6 #1 (L227), P17 (L294); refs/throw-a-seed/thumb_02.png, thumb_03.png; refs/throw-food-for-animals/thumb_01.png, thumb_03.png, yt_01.jpg

**Problem:** Throw a Seed's store art is Throw Food's template, reskinned. thumb_02 and TF thumb_01 match: same avatar and pose, the same stepped grass/grass/sand/lava/purple blocks, the same yellow arc, the same gold target ring and title card. Only the seed and the tree differ from TF's burger and Phoenix. thumb_03 and TF thumb_03 are the same over-the-shoulder shot, with the same orange throw line and flat checker walls. In game, TF yt_01 shows the same terraced checker walls with grass-drip caps and trees on ledges that §5 credits to Throw a Seed ('The walls work', 'One voxel kit'). The study treats the two as independent evidence. TaS thumb_03 also does not show TaS's real canyon: it has flat walls and a checker floor, unlike the terraces in its own yt_05_f1 and yt_04_f1. That undercuts its place among the 4 games that show their real map, and its Thumbnail score of 9.

**Fix:** State that Throw a Seed reuses Throw Food's thumbnail template and wall kit. Rank it only on what differs: the spawn framed at the canyon head and the garden pocket. Remove it from the '4 of 17' count, or justify keeping it. In P17 and mistake 16, list 'side-on stepped zone blocks + arc + rare creature + price card' as a taken template, like the dig niche's tunnel-and-pocket. Note that TF's target is a Phoenix, which is also our Magma Core mythic.

## Problem 4

**Where:** world-study.md §5 (L174, L180, L188/L195, L207, L220)

**Problem:** Several top-3 reasons are unsupported or applied unevenly. (a) Throw a Seed's 'zones are colour bands along the canyon: meadow green, autumn orange, sand, lava, crystal purple (thumb_02, thumb_03)'. thumb_02 is a diagram with no orange band, and thumb_03 shows an orange tree on a green lane. No in-game frame shows a colour change along the canyon: yt_05_f1 and yt_04_f1 are all green. 'Rarity is readable without a single sign' has no evidence. (b) Throw Food is kept out of the top 3 partly because 'its plot layout is not seen yet', but #1 Throw a Seed has the same gap ('how the 5 gardens sit is not seen yet'). (c) The 1-2-3 order of three maps that all average 8.2 is never explained, and Steal a Brainrot is the only one of the three with a good image set. (d) 'It held a 25.8 M peak, so it runs on low-end phones' presents an inference as fact. (e) P&B's 'every plot has its own landmark' conflicts with the doc's own definition (a unique shape) and with 'every gate looks the same'.

**Fix:** Cite an in-game frame for the colour bands, or relabel them as store-art evidence, and drop 'autumn orange'. Apply the 'layout not seen' rule to both games or neither. State the tie and order by evidence confidence, or justify the order. Mark the phone claim as an inference. Reword P&B's reason as a per-plot focal point with live information, not a landmark.

## Problem 5

**Where:** world-study.md §4 score table (L136-155) vs §1 (L34), §2 Landmark definition, §6 #2-3

**Problem:** Scores contradict the doc's own definitions and summary. Landmark: 10 of 18 maps score 7 or more, including Throw a Seed at 7 ('No tall built landmark'), P&B at 8 (identical gates) and Throw Food at 8 ('the lane itself'). Yet the summary says 'Almost none has a landmark you would remember', and Steal a Brainrot's carpet and cave get only 5. Thumbnail (map): Grow a Garden gets 7 though 'The map never appears'. Climb gets 8 though 'The base is never shown' and it is the first example of mistake 2. Max's game gets 7 though 'Not a store image'. First action: Throw Food gets 8 though its row says 'Unknown… (guess)', while Max's game in the same situation gets '?'.

**Fix:** Re-score Landmark, Thumbnail (map) and First action against the stated criteria, or rewrite the definitions and the summary claim. Use '?' for Max's thumbnail and Throw Food's first action. Then recompute the averages and the asterisk list.

## Problem 6

**Where:** world-study.md §8 rows and §3 notes; §12 Method (L867-883); sources.csv (images only)

**Problem:** Numbers taken from text sources do not trace to a named source and date. Examples: Throw Food's 17 areas, 168-stud steps and 6,200 studs ('the wiki'). Steal a Brainrot's 60 s lock and 150% outbid ('wiki'; 'a guide agrees'). Escape Tsunami's 12 areas and 'Guides claim about 700 m'. P&B's 7×9 tiles and the 10,000,000 vs 1,000,000 unlock ('a guide'). Drill's 100 km, 11 layers, 700 m-1 km walls and 1-8 party size. Climb's '11 zones per a third-party site' and 'a third-party wiki'. PS99's 274 areas and 50-player plaza, plus 'A guide says…' about teleports. Adopt Me's 'Since July 2026 trading'. Uplift's 1.92 M post has a name but no URL. §12 lists vault notes but no web pages, and sources.csv logs only images.

**Fix:** Add a text-sources table to §12 (or a text-sources.csv) with claim, page URL and date read (UTC). Name every 'guide', 'third-party site' and 'wiki'. Mark any claim without a URL as unverified.

## Problem 7

**Where:** world-study.md §4 asterisk (L159), E1 (L723, L732), §6 #2 (L228); D2 (L615); D5 (L688); C1 (L536); D3 (L639); C1 images

**Problem:** Five claims do not match the saved images. (1) Climb 'promises floating islands the game does not show'. But yt_02_f2 (ocean) and yt_05_f3 (pink) show the zones as platforms high in the sky, and the doc admits the upper zones were never seen from the base. Only the styling differs: earthy island undersides in the art, flat stud slabs in game. This claim drives the 0.8-point downgrade. (2) The DtEC 'ice statue at the pit edge (yt_01)' is an icy ring labelled 'WORLD 2', so it looks like a world portal. (3) Drill 'takes 1-8 players (wiki)', but all four pads in yt_05_f1 read '0/4'. (4) P&B neighbours are 'readable thanks to their labels (yt_11)', but no labels are legible in yt_11; the collection reads by silhouette and colour. (5) Dig DEEPER's spawn view rests on 'opening frame of video cnq1QT4r1Z8, not saved'. Also, P&B's spawn frame yt_01 is 13 months old (PC clock 2025-10-14, build v3636, before the rename), yet it supports two of the #2 map's reasons.

**Fix:** Restate the Climb claim as a styling gap and revisit its downgrade. Relabel the DtEC object as the World 2 portal. Reconcile the 4-player pads with the wiki figure. Say 'by silhouette and colour' for P&B. Save and log the Dig DEEPER frame (an i.ytimg.com image), or mark the claim unverified. Note the frame's date next to the P&B reasons.

## Problem 8

**Where:** world-study.md B3 (L487), B4 (L513), D3 (L647); Spawn view rows; §11 (L854); §3 note (L94); P1 (L266), P11 (L282)

**Problem:** Some checklist items are not covered per game. The skybox (brief 3.3) is missing for Break and Steal an Egg, Escape Tsunami and Dig DEEPER. The Spawn view rows never say whether the view was seen, inferred or missing (Steal a Brainrot, DtEC, Dig for Dinos! and Climb have no tag), so §11's '7 seen / 7 inferred / 4 missing' cannot be traced. P1 and P11 use spawn views that the per-game rows mark as a guess or not captured: Break and Steal (guess), Steal An Egg (not captured, measured from the pen). The §3 note says 'In plot games this is also the plot count', but P&B has 6 islands for 5 players.

**Fix:** Add the sky, or 'not visible', to the three rows. Tag every Spawn view row as seen, inferred or missing. Mark those P1 and P11 examples as inferred. Fix the per-server note.

## Problem 9

**Where:** world-study.md §7 P7 (L275), P8 (L276), P17 (L294); §8 'Take' lines (L359, L411, L491, L599, L811)

**Problem:** Some section 7 wording points at specific elements instead of principles. P7 says 'Dig For Eggs' name arch with the owner's avatar is the right idea, made bigger'. That endorses copying a specific building or UI element: the yellow arch with an avatar headshot in dig-for-eggs/yt_01. P8 recommends 'an on-screen depth ruler that shows every player (Dig to Earth's CORE!, Climb)', and both games draw it the same way: a vertical bar in zone colours with player headshots (climb yt_02_f2). P17 models our thumbnail on the shared Throw template (see the Throw a Seed problem). The §8 'Take' lines read like a list of things to adopt: 'the capacity sign on the plot fence', 'a capacity sign and claim pad per plot', 'the owner's name and avatar on a big arch', 'the treadmill raised on a platform', 'locked items as dark silhouettes (fits an animal index wall)'.

**Fix:** Rewrite P7 as the job only: owner identity on each plot's tallest element, readable from the hub. Drop the 'right idea, made bigger' endorsement. Rewrite P8 as 'every player's depth visible at a glance' and require an original form. Add the taken-template warning to P17. Rename 'Take' to 'Principle' and rewrite each element-level item as the job it does.

## Problem 10

**Where:** world-study.md §5 (L220), A1 (L338) vs §3 row 14 and §9 #10 (L829)

**Problem:** The doc contradicts itself on who started the wave. Throw Food is called 'the game that started the wave' (and 'the X For Animals wave'). But the doc's own table shows Climb For Animals Eggs created 2026-09-06, and §9 calls Jump for Animals! (2026-08-12) 'the earliest X for Animals title found'. Backflip for Animals! (2026-09-02) and Skate for Animals! (2026-09-08) also predate Throw Food (2026-09-18).

**Fix:** Say 'the biggest game of the wave' (or 'the one that made it big') in both places.

## Problem 11

**Where:** world-study.md §12 Method / §1 Summary

**Problem:** Nothing records how the genre list was built. Brief 3.1 asks for chart sites plus searches on title patterns, but the doc never lists which charts or searches were used, when, or what each returned. No results are recorded for '…for Egg(s)', 'Hatch…' or 'Catch…', which is how the first problem's games were missed. RoStats and RoMonitor are never mentioned.

**Fix:** Add a short method paragraph: each chart page or search query, the date and time (UTC) and the number of hits, with one line per title pattern from brief 3.1 showing what was kept or dropped.

## Problem 12

**Where:** D:/roblox obs/dig-for-animals/art/research/screenshot-shot-list.md L7, L174-177

**Problem:** The shot list's 'Not needed' line includes Adopt Me! and Escape Tsunami. Yet world-study §11 lists Adopt Me's spawn view as missing, and Escape Tsunami's is only 'assembled from frames… not seen directly'. The three Grow a Garden wiki files do exist (checked via the Fandom API on 2026-11-27). But they were uploaded 2025-06-15, 2025-07-10 and 2025-11-27, possibly before the switch from 6 gardens to 4, and the list does not warn Max.

**Fix:** Add one spawn-view shot for Escape Tsunami, and optionally Adopt Me, or say why it is not needed. Add the upload dates and a note that the map may show the old 6-garden layout.

## Problem 13

**Where:** sources.csv date_fetched; world-study.md L862, L178, L390

**Problem:** Two minor consistency issues. First, sources.csv mixes local and UTC dates: the P&B and dig-game rows say 2026-11-27, but the files were written 23:28-23:58 UTC on 2026-11-26, the same half hour as the rows dated 11-26. The note calls them 'older rows'. Second, 'Candy look/style' is used but never defined; it appears only in ArtConfig code.

**Fix:** Normalise date_fetched to UTC, or add a timezone column, and correct the note. Define 'Candy look' in §2, or point to its source.
