# Admin desk (DIGCAST TX-1): server-side brief for the game-code chat

From the GUI chat, 2026-12-07. Kept in the repo at `art/ui/admin/` with the judge's spec `admin_final.json`, so no
temp cleanup loses them. Sent to the game-code chat on 2026-12-07.

**Status: queued for after S3.** Max has approved the desk's look (G36) and its admin list. He has **not** approved the
server work yet: nothing is wired and no server code is due until he says so.

## Max's words and decisions

- Ask (2026-12-05): "make an admin panel that i can send messages, change weather events, change server luck and etc on
  ALL servers ... The GUI doesnt have to match the games theme just make it unique and good, come up with ur own designs
  and more buttons if that is needed."
- 2026-12-07, asked in the GUI chat:
  - The sample: "Yes, build the rest" (G36).
  - Who counts as an admin: "A list of user ids". Only accounts listed in config; for now that is Max's user id only, as
    owner (the master chat, 2026-12-07). He adds mods by id later. No group-rank access.

## Who does what

- **GUI chat:** the screens only: `src/Client/Gui/AdminPanel.luau` (the shell), `AdminKit.luau` (the look) and one
  module per page (`AdminAir`, `AdminCast`, `AdminSky`, `AdminLuck`, `AdminEvents`, `AdminPlayers`, `AdminNetwork`,
  `AdminLog`, `AdminSetup`). It draws what it is given and sends requests; it
  never decides an outcome.
- **Game-code chat:** everything else:
  - the server side, plus the client controller that opens the panel for admins and wires it to the remotes;
  - the admin list in `GameConfig` (or a ServerScriptService module, as it prefers).

The GUI chat does not edit `GameConfig`, `src/Client/Controllers`, `src/Server` or `src/Shared`.

## The contract the GUI is built against

The full detail is in `admin_final.json` (this folder, `art/ui/admin/`), under the keys `serverApi`, `confirmAndStates` and `risks`. In
short:

**Remotes** (`ReplicatedStorage.AdminTX`):
- `Hello()`: is this user an admin, their role and permissions, this server, the server and player counts, the effects on
  air, the sky state, the luck state, the log tail, the limits, and dry run.
- `Preview(req)`: returns a sentence built from live numbers, the fact lines and a single-use token that lasts 30 s.
- `Execute({ token, expect })`, or `Execute(req)` for actions that need no confirm.
- `Stop({ effectId })`.
- `Query` (read-only): players, a player, servers, the log.
- `Push`, server to client: `tx` progress (sent, progress, applied, partial, refused, failed, with acks, total and
  missing), `preview`, `effects`, `network`, `log`, and a `beat` every 5 s. With no Push for 15 s the client shows LINK
  LOST.

**A request:** `{ action, scope = { kind = "ALL" | "THIS" | "SERVER", id? }, args, clientReqId }`. The sample sends
`{ action = "Luck.Set", scope = { kind }, args = { mult, minutes } }`.

**Actions:**
- `Msg.Banner`, `Msg.Chat`, `Msg.Countdown`, `Poll.Start`, `Poll.End`.
- `Sky.Force`, `Sky.Clear`, `Sky.Extend`, `Sky.Skip`, `Sky.Swap`, `Cycle.Set`, `Cycle.Resume`.
- `Luck.Set`, `Luck.Extend`.
- `Event.GoldRush`, `Event.LuckyHourAll`.
- `Schedule.Add`, `Schedule.Cancel`.
- `Player.Give`, `Player.Gear`, `Player.GiveAnimal`.
- `Mod.Warn`, `Mod.Mute`, `Mod.Kick`, `Mod.Ban`, `Mod.Unban`, `Player.Join`.
- `Server.SoftRestart`, `Server.Ping`, `Effect.Stop`, `Effect.StopAll`.

**Server work (summary of the spec):**
- Check the allowlist and the role on every call. A MOD may only use `Msg.*`, `Mod.Warn`, `Mod.Mute` and `Mod.Kick`.
- Rate limits, with `clientReqId` making a repeated request safe.
- Clamp every argument.
- Filter text on the sending server.
- Send to other servers with MessagingService (`ATX_CMD`), and have them answer (`ATX_ACK`).
- MemoryStore holds the server list (`ATX_Servers`) and the timed effects (`ATX_Effects`), so a server that missed a
  message catches up within 15 s.
- Bans use `Players:BanAsync`.
- The log is written on the server (MemoryStore for the recent entries, DataStore for the last 500).
- A DRY RUN mode.

