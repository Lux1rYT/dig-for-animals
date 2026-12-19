# Plan: thumbnail loop until 5 of 5 personas pick ours

Owner: thumbnails chat (Claude Code host). Asked by Max on 2026-12-18: "Lets recreate the thumbnails till all the 5 sonnet subagents select our thumbnail".

## Goal and acceptance

Make one new 1920x1080 game thumbnail for Dig for Animals ("the winner") that all five frozen Sonnet personas pick first on a mock Roblox Home phone grid against the five strongest real competitor tiles.

Pass when, in one confirm round:
- there are two confirm grids with our tile at two different positions, one of them in the bottom row (rows are fixed by the letters: A-B top, C-D middle, E-F bottom);
- each confirm grid gets its own five fresh agents (ten agents in all), each seeing only that one grid; and
- every one of the ten agents picks our tile first (10 of 10 first picks).

Also required for the winner:
- 1920x1080 RGB JPG, under 3 MB.
- Every claim on it is true in the game today (see "Honest content").
- No Robux symbol, no "FREE", no fake Roblox UI, nothing that copies a competitor's art.
- Key elements stay out of the bottom 12 % of the image (the player count covers it).

Stop after 6 build rounds even if the goal is not met. Then report the best result and what blocked it.

## Fixed test setup (never changed between rounds)

- Grid builder: `art/ui/launch/make_front_page_test.py`, phone layout (2 columns, 780 px wide), BuilderSans titles, letters A-F.
- Competitors, fixed: Evolve A Pet (10772162465), Steal An Egg (10563114921), Throw Food For Animals (10766972131), Drill to Earth's Core (9796898051), Depth Incremental (10769835283). These are the tiles that beat ours in the 2026-12-18 run. Files and titles come from `out/frontpage/competitors/competitors.json`.
- Our title under the tile: "Dig For Animals".
- Personas: the five prompts in the appendix, word for word, not edited between rounds. The prompts never say which tile is ours. Titles show under every tile, ours included ("Dig For Animals"), as on the real Home page: this is a test of the tile as players see it, title and art together, not an anonymous art-only test. Results are read that way.
- Independence: every agent is new (Sonnet) and sees exactly one grid, so it cannot compare our candidates or carry a choice from one grid to another. No agent sees an earlier round.
- Placement: our tile's letter is set per grid and differs between grids in a round, so position bias is visible.

## Approach

1. Small change to `make_front_page_test.py`: optional `--comp ID,ID,...` (fixed competitor list) and `--pos LETTER` (where our tile goes), and `--name` for the output file stem. With no new flags it behaves exactly as today.
2. A new script `art/ui/launch/make_thumb_loop.py` draws candidate thumbnails into `out/loop/rNN/` with the existing helpers (`make_launch_r3.py`, `make_genre_art.py`, `make_launch_art.py`). The launch files in `final/` are not touched.
3. Round 1 candidates (from what the last vote said):
   - L1 "small to huge": a small Bunny in a shallow pit on the left, a huge glowing Phoenix bursting from a deep pit on the right, an arrow down into the ground, labels "+3/S" and "+5.04M/S", SECRET pill and "1 IN 65K". Shows the dig depth (answers "looks like the throw game I know") and a real big number (answers the grinder).
   - L2 = I4 plus a "+5.04M/S" number and a visible deep pit.
   - Held for a later round (not round 1, which has 2 candidates): L3 = L1 without the avatar, if L1 reads as crowded.
4. Each round: render all candidates (at most 2 per round to keep agent use bounded), one grid per candidate (same five competitors, our tile at a different letter per candidate). Each grid gets its own five fresh persona agents, each seeing only that grid and answering the JSON in the appendix. Tally first picks and average rank per candidate.
5. Change the best candidate from the agents' "skip" reasons, drop the weakest, add at most one new idea. Repeat.
6. When a candidate gets 5 of 5 first picks in a round, run the confirm round (fresh agents, two new positions as above). Pass there ends the loop. If the confirm round fails, it counts as that build round's vote: change the candidate from the confirm agents' "skip" reasons and go on to the next build round. At most 2 confirm rounds in the whole loop; after a second failed confirm, stop and report.

