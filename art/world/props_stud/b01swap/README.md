# Blossom Valley v2: the generator patch (biome 1)

Puts the Blender stud kit `BlossomValleyV2` (21 props) in place of biome 1's block-built props and its lead landmark,
the Great Blossom Tree. Made by the props chat on 2026-12-17.

**Applied. Do not run `apply_b01_swap.py` on `art/world/gen/` again.** The world chat put the patch in on 2026-12-17 and
then changed `BiomeProps.luau` and `ConfigB01.luau` there. **The copies in `gen/` are the source from here on**; this
folder is the record of the patch as it was handed over. The script now refuses a folder that holds a newer
`BiomeProps.luau`.

Current state, the world chat's changes and its checks: `../../handover/b01v2/HANDOVER.md`. It changed three things:
- the tree stands at ring 83, not 86, so its low lantern hangs in front of terrace 2's lip; LipGarden's stone lantern
  moved to make room;
- a check for lanterns low over a ledge;
- no shadows: the kit came with 555 shadow casters and no part of the biomes casts one.

Everything below describes the patch as handed over, run in a throwaway copy of the world place.

## Files

| File | What |
|---|---|
| `apply_b01_swap.py` | Puts the patch into a `gen` folder: 12 exact-text edits in 5 files, and copies the two modules |
| `BiomeProps.luau` | The import test, the kit, the lead, the block-by-block clash test, the check and its self-test |
| `BiomePropsCells.luau` | Generated: every prop as the solid boxes it was built from |
| `make_cells.py` | Writes `BiomePropsCells.luau` from `../biome_v2/props_b01/*.py`. Run it again if a prop changes |
| `frames/` | Before and after from the pit (the lighting is the copy's own) |

The edits: `ConfigB01` (the `props` block), `Biome01` (config, kit and lead switches), `WorldChecks` (the exact clash
test and a "prop kit" line), `Dev` and `_load` (the two modules, and the actions `biomeKit` and `biomeProps`).

## Apply

1. `py apply_b01_swap.py <gen> --check` writes nothing and says what would go in. Expected: 12 edits, 5 files.
2. `py apply_b01_swap.py <gen>`. It stops before writing if any anchor text has changed, and a second run changes
   nothing.
3. Put the changed modules and the two new ones into `ServerStorage.WorldGen`.
   `Dev.load()` over 127.0.0.1 does not work through `execute_luau` since the 2026-12-17 Studio update.
4. Make the templates: `PropKitSetup.fromAssets({ data, kit = "BlossomValleyV2", ids, image, seconds = 20 })`, and call
   it again until `done` is true.
   - `data`: `../out/b01v2/PropKitData_BlossomValleyV2.luau`
   - `ids`, `image`: `../studio/asset_ids.json`, `v2.kits.BlossomValleyV2` (113) and `v2.image`
5. `Dev.actions.biomeKit(1)` must say `PASS the templates fit the generator`.
6. Set `ConfigB01.props.use = true`, then `Dev.actions.biome(1)`.
7. `Dev.actions.biomeProps(1, true)`, `Dev.actions.checks(true)`, `Dev.actions.edges(1)`.

Off again: `use = false` and `Dev.actions.biome(1)`. Without the templates a build with the switch on stops with the
reason, before it touches the world.

### How the modules got into the test copy

Not through Studio, and no permission or setting was changed for it. `B01SwapTest.rbxl` was a throwaway copy of the
world place. With it closed, a small script rewrote the script sources inside the file, and Studio then opened the result.

That script is not in this folder: it overwrote five spare modules in the copy (`DropShots`, `PlayTests`,
`PlayTestsClient`, `Swatch`, `TestScenes`). Use the world chat's `../../studio/inject_modules.py`, which rewrites only
the sources of the modules you name and never writes to its input. Both edit the raw file format, which Roblox does not
support, so keep the original file and compare the checksums after opening the result.

## Results in the copy (2026-12-17)

| Test | Result |
|---|---|
| Patched, switch off | Same signature as the unpatched build (3,348 instances: names, places, sizes, colours, attributes) |
| Switch on | 2,321 parts (was 2,847), 3,378 instances (was 3,348), built in about 1.6 s (was 0.7 s) |
| Built twice | Same signature both times |
| Switched off again | The unpatched signature again |
| Other nine biomes and the surface | Unchanged |
| `biomeKit(1)` | PASS |
| `biomeProps(1, true)` | 118 props, 0 faults; all 10 planted cases found |
| `checks(true)` | ALL CHECKS PASS; all 8 planted faults found |
| `edges(1)` | L1, L2 and L3 clear |
| Mobile budget | No warnings: 7 lights, 17 emitters, 270 textures |

The kit's placed props come to 67,360 triangles in 599 mesh parts. No frame rate was measured, on a phone or elsewhere.

## Things to know

- **Why a block-by-block clash test.** A prop is one mesh per colour, so a part's box is far larger than the prop. By
  boxes alone 60 pairs "overlap"; by the real blocks none does. `WorldChecks.propOverlaps` now asks the blocks when a
  kit prop is in the pair. The check also covers props thinner than `propOverlaps` looks at (stepping stones, flower
  patch, pond).
- **One prop moved.** At scale 1 the LipGarden group's stepping stones sank into a lantern (at 166) and a tree (at 42).
  `props.moves` puts them half a stud along, at -6.5 instead of -7. It is the only place near by that is clear at all
  four LipGardens, with 0 to 0.25 stud to spare: do not nudge it without running the check.
- **Scale 1.** The props in `props.scaleOne` ignore the scale in the groups, so their studs stay one size.
- **Footbridge and Pond** stand in each other on purpose (`props.meets`).
- **The hero's low lantern** (fixed since by the world chat, see the top) hangs 0.33 stud above terrace 2's lip and reaches about 2 studs in over it, so it looks as
  if it stands on the lip (right of the trunk in `frames/low_lanterns_after.jpg`). Look at it in the world place.
- **Band tests.** `View.samples` samples part boxes, so the numbers for these meshes are rough. The lead's lanterns are
  now part of the lead, not "hanging": middle 95% to 27%, top 80% to 4%. The lead's trunk in the middle band goes from
  62% to 10%: the new crown covers more of it. The lead itself: middle 90% to 97%, top 0% to 15%.
