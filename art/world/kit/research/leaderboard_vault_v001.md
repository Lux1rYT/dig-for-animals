# Leaderboards: what the vaults say (v001)

Read only: the vault `D:\roblox obs\roblox` and three repo files. No Studio or Blender tools. "computed" = my arithmetic; "guess" = my judgement.

Note keys: [GL] "Global Leaderboards End to End" · [OD] "OrderedDataStores and Leaderboards" · [WS] "World-Space UI - BillboardGui and SurfaceGui" · [BG] "BillboardGui - Engine Reference Card" · [RT] "Readable Text and UI Scale" · [LH] "Lobby and Hub Design" · [SD] "Social Design and Multiplayer Play" · [LL] "LihFolk library lessons" · [TP] "Dig for Animals - Technical Plan (Phases 0-2)". Other notes by full title.

## (a) Design rules

- The eye goes to light and contrast first, then motion, silhouettes, openings; text last. ("World Composition and Set Dressing - Designed, Not Scattered") So the board's shape and light must pull the eye, not its text (guess).
- Boards are hub job 4 of 6, "show progress and status"; spawn and exits come first. [LH]
- The long goal should be visible from minute 2, for example a leaderboard. ("Core Loops and Session Design")
- Top 3: the reference project showed 10 rows: headshot, medal badge for ranks 1-3, value chip. [OD]
- Never mark rank by colour alone; add a number, shape or word. Body text contrast at least 4.5:1. ("Accessibility")
- Own rank: highlight your row; show "#12" or "Not in top 50" in the HUD. [GL] A line only you see needs a client copy: a SurfaceGui in PlayerGui with Adornee set. [WS]
- Short titles. Here a short word at 40 pixels per stud read from about 60 studs; the long label blurred. ("Dig for Animals - Stands and Rebirth Landmark (Blender kit)")
- Say "updates every few minutes" [OD]; a weekly board adds "resets in Xd Yh" [GL].
- Numbers: one formatter, 3 significant digits, round before picking the suffix (else "1000K"). Rank by true value, never the formatted string. ("Big Numbers Precision and Formatting")
- AutoLocalize = false on names and numbers. ("Localization") Only Roblox-given names. [GL]
- Playtime: "Rank on things players control ... not on raw playtime alone, which rewards AFK." [SD] If kept, count only active time from a server-side activity model (guess, from "AFK Detection Idle Kicks and AFK Reward Rules").
- Weekly boards give newcomers a chance; all-time boards are for status. [SD] Weekly = a new store each week from one shared UTC formula. [GL]

## (b) SurfaceGui settings and readability

- Set SizingMode = PixelsPerStud and MaxDistance in code: Instance.new reports FixedSize and 0; docs list PixelsPerStud and 1000. Defaults: PixelsPerStud 50, CanvasSize 800 x 600. [BG]
- PixelsPerStud: 50-100 up close, 20-50 across a room, 5-20 far. Canvas = face size x PixelsPerStud = texture memory. [WS]
- TextScaled stops at 100 px [RT; LL], so the tallest letter is 100 / PixelsPerStud: 2 studs at 50, 2.5 at 40 (computed).
- LightInfluence = 0 so text reads at night. [GL] Brightness takes 0-1000. [BG]
- The vault's two reference places: titles at Brightness 3, MaxDistance 1000, LightInfluence 0; one list at MaxDistance 200, PixelsPerStud 50 (GUI property exports, "Studio UI Style Library"). This project's SurfaceGui rings read crisp at LightInfluence 0, Brightness 2.2. [LL]
- AlwaysOnTop off: signs would show through walls. [BG]
- ZOffset orders SurfaceGuis on one face; it does not lift them. [BG] Inside: row backgrounds ZIndex 1, text ZIndex 2, margins so the frame never covers letters. (`Roblox Skills\easy-asset\references\construction.md`)
- No buttons on a SurfaceGui in Workspace; clicks never register. [BG]
- Phone text, rendered: body 14 px, small 12 px floor, titles 20 px+. [RT]
- Pixels = size x screen height / (1.40 x distance), 720 px phone. ("Modelling to the Roblox Camera and Player Scale")
  - Computed: 14 px rows at 30 studs need 0.82-stud letters; a 20 px title at 60 studs needs 2.33 studs, so PixelsPerStud 43 or less.
  - Check (computed): the stands' ~1.5-stud letters give 13 px at 60 studs, at the floor, matching the measured 60 studs.
- Strokes at most about 7% of text size on rounded heavy fonts, or "10" becomes a blob; ScaledSize strokes on TextScaled text. ("UIStroke on Text - Glyph Counters and the Stroke Ratio") One reference place uses 0.075 ScaledSize. (export)
- Test on a phone in a live play test; tool captures miss AlwaysOnTop UI and sometimes the first SurfaceGui draw. [WS; LL]

