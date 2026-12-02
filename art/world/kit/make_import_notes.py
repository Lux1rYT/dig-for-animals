"""Dig for Animals: writes IMPORT.md, the hand-over note for whoever brings the kit's models into Studio, from the
manifests of the last build (so its numbers are the build's numbers).

  python make_import_notes.py <out_dir>
"""
import io
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import kit_config as C  # noqa: E402

OUT = sys.argv[1]

# What has been tried in Studio so far: edit these when that changes (they record a Studio run, not the build).
STATUS = ("**Imported and play-tested in Studio on 2026-12-01** (the world place, in a test area far from the world, with "
          "`studio/StandTestArea.luau`; results below), then fixed (the signs, the pit side, the ring's prompt reach), "
          "imported again and re-tested the same day. **The hub swap is written, tested on a throwaway hub copy and, "
          "with Max's OK, built into the real hub** (`gen/HubBuild.luau`, `WorldConfig` `Hub.stands.use` on; the world "
          "place `studio/DigForAnimals_World.rbxl` saved with the stands; results under *The hub swap* below).")
SWAP_TEST = """## The hub swap (written and tested 2026-12-01, then built into the real hub)

- **The real hub (Max: "Yes, rebuild the hub", 2026-12-01).** In the world place, with the Phase 3 session's
  hand-over: `ServerStorage.StandKit` added (the kit modules, the three group-owned imports, the templates; moved from
  the test place with `SerializationService` over a localhost relay, checked identical on a round trip), `Hub.stands.use`
  set on, `Dev.run("hub")`. `World.Surface` 3,289 parts / 4,121 instances (3,614 / 4,375 before). `Dev.run("checks",
  true)`: ALL CHECKS PASS, the stands line included, the self-test finding all 7 planted faults. `PlayTests` walks: 18
  of 18 pass (rim 4.15-4.18 s, nearest sell 2.50-5.88, farthest 16.38-17.55; targets 5, 8, 20). Saved. The stall
  shots (`ShotList` #8 and #9, and a view of the ring) were taken afterwards: the roof word, the front name plate's
  label and the floating icon read on all three (vault pictures `stands-34` to `stands-36`).


- **How it works.** `WorldConfig` `Hub.stands` (`use = false` until Max approves): a stall whose kind (its id without
  the trailing digits) is in `kinds` gets a clone of the set-up stand from `ServerStorage.StandKit.Templates` instead
  of the generated platform, posts, awning, counters, shelf, sign, vines and dress. `StandSetup.makeTemplates` makes
  that store from the filed imports: set up at the origin, the two marks removed, the numbers the hub needs written on
  each template as attributes (`SignSize`, `PanelWordSize`, `SignPixels`, `PromptReach`, `Lift`), the ring shown as
  `count0`. The stand is nested in its `Station<n>_<id>` model. The station keeps its two prompt pads; the
  `NpcMarker` stands on the grass at the stand's `Attendant` socket (the ring: `npcAt` (-4.5, -6) in the config, in
  front of the ring beside the button, on the side away from the tower); the boards get their words on invisible
  carriers (`boards` in the config; Max's choice 2026-12-01, "Word plus label plate": the short word on both faces of
  the roof board, the 3-8 word label on the back panel's plate facing the pit, picture `stands-31`, and toward the ring
  path on the name plate the GLBs of 2026-12-01 17:10 carry: a board on the middle of the stands' awning flap and a
  plaque on two stakes in front of the ring, socket `LabelPlate`); the icon hangs on an invisible anchor at the board's middle
  (the ring: its `Beam` socket), its centre still 25.5 above the grass. The generator's foot props are off at stand
  slots (`footProps`). With `use` on and the store missing, `Hub.build` stops before anything is replaced.
- **Tested on a throwaway hub copy** (the test place, a copy at x = -30000; `Workspace.World` only read):
  - with the stands off, every part of the 12 generated stations matched the real hub's (1,206 instances, within
    0.003 studs): the refactor changed nothing;
  - with the stands on, every hub check passed except one: `budget warnings` (28 unique meshes for 40 MeshParts;
    settled by Max's scoped exception, below: with it the hub line passes all 11 criteria). auditWorld 0, overlaps 0, stall parts in a plot path 0, markers full (12 stalls), 6 point
    lights, none shadowed; `HubTests.stands` (new) 0 faults: each stand 0.02 above the grass, each icon at 25.50,
    every attendant's body clear of the stand's collision boxes, the words on every board;
  - `HubTests.mapSight`: only plot 5's spawn changes (the Sell stand at Station10). Read with the meshes' box
    shapes, as the check reads them (and as it will read the real hub): 3 of 11 map rows clear at head height and 8
    of 11 from the camera (least-seen row 0%), against 7 and 11 (93%) for the generated stall. With the stand's real
    shape (precise shapes set on the copy only): 6 of 11 at head height and 11 of 11 from the camera (93%), which is
    what a player sees;
  - walks (play mode, server physics, as the CP2 walks): all 17 arrived. Gate to the nearest sell stall 2.52 to
    5.90 s (as CP2); gate to the farthest stall 16.0 to 18.7 s (target 20). The 18.7 s walk (plot 1) is the path
    finder taking the long way round: the inner walkway past every stand is open (each pit pad to the next is 43
    studs on both copies), and the shortest chain is 277 studs, shorter than the generated hub's 284 (the generated
    stall's open side let that path cut through a corner of Station2). Round each stand from pad to pad 1.9 s (2.4
    round a generated stall, which is wider);
  - pictures: `stands-25` to `stands-30` in the vault (Screens).
- **Code review** (three independent reviewers, 2026-12-01; every finding checked in the code, the real ones fixed
  and run again in Studio the same day):
  - the ring's first attendant spot (-3.5, -3) stood inside the ring's base mesh (measured with precise shapes; the
    check sees collision boxes only): moved to (-4.5, -6), clear of every mesh by at least 1.5 studs;
  - `makeTemplates` builds each template in a staging folder and moves the replaced one to
    `StandKit.PreviousTemplates` (never deleted); a broken import leaves the old template in place (tested with a
    wrong mark gap); `only` limits a run to some stands; each glow part carries `GlowClass`, so a client can show a
    player's own rebirth count without the kit's modules (ServerStorage never reaches clients);
  - `findImports` takes a folder holding a real import again, but refuses a mark inside the built world, a test
    copy or a set-up stand (tested with a planted mark); `buildArea` copies a still-generated stall once the
    configured one is a stand;
  - `HubTests.stands` also fails a stand floating above 0.25 studs (the toolkit's floating test sees only the
    station's lowest point, the marker), a `kinds` key that matches no station, a missing `Stations` folder and
    fewer stand stations than configured (each tested with a planted fault); `mapSight` lets its rays through
    invisible parts (the generated hub's 24 rows unchanged); `stallsInPaths` names the station;
  - `Hub.withStands(cfg, use)` copies the config for test builds (`Config.with` copies only the top level, so
    setting `Hub.stands.use` on a copy would change the shared config).
- **Council** (Standard tier, blind: Skeptic, Player Advocate, Art Director; `research/council_hub_swap_v001.json`):
  all three "ready after fixes". Medians: player experience 8, cohesion 6, correctness and safety 8, cost 5,
  clarity of the decisions 7. Agreed: settle the unique-mesh warning explicitly (a scoped, written exception for the
  modelled stands, or shared meshes), keep the short word on the roof board and put the 3-8 word line on a second
  plate (or the prompt text) and amend the brief, foot props off, the ring's attendant spot accepted, wire
  `HubTests.stands` into the world checks (done the same day), plan the other seven stalls (two art families in one ring), swap all five
  or none. Not taken: precise collision shapes on the templates to fix plot 5's `mapSight` reading. Collision
  shapes change what rays hit, not what is drawn, and with the real shapes the view is like the generated stall's.
- **Path-side name plates (Max, 2026-12-01: "Yes, with the re-upload"):** `stall_parts.label_board` hangs a dark board
  with a parchment face (8.27 x 1.6 studs, as the pit plate) on the middle of the awning's front flap, its face 11.0
  studs up (`STALL["label_board"]`; two plain boxes and one outline: Sell 16,988 of its 17,000 triangles, Upgrade
  15,653); `landmark_ring.plaque` stands a framed plaque (5.0 x 1.6) on two stakes in front of the ring on the
  tower's side, its face 2.55 up (`REBIRTH["plaque"]`; the ring 4,368). A one-seat council (Skeptic, 2026-12-01)
  passed the stands' board and had the plaque raised from 1.0-2.9 to 1.5-3.6 and enlarged (it sat below the button);
  its top stays under the sight line from the player's camera to the ring's lowest inlays. Imported by Max the same
  day into the test place copy (Upload on), filed and made into templates (the older ones archived); on the hub copy
  every hub criterion passes, `HubTests.stands` 0 faults, and the path-side plates say "Sell Your Animals", "Upgrade
  Workshop Here" and "Rebirth Shrine Here". No Studio picture with the words yet (the screen was in use).
  `MarketplaceService:GetProductInfo` showed these uploads belonged to the personal account that imported them, so Max
  imported them again the same day with the 3D Importer's **Creator** set to the group (vault: *3D Importer Settings
  Reference*): all 44 assets (34 meshes, 10 textures) are owned by the group, filed and made into templates; on the
  hub copy every hub criterion passes, `HubTests.stands` 0 faults, all 40 stand MeshParts are the group's, and the
  path-side plates carry the labels. The group's ids are in `studio/asset_ids.json` (the personal test uploads kept
  beside them, not for the game).
- **Before the real swap,** in the canonical world place (`studio/DigForAnimals_World.rbxl`, the Phase 3 session's
  file now), which has no stand imports yet:
  1. the current `art/world/gen` modules (reload with `_load.luau`) and `ServerStorage.StandKit` with `StandSetup`,
     `StandData` and `StandTestArea` from `kit/studio/`;
  2. the three GLBs imported with Upload on and the importer's **Creator** set to the group that owns the game (done
     once on 2026-12-01: those group-owned ids are in `studio/asset_ids.json`, so the world place can instead rebuild
     the meshes from them with `AssetService:CreateMeshPartAsync`, which keeps the group's ownership); then
     `StandTestArea.buildArea()` and `setUp()` (or file each import in `StandKit.Imported` under exactly
     `SellHubStand`, `UpgradeHubStand`, `RebirthLandmark`); then write the new ids into `studio/asset_ids.json`
     (today it holds the test import's 28 mesh ids), so the stands can be rebuilt from the repo if the place is lost;
  3. `StandSetup.makeTemplates`: it must print three "template with ..." lines and no "NO template";
  4. Max's remaining decisions (the foot props, the ring's attendant spot, a label plate on the path side and on the
     ring), then `Hub.stands.use = true` and `Dev.run("hub")`;
  5. `Dev.run("checks", true)` (its "Surface stands:" line is `HubTests.stands`, added to `WorldChecks.run` by the
     Phase 3 session on 2026-12-01), the walks, `HubTests.mapSight` and the stall shots;
  6. delete `Workspace._StandKitTest` before publishing (it holds test parts and a live test prompt).
- **For the scripting session:** the ring (`Station12_Rebirth.RebirthLandmark`, found by the station's `Stand`
  attribute) shows `count0` to everyone; a client shows its player's own count by the parts' `GlowClass`, and must
  apply it again whenever the ring streams back in (the stand streams as one piece, `Atomic`). The ring's button
  prompt belongs on its `Root` socket `Prompt` (reach in the stand's `PromptReach` attribute); the hub's own prompt
  zones stay the two pads. The ring has no boards, so a 3-8 word label cannot go on it as on the Sell and Upgrade
  stands (its `Label` socket stands 22.4 studs up, above the hub's 21-stud limit).
"""
PLAY_TEST = """## What the first Studio test found (2026-12-01)

- **The import.** The 3D Importer kept every mesh name, uploaded the meshes (`rbxassetid://`) and put each painted
  texture on as `TextureID`. The parts arrived unanchored (StandSetup anchors them). The marks were exactly 2 studs
  apart, so the scale was right.
- **Set up** with StandSetup: the lowest point 0.02 studs above the grass on all three; tops 19.86 (Sell), 20.46
  (Upgrade), 20.63 (ring); 9, 9 and 2 collision boxes.
- **The hub's own audit** (`WorldChecks.audit` and `budgetReport`, as the hub checks run them): clean on all three. The
  one warning is unique meshes (see the swap list). A copy set up without the lift fails as floating, so the lift is
  needed.
- **Walks** (`StandTestArea.walks`, the real character, server physics; two runs agree): Sell and Upgrade are closed by
  their boxes. Walking at the middle the character stops 5.19 studs in front, 3.52 behind and 7.5 to the side, half a
  stud outside each box. The generated stall is open at its sides: the character walks in to 0.66 from its middle. The
  ring stops it at its plinth (1.12 in front, 4.65 behind) and from the side at 7.92, where the ring's lower edge meets
  the character's upper body. Path pad to pit pad round the side: 2.8 to 2.9 s, nothing in the way.
- **Jumping:** the character jumps over the front counter (3.6 studs; a jump reaches 7.2) and lands between the
  counters, on the attendant's spot (0.25 to 0.44 studs in front of the middle); on the ring it lands on the plinth.
  The generated stall can be jumped into as well. Decide: keep it, or add an invisible box over the front and side
  counters up to the awning.
- **The look against Blender:** the same view in Studio (near-orthographic) and in the Blender render match element
  for element, outline included; the game's light is brighter and cooler, so the white stripes read a little blue. The
  forge and brazier lights (range 14 and 18) leave a warm pool on the grass by day: tune `STUDIO["lights"]` once the
  hub's lighting is final.
- **Walk-through:** the props in front of the counter (bear, wheelbarrow, crates) and the ring's button post have no
  collision box, so the character walks through them. The generated stall's foot props do not collide either.
- **Signs:** the station's name shows on both faces of the board, reading the right way, in the generator's sign
  style. The board is small: 7.27 x 1.67 studs with letters about 0.75 studs high, beside the generated stall's
  16 x 5 sign, and "Upgrade Workshop Here" wraps to two lines. (A first note here said the anvil on top hid part of
  Upgrade's text. That probe was wrong: raycasts meet a mesh's collision shape, not what shows, and seen straight on
  nothing covers the board.) Fixed the same day: the boards carry the short word, and a word plate on the back panel.
- **Icon:** hung on a small part at the sign board, its centre 25.5 studs above the grass like the generated stall's.
- **The pit side in the game camera:** from the pit pad the character stands right in front of the pit counter and
  hides most of its goods.
- **Capturing:** the first capture after the editor camera jumps 9,000 studs can miss SurfaceGuis (their draw distance
  had not updated yet), so take it again. Studio's own prompt UI is not drawn in captures; the prompt's shown and hidden
  events confirm it instead.
- **Council** (Standard tier: Art Director, Player Advocate, Skeptic, blind, on the captures and these numbers;
  `research/council_studio_test_v001.json`): all three "ready after fixes", fidelity 8 / 8 / 7 of 10, readability
  6 / 6 / 5. Before the swap they ask for: a sign that reads (a short word, letters about twice as big), a pit side
  that says what the stall is, the ring's prompt reach raised (14 for a margin on phones), and decisions on jumping in
  and on walk-through props. Three of their claims did not hold: the three Sell stands already share one mesh set
  (clones), the pit side does show the name on the board's back, and the anvil does not cover Upgrade's sign (they
  took that from the faulty probe above).
- **Fixes after it (Max: "Fix first", 2026-12-01):** the short word on the boards (40 pixels per stud),
  a parchment word plate across the back panel's framed lower half with the emblem above it (sockets `PanelWord`,
  `PanelWordSize`), the pit counter's goods moved out to its ends so the player's character no longer hides them, and
  the ring's prompt reach 14.
- **Re-test after the fixes** (the two stands imported again, the same day): "SELL" and "UPGRADE" read on the roof
  boards from about 60 studs; from the pit pad, in the player's own camera, the panel's word and emblem show above the
  player's head and the goods on both sides of the character. The hub's audit is still clean. The ring's prompt (reach
  14) shows on the pad's far corner (12.2 studs) and hides at 14.5. A prompt behind the camera does not
  show at all, so test prompts with the camera behind the player, looking at them. Every mesh of this import came
  wrapped in its own `<Mesh>_Node` model; StandSetup finds the meshes by name inside them.
- **Council on the fixes** (Standard tier, blind; `research/council_studio_fix_v001.json`): all three "ready after
  fixes"; the word plate is the pit side's clearest win, and the short words fixed the roof boards (path 8 / 7 / 7,
  pit 8 / 8 / 7 of 10). Still weak: the pit goods (6 / 6 / 5). In the game camera the player's character covers about
  2 studs either side of the counter's middle, and Sell's inner goods sit at that edge; they would need to stand higher
  or further out. Also raised: the forge and brazier lights' warm pool on the grass by day, and the ring's prompt reach
  (14 leaves under 2 studs of margin; the Skeptic proposes 16).
- **Goods pass (Max: "Goods pass first", 2026-12-01):** every pit good now stands outside the band the player's
  character covers in the game camera (about -2.2 to 2.2 studs, up to about 3.5), the low ones on 0.5-stud crate-wood
  risers (`STALL["pit_riser"]`); the bunny stays on the counter (too tall for a riser under the lower shelf). A Blender
  render from the play camera with a player-sized block, then Play in Studio, show every good beside the character.
  Sell rose to 16,954 of its 17,000 triangles (two plank bodies per riser had put it at 17,042, a gate failure).
  The import landed in another Studio window; it was rebuilt in the test place from its uploaded mesh and texture ids
  (`AssetService:CreateMeshPartAsync`), which set up and audited like the importer's own.
- **Lights:** with the Upgrade stand's point lights at range 8 and brightness 0.9 (instead of 14 / 1.6, 18 / 1.8, 12 /
  1.2) its pit side keeps its colours and the warm pool on the pad is gone (a comparison in a play session). Max chose
  the dimmed values the same day: `STUDIO["lights"]` now holds range 8 and brightness 0.9 for all three kinds.
- **Council on the goods pass** (Standard tier, blind; `research/council_studio_goods_v001.json`): all three "ready
  after fixes"; the pass fixed the occlusion, and at about 20 studs the goods are small accents (goods 6 / 6 / 6); all
  three prefer the dimmed lights, at a cost to the forge's mood. Before the swap: check the pad's ends and an attendant
  placeholder in the window's middle.
"""


