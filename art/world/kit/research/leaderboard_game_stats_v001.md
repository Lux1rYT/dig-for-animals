# Leaderboards: game stats and board needs (v001)

Research for Max's three boards: top money, top playtime, top diggers. Files read only. Paths are under
`D:\roblox obs\dig-for-animals` (`LF/` = `vendor/lihfolk-systems/`; game services in `src/Server/Game/Services/`); vault notes are cited by title. "computed" = my arithmetic, "guess" = my judgement.

## Context

- Leaderboards belong to Phase 4 (Social), not started. The plan named "deepest dig, richest burrow": "The numbers they need are saved from Phase 1" [Dig for Animals - Brief §4, §8; Dig for Animals, Status; Dig for Animals - Technical Plan (Phases 0-2) §4].
- The greybox hub has a "TOP DIGGERS" sign, "Leaderboards arrive in Phase 4" [src/Shared/ArtConfig.luau `Hub.boards`; src/Server/Game/Services/WorldDress.luau].
- The library module ships in the place (`ServerScriptService.LihFolk.Leaderboard`) but nothing requires it; the game's LihFolkConfig has no `Leaderboard` section [default.project.json; src/Server/Main.server.luau; src/Config/LihFolkConfig.luau].

## 1. Money

- The one currency is `Coins`: `Coins = { start = 0, paid = false, leaderstat = true }` [src/Shared/GameConfig.luau], shown in the player list as leaderstat `Coins` [LF/src/Server/Currency.luau].
- UI text says "coins" ("Not enough coins yet.", "Coins per second"); the HUD shows a coin icon and "1.23K"-style numbers [src/Client/Controllers: HudController, ShopController, RebirthController, Ui `Ui.number`].
- Both numbers are saved: slice `Currency = { Balances = { Coins }, Earned = { Coins } }` [Currency.luau; Technical Plan §6].
  - `Balances.Coins` is the balance. A rebirth sets it to 0 [RebirthService.luau].
  - `Earned.Coins` is lifetime earned. `Currency.Add` raises it, `Currency.Set` does not; read with `Currency.GetEarned` [Currency.luau].
  - Gap: coins paid on leave (`BankOnRelease`, the held-animal `Releasing` handler) go straight into `Balances`, skipping `Earned` [BurrowService.luau].
- Recommendation: rank `Earned.Coins`. It never drops, so it fits the module's default "never lower" write. Spending and rebirths lower a balance, so a balance board needs `monotonic = false`, and everyone who rebirths falls off it (computed; guess: it also rewards hoarding). `CoinsEarned` is the library's own example board [LF/examples/Leaderboard.server.luau].

## 2. Playtime

- Not saved anywhere. Near misses: `Burrow.LastSeen`, a timestamp for offline pay [IncomeService.luau]; `Meta.Created`, profile creation time [PlayerData.luau]; Funnel's session clock, memory only [Funnel.luau].

## 3. Top diggers

Slice `Dig = { Power, Hits, Dives, RecordDepth, RecordLayer, Animals }` [DiveService.luau; Technical Plan §6].

| Candidate | Saved as | Notes |
|---|---|---|
| Animals dug up | `Dig.Animals` | Every carried animal at dive end, also on leaving mid-dive; kept through rebirth [DiveService.luau] |
| Deepest depth | `Dig.RecordDepth` (m), `RecordLayer` | Personal Record, kept through rebirth [Dig for Animals, Q8]; "the future leaderboard value" [Technical Plan §6]. Stops at 1,200 m [GameConfig `Layers`] |
| Dig Power | `Dig.Power` | Rebirth sets it to 0 [DiveService `ResetForRebirth`] |
| Dives | `Dig.Dives` | Lifetime |
| Smashes | `Dig.Hits` | +1 per boulder smash [DiveService `AddPower`] |
| Swings | not saved | `swing()` counts nothing [DiveService.luau] |
| Blocks dug | no such thing | Depth is metres, 125 swings per layer [GameConfig] |
| Species found | `Burrow.Index[species].N` | At most 29 species [GameConfig] |

Recommendation: `Dig.Animals`, shown as "animals dug up".
- Saved since Phase 1, lifetime, only goes up.
- No ceiling. Depth ties every late player at 1,200 m; species tie at 29 (computed).
- Each animal takes a dive and a coax. Dig Power and smashes grow unattended during auto-smash, up to 10 minutes [GameConfig `presenceSeconds`; Dig for Animals - Open Questions and Risks].
- Risk: the world brief removes the map the dive code is built on; that scripting change was not planned then [Dig for Animals, log 2026-11-27, W3]. Metres may change; an animal count should survive (guess).
- If Max wants depth: store `metres x 1e9 + animals` so animals break ties (computed: at most about 1.2e12, below 2^53).

