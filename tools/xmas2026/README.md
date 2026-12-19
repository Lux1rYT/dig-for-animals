# Christmas 2026 wiring kit (game code, prepared 2026-12-18)

Everything game code needs for the Christmas update, as one patch. On 2026-12-18 Max approved its values and asked for
it to ship with the launch switch of Sun Dec 20 instead of a separate publish on Dec 23 ("lets try to publish it earlier
than 23 december. Maybe 20th or 19th even", through the master chat). Everything in it stays shut by the sky clock until
the window opens on Dec 24 00:00 Swedish time, so it can go live four days early.

The game's source (`src/`, `tests/`) is **not** changed yet: the patch goes in at the fold-in (step list below), after
the plain launch staging file is built, so the plain file stays the fallback.

State of the patch on 2026-12-18:
- A second reader went through the whole patch and found no blocking bug; its six findings are fixed (end of this note).
- **Specs run in Studio**, in a test place built with Rojo from `test.project.json` over a patched copy of the tree:
  **282 passed, 1 failed, 23 modules**. The one failure is `FloorLooks.spec` "finds the place's MaterialVariant": that
  test place has no world and no MaterialVariant (the dev place has both), and the patch touches neither. The run also
  caught a parse error in `SkyEvents.validate` (braces in an interpolated string), fixed in this version.
- Not play-tested yet: the dev place and the staging file are untouched until the fold-in.
- **Changed later on 2026-12-18:** Christmas ships in its own publish on Dec 21-22 (the fence levels took the Dec 20 slot; the Sat 13:00 go/no-go is cancelled). A second test place, the repo tree (fence levels, the GUI chat's Christmas Gui files) plus this patch: 287 passed, 1 failed (FloorLooks, environment-only), 24 modules; every changed client module loads. The step list below keeps its order; read "after the switch" for its start.

| File | What |
|---|---|
| `christmas-2026.patch` | One git patch over `main` at `45b7645`: 22 changed files and 2 new ones, 932 lines in, 50 out. `git apply --check` passes on 2026-12-18 on the working tree with the fence levels and the GUI chat's Gui files. Includes the GUI chat's two `OddsScreens` blocks (`GUI-HANDOFF.md`); the Index's mutation list skips `eventOnly` rows; the Index rebuilds when a `Season_<id>` attribute changes while it is open. |
| `GUI-HANDOFF.md` | The GUI chat asked (2026-12-18) to hold `Journal.luau`, `OddsPanel.luau`, `Theme.luau`, `AssetMap.luau` and `Assets.luau` out of the launch sync and the launch commit; they go in with this patch on Dec 21-22, after it draws their plain states. Only its `Rebirth.luau` goes in at launch. The GUI chat's note: its Christmas files in `src/Client/Gui/` (already in the repo's working tree, inert without the patch) and the lines now in the patch. |
| `README.md` | This note: what the patch does, the step list with times, Max's approved values, what other chats deliver. |

Apply (at the fold-in):

```
cd "D:\roblox obs\dig-for-animals"
git apply --check tools/xmas2026/christmas-2026.patch
git apply tools/xmas2026/christmas-2026.patch
```

The id wiring touches `GameConfig.ProductIds` and `PassIds`, far from these hunks; if `src/` moved anyway,
`git apply --3way` merges. To take it back out (the no-go case): `git apply -R tools/xmas2026/christmas-2026.patch`.

## What the patch does

| Part | Files | How |
|---|---|---|
| The season's window | `Shared/GameConfig.luau`, `Config/LihFolkSecrets.luau` | `GameConfig.Seasons.Christmas2026 = { from = 1798066800, to = 1799276400 }`: Dec 24 00:00 to Jan 7 00:00 Swedish time (2026-12-23 23:00 UTC to 2027-01-06 23:00 UTC; Max, 2026-12-18). Everything below reads it against the sky's clock (`Sky.now()`). The MERRYDIG code now opens at `GameConfig.Seasons.Christmas2026.from`, so the two cannot drift; it still expires at the end of Jan 7 UTC. |
| The 4 event animals | `GameConfig.luau`, `Pure/RollMath.luau`, `Services/DenService.luau` | `GameConfig.EventAnimals` (the animals chat's `events.csv`, Max 2026-12-09). Each is in `GameConfig.Animals` with no biome, so the Inventory catalog, the coax classes and the plot take it as any animal. While the window is open, every find in any biome walks the 4 first, rarest first, each caught with `min(1, luck / N)`; the Frost Fox and the Jingle Reindeer roll at x1 (Max: "Luck on Bear + Serpent"). The first success wins, else the biome's own roll runs. The list takes at most `Roll.eventLuckCap` = 10 of the throw's luck. No pity on the list; a catch on the list leaves the biome's pity count alone. `RollMath.eventFinals` (the odds shown) and `RollMath.eventPick` (the roll) are the same walk, so the odds shown are the odds rolled. |
| Odds disclosure | `DenService.luau`, `Client/Controllers/OddsScreens.luau` | The 4 rows come in every biome's odds with `event = true` (the GUI chat may mark them; the panel sorts by rarity). The biome's own rows shrink by what the list takes (about 5.7% of finds at x1, 6.7% from x10 up). The Index skips them in the biome lists (they belong to the GUI chat's "Christmas 2026" section). |
| Income | `Pure/IncomeMath.luau`, `Services/BurrowService.luau`, `Services/DiveService.luau`, `Services/CoaxService.luau`, `HudController`, `PlotView`, `BurrowController` | An event animal earns the biome it was caught in x its tier, like a biome animal of that tier there (a Frost Fox from Void Isles earns like a Void Isles Uncommon). The catch keeps the biome as `traits.B` (saved with the animal; other animals carry none), on the throw and on the den paths alike. Without a B it earns biome 1's. |
| Snowfall and Peppermint | `GameConfig.luau`, `Pure/SkyEvents.luau`, `DenService.luau`, `RareFx.luau`, `Dev/EconomySim.luau`, `Dev/EconomySimV2.luau` | The Snowfall sky event (`season = "Christmas2026"`, weight 2, "Any") is left out of every slot that does not lie wholly inside the window, so the chain of events before Dec 24 is the one players see today and no Snowfall runs past the end. Peppermint (`eventOnly = true`, weight 1.5, income x5.5) rolls only under Snowfall, at weight x the event boost (4): about 1 find in 18 while it snows. Every other table leaves it out (`SkyEvents.plain`, `SkyEvents.boosted`). |
| The snow and its light | `Client/Controllers/SkyController.luau`, `Shared/SkyLight.luau` | The VFX chat's loop: SnowfallFx starts with the event and thins out with its light, `SkyLight.fadeSeconds` before the end. `SkyLight.events.Snowfall` is the VFX chat's look (approved by Max 2026-12-18). |
| The snowy hub | new `Services/SeasonService.luau`, `Main.server.luau`, `GameConfig.SeasonHubs` | Every 5 s on the server: when the window opens it calls the world chat's `ServerStorage.WorldXmas.XmasHub.set(true)`, when it closes `set(false)`, and sets the `ReplicatedStorage` attribute `Season_Christmas2026`. A server that starts outside the window leaves the world as the place was saved (switch off). A missing hub is reported once and skipped. |
| The season's light | `Client/Controllers/AmbienceController.luau` | The world chat's hand-over blocks (`art/world/handover/xmas/HANDOVER.md`, step 2): `BiomeAmbience.seasons.Winter` over the Surface preset while `WorldAmbience.Season` is set. Added: the season look's keys are filled from Lighting like the event looks' keys, so switching it off puts every value back. |
| Specs | new `tests/Christmas.spec.luau`, `tests/SkyEvents.spec.luau`, `tests/Passes.spec.luau` | 15 new cases: the config and the approved window, `eventFinals` against hand-worked numbers at x1 and x100, the luck cap at x16,000, `eventPick` against a scripted generator and 50,000 seeded rolls, the chain before the window unchanged, Snowfall inside the window only and never past its end, Peppermint only under Snowfall, income by caught biome. `SkyEvents.spec`: 15 mutations; the season event is the one event not seen outside its window. `Passes.spec`: MERRYDIG opens 2026-12-23 23:00 UTC, with the window. |

Testing in Studio needs no new DevTools action: `Invoke("SkyOffset", userId, from - now + 60)` puts the clock inside the
window (the roll, SeasonService and the snow all read `Sky.now()`), then `Invoke("SkyEvent", userId, "Snowfall")`.

## Step list, Dec 18-24 (ships with the Dec 20 switch)

The ids come first. The switch must not slip because of Christmas: the plain launch staging file is built first and
stays the fallback. Times are game code's own; waits on other chats and Max are apart.

| # | When | Step | Who | Time |
|---|---|---|---|---|
| 1 | Fri Dec 18 (done) | Max's approved values into the patch; specs in a Rojo test place (282 passed, the 1 failure environment-only) | Game code | done |
| 2 | When the ids arrive | Wire the 12 product ids and 3 pass ids, compare names and prices, specs, Studio test purchases | Game code | as planned |
| 3 | Right after | Build the plain launch staging file (the fallback) and keep a copy of the dev place as it is then | Game code | 30 min |
| 4 | Right after 3 | Go to the world chat (copy to the master): `ServerStorage.WorldXmas` (XmasHub, the baked `_Christmas` with the roof snow) and the `BiomeAmbience` with `seasons.Winter` into the dev place; it runs its checks, saves with the switch off, confirms that `BiomeAmbience` differs from the dev place's copy only by `seasons` | World chat | its own, about 30 min; ready by Sat 10:00 |
| 5 | After 4 reports | Go to the animals chat (copy to the master): the 4 Christmas models into the dev place's `StudAnimals`; it confirms the Peppermint kit there has the mint swap | Animals chat | its own; ready by Sat 10:00 |
| 6 | After 5 | Apply the patch in the repo; sync its 24 files and `SnowfallFx` (in the repo since Dec 12, never in the dev place) into the dev place; checksums against the repo | Game code | 1 h 20 min |
| 7 | After 6 | Specs in Play in the dev place: expect 0 failed over 23 modules (283 cases). Fix what fails | Game code | 15 min, plus up to 1 h of fixes |
| 8 | After 7 | Play test in the dev place (below): window shut, then open | Game code | 1 h |
| 9 | Sat Dec 19, by 12:00 if ready | The GUI chat's pieces into the dev place, on game code's go (optional for Dec 20) | GUI chat | its own |
| 10 | After 8 (and 9) | Build `staging-xmas` (the usual recipe), Play check | Game code | 30 min |
| 11 | **Sat Dec 19, 13:00** | **Go/no-go**, reported to the master. Go: Max tests `staging-xmas`. No-go: Max tests the plain file from step 3, the repo takes the patch back out (`git apply -R`) before the launch commit, and Christmas ships on Dec 21-22 from the dev place | Game code, Max | 10 min |
| 12 | Sun Dec 20 | Max's OK to commit and tag `launch-2026-12-20` (with Christmas on a go); the switch | Max, then game code | as planned |
| 13 | Thu Dec 24, 00:00 Swedish time | The window opens: check one live server (snowy hub on, odds rows, a Snowfall within the hour). Max resubmits the Content ratings (the Christmas animals are new content; the odds are in the panel) | Game code, Max | 15 min |

Game code's extra time for the fold-in: about 4 hours after the plain staging file, plus fixes. For the go/no-go at
Sat 13:00 the plain file must be built by about Sat 09:00.

If the ids are not in by Sat Dec 19, 07:00 (master chat, 2026-12-18, approved):
1. Save a copy of the dev place as `build/DigForAnimalsDev-World.xmas-wip.rbxl`. It is a work file only: never published,
   never the base of a staging file.
2. Run steps 4 to 8 on that copy (the world and animals chats write into the copy, on game code's go, one at a time).
   The real dev place `build/DigForAnimalsDev-World.rbxl` stays the launch base.
3. When the ids arrive: wire them, build the plain launch staging file from the real dev place (step 3).
4. Only then move the Christmas work into the real dev place: sync the patch's 24 files and `SnowfallFx` from the repo,
   and the world and animals chats put their pieces in again (their scripts rerun). Then checksums against the repo,
   so the ids and the Christmas code are in the dev place alike; specs; a short re-run of the play test; `staging-xmas`
   (step 10). About 1 hour more than the plain path.
5. The go/no-go stays Sat 13:00.

The play test (step 8), with DevTools in the dev place:
1. Before the window: no event rows in Odds (the panel as at launch), the hub as today, no Snowfall in `SkyEvents.find`
   for the next day, MERRYDIG refused.
2. `SkyOffset` into the window: within 5 s the hub turns white (the XmasHub report line in the server log), the light
   changes, the Odds panel shows the 4 rows in every biome and the biome rows a little lower, MERRYDIG accepted.
3. `Snacks` Rainbow Cake x3 and throws until an event animal comes (about 1 throw in 15 to 18 gives one): its card, its
   plot income against the biome it came from, its name in the Index's Christmas section once the GUI chat has it.
4. `SkyEvent` Snowfall: the snow and the light, Peppermint in the mutation odds at about 5.7%, a Peppermint catch looks
   right (the mint Candy Cane Serpent if one comes).
5. Rejoin: the event animal keeps its income (its `B` was saved).
6. `SkyOffset` past the window's end: the hub back to normal within 5 s, no event rows, no Snowfall, owned event
   animals still earn.

The staging file can show only the shut state to Max (DevTools is Studio-only); the open state is tested in Studio on
the staging file itself (step 10).

## Max's values (approved 2026-12-18, through the master chat)

| # | Decision | In the patch |
|---|---|---|
| 1 | The window | Dec 24 00:00 to Jan 7 00:00 Swedish time (2026-12-23 23:00 UTC to 2027-01-06 23:00 UTC). MERRYDIG's `startsAt` is the same moment (it reads the window). |
| 2 | How often it snows | Snowfall weight 2: about 1 sky event in 5 during the window, about one Snowfall every 45 to 50 minutes, 3 minutes each |
| 3 | Peppermint's chance and income | Weight 1.5 (x4 under Snowfall: about 1 find in 18 while it snows), income x5.5 (between Electric x5 and Diamond x6) |
| 4 | An event animal's income | The biome it was caught in x its tier |
| 5 | How much luck the event list takes (`Roll.eventLuckCap`) | 10: the Bear at best 1 in 100, the Serpent 1 in 1,000. Without a cap, luck of 1,000 makes the Bear certain and 10,000 the Serpent; a Rainbow Cake throw (about x16,000) would then always give a Serpent. With the cap: 5.7% of finds at x1, 6.7% at any luck from x10 up. |
| 6 | The Snowfall sky light | The VFX chat's values |
| 7 | When to publish | With the Dec 20 switch (fallback: a separate publish on Dec 21 or 22) |

Already decided and built in: the 4 animals and their odds, luck on the Bear and the Serpent only (2026-12-09); the snow
look and the mint swap (2026-12-11); the snowy hub (2026-12-17). Blossom Valley v2 is not in this build (it has no clock
gate, so it would be live from Dec 20).

## What others deliver

| Chat | Piece | When |
|---|---|---|
| World | `ServerStorage.WorldXmas` and the `BiomeAmbience` with `seasons.Winter` into the dev place, on game code's go | Ready by Sat Dec 19, 10:00 |
| Animals | The 4 Christmas models into the dev place's `StudAnimals`; the mint swap confirmed, on game code's go | Ready by Sat Dec 19, 10:00 |
| GUI | The Index's "Christmas 2026" section (reads `GameConfig.EventAnimals`; hidden until `Season_Christmas2026` is true or the player owns an event animal); a mark on Odds rows with `event = true`; the `PEPPERMINT` chip in `Theme.Chip.mutations`; the `sky_Snowfall` picture in the sky pill (GoldenHour's until then) | By Sat Dec 19, 12:00 for Dec 20; else in the Dec 21-22 publish |
| VFX | Nothing new (SnowfallFx is done) | - |
| Max | Item 19: upload the Christmas GUI sheet (`art\ui\upload_xmas\dfa_ui_atlas_xmas.png`), now by Fri or Sat for the GUI pieces; the staging check; the OK to commit; the publish; the Content ratings recheck on Dec 24 | Dec 18-24 |

Each chat writes into the dev place only on game code's go, one at a time.

## Known gaps (not in the patch)

- Until the GUI chat's Christmas section is in, a caught event animal shows in no Index list (they are skipped in the
  biome lists on purpose). The Odds panel sorts rows by rarity, so the event rows sit among the biome's, unmarked, until
  the GUI chat draws the `event` flag.
- The Index's mutation legend lists the server's table of the moment, so Peppermint shows there only while it snows.
- `RareFx`'s fallback 1-in-N for an animal with no chance from the server finds no event animal (the server always sends the chance).
- A rollback to a build without the patch after Dec 24: that code has no event animals, so owned ones would not show or
  earn until the Christmas build is back (they stay in the save); its `cleanTraits` would drop `B` from any it rewrites.
- No server-wide announcement for an event catch: the rarest, the Serpent at 1 in 10,000, is below `Roll.announceOneIn`
  (1 in 100,000).
- The admin tools' haul gives an event animal no `B` (it earns biome 1's).
- Once `BiomeAmbience.seasons` is in the place, AmbienceController also writes the season look's keys at the surface
  outside the window, with the values Lighting had at start (no visible change; the event looks' keys work the same way).
- No live server sees the window open before Dec 24; a bug found then needs a fix publish on Christmas Eve.

## The second read (2026-12-18), fixed in this version

1. A den catch (drop ending B or off, dormant while the ending is A) lost the event animal's biome: the den now keeps it,
   `Carry` saves it and the Den.Tap reply sends it.
2. `PlotView` never stored the entry's `b`: added to its `Entry` type and its new entries.
3. Luck could make an event animal certain: `Roll.eventLuckCap`.
4. A Snowfall slot starting just before the window's end could run past it: a season event now needs its whole slot
   inside the window.
5. `SeasonService` called `set(false)` at every boot outside the window: now only when the window closes.
6. Comments named a `RollMath.first` that does not exist; economy sim v1 rolled Peppermint all the time.
