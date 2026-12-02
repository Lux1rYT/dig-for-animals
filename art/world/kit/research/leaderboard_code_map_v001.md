# Leaderboard code map (v001, 2026-12-02)

Max's choice (2026-12-02, "Yes, those three"): the boards rank lifetime coins EARNED (Currency Earned.Coins), ACTIVE play minutes (a new server-side counter; idle time must not count), and ANIMALS DUG UP (Dig.Animals).
Five parallel readers mapped the code for the next step: server boards with the vendored Leaderboard module, an active-time tracker, the Earned.Coins gap (BurrowService BankOnRelease and the Releasing handler write Balances directly), and a client display on the Dig Cup's sockets. Not written yet.

## data

Citations are file:line. Every file is under D:\roblox obs\dig-for-animals. The full paths are listed at the end.

## 1. Slices and defaults
- `PlayerData.RegisterSlice(name, makeDefault)` is at PlayerData.luau:621-628. It asserts three things: it is not called after `PlayerData.Start` (622), no slice is registered twice (623), and each call returns a fresh table (624-625).
- A new profile gets every slice from `makeData()` (257-263). A loaded profile goes through `PlayerData.prepare`, which runs the migrations and then `reconcile(raw.Data, makeData())` (219). `reconcile` fills in missing keys and never overwrites. It only steps into default tables that are not empty (133-144).
- Each service sets its defaults in its own Init:
  - "Currency" `{ Balances = start, Earned = earned }` (Currency.luau:136-144)
  - "Dig" (DiveService.luau:521-523)
  - "Burrow" (BurrowService.luau:441-443)
  - "Gear" (GearService.luau:319-321)
  - "Rebirth" (RebirthService.luau:110-112)
  - `Leaderboard.Init` would add "Leaderboards" `{ Week, Values, AllTime }` (Leaderboard.luau:293-295).
- The schema is `schemaVersion = 1` (GameConfig.luau:29) with `migrations = {}` (src LihFolkConfig.luau:17).
- **Adding an active-seconds counter with no migration:** add `ActiveSeconds = 0` to a default table that is not empty, such as Dig (DiveService.luau:522). Or register a new slice in a new service's Init before Start. Old saves get the key from `reconcile` when they load. Do not put it under an empty default such as `Burrow.Traits = {}`, because `reconcile` does not step into it.

## 2. Coins
- `Currency.Add` (Currency.luau:180-198):
  - needs a live profile (`PlayerData.Get`) and a whole amount of at least 1
  - clamps the balance
  - adds the full amount to `Data.Currency.Earned[name]`, capped at 2^53-1 (193-194)
  - marks the profile dirty and fires `Currency.Changed` (92).
- `Currency.Earn` (254-263) is not used by the game.
- `Currency.Spend` (201-216) and `Currency.Set` (218-232, "Does not count as earned") never touch Earned.
- Earned is part of the original slice, so live profiles already hold `Earned.Coins` from every `Add`.

**Every coin grant:**
1. IncomeService.luau:68 `Currency.Add(player, COINS, whole, "burrow")`. Counts in Earned. It is passive, so AFK players keep earning.
2. IncomeService.luau:49 `Currency.Add(player, COINS, coins, "offline")`. Counts. It pays for time away.
3. BurrowService.luau:206 `Currency.Add(player, COINS, coins, "release")` in `payHeld`. Fires on "let go" (357-358) or the 45 s timeout (241-249). Counts.
4. BurrowService.luau:273, the same call in `BurrowService.Release`. Reached from the `Burrow.Release` remote (454-461) and the swap in `resolveOverflow` (369). Counts.
5. **Skips Earned:** `BurrowService.BankOnRelease`, BurrowService.luau:340-341. It runs when a player leaves mid-dive with a full burrow, and DiveService.luau:559 calls it.
```lua
local balances = profile.Data.Currency.Balances
balances[COINS] = math.min((balances[COINS] or 0) + releaseValue(def, traits), 1e15)
```
6. **Skips Earned:** the `PlayerData.Releasing` handler, BurrowService.luau:474-476. It pays for held animals when a player leaves.
```lua
local balances = profile.Data.Currency.Balances
for _, h in mine do
	balances[COINS] = math.min((balances[COINS] or 0) + releaseValue(config().animals[h.species], h.traits), 1e15)
end
```
   **Fix for 5 and 6:** also add the same amount to `profile.Data.Currency.Earned[COINS]`, capped the same way as Currency.luau:194. `Currency.Add` cannot be used here, because `PlayerData.Get` is already nil (PlayerData.luau:567). The hard-coded `1e15` repeats `GameConfig.Limits.currencyCeiling` (GameConfig.luau:62).
7. Rewards.luau:80 `Currency.Add` is unreachable today:
   - Shop rewards are `kind = "item"` (src LihFolkConfig.luau:60).
   - `Receipts.products = {}` (src LihFolkConfig.luau:72).
   - Codes, DailyRewards and Quests are never initialised.
8. These do not count in Earned, by design:
   - RebirthService.luau:88 `Currency.Set(player, COINS, 0, "rebirth")`
   - DevTools.luau:45 (Studio only).

   So Earned survives a rebirth.

## 3. Dig.Animals
- Its default is `Animals = 0` (DiveService.luau:522).
- It is raised in two places:
  - `stats.Animals += #dive.carried` in `DiveService.End` (DiveService.luau:285), after `BurrowService.Deposit` at 282
  - `profile.Data.Dig.Animals += #dive.carried` in the Releasing handler (561).
- Nothing else in src writes it:
  - `DiveService.ResetForRebirth` (251-259) resets only `Power`.
  - The DevTools "Animals" action goes through `BurrowService.Deposit`, which never touches it.
- So it can only rise. It counts every animal brought up, including overflow animals that are let go for coins.
- It is published as the `Animals` attribute (149).
- `Burrow.Index[species].N` (BurrowService.luau:189-194) is a different count: it leaves out overflow animals.