def model_info():
    """Per exported model, from the last check_glb.py run (glb_check.json beside the GLBs): its size, how far it
    reaches from its origin, how far it dips below it (and so the lift), its height once lifted, and how many of its
    vertices stand on the hub's two prompt pads."""
    out = {}
    p = os.path.join(OUT, "glb_check.json")
    if not os.path.exists(p):
        return out
    for name, c in json.load(io.open(p, encoding="utf-8")).items():
        r = c["reach"]
        out[name] = {"size": "%.2f x %.2f x %.2f" % tuple(c["size"]), "reach": (r["front"], r["back"], r["sides"]),
                     "height": c["placed_top"], "lowest": c["lowest"], "lift": c["lift"], "pads": c["pads"],
                     "npc_vertices": c.get("npc_spot_vertices")}
    return out


def attendant_blocked(m):
    """The model's collision boxes that cover the spot where the generator puts a stall's attendant (SLOT['npc'])."""
    x, y = C.SLOT["npc"]
    h = C.SLOT["npc_size"] / 2
    hits = []
    for b in m.get("boxes", []):
        (cx, cy, cz), (sx, sy, sz) = b["centre"], b["size"]
        if abs(x - cx) < sx / 2 + h and abs(y - cy) < sy / 2 + h and cz - sz / 2 < C.SLOT["npc_height"]:
            hits.append(b["name"])
    return hits