## 4. New fields and schema

Money and diggers read existing fields. Only playtime needs a new server field (swings too, if picked).
The store is `DigForAnimals_PlayerData_v1`, `schemaVersion = 1`, `migrations = {}` [GameConfig `Data`; src/Config/LihFolkConfig.luau]. On load, `PlayerData.prepare` fills missing keys from slice defaults (`reconcile`) without overwriting [LF/src/Server/PlayerData.luau]. So a new key (say `Dig.PlaySeconds = 0`) or a new slice needs no migration and no version bump. Do not bump `schemaVersion`: a server on the old build refuses ("newer") any profile a new build saved [PlayerData.prepare]. Old profiles start at 0 playtime; no history exists. Proposal (guess): count it on the server, adding elapsed `os.clock()` per loaded profile in a loop with a hitch cap (as IncomeService does), plus the rest in a `PlayerData.Releasing` handler. `Releasing` fires before the release hooks, so the board's last write sees it [PlayerData `release`]. `Leaderboard.Init` registers slice `Leaderboards` (free here) and must run before `PlayerData.Start` [Leaderboard.luau; PlayerData `RegisterSlice`]. A counter board could hold playtime in `Leaderboards.AllTime`, but `Leaderboard.Add` needs an active profile, so each session's tail is lost (guess: use an own field).

## 5. The vendored system

Storage [LF/src/Server/Leaderboard.luau]:
- `DataStoreService:GetOrderedDataStore(storeName)`, key `tostring(userId)`, integer value.
- `BoardDef`: `storeName` (40 chars max; vendor example `"LB_CoinsEarned_v1"` [LF/src/Config/LihFolkConfig.luau]), `period` (`"all"`/`"weekly"`), `source(player, profile)` (read the given profile), `monotonic` (default true), `encode`/`decode`, `topN` (default 50, clamped 1-100). Board ids match `^[%w_]+$`.
- Monotonic: `UpdateAsync` that never lowers a score; otherwise `SetAsync`.
- Weekly: store `<storeName>_W<weekIndex>`, weeks from Monday 00:00 UTC. Studio uses `<name>_STUDIO`.
- Writes per player and board every `writeSeconds` (default 120, min 60), only if changed and above 0, skipped on a low budget, plus a forced write on leave (`PlayerData.OnRelease`).
- Reads one page per board every `refreshSeconds` (default 120, min 60): `GetSortedAsync(false, topN):GetCurrentPage()`, names from `UserService:GetUserInfosByUserIdsAsync`, `exclude(userId)` filter.
- Integers below 2^53; `LogEncode`/`LogDecode` beyond. Currency caps `Earned` at 2^53 - 1, so raw coins pass (computed).
- Three boards, 6 players [GameConfig `Map.plotCount`]: about 9 writes and 1.5 reads a minute; the module quotes budgets of 60 and 17 (computed).
- "reviewed, not run in Studio"; the spec covers pure helpers, "NOT yet run" [LF/tests/Leaderboard.spec.luau].

Display: none. No SurfaceGui, part names, faces, sizes or attributes. It serves rows: remote `Leaderboard.Get(boardId)`, push `Leaderboard.Updated(boardId, rows)` to all clients, server `Leaderboard.GetRows(boardId)`. Row = `{ rank, userId, name, displayName, value }`. The client example only prints them [LF/examples/Leaderboard.client.luau]. The game writes the display; the model gives it surfaces.

What the board model should give (hub conventions):
- One flat face per board, each a socket on the invisible `Root` part plus a Vector3 size attribute (width X, height Z), like `SignFace`/`SignSize`, `PanelWord`/`PanelWordSize`; `SignPixels` 40 [art/world/kit/IMPORT.md; art/world/kit/studio/StandData.luau; art/world/gen/HubBuild.luau carrier `Vector3.new(size.X, size.Z, d)`].
- Faces `"Front"` (ring path) or `"Back"` (pit) only [HubBuild `standStall`].
- For the hub station `{ id = "Leaderboards", label = "Top Diggers Board", icon = "TOP", group = "info" }` [art/world/gen/WorldConfig.luau]: an `Attendant` socket (or `npcAt`), `SignFace` and `SignBack` (or an `iconSocket`), a size attribute per board socket, or the build stops [HubBuild `standStall`].
- Slot 16 x 16, at most 21 studs high, 0.25 inside, off both prompt pads [art/world/kit/README.md]. Slot 9 got a low stall so southern plots see the map [WorldConfig `stationOrder` comment]; measure before going taller (guess).
- Row count is the model's choice, up to `topN` (guess: about 10 legible rows per face).