## 4. Signs a player is actively playing
Player-made remote calls (all go through Net):
- `Dig.Swing` (Net.Listen, DiveService.luau:534-539) calls `swing` (425). The swing only does work while digging (guard at 428). It is capped at 4 a second.
- `Dive.Start` (529) calls `start` (347). `Dive.Surface` (540) calls `surface` (490).
- `Den.Coax` (CoaxService.luau:158) calls 58. `Den.Tap` (163) calls 85. `Den.Skip` (168) calls 129.
- `Smash.Start` (SmashService.luau:249) calls 187; it is also KEEP GOING (203-209). `Smash.Stop` is at 254.
- `Gear.Upgrade` (GearService.luau:324) calls 192 and fires `GearService.Upgraded` (243). `Gear.EquipSnack` is at 329.
- `Shop.Buy` (Shop.luau:266) calls `buy` (93). It has no signal of its own, but `Currency.Changed` fires with the reason `shop:Snack_<id>` (Shop.luau:120).
- `Burrow.ResolveOverflow` (BurrowService.luau:462). `Rebirth.Request` (RebirthService.luau:118).

These are not activity:
- `Burrow.Snapshot`: the client calls it once at start (BurrowController.luau:426).
- `Den.Preview`, `Den.GetOdds`, `Leaderboard.Get`.

How to hook them:
- Net has no "call accepted" signal; it only has `Net.Violation` (Net.luau:60). So every handler needs an explicit touch call.
- The existing `Funnel.mark` calls already sit at the right spots: DiveService.luau:457, CoaxService.luau:81 and 114, SmashService.luau:184, GearService.luau:239, RebirthService.luau:96.
- Funnel is a module with no dependencies that every service already requires. An activity module can copy that shape.

Movement:
- There is no general movement tracker.
- The server reads `HumanoidRootPart.Position` only in two places: SmashService `step` (150-158), and PlotService `recoverFallen` every 0.5 s (104-122, 141-146).

How auto-smash presence works:
- Each session holds `presenceUntil` and `anchor` (SmashService.luau:51-58).
- `step` runs 4 times a second on Heartbeat (264-281).
- Three things reset presence:
  - a `Smash.Start` tap (205-206, 213)
  - a step of `presenceMoveStuds` = 2 studs (154-157)
  - `GearService.Upgraded` (284-289), which does not lift a pause.
- Buying a snack does not reset it.
- At `presenceSeconds` = 600 the state turns "Paused" (162-164). It shows "Warn" for the last 30 s (166). Only `Smash.Start` resumes it (159-161).
- So an "On" state only proves the player was there in the last 10 minutes. Counting it as active play would credit up to 10 AFK minutes per tap. The playtime board needs a shorter idle window, set in GameConfig.

## 5. Init order, remotes and loops
Init order in Main.server.luau:
1. `PlayerData.Configure` (42)
2. library Inits (45-50)
3. game service Inits (53-104), with `RebirthService.Init` last
4. hooks (140-142)
5. `Receipts.Start` (145)
6. `PlayerData.Start` (148)

Where Leaderboard.Init goes:
- default.project.json already syncs Leaderboard.luau into ServerScriptService.LihFolk, but nothing requires it.
- Add `local Leaderboard = require(Server.Leaderboard)` next to the other requires (21-27).
- Call `Leaderboard.Init` after line 104, and after any new activity service, but before 145.
- It registers a slice and `PlayerData.OnRelease` (Leaderboard.luau:293-310). Registering a slice after Start fails an assert (PlayerData.luau:622).
- A board's `source` must read the profile it is given, never `PlayerData.Get` (Leaderboard.luau:37-38). The pattern is in vendor examples/Main.server.luau:51-60.
- Release hooks start only after the Releasing handlers have finished (PlayerData.luau:570-574). The handlers never yield, and `Signal.Fire` runs them with task.spawn (Signal.luau:103-111). So the final write includes a leaving player's last haul.
- All three values only rise, which fits the default `monotonic` boards (Leaderboard.luau:171-177).
- Put the store names, writeSeconds, refreshSeconds, topN and the idle window in GameConfig. Derive `Config.Leaderboard` from them in src LihFolkConfig, following its rule at lines 5-6. The vendor's config shape is at vendor LihFolkConfig.luau:158-166.

Remotes:
- One module creates them all: `Net` ("The one place that creates remotes", Net.luau:5).
  - `Net.Handle` makes a RemoteFunction (273).
  - `Net.Listen` makes a RemoteEvent (316).
  - `Net.Push` makes a server-to-client event (340).
- They all live in the `LihFolkRemotes` folder (29). Every remote needs a rate (242-244), and a duplicate name fails an assert (229).
- The display needs no new remote: `Leaderboard.Get` and `Leaderboard.Updated` already exist (Leaderboard.luau:296-303).

Loops to copy:
- IncomeService.luau:108-117 is the one to copy for an active-seconds tick:
  - `dt = math.min(now - last, MAX_STEP_SECONDS)` with `MAX_STEP_SECONDS = 5` (24)
  - `tick` skips players who are not loaded (58-59)
  - a per-player fractional `carry` (66-71), cleared when the player leaves (105-107).
- Other loops:
  - the 30 s LastSeen loop (92-104)
  - the Smash Heartbeat clock with `SmashMath.nextHit`, which drops the backlog after a hitch (SmashMath.luau:55-64)
  - the Leaderboard write and read loops (Leaderboard.luau:318-344).
- Autosave only writes dirty profiles, every 30 s (PlayerData.luau:758-774). So calling MarkDirty once a second is cheap.