def placement(models):
    """Where each model reaches, measured on the exported file, and whether the generator's attendant spot is free."""
    info = model_info()
    S = C.SLOT
    rows = ["| Model | To the front | To the back | To the sides | Above the ground (lifted) | On the path-side pad | On the pit-side pad | The attendant's spot |",
            "|---|---|---|---|---|---|---|---|"]
    for name, m in models.items():
        i = info.get(name, {})
        r, p = i.get("reach"), i.get("pads", {})
        if not r:
            continue
        hits = attendant_blocked(m)
        own = m.get("sockets", {}).get("Attendant")
        verts = i.get("npc_vertices")
        if hits:
            spot = "taken by " + ", ".join(hits)
        elif verts:
            spot = f"no collision box, but {verts} of the model's vertices stand in it: it needs another spot"
        else:
            spot = "free"
        if hits or verts:
            spot += f"; use the socket `Attendant` ({abs(own[1]):.2f} studs {'in front of' if own[1] < 0 else 'behind'} the middle)" if own else ""
        height = f"{i['height']:.1f}" if "height" in i else "?"
        rows.append(f"| {name} | {r[0]:.1f} | {r[1]:.1f} | {r[2]:.1f} | {height} | {p.get('path-side', '?')} vertices | {p.get('pit-side', '?')} vertices | {spot} |")
    return "\n".join(rows)


