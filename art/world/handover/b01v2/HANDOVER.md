# Blossom Valley v2: hand-over (biome 1, the Blender stud props)

World chat, 2026-12-17. The props chat's kit `BlossomValleyV2` (21 props) in place of biome 1's block-built props and
its lead, the Great Blossom Tree. **In the world place behind a switch, saved with the switch off.** Max
approved it as built for the Dec 24 update (2026-12-17, through the master). It is not in the Dec 20 launch build. Nothing of it is in the dev place. Not committed.

Frames, before and after from the same cameras: `art/world/screens/b01v2_v001/`.

## The switch

`gen/ConfigB01.luau`, `props.use` (ships `false`). To build either version in a place that holds the modules and the
templates:

```lua
local gen = game.ServerStorage.WorldGen
require(gen.WorldConfig).B01.props.use = true -- false for the old props
require(gen.Dev).actions.biome(1)
```

This lasts until the modules are loaded again. For good, set it in the source. Use `Dev.actions`, never `Dev.run`, in
the dev place: `Dev.run` loads every module from the repo again.

Without the templates a build with the switch on stops with the reason, before it touches the world.

## What goes into the dev place (only on game code's go, through the master)

| What | From |
|---|---|
| `ServerStorage.WorldGen`: `Biome01`, `ConfigB01`, `WorldChecks`, `Dev`, and new `BiomeProps`, `BiomePropsCells` | `art/world/gen/` |
| `ServerStorage.PropKit.BlossomValleyV2` (21 templates) | the world place, or `PropKitSetup.fromAssets` with `PropKitData_BlossomValleyV2` and `asset_ids.json` `v2.kits.BlossomValleyV2`, `v2.image` |

Then `Dev.actions.biomeKit(1)`, switch on, `biome(1)`, `biomeProps(1, true)`, `checks(true)`, `edges(1)`, and game
code's specs. Only `World.Biomes.B01_BlossomValley`, `_Markers.B01_BlossomValley` and `WorldKit.BlossomValley` are
rebuilt. The templates are needed to build, not to play.

## What the world chat changed on the props chat's patch

The copies in `gen/` are the newer ones. **Do not run `apply_b01_swap.py` on `gen/` again:** it would put the older
`BiomeProps.luau` back and add the config block a second time.

1. **The low lantern over terrace 2's lip.** With the tree at ring 86 a lantern hung 0.33 studs over the lip and
   seemed to stand on it. The tree now stands at ring 83 (`props.lead.out`), so the lantern hangs in front of the ledge
   (to ring 95.7; the lip is at 96). The tree's root then met LipGarden's stone lantern, so that moved from (6, 1) to
   (6, -1.5) in `props.moves`, the nearest spot that is clear at all four LipGardens.
2. **A check for it** (`props.lead.overLedge = 4`): `BiomeProps.check` fails when a block of the lead hangs less than 4
   studs over a higher terrace's floor, past its lip.
3. **No shadows.** The kit came with 555 shadow casters. No part of the ten biomes casts one, so the generator turns
   them off, and the check fails on any. The frames look the same without them.

## Checks (world place, 2026-12-17)

All on the final version, except the two marked *: those ran just before the shadows went off, which moves no part.

| Check | Result |
|---|---|
| Patched, switch off | Biome 1 and its kit have the signature they had before the port (3,348 instances) |
| Switch on | 2,321 parts (was 2,847), 3,378 instances (was 3,348), built in 1.7 s (was 0.7 s) |
| Switch on, built twice * | The same signature |
| Switch off again | The old signature; the other nine biomes, Surface, Shared and the markers unchanged |
| `biomeKit(1)` | PASS |
| `biomeProps(1, true)` | PASS: 118 props, 0 faults; all 12 test cases right |
| `checks(true)` | ALL CHECKS PASS: 50 PASS, 0 FAIL; all 8 planted faults found |
| `edges(1)` | L1, L2 and L3 clear |
| Shadow casters | 0 |
| Animal spots * | 12; no prop of the new kit stands in one (a 4-stud box on each spot) |
| Mobile budget | No warnings: 7 lights, 17 emitters, 270 textures; 599 mesh parts of 113 meshes |

**Not checked:** a Play test, the frame rate, a phone, graphics quality 1, and the game itself with these props.
The kit's placed props come to 67,360 triangles (the props chat's figure).

## How the modules got into the place

Since the Studio update of 2026-12-17, `execute_luau` refuses 127.0.0.1. `studio/inject_modules.py` writes module
sources into a copy of the closed place file instead (the props chat's method). The checksums of every module were
compared after opening it. No Studio setting or permission was changed.

**Do not use that script on the dev place.** It edits the raw place file format, which Roblox does not support. For the
dev place, paste the modules through `execute_luau` with a checksum for each, and copy the templates from the world place.

The world place was compared with its backup after Studio had saved it again: the 4 updated modules, the new `BiomeProps`,
`BiomePropsCells` and `PropKitData_BlossomValleyV2`, and the kit (21 models, 113 meshes) are the only differences in
scripts and instance counts.