Files:
- D:\roblox obs\dig-for-animals\src\Server\Main.server.luau
- D:\roblox obs\dig-for-animals\src\Server\Game\Services\DiveService.luau
- D:\roblox obs\dig-for-animals\src\Server\Game\Services\BurrowService.luau
- D:\roblox obs\dig-for-animals\src\Server\Game\Services\IncomeService.luau
- D:\roblox obs\dig-for-animals\src\Server\Game\Services\CoaxService.luau
- D:\roblox obs\dig-for-animals\src\Server\Game\Services\SmashService.luau
- D:\roblox obs\dig-for-animals\src\Server\Game\Services\GearService.luau
- D:\roblox obs\dig-for-animals\src\Server\Game\Services\RebirthService.luau
- D:\roblox obs\dig-for-animals\src\Server\Game\Services\DevTools.luau
- D:\roblox obs\dig-for-animals\src\Server\Game\Services\PlotService.luau
- D:\roblox obs\dig-for-animals\src\Server\Game\Services\Funnel.luau
- D:\roblox obs\dig-for-animals\src\Shared\GameConfig.luau
- D:\roblox obs\dig-for-animals\src\Shared\Pure\SmashMath.luau
- D:\roblox obs\dig-for-animals\src\Config\LihFolkConfig.luau
- D:\roblox obs\dig-for-animals\src\Client\Controllers\BurrowController.luau
- D:\roblox obs\dig-for-animals\vendor\lihfolk-systems\src\Server\PlayerData.luau
- D:\roblox obs\dig-for-animals\vendor\lihfolk-systems\src\Server\Currency.luau
- D:\roblox obs\dig-for-animals\vendor\lihfolk-systems\src\Server\Leaderboard.luau
- D:\roblox obs\dig-for-animals\vendor\lihfolk-systems\src\Server\Shop.luau
- D:\roblox obs\dig-for-animals\vendor\lihfolk-systems\src\Server\Rewards.luau
- D:\roblox obs\dig-for-animals\vendor\lihfolk-systems\src\Shared\Net.luau
- D:\roblox obs\dig-for-animals\vendor\lihfolk-systems\src\Shared\Signal.luau
- D:\roblox obs\dig-for-animals\vendor\lihfolk-systems\src\Config\LihFolkConfig.luau
- D:\roblox obs\dig-for-animals\vendor\lihfolk-systems\examples\Main.server.luau
- D:\roblox obs\dig-for-animals\default.project.json

## module

Leaderboard system report. I only read files; nothing was run. LB = `D:\roblox obs\dig-for-animals\vendor\lihfolk-systems\src\Server\Leaderboard.luau`; Net = `D:\roblox obs\dig-for-animals\vendor\lihfolk-systems\src\Shared\Net.luau`; PD = `D:\roblox obs\dig-for-animals\vendor\lihfolk-systems\src\Server\PlayerData.luau`.

1. Runtime paths (`D:\roblox obs\dig-for-animals\default.project.json`)
- `ServerScriptService.LihFolk` = `vendor/lihfolk-systems/src/Server` (27-29). So the module is `ServerScriptService.LihFolk.Leaderboard`. It needs `ReplicatedStorage.LihFolk.Net` and `script.Parent.PlayerData` (LB 28-30).
- `ReplicatedStorage.LihFolk` = `vendor/lihfolk-systems/src/Shared` (13-15).
- `ReplicatedStorage.LihFolkConfig` = the game's own `src/Config/LihFolkConfig.luau` (16-18). The vendor's `Config.Leaderboard` (vendor `src/Config/LihFolkConfig.luau` 158-166) is not in the place. The game config has no leaderboard section.
- `examples/` is not mapped. `tests/` is mapped only in `test.project.json` (as `LihFolkTests`).
- Not wired yet: `src/Server/Main.server.luau` never requires `Leaderboard`. `Leaderboard.Init` must run before `PlayerData.Start()` (Main 148), because `RegisterSlice` asserts "not started" (PD 622). Init can run only once (Net 229, PD 623).

2. Public API
- `Leaderboard.Init(config)` (280).
- `Leaderboard.Add(player, boardId, amount)` (124-137): counter boards only (it asserts `def.source == nil`, 126). It ignores amounts that are ≤ 0, NaN or infinite. It silently drops the call when `PlayerData.Get` is nil, meaning the profile is still loading or the player is leaving (130-133).
- `Leaderboard.GetRows(boardId)` (272): this server's cached rows, or `{}`.
- Pure helpers: `weekIndex`, `storeNameFor`, `LogEncode`, `LogDecode`, `toStored` (73-106).

`Config` (47-52):
- `boards`: ids must match `^[%w_]+$` (285).
- `writeSeconds`, `refreshSeconds`: default 120, minimum 60 (281-282).
- `exclude(userId) -> boolean`: this is a Config field, not a BoardDef field, so one function covers all boards. It only drops rows when reading (255). Excluded players' scores are still written and still take top-N slots.

`BoardDef` (34-45):
- `storeName`: required, at most 40 characters (286). A new name starts a fresh board (35).
- `period`: `"all"` or `"weekly"` (287). A weekly board uses the store `<storeName>_W<weekIndex>`, and weeks start Monday 00:00 UTC (73-82).
- `source(player, profile) -> number`: reads the profile it is given, not `PlayerData.Get` (37-38). It runs in `pcall` (141). A board with no `source` is a counter board. All-time counters are stored in `profile.Data.Leaderboards.AllTime[boardId]` (134, 148).
- `monotonic`: default true (171). It writes with `UpdateAsync` and cancels when the stored value is already ≥ the new one (172-177). `false` writes with `SetAsync` (179).
- `encode`/`decode`: set both or neither (288). `toStored` rounds down and rejects NaN, infinity, values below 0 and values ≥ 2^53 (97-106).
- `topN`: default 50, clamped to 1-100 (235). It reads one page only.

3. Writes and reads
- Write loop (318-333): one player at a time, spaced `writeSeconds / #players` apart. A board is written only if the value is above 0 and has changed since this server's last successful write (197). A failed write calls `warn` and is retried next cycle (182-185, 200-202).
- On leave: a `PlayerData.OnRelease` hook writes with `force = true` (307-310). `BindToClose` waits up to 26 s live and 3 s in Studio (PD 776-786).
- Read loop (336-344): the first read comes after 0-30 s (0-2 s in Studio), then every `refreshSeconds`. For each board it calls `GetSortedAsync(false, topN):GetCurrentPage()` (238), gets names from `UserService:GetUserInfosByUserIdsAsync` (222), updates the cache and pushes.
- Delay: no profile is loaded when Init runs, so the first write waits a full `writeSeconds` (327-331). A new score shows within about 6 minutes, and in Studio after about 2-4 minutes (computed).

4. Remotes (folder `ReplicatedStorage.LihFolkRemotes`, Net 29, 212-224)
- `"Leaderboard.Get"`: a RemoteFunction made by `Net.Handle` (297-303). It takes one argument, a board id, checked by `T.key(boards)` (Net 108-112). Rate limit: burst 4, 1 per second.
- `"Leaderboard.Updated"`: a RemoteEvent made by `Net.Push` (296) and sent with `FireAll(boardId, rows)` (268).

5. Row format (54): `{ rank, userId, name, displayName, value }`.
- `rank` = `#rows + 1` after exclusion (258), so tied scores get different ranks.
- `name` and `displayName` become `"#<userId>"` if the name lookup fails (260-261).
- `value` = `decode(stored)` if `decode` is set, else the stored integer (262).