def table(models):
    known = {k: v.get("size", "") for k, v in model_info().items()}
    rows = ["| Model | File | Triangles in the file | Meshes | Textures | Width x depth x height (studs) |", "|---|---|---|---|---|---|"]
    for name, m in models.items():
        painted = [x for x in m["meshes"] if x["kind"] == "body"]
        glow = [x for x in m["meshes"] if x["kind"] == "glow"]
        sizes = sorted({C.BAKE["sizes"].get(x["class"], C.BAKE["size"]) for x in painted})
        rows.append(f"| {name} | `{name}.glb` | {m.get('tris_exported', m['tris'])} | {len(painted)} painted, {len(glow)} glow, 1 outline, 2 marks | "
                    f"{len(painted)} x {'/'.join(str(s) for s in sizes)} px | {known.get(name, '')} |")
    return "\n".join(rows)


def mesh_table(m):
    rows = ["| Mesh | Kind | Triangles | In Studio |", "|---|---|---|---|"]
    what = {"body": "painted texture; `Color` = the tint below", "glow": "`Material = Neon`, one colour, no shadow",
            "outline": "the dark line: single-sided, **no shadow**", "mark": "invisible; read its position, then keep or delete"}
    for x in m["meshes"]:
        rows.append(f"| `{x['name']}` | {x['kind']} | {x['tris']} | {what.get(x['kind'], '')} |")
    return "\n".join(rows)


