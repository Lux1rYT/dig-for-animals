# Leaderboards: the hub slot and its limits (v001)

Research, 2026-12-01, from files only. Paths are under `art/world/`. "Computed" = my Python on the config numbers
(`kit/research/leaderboard_hub_slot_v001_scripts/`: `slot_sight.py`, `slot_envelope.py`, `slot_extra.py`,
`slot9_envelope.py`; run with Python 3 and numpy from that folder). "Guess" = my judgement.

## 1. The slot is Station7, not slot 9

- The hub is round (`gen/WorldConfig.luau`, `PIT_SHAPE = "round"`, DECIDED 2026-11-30).
- On the round hub, slot n takes `Config.Stations[n]` (`gen/HubBuild.luau`, `station`, line 591). Leaderboards is
  entry 7: `Station7_Leaderboards` (so named in `research/cp2_measurements_v001.txt`).
- "Slot 9" is the square pit's `Config.Square.stationOrder` (not built). On the round hub, slot 9 is Event.

| | 6 plots (built) | 8 plots |
|---|---|---|
| Bearing of the slot's middle | 195° | 191.25° |
| Middle (X east, Z south) | (-24.33, 90.80) | (-18.34, 92.19) |
| Nearest plot path, gap to the footprint | plot 4 (210°): 8.5 studs | plot 5 (202.5°): 2.9 studs |
| Rim behind | stairway (side 13) straight behind; diving board (side 12) back-right; plot 4's path end (side 14) back-left | diving board (side 12) back-right; plot 5's path end (side 13) behind |

Computed with the logic of `Layout.surface`, `Layout.faults` and `HubBuild.sideRoles`.

- The front (path counter, path pad) points away from the pit, to the ring path (`gen/Kit.luau`, `Kit.frame`). The
  back faces the pit; across it stands the Dig Tower, its map about 158 studs away in plan (computed).
- Radii (`gen/Layout.luau`): rim walkway 64-80, stall band 80-108 (slot middle 94), ring path 108-132.

Kit frame below (`kit/studio/StandSetup.luau`): x to the right of a viewer on the ring path facing the stand
(counter-clockwise), y toward the pit, front = -y.

## 2. Sight lines to the biome map (`HubTests.mapSight`)

mapSight (`gen/HubTests.luau`) looks from each plot's spawn (radius 123) and rim point (radius 76), with the head
(4.5 up) and the camera (12 studs further out, 8.5 up), at 15 points on each face of the 11 map rows (30 to 90 up). A
row is clear when 90% of one face is seen, that face at most 60° off-axis.

Model check (computed): my geometry gives the same rows-clear count and main blocker as all 24 measured CP2 lines
(`cp2_measurements_v001.txt` section 7), for example plot 2's spawn head: 7 of 11, main blocker `Station3_Gear.Sign`.

**Result (computed):**
- No sight ray crosses the Leaderboards footprint: 0 of 7,260 rays (6 plots), 0 of 9,900 (8 plots).
- **Envelope: all 64 cells of a 2-stud grid are free. mapSight sets no height limit on this 16 x 16.** A 32 x 32
  square round the slot is free too.
- Nearest ray: 12.6 studs outside the footprint (6 plots, plot 4's rim, at the eye); 8.5 studs (8 plots, plot 5's rim
  camera, 13.0 up there). Both pass back-left (kit -x, +y). Spawn rays stay 18.0 / 11.6 studs away.
- Control: a solid 16 x 16 x 60 block on Station7 changes no mapSight line (6 and 8 plots).
- Rays do cross slots 1, 3, 10, 12 (6 plots; lowest 10.4) and 1, 2, 3, 5, 9, 11, 12 (8 plots; lowest 8.5). The
  21-stud rule protects those slots, not this one.

## 3. The generated stall for comparison

| Build | Top | Sign |
|---|---|---|
| Phase 2 stall (`HubBuild.station`, one build for all 12; group "info" only sets colours; roof "board" unused) | 21.5 (SignFrame) | 16.0-21.0, over the back posts |
| CP1 greybox "board" roof (`gen/SurfaceBlockout.luau`) | 17.0 (board posts) | 11.5-16.5 |
| Modelled stands (`kit/IMPORT.md`, measured) | Sell 19.86, Upgrade 20.46, ring 20.63 | |

The first two tops are computed from config numbers.

Rows: with the generated stall on Station7, plots 3 and 4 see 11 of 11 rows from spawn and rim, head and camera
(measured, `cp2_measurements_v001.txt`). With 8 plots, plots 4 and 5 see 11 of 11 at all four eyes (computed). No
plot is affected. (Square pit only: a board stall on its slot 9 let plot 5 see 8 of 11 from head height, the event
tent 4; `CP1_TESTS.md`.)

