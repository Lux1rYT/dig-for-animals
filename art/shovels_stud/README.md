# Stud shovels (long handles)

The 24 shovels of Dig for Animals, remade on 2026-12-02 because the old ones were too short to read as shovels.
Every shovel is a small set of Roblox Parts (blocks and wedges), with square studs only on the big blade faces: no
mesh import, no textures. Each has a mascot animal; none is themed on a biome. The top of every handle carries
something of its own, because that is what the player's own camera sees.

Owner note (decisions, reviews, what is open): `D:\roblox obs\roblox\Projects\Dig for Animals\Dig for Animals - Stud Shovels (long handles).md`

## What is here

| Path | What |
|---|---|
| `kit.py` | The data model (`Shovel`: blocks, wedges, groups, mirror, tilt), the checks (`qa`) and the exports. Plain Python |
| `anatomy.py` | The shared pieces: shaft, wrap bands, socket, the forked D handle, T handle, blade plate, point, spike, bar |
| `designs/<band>.py` | The designs, one function per shovel, one file per rarity band |
| `roster.py` | The ladder: order, luck and price for each shovel (placeholders for Max) |
| `build.py` | Checks, Roblox data and preview renders; `sheet.py` makes the review sheets |
| `render_blender.py`, `render_held.py` | Preview renders in headless Blender (single shovels; a shovel in a character's hand) |
| `roblox/StudShovels/` | What goes into `ReplicatedStorage`: `ShovelBuild`, `Catalog`, `Data/<Id>` (the last two are generated) |
| `pack_place.py`, `preview.project.json`, `studio/StudShovels_Preview.rbxl` | A preview place built with Rojo, no Studio needed: all 24 on a stand under the game's lighting |
| `verify_expected.py`, `verify_studio.luau` | A check that needs no screen: Studio builds each shovel with `ShovelBuild`, fires rays at it, and the hits are compared with the design |
| `preview_stage.luau` | A temporary stage for Studio captures (lineup, and two characters holding a shovel in the game's hold) |
| `proposal_GameConfig_Shovels.luau` | The ladder as a block for `GameConfig.Shovels`. A proposal: nothing is wired in |
| `out/` | Build output (renders, sheets, `shovels.json`, `verify/`). Not committed; regenerate with `build.py` |

## Commands

```
py build.py --mode qa            # the checks only (instant, no Blender)
py build.py                      # checks + Roblox data + every preview render (about 3 minutes)
py build.py RustySpade MoleClaw  # only these renders
py sheet.py wide                 # out/lineup_wide.png and out/silhouette_wide.png
py sheet.py turn RustySpade ...  # front, 3/4, side and back of the named shovels
py pack_place.py                 # rebuild studio/StudShovels_Preview.rbxl
py verify_expected.py            # the expected ray hits for verify_studio.luau
```

Needs Blender (the newest under `C:\Program Files\Blender Foundation`, or `BLENDER_EXE`), Python with Pillow, Rojo in
`.tools/rojo`, and the `lihfolk-stud-voxel` skill in `~/.claude/skills` (its stud picture is used for previews only).

## Rules of the set

- **Units are studs.** In the design files X is right, Y is depth with the blade's front at -Y, Z is up; the tip is z = 0.
  In Roblox the shovel stands along +Y with the blade's front toward -Z and its origin at the grip.
- **Everything sits on a 1/8 stud grid**; the smallest piece is 1/8 stud.
- **Long handle:** 5.75 to 7.5 studs tall, the handle at least 55% of it.
- **The hand:** the game holds a shovel with its grip point 3.80 studs above the ground (measured on an R15 rig), so
  `grip_z` may be at most 3.875 above the tip, and nothing but the shaft and its wraps may sit within half a stud of
  the shaft for 0.44 studs above and below the grip. Wings and the like may pass further out.
- **Studs** only on faces that are whole studs wide and tall. A blade with a face or a mark on its front is studded
  on its back only (`studs='back'`).
- **Glow (Neon) from Epic upward only.** Floating pieces from Legendary upward; each floating piece is ONE part,
  because the game turns every floating part round the handle on its own.
- **Budget:** 260 triangles for a Common up to 960 for the Secret (a block is 12, a wedge 8).
- **The checks** (`kit.qa`): the budget; height; the grip rules; glow below Epic; pieces off the grid; studded faces
  that are not whole studs; two faces on one plane facing the same way (they flicker in Roblox); a piece that
  touches nothing.

## Adding or changing a shovel

Edit its function in `designs/`, run `py build.py --mode qa` until it is clean, then `py build.py <Id>` and look at
`py sheet.py turn <Id>`. Sink things into their parent by 1/16 instead of putting two faces on one plane, and give
overlapping pieces of different colours their own depth.

## In Roblox

```lua
local SS = ReplicatedStorage.StudShovels
local Build = require(SS.ShovelBuild)
local model = Build.build(require(SS.Data.RustySpade), CFrame.new(0, 10, 0))  -- the CFrame is the grip's
Build.templates(SS, ReplicatedStorage, "ShovelTemplates")                    -- all 24, one Model per id
```

A built Model follows the contract `ShovelController` already uses: PrimaryPart `Body` at the grip (LookVector = the
blade's front, UpVector = up the handle) with `Grip`, `Tip` and `Blade` attachments, every part welded to it, and
`Float = true` on floating pieces. `ShovelBuild` was run in Studio (Edit) on 2026-12-02; nothing here is wired into
the game, and nothing was play-tested.