def leaderboard_notes(models):
    """The leaderboards' own section, when their manifest is in the build folder."""
    m = models.get("LeaderboardStand")
    if not m:
        return ""
    L, S = C.LEADERBOARD, C.STUDIO
    so = m["sockets"]
    size = lambda k: "%.2f x %.2f" % (so[k][0], so[k][2])  # noqa: E731
    i = model_info().get("LeaderboardStand", {})
    height = f"{i['height']:.2f}" if "height" in i else "?"
    reach = "%.2f to the front, %.2f to the back, %.2f to the sides" % i["reach"] if i.get("reach") else "?"
    return f"""## The leaderboards: "The Dig Cup" (built in Blender 2026-12-01; tested in Studio and in the hub 2026-12-02)

Max asked for boards for top money, top playtime and top diggers, made like the stands. Four designers blocked out
concepts and three blind judges picked this one (`research/leaderboard_panel_v001.json`); a council of three blind
seats then reviewed the built model ("ready after fixes"; the fixes are in). It is for the hub's Leaderboards
station (Station7 on the round hub): three boards in a shallow U that opens to the ring path, money on the left,
top diggers in the middle, playtime on the right, the side boards turned in {L['turn']:g} degrees, and behind the
middle board a cup of studded gold bricks with crossed shovels on its bowl. **It is wider than the 16-stud stall
slot** (Max, 2026-12-02: "B: full size, 30°", over a version that kept the slot with smaller boards): the kit allows
it {C.SLOT_HALF_WIDTH['LeaderboardStand']:g} studs each way (`kit_config.SLOT_HALF_WIDTH`). Station7 has that room with the built 6 plots
(about 5 studs clear of plot 4's path); with 8 plots it would be tight. The hub's own tests decide at the swap.
File `LeaderboardStand.glb`, manifest
`leaderboard.json` (`leaderboard_cup.py`; numbers in `kit_config.LEADERBOARD`). Measured on the file: {reach},
{height} studs high once lifted; nothing on either pad.

- **Import** like the stands: the 3D Importer with **Creator set to the group (SlopLab)**, Scale unit Stud, merge
  meshes off, imported pivot on; name it `LeaderboardStand`; then `StandSetup.setup` with `Data.LeaderboardStand`
  (written into `studio/StandData.luau` by `make_studio_data.py`). Done 2026-12-02: Max imported the 30-degree GLB
  under SlopLab (meshes and textures checked as the group's; ids in `studio/asset_ids.json`) into the stand test
  place; an earlier 66.5-degree import there is archived as `StandKit.Imported.Previous.LeaderboardStand_1`.
- **Studio test (2026-12-02, `studio/StandTestArea.luau`, slot 5 of the test area far from the world):** set up with
  its lowest point 0.02 above the ground and its top at 20.63, 14 collision boxes; the TOP icon centred 25.5 up like
  the other stations; the station's label on the pit-side plate. The hub's audit: clean (its only budget line, unique
  meshes, is the one every stand gets alone). Walks in a play test: from the front the character reaches 1.0 stud
  from the middle (into the U), from behind it stops 4.7 out, from the side 5.8 out; a jump at the front lands in
  front of the boards; path pad to pit pad round the side in 3.3 s. Test-only sample rows (`previewBoards`: 10 rows
  of 0.81 studs, text 20 px at 40 px per stud) read from the path pad's camera and easily from 4 studs in front;
  captures in the vault (`leaderboards-12` to `-16`).
- **Meshes:** `Frame`, `Roof`, `Props` and `Cup` are painted; `GlowSand` is the hourglass's sand, Neon
  ({L['glow_sand']}), the stand's one glow (no PointLight); the `Outline` and the two marks as on every model.
- **No text is modelled.** Each board has a parchment list face and a title plate; Studio covers them with
  SurfaceGuis. Sockets (Attachments on `Root`, Roblox studs): `Board<Key>` is a face's middle on its front surface,
  `Board<Key>Size` its size, `Board<Key>Aim` a point 1 stud out along its normal; the same with `Title` for the title
  plate (keys `Money`, `Diggers`, `Playtime`). List faces {size('BoardMoneySize')}, title plates {size('BoardMoneyTitleSize')}.
  **The wings are turned and sockets carry no turn:** put each carrier part at `CFrame.lookAt(face, aim)` (its Front
  face then looks at the reader) with the SurfaceGui on `Face = Front`.
- **The display is written (2026-12-02):** `src/Client/Controllers/LeaderboardController.luau` in the game repo,
  layout and texts in `GameConfig.Leaderboards.display`, fed only by the server (`LeaderboardService` on the vendored
  `Leaderboard` module: `Leaderboard.Get`, `Leaderboard.Updated`, the player's own values as `LB_<board>` attributes;
  nothing a client sends). Run in a local test place on a stand-in with these sockets, then on a copy of this
  model's hub template: every list and title fits its face (vault capture `leaderboards-21`).
  The rules it follows, from the vault and the council: `SizingMode = PixelsPerStud` (about 40 to 50), `LightInfluence = 0`, `AlwaysOnTop = false`,
  an opaque parchment background (it covers the painted bake's light and shade), ten rows and a separate, larger
  "your place" strip, the player's own row highlighted, the board's colour on its header and values, an icon by each
  title (a coin, a shovel, an hourglass), short titles (the long mock title "LANTERN KEEPERS" came out smallest).
  Rows about 0.43 studs high read at 14 px on a 720-pixel phone with the camera within about 16 studs: a player walks
  up to read; from the path pad the rows are about 9 px.
- **In the hub since 2026-12-02** (Max: "Yes, swap it in"): `WorldConfig` `Hub.stands.kinds.Leaderboards = {{ model =
  "LeaderboardStand", iconSocket = "Cup" }}` (the floating TOP icon hangs over the cup, its middle {C.SLOT['icon_height']:g} studs up; the
  cup's rim is at {so['Cup'][2]:.2f}); the import moved from the test place to the world place over the localhost relay
  (identical checksum); `makeTemplates` made `StandKit.Templates.LeaderboardStand` (6 meshes, 14 collision boxes,
  `Kit` = "stand"); the hub rebuilt (`Dev.run("hub")`: 3,238 parts, 4,079 instances); `Dev.run("checks", true)`: ALL
  CHECKS PASS (no stall part in a plot path, no overlaps, no budget warning: the exception covers 46 stand MeshParts;
  Station7's stand at 0.02 above the grass, icon at 25.5), self-test 7 of 7; mapSight: plots 3 and 4 see 11 of 11 rows;
  walks: 18 of 18 pass (plot 1's farthest stall is now the leaderboards, 17.2 s against 20). The world place's only
  spawn (`World._Test.TestSpawn`) has no ground under it: for the walks it was moved onto the ring path inside the play
  test only; the world session then moved it onto the ring path for good, the same day (in its next save). `DigForAnimals_World.rbxl` saved.
"""