## 4. Limits that still apply

- Kit gate: footprint 16 x 16 and height 21.0, each less 0.25, outline counted, after the lift: within ±7.75 and
  under 20.75 (`kit/kit_config.py` `SLOT`; `pipeline.slot_check`, `check_glb.py`). Its stated reason is the map view
  (`kit_config.py`; vault note *Dig for Animals - Stands and Rebirth Landmark (Blender kit)*), which does not hold
  here. Going higher needs a kit-gate change for this model and a Studio mapSight run (guess: low risk).
- The "TOP" icon's lower edge is 23.8 up (computed: 25.5 - 3.4 / 2). Stay below it.
- Nothing that collides may reach a plot path (`HubTests.stallsInPaths`).
- No check covers this: from the path pad's middle, a model over about 7.6 studs at its back edge hides the map's
  lowest row, over about 15 the whole map (computed). The generated stall already does.

## 5. Pads, attendant, icon

| Item | Kit (x, y) | Size | Notes |
|---|---|---|---|
| `PromptZonePath` | (0, -13) | 8 x 0.25 x 5, bottom 0.06 up | `Side` "Path"; reaches into the ring path |
| `PromptZonePit` | (0, +11) | same | `Side` "Pit"; on the grass before the rim |
| `NpcMarker`, generated | (0, -2.15), on the 1-stud platform | 2 x 0.3 x 2, invisible | |
| `NpcMarker`, stand | under socket `Attendant`, on the grass, or the kind's `npcAt` (stall frame, x clockwise) | same | |

Pads: colour (255, 226, 120); attributes `Station`, `StationId`, `Side`, `LF_AllowOverlap`; tag `StationPrompt`.
Marker: attributes `Station`, `StationId`; tag `StationNPC` (`HubBuild.promptPads`, `npcMarker`; `Hub.stall`). A stand
keeps both pads (`standStall`).

Icon (`HubBuild.icon`, `Hub.icon`, `HubParts`, `Surface.iconDistance`): BillboardGui "Icon", word "TOP"
(`Config.Stations`), disc in the info colour (196, 206, 220), white stroke, white GothamBlack text; 5.44 x 3.4 studs;
centre 25.5 above the grass; hidden beyond 110 studs. On a stand it hangs on an invisible 0.2-stud `IconAnchor` midway
between sockets `SignFace` and `SignBack`, or at the kind's `iconSocket`. It is not a part, so sight rays ignore it.

## 6. What a modelled stand needs (`HubTests.stands`, `HubBuild.standStall`)

- `Hub.stands.kinds.Leaderboards = { model = "<Name>" }` (optional `npcAt`, `iconSocket`); template `<Name>` in
  `ServerStorage.StandKit.Templates` (`StandSetup.makeTemplates`).
- In `Station7_Leaderboards`: one child Model `<Name>`; no `Platform` or `Sign`; no `*_MarkO` / `*_MarkF` mesh; one
  `NpcMarker`, bottom 0 ± 0.01; icon centre 25.5 ± 0.01.
- A `Root` part with sockets (Attachments): `Attendant` (unless `npcAt`); `SignFace` and `SignBack` (unless
  `iconSocket`); optional `PanelWord`, `LabelPlate`. Each word socket needs its Vector3 attribute (width, 0, height):
  `SignSize`, `PanelWordSize`, `LabelPlateSize`.
- The hub writes "TOP" on `SignFace` / `SignBack` and "Top Diggers Board" on `PanelWord` (pit) and `LabelPlate`
  (path); the check compares them with `Config.Stations`. Sockets carry no turn, so these words face straight front or
  back (computed from `StandSetup.setup`).
- Attributes from StandSetup: `Kit` = "stand" (the unique-mesh exception needs it), `Biome`, `SignPixels`, `Lift`,
  `Tris`. Meshes do not collide; `Collide_*` boxes do. Lowest point -0.01 to 0.25 above the grass (StandSetup: 0.02).
- A 2 x 5 x 2 attendant body over the marker clear of every `Collide_*` box.
- No `StationPrompt` or `StationNPC` tag inside the stand: `WorldChecks.hubMarkers` wants exactly 2 and 1 per station.
- Foot props off (`footProps = false`); `HubTests.overlaps` forbids touching other groups.
- The hub has no socket or rule for the three score lists (guess: one socket per board, like `PanelWord`).

## 7. Uncertainties

- My blocker model leaves out lamps, trees, fences, rails, boards, cage and wheel. They can block a ray, not move it,
  so the crossing result does not depend on them.
- 8-plot numbers are computed only; the Phase 2 hub was measured with 6 plots.
- mapSight puts the ground at y = 0 (the ring path is 0.2 higher, `Hub.pathLift`). I followed mapSight.