## Honest content (checked against the code)

- Phoenix: `src/Shared/RosterOdds.luau` line 84: tier Secret, biome 6 (Ember Core), oneIn 65000. This is the base chance, the same "1 in N" the game's own Index lists for every animal (`src/Client/Controllers/OddsScreens.luau` line 13: "every biome's animals with their base odds"). Luck divides each animal's 1 in N (OddsScreens line 202) and pity can only help, so a live roll is never harder than 1 in 65,000. The thumbnail shows "1 IN 65K" as the base odds, the way the Index shows it; it never says or implies a player's chance is fixed, and no boosted or pity chance is drawn.
- Phoenix base income: `GameConfig.Economy.layerIncome[6]` = 1400 times `rarityIncome.Secret` = 3600 (`src/Shared/GameConfig.luau` lines 163-174, 239-247), so 5,040,000 coins per second, drawn "+5.04M/S". The live game shows a catch's income this way: `src/Client/Gui/DropHud.luau` (required by `src/Client/Controllers/DropController.luau`) draws a coin icon and the income text, format "+90/s" or "+223.02K/s" (lines 75, 336-341, 909). A plain Phoenix (no mutation, normal size) earns exactly this base value.
- Bunny: RosterOdds line 11: Common, biome 1; income 1 x 3 = 3/s, drawn "+3/S".
- Coins are the game's soft currency (no Robux). No other number may appear unless it is checked the same way and added here.

## Non-goals

- No change to the launch set in `final/`, no upload, no commit. Max uploads and decides.
- Not a claim about real click rate. Personas are a cheap filter. The real test is Roblox thumbnail personalization after launch.

## Risks

- Overfitting to five model personas. Kept small by frozen prompts, one grid per fresh agent, two positions in the confirm round.
- Agent cost: at most 2 candidates x 5 agents per build round (6 rounds, 60 agents) plus at most 2 confirm rounds x 10 agents (20), so at most 80 persona agents.
- The grinder persona may only ever pick the biggest number. If 6 rounds pass without 5 of 5, report that rather than invent a bigger number.
- Look-alike risk: Throw Food For Animals also shows a Phoenix and an arc. The new art must lead with the pit and the dig.

## Verification

- `py art/ui/launch/make_front_page_test.py final/01_thumb_phoenix.jpg --shuffles 1 --seed 11` still runs and makes a grid exactly as before (no flags).
- `py art/ui/launch/make_thumb_loop.py` prints each candidate's size and path; a check prints width, height, mode and bytes, and fails if not 1920x1080 RGB under 3 MB.
- Visual check of every candidate at full size and at grid size before voting.
- Tally kept in `art/ui/launch/loop/THUMB_LOOP_LOG.md` per round: each persona's first pick and rank, per candidate.

## Appendix: persona prompts (frozen)

Common text for all five, with {persona} replaced:

"{persona} You open Roblox Home and scroll the "Recommended For You" row quickly, about one second per screen.
Look at this screenshot with the Read tool.
{the one grid path}
Each tile has a grey letter A-F at its right corner. Do not open any other file. Answer as that player, with gut reactions, not design theory:
- first: the letter you tap first
- rank: all six letters from most to least likely to tap
- why: one short sentence on why the first pick won
- skip: for each tile you would NOT tap, a few words on why you scrolled past it
Reply with only this JSON: {"first":"","rank":"","why":"","skip":{}}"

Personas:
1. "You are a 9-year-old Roblox player on a phone. You love cute animals and pets."
2. "You are a 12-year-old Roblox player on a phone. You play simulator and grinding games ("Steal a ___", "+1 per click", incremental games) and like big numbers and upgrades."
3. "You are a 14-year-old Roblox player on a phone. You love RNG and rare finds: secret pets, 1-in-a-million rolls, rarity reveals."
4. "You are a 10-year-old casual Roblox player on a phone. You have no favourite genre. You tap whatever looks fun and easy to understand in one look."
5. "You are an 11-year-old Roblox player on a phone. You follow whatever is trending on TikTok and YouTube ("for Animals" games, brainrot, Steal games) and you have seen many of these games already, so you look for something that feels new."