## (c) Data rules

- The profile is the truth; the ordered store is a rebuildable index. [GL]
- Per server per minute: ordered writes 30 + 5n, list pages 5 + 2n, ordered reads 60 + 40n; experience lists 300 + 2 x CCU. [OD] Stay under half. [GL]
- Computed, 3 boards written every 120 s: 6 players use 9 of 60 writes a minute (15%), 8 players 12 of 70 (17%). Reading 3 boards every 120 s: 1.5 of 17 list requests (9%).
- Write every 120 s, staggered, only on change, only loaded profiles, plus once on leave. Read every 60-120 s after a random start delay. On failure keep the last good board, or rank this server. [GL; OD]
- Rising scores (playtime, digs): UpdateAsync that never lowers. Falling scores (current money): SetAsync. [GL] [OD] prefers SetAsync for every index: the notes disagree.
- Integers only; floor first; above 2^53 use a log encoding. ("Big Numbers Precision and Formatting") The coin ceiling is 1e15 [TP], under 2^53 (about 9.0e15): no encoding while that holds (computed).
- Top N: a page holds 1-100 and costs one list request. The reference project read 100 per board, showed 10, and "100+" outside. [OD]
- Ties: the vault does not say how GetSortedAsync orders equal values (computed). MemoryStore sorted maps break ties by key. ("MemoryStore Service")
- Names: GetUserInfosByUserIdsAsync, batched, cached; unresolved shows "Unknown player". [GL]
- Server-authoritative: no score remote, a max-gain-per-minute check, exclusions filtered on read, an admin removal tool. [GL; OD]
- Without a server cap, autoclickers top boards. ("Teardown - Tap Simulator REBORN") Our smash loop runs on the server at 4 a second [TP], so a Hits board would mostly count station time (guess).
- Studio writes off by default; Studio writes to live stores. [GL]
- Keys `u_{UserId}`; one Ordered Key deletion template per store. ("Player Privacy and Data Deletion")
- The plan saves `Currency {Balances, Earned}` and `Dig {Hits, Dives, ...}`, no playtime. [TP] (computed) "Top money" can rank Balances (falls) or Earned (only rises); Max decides (guess).

## (d) Placement in the hub

- Boards are a loiter node: beside the spawn line, visible, standing room in front, off the main flow; new players must not spawn into a crowd. Big scrolling boards near spawn "cost more than they look": fewer rows, slower refresh. [LH]
- One production hub lined its spawn avenue with boards. ("Level Design for Roblox") People stand where they can be seen. [LH]
- Project: the brief's one Leaderboards station is a placeholder (`art/WORLD_BRIEF.md`). It is slot 9, "Top Diggers Board", kept low: with a tall tent there a southern plot saw 4 of 11 map rows, with a board stall 8 (`art/world/gen/WorldConfig.luau`, measured). A slot is 16 studs across, at most 21 high (`art/world/kit/README.md`). Three boards need that slot or a new spot (guess).

## (e) Mistakes to avoid

- Writing on every change; reading too often; board as truth; raw huge numbers; no removal tool; resets by deleting. [OD]
- SetAsync on rising scores; a name lookup per row; Studio writing live; floats. [GL]
- Ranking AFK time [SD]; TextScaled on content, which ignores the player's text size [RT]; rebuilding the board every second ("Cookbook - UI").
- Copying: one reference place's board objects use Max's own words (money, playtime). Pick our own titles. (export; hard rule)

## Reference images (robloxdev-reference-finder method; each opened)

- No leaderboard screenshots in the UI galleries (computed: catalog and screenshot grep).
- `D:\roblox obs\roblox\UI\Studio UI Style Library\Artwork\97267228076847.png` (UI 0102): a reference game's admin image of a brick-framed ranked board; shows real usernames; study only.
- `D:\roblox obs\roblox\icons\Menu and Controls\Golden Trophy 1st 256px.png` (0198), with Silver (0396) and Bronze (0065) twins: one flat cup in three metal colours; no licence (`icons/README.txt`).
- `D:\roblox obs\roblox\icons\Menu and Controls\Golden Medal 1st 256px.png` (0176): a star medal on ribbons; silver and bronze not opened; no licence.
- `D:\roblox obs\roblox\icons\Menu and Controls\Crown_Glossy.png` (0115): a glossy crown with a gem; no licence.
- `D:\roblox obs\roblox\icons\Ranks\hexagon-gold-1.png` (Ranks, 726 badges): an outlined gold hexagon; CC0 (RhosGFX). The catalog says neighbouring ranks should differ by shape too.