def main():
    models = {}
    p = os.path.join(OUT, "stands.json")
    stands = json.load(io.open(p, encoding="utf-8")) if os.path.exists(p) else {"stands": {}}
    for key, m in stands["stands"].items():
        models[m["model"]] = m
    for manifest in C.LANDMARK_MANIFESTS:  # the rebirth ring's landmark.json, the leaderboards' leaderboard.json
        p = os.path.join(OUT, manifest)
        if os.path.exists(p):
            m = json.load(io.open(p, encoding="utf-8"))
            models[m["model"]] = m
    ring = next((m for m in models.values() if "Prompt" in m.get("sockets", {})), None)
    if ring:  # how far the ring's button is from the pad where the player stands (in plan: the root part and the button stand about level)
        px, py, pz = ring["sockets"]["Prompt"]
        near = math.hypot(px, py + C.SLOT["prompt_out"])
        far_edge = C.SLOT["prompt_out"] + C.SLOT["prompt_pad"][1] / 2 + py
        corner = math.hypot(C.SLOT["prompt_pad"][0] / 2 + abs(px), far_edge)
        prompt_gap = (f"about {near:.1f} studs from that pad's middle, {far_edge:.1f} from the middle of its far edge and "
                      f"{corner:.1f} from its far corners")
        prompt_need = math.ceil(corner)
    else:
        prompt_gap, prompt_need = "measure it after the import", None
    painted = ", ".join(f"`{c}`" for c in sorted({x["class"] for m in models.values() for x in m["meshes"] if x["kind"] == "body"}))
    S = C.STUDIO
    info = model_info()

    def dip(i):
        return f"dips {-i['lowest']:.2f} below its origin" if i["lowest"] < 0 else f"sits {i['lowest']:.2f} above its origin"
    lifts = "; ".join(f"{n} {dip(i)} and stands {i['lift']:.2f} up" for n, i in info.items() if n in models)
    top_lift = max((i["lift"] for n, i in info.items() if n in models), default=0.0)
    # the hub's budget rule: unique MeshIds against MeshParts, every stand a clone of its set-up model (C.HUB_USES)
    used = {k: n for k, n in C.HUB_USES.items() if k in models}
    marks = 2
    unique = sum(len(models[k]["meshes"]) for k in used)
    parts = sum(len(models[k]["meshes"]) * n for k, n in used.items())
    unique_nm = sum(len(models[k]["meshes"]) - marks for k in used)
    parts_nm = sum((len(models[k]["meshes"]) - marks) * n for k, n in used.items())
    steps = max((sum(1 for x in models[k]["meshes"] if x["class"].startswith("GlowStep")) for k in used), default=0)
    slots = sum(used.values())
    text = f"""# Bringing the kit's models into Studio

Written by `make_import_notes.py` from the manifests of the last build in `{os.path.basename(OUT.rstrip('/'))}/`.
{STATUS} The import facts come from the earlier shovel import (vault note *LihFolk library lessons*,
"Importing my own models into Roblox") and the LihFolk notes *Exporting and Validating Models for Roblox* and
*3D Importer Settings Reference* (as summarised in `research/vault_modeling_v001.md`).

## The files

{table(models)}

Each GLB is one model: 1 unit = 1 stud, its origin in the middle of its footprint on the ground. The textures are
inside the GLB (and as PNG in `tex/`). `stands.json`, `landmark.json` and `leaderboard.json` list every mesh, the collision boxes and
the named points (sockets); `studio/StandData.luau` is the same as a Luau table.

## Import (3D Importer)

1. File, Import 3D, pick the GLB. **Name the asset** (a GLB otherwise arrives as "Scene").
2. Scale unit: **Stud**. **Merge meshes: off** (the meshes have different jobs). **Use imported pivot: on.**
   Anchored: on. Upload off while trying things, on for the final import.
3. After the import look for the meshes **by their names** (`<Model>_Frame`, `<Model>_Outline` ...), never by the
   model's name.

## What each mesh needs

- **Painted meshes** ({painted}): they arrive with their texture.
  Set `Color` to a grey of {S['tint']} (the texture multiplies with it): under a bright sun the shovels' painted
  textures washed out at 1.0 and were right at 0.74. Tune this number in the game's light.
- **`<Model>_Outline`**: an inside-out shell that draws the dark line. `DoubleSided` must stay **false** and
  `CastShadow` must be **false**, or the whole model turns black. `Material` SmoothPlastic, `Color` {C.OUTLINE['colour']}.
  On weak devices it can simply be hidden: the model stays complete without it.
- **Glow meshes** (`Glow...`): `Material = Neon`, `CastShadow = false`, one colour each (in the manifest). Neon
  shows brighter and yellower than its colour: start at {int(S['neon_value'] * 100)}% of the value.
- **`<Model>_MarkO` and `<Model>_MarkF`**: two cubes of 0.04 studs. `MarkO` is the model's origin, `MarkF` lies
  {C.MARKS['front']:g} studs in front of it. Read them to place the model whatever the importer did to its axes, then make them
  invisible. StandSetup refuses an import whose marks are not {C.MARKS['front']:g} studs apart: it was scaled (a wrong Scale unit).
- All of them: `Anchored`, and `CanCollide`, `CanTouch`, `CanQuery` **off**, `CollisionFidelity` Box. Players
  collide with a few invisible boxes instead (the `boxes` of the manifest: counter, posts, shelves), which also keeps
  collision cheap.
- Lights: the sockets `Light_...` mark the lanterns, the forge and the brazier. A `PointLight` each, `Shadows`
  off; values to start from are in `kit_config.STUDIO["lights"]`. Neon does not light anything by itself.
- **Prompts.** The stands work with the hub's own prompt pads ({C.SLOT['prompt_out']:g} studs in front of the slot's middle, and
  {C.SLOT['prompt_out_pit']:g} behind it on the pit side). The ring's
  prompt belongs on its button (socket `Prompt`, {prompt_gap}): set `MaxActivationDistance` to {S['prompt_reach']} there
  (StandData `promptReach`; at least {prompt_need} for the whole pad, and the council asked a margin for touch players),
  or bring that slot's pad closer. Measured in Studio (2026-12-01, play test):
  with 12 the prompt showed on the pad's middle (9.0 studs from the button) and at its far edge (11.5) and hid at 13.5.
  Decor blocks a ProximityPrompt's line of sight (on by default), so switch `RequiresLineOfSight` off or keep the line
  clear.
- **Signs.** Each game stand has a sign board on its roof with plain parchment faces, and a parchment word plate on
  the back panel facing the pit. Put the station's short word on them (`Config.Stations[i].icon`: "SELL", "UPGRADE";
  the long label "Sell Your Animals" makes the letters half as big on a 7.3-stud board) with SurfaceGuis: on the socket
  `SignFace` and on `SignBack` for the pit side (the board's size is `SignSize` in StandData's `sizes`), and on
  `PanelWord`, facing the pit (`PanelWordSize`). `PixelsPerStud` {S['sign_pixels']} (StandData `signPixels`).
- **The ring's count.** `GlowStep01` to `GlowStep10` and `GlowMax` are separate Neon meshes: show steps 1 to N for
  the player's own rebirth count (on that player's client, from a value the server replicates) and `GlowMax` at ten;
  `StandSetup.showClasses` does this.
- `Model.ModelStreamingMode = Atomic`, so a stand never arrives in pieces.
- **Lift and `Root`.** The outline shell dips a little below each model's origin ({lifts or 'run check_glb.py'}).
  The hub's floating test casts its rays from 0.05 studs above a unit's lowest point, so a model whose lowest point
  is under the grass would read as floating. StandSetup stands the geometry `lift` above the model's pivot
  (StandData), which keeps the lowest point {S['ground_clearance']:g} studs above the ground while the pivot stays on it. The
  invisible `Root` part ({S['root_size']:g} studs, `CastShadow` off, its bottom on the origin plane) carries the sockets.

`studio/StandSetup.luau` does all of this for one imported model (run in Studio on the three imports, 2026-12-01).

{PLAY_TEST}
{SWAP_TEST}
{leaderboard_notes(models)}
## Where a stand goes

- **On the ground, in place of the generated stall.** `gen/HubBuild.luau` (`station`) builds each slot from parts: a
  1-stud `Platform` (`Surface.stallPlatform`), posts, beams, the striped awning and valance, the cloth, two counters
  (`CounterPath` toward the ring path, `CounterPit` toward the pit), a shelf, a sign and vines. A modelled stand
  replaces all of those (`standStall`, *The hub swap* above): the set-up template from
  `ServerStorage.StandKit.Templates` (never `ReplicatedStorage.WorldKit.Surface`, which every hub rebuild deletes and
  which every client would download) is placed with `Art.place` at the slot's `spot.cframe` (its pivot is the middle
  of its footprint on the ground), without the platform. On the platform the stands would top out above the hub's
  height limit. The Blender hub scene places them the same way, without the lift (at most {top_lift:.2f} studs, too
  small to see there).
- **Limits the hub checks** (from the Phase 2 build): nothing outside the 16 x 16 footprint (the generator's own
  props stand round each stall's foot, `Hub.stationFoot`, and `HubTests.stallsInPaths` checks colliding parts
  against the plot paths); nothing above about {C.SLOT['max_height']:g} studs (higher hides the Dig Tower's biome map from the
  plots, `HubTests.mapSight`); anchored; no collision on decor. The kit's slot check and `check_glb.py` hold every
  model to the footprint, the two pads and the height (table below).
- **Keep from the generated stall:** the two prompt pads (`PromptZonePath` and `PromptZonePit`, tag `StationPrompt`),
  the attendant's marker (`NpcMarker`, tag `StationNPC`) and the floating icon. The generator's attendant spot lies
  inside a modelled stand's counter (table below): move the marker under the stand's socket `Attendant`, on the floor
  between the two counters (at the ground's height: the socket stands `lift` up with the geometry). The stand's own
  sign board takes the station's name (see *Signs* above).
- **Both sides serve, like the generated stall.** The front counter (the cloth with the pointed drape) faces the
  ring path; a second counter under the back shelves faces the pit (Max, 2026-11-30), with a cloth in the stall's
  colour down its face. Prompts on both sides stay the generator's two pads. The attendant stands between the two
  counters (socket `Attendant`).
- Its front (the counter) is the direction from `MarkO` to `MarkF`; it goes where the generator's -Z (the ring path
  side) points.
- **What the swap handles** (all done in `gen/HubBuild.luau` `standStall`, tested on the copy): each stand nested in
  its `Station<n>_<id>` model (as a direct child of `Stations` it would count as a thirteenth stall); the pads kept
  as direct children with their tags; the `NpcMarker` on the grass under the socket `Attendant` (`Hub.stands.npcLift`;
  the generated stalls keep their platform), the ring's at `npcAt`; the icon on its own anchor with its centre
  {C.SLOT['icon_height']:g} studs above the grass.
- **The unique-mesh warning: Max chose a scoped exception (2026-12-01).** The hub's budget check
  (`LihFolkWorld.budgetReport`) warns when unique meshes are more than half the MeshParts, and any budget warning
  fails the hub line (`WorldChecks`). With every stand a clone of its template (`Art.place` keeps the MeshIds) and the
  marks removed, the {len(used)} game models in their {slots} slots give {unique_nm} unique meshes of {parts_nm} (measured
  on the copy: 28 of 40 for the first five, 2026-12-01; the real hub with the leaderboards: 46 stand MeshParts, 2026-12-02). `WorldConfig` `Hub.stands.uniqueMeshException` (on) makes `HubTests.check` apply the rule
  again to the hub's MeshParts outside the stands only (a stand is a Model whose `Kit` attribute is "stand") and note
  it on the line. Run on the copy: the hub line passes all 11 criteria; with the exception off the warning comes back;
  two unique meshes planted outside the stands still fail it. The other way out, kept for later: the ring's {steps}
  glow steps are one shape turned round the ring, and one mesh placed {steps} times gives {unique_nm - steps + 1} of
  {parts_nm} (a Blender change and a new import).
- How far each model reaches from its origin, in studs, measured on the exported file by `check_glb.py`. The slot is
  {2 * C.SLOT['half_width']:g} studs across; the path-side pad's middle lies {C.SLOT['prompt_out']:g} studs in front and the pit-side pad's
  {C.SLOT['prompt_out_pit']:g} studs behind, each {C.SLOT['prompt_pad'][0]:g} x {C.SLOT['prompt_pad'][1]:g}. The attendant's spot is the generator's `NpcMarker`
  ({C.SLOT['npc_size']:g} x {C.SLOT['npc_size']:g}, {abs(C.SLOT['npc'][1]):g} studs in front of the slot's middle), checked against the model's collision boxes and
  against its own vertices up to {C.SLOT['npc_height']:g} studs (a mesh without a box, such as a post, still blocks it):

{placement(models)}

## The models, mesh by mesh
"""
    for name, m in models.items():
        text += f"\n### {name}\n\n{mesh_table(m)}\n"
        if m.get("states"):
            text += "\nStates (which meshes the game shows): " + "; ".join(f"`{k}` = {len(v)} meshes" for k, v in m["states"].items()) + ". " + m.get("notes", "") + "\n"
        if m.get("props_missing"):
            text += f"\nProps named in the layout but not built: {', '.join(m['props_missing'])}.\n"
    io.open(os.path.join(HERE, "IMPORT.md"), "w", encoding="utf-8", newline="\n").write(text)
    print("wrote IMPORT.md for", ", ".join(models))


main()
