# The snowy hub for Dec 24: plan and status (world chat, 2026-12-12)

**Update 2026-12-17: the real Christmas kit is on hub v2 in the world place, checked and saved (switch off). What game
code needs is in `HANDOVER.md` beside this file; frames in `screens/xmas_hub_v002/`.** All three items under "Waiting
on" are done. The sections below are the 2026-12-12 stand-in pass, kept as the record. New since then: the switch also
hides the plots' bunting, whose pennants stuck out through 40 of the 156 fence lights.

Max, 2026-12-11 (through the master chat), on the props chat's sample: "Approve + whole bowl white". The world chat does
the ground snow, the winter light, the placements, the switch and the colour keys. The props chat delivered the set
(`props_stud/out/xmas/HANDOVER_world.md`). Everything here stays **off the launch build**: the switch goes on with the
Christmas update (Dec 24). Nothing is committed. Order of work: S5 (game code's move of the world into the published
place, about Dec 15-18) comes first whenever game code calls for it.

Sheet: `screens/xmas_hub_v001/XMAS_hub_snow_light_v001.jpg` (the world place, desktop, 2026-12-12).

## Done (2026-12-12, run in the world place)

- **The switch, `gen/XmasHub.luau`.**
  - `XmasHub.set(true)` turns the bowl white, moves the baked Christmas set into `workspace.World`, and sets
    `ReplicatedStorage.WorldAmbience`'s `Season` attribute to `"Winter"`.
  - `XmasHub.set(false)` undoes all three and leaves no trace.
  - Server only, idempotent. Nothing calls it by itself.
  - Run in Studio: 262 ground parts change. A second `set(true)` changes 0. `set(false)` restores the hub's signature
    exactly (Surface `5263/82409.136` before and after), with no leftover attributes.
  - The runtime copy (`XmasHub.install()` -> `ServerStorage.WorldXmas.XmasHub`) ran the same.
- **The ground snow (whole bowl), by part name**, never by colour (a colour test catches the lawn markers):
  - the ground's `Grass_*` (236, 242, 250);
  - each plot's `Grass` (226, 234, 246), a touch cooler, so the plots still read;
  - `Plateau*` (236, 242, 250);
  - the boundary's `Cap*` (238, 244, 252) and `LipDrop*` (212, 222, 238);
  - the hills' `Step*` in three tones that keep their order.

  The cream plaza, the team paths and the markers keep their colours, as on the sheet Max approved. The props' caps
  are `cloud` (250, 252, 255), whiter than the ground, so they still read on it.
- **The winter light, `BiomeAmbience.seasons.Winter`.** A look laid over the Surface preset at the hub only:
  - a lower warm sun (ClockTime 14.6, ColorShift_Top 255/228/198);
  - Brightness 2.4 and exposure -0.2;
  - cooler ambient;
  - a soft cool haze (Density 0.3, Haze 0.6);
  - grade saturation 0.18;
  - bloom from 1.2, so the bulbs glow.

  Without it the snow blows out flat (sheet, row 2). `AmbienceTools.apply("Surface", "Winter")` shows it in the editor.
- **The placements** (`XmasHub.PLACEMENTS`, the props chat's):
  - The tree at (0, 0, 112) on the cream plaza ring, behind the Leaderboards and Sell stalls, clear of the plot paths.
  - The three gift piles round it.
  - Nothing of the hub's is in their boxes. The world place's own `_Test` spawn pad is, but that capture rig isn't in
    the dev place.
- **The fence-light plots:** all six (`LIGHT_PLOTS = nil`), 26 bays each, 156 in all.
- **The bake, `XmasHub.bake({ hubData })`, run with stand-in boxes** for the 19 Christmas props and the hub's v1 data:
  - 449 caps, 156 lights, 4 placed (1,220 instances), the same counts as the props chat's preview;
  - parked in `ServerStorage.WorldXmas` while off, moved into the world when on;
  - stand-ins removed afterwards.
- **The colour keys: OK** from the world chat: `xmasRed` (214, 40, 52), `bulbRed` (255, 70, 70), `bulbGold` (255, 196,
  70), `bulbBlue` (90, 170, 255), `starGold` (255, 214, 90). They read on the snow and against the plaza.
- `gen/XmasDressing.luau` is the props chat's module, ported unchanged. `Dev.actions.xmas(on)` and `xmasInstall()` are
  in Dev, and `_load` lists the two new modules.
- **Back-ups:** `versions/*_pre_xmas_2026-12-12.luau` (BiomeAmbience, AmbienceTools, Dev, _load).

## Waiting on (all done 2026-12-17)

1. **Max's import session** (`props_stud/IMPORT_hubv2_b01v2.md`, rows 1 and 3: the hub kit v2 and the Christmas kit,
   about five minutes, planned Dec 12-13). The caps are cut to the hub v2 props, so nothing can be baked for real until
   then.
2. **The hub v2 swap** (world chat, after row 1): the hub's props move to PropKit v2 (`gen/PropSwap.luau`).
3. **The real bake** (world chat, after row 3 and the swap): `XmasHub.bake({ hubData = require(PropKitData_HubV2) })`,
   frames with everything on, then the hand-over to game code. Target: by about Dec 20-21, so game code can wire it
   Dec 21-23.

## Roof snow (done 2026-12-18)

Max, through the master chat, 2026-12-18: "Yes, add snow" on the stalls, the leaderboard and the Dig Tower. Built from
plain parts by `gen/XmasRoofs.luau` into `_Christmas.Roofs` (189 parts), so it sits behind the same switch. No import.
Checks and numbers: `HANDOVER.md`, section "Checks run in the world place (2026-12-18)". Frames:
`screens/xmas_hub_v003/`.

## For game code (at the Christmas wiring, Dec 21-23)

- Require `ServerStorage.WorldXmas.XmasHub` and call `set(true)` when the Christmas window opens and `set(false)` when
  it closes. The window is yours (the same one as the Snowfall event and MERRYDIG). The launch build never calls it.
- **AmbienceController:** lay `Ambience.seasons[WorldAmbience:GetAttribute("Season")]` over the resolved Surface preset
  (the `base` used at the surface). Keys it leaves out keep the Surface value. Re-read it on
  `GetAttributeChangedSignal("Season")`. A running sky event's look then mixes over that base as today, so Snowfall sits
  on top of Winter.
- The world chat's hand-over then brings: the 10-biome `BiomeAmbience` with `seasons`, the `WorldXmas` folder (the
  module and the baked `_Christmas` set), and expected counts and signatures.