6. Client
- `Net.Request("Leaderboard.Get", boardId)` returns `{ ok, code, data }`. `data` is the array of rows (301). Failure codes are `"TooFast"`, `"Invalid"`, `"Busy"`, `"Error"` and `"NetworkError"` (Net 284-313, 385-396).
- `Net.On("Leaderboard.Updated", function(boardId, rows) end)` receives the whole board after every successful refresh, whether it changed or not. Replace the rows; do not merge them.
- Request each board once when the player joins (3 requests fit the burst of 4), then listen for pushes (client example 19-23).
- Both calls wait on `WaitForChild` with no timeout (Net 379). If the server never calls `Init`, the client waits forever.

7. Studio and DataStore failures
- Studio adds `_STUDIO` to every store name (155-160). Writes are not turned off. Max tests in the published place (`D:\roblox obs\roblox\Memory\Memory Index.md` 37). With API access on, Studio writes to that experience's real stores under these `_STUDIO` names (vault "Debugging DataStore Problems" 218).
- Unpublished local place: PlayerData falls back to an in-memory store (PATCH 001, PD 270-289, 739-745). Leaderboard has no such fallback. Its DataStore calls run in `pcall` (169-181, 236-243), so they call `warn` and the rows stay `{}`. If the budget check reports a low budget there, it skips silently instead (199, 231). The files do not show which of the two happens.
- In that case `Leaderboard.Get` returns `ok = true` with `data = {}`. A failed read sends no push.
- Last good board: yes, kept per server in memory. A failed read returns before it touches the cache (240-243). A new server starts with empty rows (290). Rows carry no timestamp or stale flag, so the client cannot tell "loading", "empty" and "failing" apart.

8. Own rank beyond the top N: no. It reads one top-N page (max 100) and has no rank lookup or rank attribute. The vault's build publishes `Rank_<board>` or -1 ("Global Leaderboards End to End" 312, 534), but this module does not. The client can only search `rows` for its own `userId`.

9. Budget logic
- Write gate: writes only when `GetRequestBudgetForRequestType(Enum.DataStoreRequestType.SetIncrementSortedAsync) > 10`, except the write on leave (199).
- Read gate: skips a board when the `GetSortedAsync` budget is below 2 (231). It logs no warning.
- The header (12-13) quotes writes of 30 + 5 × players and pages of 5 + 2 × players per minute. The vault cheat sheet gives the same numbers (32-33).
- Our case (computed): 3 boards, 6 players (`plotCount = 6`, GameConfig 508), 120 s intervals give at most 9 writes and 1.5 pages a minute, against budgets of 60 and 17.
- `GetOrderedDataStore`, `GetSortedAsync`, `GetUserInfosByUserIdsAsync` and both enum items exist in the vault API dump (`D:\roblox obs\roblox\_tools\roblox_api.json`, 2026-10-27).

10. Status
- "Status: reviewed, not run in Studio." (LB 20; line 5 of both examples).
- Spec: "Written for Studio, NOT yet run." (spec 3). It tests the pure helpers only. Its date checks out: 1792972800 is Monday 2026-10-26, week 2964 (computed).
- The game's Main has run in Studio (Main 11), so Net and PlayerData have run. Leaderboard has never run.

11. Wrong or risky
1. `encode` (101), `decode` (262), `exclude` (255) and `budget()` (162-164) run inside the loops without `pcall`. One error stops that loop until the server shuts down.
2. A broken `source` fails silently: it runs in `pcall` but logs no warning (141-142).
3. Monotonic boards never go down. Undoing a rollback or a wrong score needs a new `storeName`.
4. There is no delete. `exclude` only hides a player. A right-to-erasure request needs a manual removal from each ordered store.
5. Weekly store names in Studio can pass Roblox's 50-character limit: 40 + `_W2964` + `_STUDIO` = 53 (vault cheat sheet 26). This does not affect us, since all three boards are all-time.
6. `Add` loses the last part of a session (130-133). For active minutes, a source board on a field the game owns is safer. Top that field up in `PlayerData.Releasing`, which fires before the release hooks (PD 570-574; `Signal.Fire` uses `task.spawn`).
7. `nameCache` (61) is never refreshed, so name changes only show on new servers.
8. Coins: `profile.Data.Currency.Earned.Coins` already exists and is capped at 2^53 - 1 (`Currency.luau` 143, 194). No encode is needed.

These findings match section 5 (lines 53-66) of `D:\roblox obs\dig-for-animals\art\world\kit\research\leaderboard_game_stats_v001.md`.

## client

Corrections to the brief
- `Board<Key>Size` and `...TitleSize` are not attachments. They are Vector3 attributes on the stand model (X = width, Z = height) (StandSetup.luau 18, 237-239; HubBuild.luau 555-559). The face, `Aim` and `Title` sockets are Attachments on `Root`.
- Nothing in src calls `Leaderboard.Init` yet (src/Server/Main.server.luau 45-104 starts the other systems). Until something does, `Net.On` and `Net.Request` wait forever, because they call `WaitForChild` with no timeout (Net.luau 223, 379).

1. Controller
- New ModuleScript `src/Client/Controllers/LeaderboardController.luau`. Give it the same header as the other controllers (`--!strict`, Install, Status) and one `Start()`. Main.client.luau requires it with the others (11-23) and calls it after `HubController.Start()` (38). Main runs the Starts one after another (29-40), so Start must not yield.
- Remotes, as in HudController.luau 20-22: `Net = require(ReplicatedStorage:WaitForChild("LihFolk"):WaitForChild("Net"))`.
  - Inside a `task.spawn`, first call `Net.On("Leaderboard.Updated", fn(boardId, rows))`. Then call `Net.Request("Leaderboard.Get", boardId)` for each board, one after another (Leaderboard.client.luau 19-23).
  - Get allows one request at a time, with a burst of 4 and 1 per second (Net.luau 40-41; Leaderboard.luau 297-303). Parallel calls return "Busy".
  - Cache the rows. Never ask again on stream-in. Type-check the pushed values. Send nothing else.
- The stand is `Station<n>_Leaderboards.LeaderboardStand` (HubBuild.luau 530, 595-597).
  - n changes, so never hard-code Station7.
  - The stand streams in and out as one piece (`Atomic`, StandSetup.luau 195; streaming is on, default.project.json 7-9).
  - Ask the world session to tag it in `standStall` (`CollectionService:AddTag(stand, kind.model)`). Then use `GetTagged` and `GetInstanceAddedSignal`.
  - Fallback: `workspace.DescendantAdded`, watching for a Model named `LeaderboardStand`.