## Points to check against today's game: answered by the game-code chat (2026-12-07)

- Gear: the server's `Gear.Upgrade` kinds are Shovel, Backpack, Habitat, Room (plot space, `PlotService.SetSpace`) and
  Boulder. Lantern and Cage are left off. The GEAR page now has five ladders: it sends `Player.Gear` { gear = "Shovel" |
  "Backpack" | "Habitat" | "Room" | "Boulder", delta = 1 or -1 } and shows Room as "Plot Space". Each ladder's tier and
  top come from the player's state (`gear[i] = { kind, label?, tier, max }`).
- Server luck: D3's rarest-first roll has no x32 cap. The LUCK page reads `GameConfig.Roll.maxLuck` (the 1e15 sanity
  ceiling) as `state.luck.cap`; a cap that high shows as "UNCAPPED" and the maths line drops the cap term. Nothing in the
  GUI hard-codes 32. The confirm line says "x each player's own luck · uncapped".
- Gold Rush: biome only, no rules in GameConfig (confirmed). The page sends a biome id or "RANDOM" and a length.
- Sky events: the 11 ids in `GameConfig.SkyEvents`. Gold Rush and Lucky Hour reuse the existing banners and the x2
  Lucky Hour.
- Action names: the game-code chat will review the request names below and tell the GUI chat about any rename.

## Order

The GUI chat built all eight pages and the SETUP drawer on 2026-12-07, in the UI preview place with made-up data
(captures: `art/ui/screens/v031b_*`; vault note: Projects/Dig for Animals/Dig for Animals - GUI Drafts (round 31)). The
server side is the game-code chat's, queued for after S3. Nothing is wired until Max says so.

## Requests the built desk sends (2026-12-07, round 31 phase B)

Where this list and the spec's action list above differ, this one is what the GUI sends today (for example
`Event.LuckyHour` for `Event.LuckyHourAll`, `Player.Add` and `Player.Set` for `Player.Give`, `Server.RestartOld` and
`Server.RestartAll` for `Server.SoftRestart`). The game-code chat may rename them; the GUI chat follows.

Every action goes through `handlers.request({ action, scope = { kind = "ALL" | "THIS" | "SERVER" (id) | "UNIVERSE" }, args })`;
STOP and +TIME on a cartridge go through `handlers.stop(id)` and `handlers.extend(id)`. The names, by page:
- AIR: `Effect.StopAll`, `Quick.<id>` (a quick key runs the same Preview and confirm as its full page).
- CAST: `Msg.Banner`, `Msg.Chat`, `Msg.Countdown`, `Msg.Abort` (the 3 s window), `Poll.Start`, `Poll.End`.
- SKY: `Sky.Force` { eventId, minutes, autoTime }, `Sky.Clear`, `Sky.Extend` { minutes = 3 }, `Sky.Skip` and `Sky.Swap`
  { occurrence, eventId }, `Cycle.Set` { phase, minutes }, `Cycle.Resume`, `Schedule.Cancel` { id }.
- LUCK: `Luck.Set` { mult, minutes }.
- EVENTS: `Event.GoldRush` { biome = "RANDOM" or a Theme.Biomes id, minutes }, `Event.LuckyHour` { stacks, joiners },
  `Schedule.Add` { fromLog, delayMinutes }, `Schedule.Cancel`.
- PLAYERS: `Player.Find` { query }, `Player.Pick`, `Player.Join`, `Player.Add` / `Player.Set` { stat = coins | digPower |
  rebirths, amount / value }, `Player.Gear` { gear = Shovel | Backpack | Habitat | Room | Boulder, delta }, `Player.GiveAnimal` { species, rarity, mutation },
  `Mod.Warn`, `Mod.Mute` { minutes }, `Mod.Kick`, `Mod.Ban` { days (0 = permanent), reason }, `Mod.Unban`
  (all with userId; MOD requests carry scope UNIVERSE).
- NETWORK: `Net.Tune` { server or nil }, `Net.Join`, `Server.Ping`, `Server.RestartOld` / `Server.RestartAll` { warnSeconds }.
- LOG: `Log.ResendMissing` { id }, `Log.Repeat` { id }.
- SETUP: `Setup.Set` { key, value }, `Setup.LinkTest`.
The state each page reads is written at the top of its module (`state.sky`, `state.events`, `state.people`,
`state.network`, `state.logAll`, `state.setup`, ...). Still a proposal: the game-code chat names the real remotes.