- Each time the stand streams in, make one client Part per key (`Money`, `Diggers`, `Playtime`) and per face (list and `Title`), as in StandTestArea.luau 307-309:
  - size (w, h, 0.05) and `CFrame.lookAt(face.WorldPosition + look * 0.03, aim.WorldPosition)`;
  - invisible and anchored, with no collide, query, touch or shadow;
  - parented under the stand, so it goes away when the stand streams out.
  - Set the SurfaceGui's `Adornee` to it.
- Build the six SurfaceGuis once, as direct children of PlayerGui. The own row and the strip are different for each player (leaderboard_vault_v001.md 14). Change `.Text` only when rows arrive (line 66).

2. Theme and Kit
The Gui modules are synced into the game but nothing uses them. No controller requires them. Theme.luau 15 says "not in the game", Kit.luau 17-18 says "drafts", and Gui/Hud.luau 18 says "Not wired into the game yet". Max approved the style, but he reviews each screen before it goes into the game (vault "GUI direction" note, 18-21). Requiring them has no side effects. So: use `script.Parent.Parent:WaitForChild("Gui")`, show Max a capture, then update both Status lines.
- Reuse:
  - `Theme.Font.Body` (FredokaOne, line 29; the same font as Ui.luau 48)
  - `Theme.Color.PaperInk` (62), `Theme.Color.Tape` (64), `Theme.Color.PaperLine` (61), `Theme.Ink`, `Theme.White`
  - `Kit.new`, `Kit.frame`, `Kit.corner`, `Kit.stroke`, `Kit.list`
  - `Kit.text` with `Stroke = 0`. By default it puts a 2.5 px stroke on white text (Kit.luau 172-175), and the vault caps strokes at 7% of the text size (line 36). `Kit.text` cannot truncate or set AutoLocalize, so set both afterwards.
- Do not use:
  - `Device` and `Kit.fitPanel` (they scale for the screen).
  - `Kit.image`, `Kit.tile`, `Kit.tape`, `Kit.panel`. Nothing draws until `Assets.Ids` is filled (Assets.luau 12-13, 19-33).
  - Buttons, `Kit.scroll`, `Kit.spin`.
  - `Theme.Color.PaperFaint` (contrast only 3.2:1).
  - `Ui.label` (it uses TextScaled, Ui.luau 119).
- If Max says not yet: put the same values in config and build with `Ui.make`, `Ui.corner`, `Ui.outline` (Ui.luau 30-58).
- Nothing in src sets AutoLocalize. Set it to false on ranks, names and values (vault line 18; StandTestArea.luau 334). Leave titles and status lines localizable.
- Icons: `Ui.icon("coin")` and `Ui.icon("shovel")` exist (Ui.luau 100-110). Add an "hourglass" kind; AssetMap has none.

3. Numbers
Reuse `Ui.number` (Ui.luau 168-189), the formatter the HUD uses (HudController.luau 369). Its rules:
- It rounds to a whole number.
- Under 1000 it prints the plain number ("877").
- Otherwise it divides by 1000 (K, M, B, T, Qa), keeps two decimals rounded down and drops trailing zeros: "18.2K", "12.34K", "99.99K", "9.81B".
- The widest result below Qa is 7 characters ("999.99K").

Quirk: I reran its arithmetic. A float rounding error shows some values one hundredth too low: 1150 shows as "1.14K" (1,142 of the integers from 1,000 to 199,999). The HUD has the same error. Fix it once in `Ui.number`, not in the board, so both stay identical (`Ui.luck` guards against the same error, line 195).

Do not use `Hud.Number` (Gui/Hud.luau 52-72). It is a second formatter with 3 digits, and the vault asks for one formatter (line 17).

Playtime comes in whole active minutes. Round everything down:
- under an hour: "45m"
- under 100 hours: "12h 5m" (drop "0m")
- otherwise: `Ui.number(math.floor(m / 60)) .. "h"` ("412h")
- The widest is "99h 59m".

4. One board
Both SurfaceGuis: `Face = Front`, `SizingMode = PixelsPerStud`, `PixelsPerStud = 40` (the tested value; the hub's signs also use 40), `LightInfluence = 0`, `Brightness = 1`, `AlwaysOnTop = false`, `MaxDistance = 100` set in code (vault line 24), `ZIndexBehavior = Sibling`, `ResetOnSpawn = false`. Beyond 100 studs the painted parchment shows.

Title plate, 6.9 x 1.25 studs = 276 x 50 px:
- Opaque parchment (239, 227, 196) (StandTestArea.luau 49).
- A centred `Kit.list` row: icon 36 px, gap 8 px, title 28 px (0.7 studs) in the board's dark colour. "TOP DIGGERS" is about 185 px wide.

List face, 7.5 x 9 studs = 300 x 360 px, opaque parchment. Side margins of 15 px keep text clear of the angled edges.
- y 6-34: header band in the board's dark colour, corner 6. It shows the unit at 18 px in white: "COINS EARNED", "ANIMALS DUG UP", "ACTIVE TIME". On the Diggers board the unit is in its yellow #F2BE28 instead (7.5:1).
- y 40-300: 10 rows, 26 px apart, text 20 px (0.5 studs).
  - Columns: rank 30 px, gap 6, `row.displayName` 138 px (`Enum.TextTruncate.AtEnd`, about 13 characters), gap 6, value 90 px right-aligned in the dark colour.
  - Rank and name in PaperInk (8.0:1), with a 1 px PaperLine under each row.
  - Optional: 24 px discs behind ranks 1-3, so rank is shown by shape and number, not colour alone (vault line 13).
- Own row (`row.userId == player.UserId`): a Tape band with a 2 px ink `Kit.stroke`.
- y 308-352: the "your place" strip, 44 px, dark colour, corner 8, 2 px ink.
  - Text 26 px (0.65 studs): "YOU  #12" in white on the left, the value on the right in Tape yellow.
  - The rank comes from all fetched rows (topN, default 50, Leaderboard.luau 44), so ranks 11-50 show here.
  - Unranked: "YOU: not in top 50 yet". Empty board: "YOU: not ranked yet".
- y 352-360: 8 px bottom margin.
- Status line: one centred 20 px line in the rows area. "Loading..." until rows arrive; "No one yet. Be the first!" when the list is empty.
  - The server returns `{}` before its first read (Leaderboard.luau 290). So treat an empty Get as loading until the first push, or ask the server side for a ready flag.

Dark colours (kit_config.py 510-511) and their contrast on the parchment:
- Money #98222D: 6.3:1
- Diggers #3B2F25: 10.2:1
- Playtime #0D7068: 4.7:1

The bright colours fail as text (#C7303C 4.2, #14968C 2.9, #F2BE28 1.4). Use them for icons only.

Size check on a 720 px phone, using the vault formula (line 33):
- At 16 studs: rows 16 px, strip 21 px, titles 22 px.
- At about 25 studs (the path pad): rows 10 px, so players walk up to read, as IMPORT.md 297-298 accepts. Strip 13 px, titles 14 px.
- If rows must be bigger: 22 px text on a 27 px pitch, header 24 px, strip 42 px. That still fits 360 px.

5. Config
Keep one shared list, for example `src/Shared/LeaderboardConfig.luau`, required the same way as RareFxConfig (RareFx.luau 35). Key it by the stand's socket keys. Each board has `boardId` (must match the server's ids), `title`, `unit`, `icon`, `dark`, `bright` and `format` ("number" or "minutes"). Add `tag`, `pixels`, `maxDistance`, the layout pixel sizes, the text lines and `topN`. The titles are still Max's call; the council asked for them to come from one list (council_leaderboard_studio_v001.json 130).

Files (absolute)
- D:\roblox obs\dig-for-animals\src\Client\Main.client.luau
- D:\roblox obs\dig-for-animals\src\Client\Controllers\ HudController.luau, Ui.luau, RareFx.luau
- D:\roblox obs\dig-for-animals\src\Client\Gui\ Theme.luau, Kit.luau, Assets.luau, Hud.luau
- D:\roblox obs\dig-for-animals\src\Server\Main.server.luau
- D:\roblox obs\dig-for-animals\vendor\lihfolk-systems\src\Shared\Net.luau
- D:\roblox obs\dig-for-animals\vendor\lihfolk-systems\src\Server\Leaderboard.luau
- D:\roblox obs\dig-for-animals\vendor\lihfolk-systems\examples\Leaderboard.client.luau
- D:\roblox obs\dig-for-animals\art\world\kit\studio\ StandSetup.luau, StandTestArea.luau
- D:\roblox obs\dig-for-animals\art\world\gen\HubBuild.luau
- D:\roblox obs\dig-for-animals\art\world\kit\ IMPORT.md, kit_config.py
- D:\roblox obs\dig-for-animals\art\world\kit\research\ leaderboard_vault_v001.md, council_leaderboard_studio_v001.json
- D:\roblox obs\dig-for-animals\default.project.json
- D:\roblox obs\roblox\Memory\Feedback\GUI direction (dig journal, phone first).md

## tests

LOCAL TESTING FOR DIG FOR ANIMALS (read-only findings)

Roots: repo = D:\roblox obs\dig-for-animals\ (paths below are relative to it); vault = D:\roblox obs\roblox\. "lessons" = vault Memory\Reference\LihFolk library lessons.md. "Training note", "Phase 0/1 Summary" and "World CP2 note" are in vault Projects\Dig for Animals\.

Rule: never select, open, read or sync the published place (placeId 123439356753822). Vault Memory\Projects\Dig for Animals (memory).md line 33 still says "sync scripts there with checksums". That no longer applies.

1. Build a local test place
- Rojo 7.7.1 is at .tools\rojo\rojo.exe (README.md:24-30). I checked the version.
- Use test.project.json. It is the publish tree plus `ServerScriptService.LihFolkTests` (the Runner and 18 library specs), `ServerScriptService.GameTests` (tests\) and `ServerStorage.Dev` (test.project.json:36-49).
- Build to a new file so no older build is overwritten:
  & "D:\roblox obs\dig-for-animals\.tools\rojo\rojo.exe" build "D:\roblox obs\dig-for-animals\test.project.json" -o "D:\roblox obs\dig-for-animals\build\DigForAnimalsDev-Leaderboards.rbxl"
- Open it with `Invoke-Item <file>`. After 30-60 s it shows in `list_roblox_studios` with `file` and no placeId (lessons 189, 435). Pick the window by file name on every call, because ids change after restarts (lessons 308). The world place is open in Studio now: its lock file names PID 56052, which is running.
- The build makes a greybox map at server start with a "TOP DIGGERS" placeholder (src\Shared\ArtConfig.luau:128-131). It has no Dig Cup. The cup is in Station7 of the world place (art\world\kit\IMPORT.md:299-308), and that place has no game code (World CP2 note line 17). Two options:
  - Sync the game scripts into a renamed copy of art\world\studio\DigForAnimals_World.rbxl. Nobody has tried this.
  - Build a test-only `Root` part with the Attachments listed in art\world\kit\studio\StandData.luau (`LeaderboardStand`: `sockets` 597-612, `sizes` 614-620; the axes are explained in StandSetup.luau:23-25).

2. Run the specs through the Studio MCP
- Run them in Play, on the server. Edit mode keeps old copies of required modules (README.md:32-33; lessons 22, 43).
- Call `start_stop_play` with {is_start: true}. Then call `execute_luau` with `datamodel_type` "Server":
    local R = require(game.ServerScriptService.LihFolkTests.Runner)
    local gp, gf = R(game.ServerScriptService.GameTests)
    local lp, lf = R(game.ServerScriptService.LihFolkTests)
    return { gp, gf, lp, lf }
  The README's command passes only `LihFolkTests`, so it skips the game specs (vendor\lihfolk-systems\tests\Runner.luau:94-101).
- Each failure prints `[LihFolkTests] FAIL <path>: <err>`, then a totals line follows (Runner.luau:115-118). Read them with `get_console_output`. The printed errors `bug` and `boom` are deliberate (lessons 12).
- Baseline:
  - Game specs: 5 modules, 87 `it` blocks, 88 results. One `it` runs twice in a loop (tests\DenTables.spec.luau:162-163). The last run, on 2026-11-26, gave 88 passed, 0 failed (Training note line 128).
  - Library specs: 18 modules, 79 passed, 0 failed (Phase 0 Summary line 18).
- A new spec goes in tests\<Name>.spec.luau and returns `function()`. Only `describe`, `it` and `expect` exist (Runner.luau:73-87). The matchers are `.to.equal`, `.to.be.ok`, `.to.be.near`, `.to.throw`, `.to.be.a` and `.never`. Specs test pure logic only (tests\CoaxMath.spec.luau:1-6). Put the maths in src\Shared\Pure\.

3. How earlier sessions synced code, with checksums
- Into an open, unpublished place:
  1. Run `python tools/make_bundle.py test.project.json`.
  2. In build\sync, run `python -m http.server 34999 --bind 127.0.0.1`.
  3. Run tools\sync.luau in Edit mode through `execute_luau` (README.md:35-42).
  It creates or updates scripts, never deletes, and returns `{created, updated, same}` (tools\sync.luau:8-41). It skips model files (tools\make_bundle.py:55). Later sessions turned `HttpEnabled` on and back off in the same call (lessons 143, 435).
- The check compared each script's `Source` length and Adler-32 with Python's `zlib.adler32` of the UTF-8 file, with CRLF changed to LF (lessons 77).
  - Writes were guarded: "CHANGED IN THE PLACE" refused the write, and "ALREADY CURRENT" skipped it.
  - They also diffed per-line Adler-32 hashes against the last copy pushed (lessons 179-180, 329).
  - The repo has no checksum script.
- Those syncs went into the published Team Create place, as inline `[==[...]==]` strings, because that place refuses localhost (Training note line 126; lessons 75-80). That is not allowed now. For a local place, rebuild with Rojo instead.

4. DataStores in a local unpublished place
- PlayerData (vendor\lihfolk-systems\src\Server\PlayerData.luau):
  - `GetDataStore` fails there. In Studio with `PlaceId == 0`, it then uses an in-memory store and warns "UNPUBLISHED PLACE ... NOTHING IS SAVED" (735-749; PATCHES.md 001).
  - Data lasts one Play session. Request budgets, the JSON round trip, throttling and lease contention are not exercised (301-304; PATCHES.md:23-25).
  - Store names end in `_STUDIO` in Studio (735).
  - Test switches are the ServerStorage attributes `TestProfileKey` and `SimulateLoadFailure` (313-319, 505-508).
- Leaderboard (vendor\lihfolk-systems\src\Server\Leaderboard.luau, status "reviewed, not run in Studio", line 20):
  - It has no in-memory stand-in. Its OrderedDataStore writes and reads run inside `pcall`. They only warn, or they are skipped when the request budget is low (166-186, 199, 231-242).
  - So in a local place `Leaderboard.Get` returns `{}` and `Leaderboard.Updated` never fires.
  - The profile counters do work (`Leaderboard.Add` and the `Leaderboards` slice: 124-137, 293).
  - To see rows locally, add a Studio-only `PlaceId == 0` stand-in, or a Studio-only feed of rows. A stand-in edits the vendor folder, so it needs a PATCHES.md entry.
  - Its write and refresh loops run at most once a minute (281-282).
- DevTools `Coins` uses `Currency.Set`, which "Does not count as earned" (src\Server\Game\Services\DevTools.luau:44-45; vendor Currency.luau:218). A test hook for the money board must use `Currency.Add` (180-194).
- Real saving and ranking can only be tested in a published place. Max tests that.

5. Play-test recipe
1. Build and open the place. Confirm the window shows `file` and no placeId.
2. Call `start_stop_play` with true. `get_studio_state` should list Server and Client.
3. On the server, run the specs. Expect the UNPUBLISHED PLACE warning and no errors.
4. On the server, set state with `game.ServerStorage.DevTools:Invoke(action, userId, a, b)`. The actions are in DevTools.luau:9-12, and a nil userId means the first player. Add leaderboard actions there. DevTools refuses to run outside Studio (line 34).
5. On the client, `require(ReplicatedStorage.LihFolk.Net)`. `Net.Request` and `Net.On` reach the live server handlers as that player. Keep listeners in `_G` (lessons 99). Required modules are separate copies, but instances are shared, so read the SurfaceGui text and log it with `GetPropertyChangedSignal` (lessons 156, 182).
6. Keep each call under about 40 s. `execute_luau` times out at 50-90 s (lessons 452).
7. For active time, use real input through `user_keyboard_input`. To shorten a timer, edit the config's `Source` for one session, then sync again from disk (lessons 35).
8. For captures, count `RenderStepped` first and take one capture at a time. Do not use `video_capture` (lessons 85-89, 192). Take a distant SurfaceGui twice (lessons 138).
9. Two players:
   - `start_stop_play` takes only `is_start` and `studio_id`, so it gives one player.
   - Two players need Studio's "Server & Clients" test (F7, separate windows; vault 01 Studio and Workflow\Testing Modes - Play Run and Multi-Client.md lines 33, 55). Max has to start it.
   - That note also lists `StudioTestService:ExecuteMultiplayerTestAsync` (line 98). Nobody has tried it here.
   - It is unknown whether the MCP can reach those windows. Check `list_roblox_studios`.
   - Players in that test have negative UserIds, so their names show as `#<userId>` (Leaderboard.luau:260-261).
   - No phase has tested two players yet (Phase 1 Summary line 67; Training note line 153).
10. Call `start_stop_play` with false. Never save the build over another file.

## afk

ACTIVE PLAY MINUTES: WHAT THE VAULT SAYS, AND A PROPOSED RULE
(Notes are cited by title and line. Full paths are at the end.)

WHAT THE VAULT RECOMMENDS
- Count on the server, from things it can see: accepted remotes, purchases, movement and chat. Never trust a client ping that says "I'm active" (AFK Detection Idle Kicks and AFK Reward Rules :33).
- Do not use `Player.Idled`. It runs on the client and fires about 2 minutes into idleness. Held keys, autoclickers and anti-AFK scripts get past it and past the ~20-minute disconnect (:25-29, :106; Autoclicker and Macro Detection for Combat Remotes :114).
- Combine signals, and set the limits generously so players reading a menu are not cut off. Menu activity may extend a timer but never grant one (AFK note :74, :85). One option is to pause playtime timers after a few minutes without input. Either way, "the caps matter more" (Retention and Return Hooks :239).
- Movement alone is a weak signal. Conveyors and auto-walk fool it (AFK note :74). The client simulates its own character, so measure ground (XZ) distance (Detecting Movement Exploits - Speed Fly Noclip Teleport :18, :20).
- Auto-play: "treat assisted input as active play when it is player-enabled and the player is present" (Accessibility Cross-Links for QoL Settings :58).
- Macros: make them pointless with server caps and hold-to-repeat (Autoclicker note :18, :27-28). Use presence checks at random times and in random spots (:102). Give less reward after long stretches with no variety (:103). Cap rewards per time window (:111). Timing statistics are soft signals only. Never kick or ban on them (:66, :106).
- Cap AFK gains per session or per day. Playtime gifts need some activity in each interval (AFK note :95-96). Discovery counts only 60 minutes per user per day (Discovery and the Algorithm :50).
- Do not rank raw playtime. Weekly resets help newcomers (Social Design and Multiplayer Play :226-227).
- The profile is the truth. Board writes never lower a score. Add a max-gain check (Global Leaderboards End to End :28, :124-135, :236).

THIS GAME TODAY
- Auto-smash runs on the server, 4 smashes a second, until Stop. It pauses after `presenceSeconds = 600` with no tap, no purchase and no step of `presenceMoveStuds = 2` (GameConfig.luau:356, :362-364).
- That step check measures 3D distance: `(root.Position - anchor).Magnitude` (SmashService.luau:154). So jumping in place, by hand or by macro, keeps it smashing.
- Dig Power above the Magma Core gate (`powerRequired = 90000`, GameConfig.luau:202) opens nothing today. Past that gate, a long smash-only stretch is probably idle.
- Longest smash session in the simulation: 2:30 for the typical bot, 5:48 for the trainer bot (Dig for Animals - Training, Luck and Auto-Smash :87).
- A swing at a den gate is dropped (DiveService.luau:428). So a held dig key stalls at the first den.

PROPOSED RULE
```lua
GameConfig.ActiveTime = {
	tickSeconds = 5,           -- every 5 s, add the elapsed time while the window is open (at most 10 s per step)
	windowSeconds = 120,       -- a play action counts the next 2 minutes
	helperMaxSeconds = 300,    -- helpers stop 5 min after the last play action
	smashOnlyMaxSeconds = 900, -- smash taps on their own stop counting after 15 min
	dailyCapMinutes = 180,     -- per UTC day; 0 = no cap
}
```
1. Play actions open the window. Only calls the server accepts count: `Dive.Start`, a `Dig.Swing` that moves the digger, `Den.Coax`, `Den.Tap`, `Den.Skip`, `Dive.Surface`, `Burrow.Release`, `Burrow.ResolveOverflow`, `Gear.EquipSnack`, a successful `Gear.Upgrade`, `Shop.Buy` or `Rebirth.Request`, `Smash.Start` (also KEEP GOING) and `Smash.Stop`.
2. Helpers keep an open window open longer but never open one. Helpers are: auto-smash while `SmashState` is "On" or "Warn"; walking 4 or more studs across the ground in a 2 s sample; menu reads (`Burrow.Snapshot`, `Den.GetOdds`, `Den.Preview`). Jumps never count.
3. Variety: after 15 minutes in which the only play actions were smash taps, those taps stop opening the window. A dive or a purchase resets this.
4. Cap: 180 counted minutes per UTC day, using one shared day formula. No per-session cap is needed, because the daily cap covers it.
5. Saving: count only while the profile is loaded. Add a new integer key, for example `Play.ActiveSeconds`. Reconcile fills it in for old profiles, so `schemaVersion` does not change (leaderboard_game_stats_v001.md:51). Add the last tick in `PlayerData.Releasing`. The board value is `floor(ActiveSeconds / 60)`. Refuse any gain larger than the wall-clock time since the last write.
6. Review: log each session's minutes, its share of smash time and how spread out the action intervals are. Exclude a player only after a person has looked (`exclude`, Leaderboard.luau:51). Never ban automatically.

WHY THESE NUMBERS
- 120 s: Roblox's `Idled` first fires about 2 minutes into idleness. The window covers a reveal card, the 45 s burrow-full panel and the wait after a dive.
- 5 minutes for helpers: this covers a typical smash session and a walk across the hub. Hold-E counts while the player is there, as the accessibility note asks. An AFK player, a walking macro or a jumper gets at most 5 minutes per real action.
- 15 minutes smash-only: far longer than the longest simulated session. It stops a station macro that only taps E.
- 180 minutes a day: an overnight farm gets 3 hours at most. Set it to 60 to reward play days, the way discovery does.
- Show the cap on the board (AFK note :97: label what AFK gives).

OPEN FOR MAX
- All-time or weekly board? The vendored module supports `period = "weekly"`, fed by `Leaderboard.Add` (Leaderboard.luau:36-40, :124).
- Separate fix: measure the smash presence step across the ground, so a jump does not count as a step.

FILES
D:\roblox obs\roblox\58 Player QoL and Game Tweaks\AFK Detection Idle Kicks and AFK Reward Rules.md
D:\roblox obs\roblox\58 Player QoL and Game Tweaks\Accessibility Cross-Links for QoL Settings.md
D:\roblox obs\roblox\22 Anti-Exploit and Security\Autoclicker and Macro Detection for Combat Remotes.md
D:\roblox obs\roblox\22 Anti-Exploit and Security\Detecting Movement Exploits - Speed Fly Noclip Teleport.md
D:\roblox obs\roblox\10 Game Design and Genres\Social Design and Multiplayer Play.md
D:\roblox obs\roblox\10 Game Design and Genres\Retention and Return Hooks.md
D:\roblox obs\roblox\11 Monetization Publishing and Live Ops\Discovery and the Algorithm.md
D:\roblox obs\roblox\24 Worked Builds\Global Leaderboards End to End.md
D:\roblox obs\roblox\Projects\Dig for Animals\Dig for Animals - Training, Luck and Auto-Smash.md
D:\roblox obs\dig-for-animals\src\Shared\GameConfig.luau
D:\roblox obs\dig-for-animals\src\Server\Game\Services\SmashService.luau
D:\roblox obs\dig-for-animals\src\Server\Game\Services\DiveService.luau
D:\roblox obs\dig-for-animals\vendor\lihfolk-systems\src\Server\Leaderboard.luau
D:\roblox obs\dig-for-animals\art\world\kit\research\leaderboard_game_stats_v001.md
