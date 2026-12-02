# The stud prop kit: fences, trees and other hub props (Blender)

Max, 2026-12-02: "Could u create the fences, trees and other models in blender so we can use them in the roblox
studio? Make them voxel/stud style." These replace the block-built props the hub generator makes today
(`gen/WorldConfig.luau`, `Hub.kit` and `Hub.plot`) and keep their names, so a later swap can clone them where
`Art.place` clones the old ones. Vault note: *Dig for Animals - Stud Prop Kit (fences, trees, props in Blender)*.

**The master copy is this folder.** Everything is built by script; change `props.py` and rebuild.

**State (2026-12-02):** all five kits (the hub's and the four built biomes') are imported under SlopLab and set up as
88 templates in `studio/PropKit_Preview.rbxl` (`ServerStorage.PropKit`: `Templates` for the hub, one folder per biome
key). **The hub swap is written and has been run on a throwaway copy of the world place** (the section "The hub swap"
below, `IMPORT.md` section 3) and is in `art/world/gen`, and **the real hub is built with it** (Max: "Yes, rebuild
it"; `Config.Hub.props.use` on, `DigForAnimals_World.rbxl` rebuilt and saved the same day, every check and walk
passes). The published place is untouched, no phone has been tested, and the biome kits are not swapped in.

## The kit (21 props, 6,998 triangles, 69 meshes)

| Prop | Triangles | Size (w x d x h, studs) | Notes |
|---|---|---|---|
| TreeS / TreeM / TreeL | 516 / 1,310 / 1,620 | 12x10x14 / 20x19x26 / 24x22x34 | studded leaf clumps with dark undersides; TreeL in two tiers |
| Bush / BushWide | 186 / 224 | 6x6x5 / 9x6x6 | BushWide blooms |
| FlowersA / FlowersB | 222 / 218 | 6x6x4.5 / 8x4x4.5 | blooms of whole-stud cubes on a bed |
| Rock | 158 | 9x5x4 | grey boulder (three new rock greys) |
| Lamp | 156 | 3x3x13.5 | lantern cage round a Neon glass |
| Bench, Signpost, Crates, Barrel, Trough, Hay | 52-176 | | |
| FencePost, FenceRails, FenceGate | 20 / 24 / 96 | 2x2x6 / one 8-stud bay / 18x2x10 | gate: 12 studs clear, posts and bar take the plot's colour |
| CloudA / CloudB / CloudC | 556 / 320 / 718 | 44x20x14 / 36x20x10 / 68x24x14 | smooth, no studs |

## How it is made

- `voxkit.py`: shapes on a half-stud grid (`Grid.box`, `blob`, `shape`), greedy meshing per colour, and the stud
  rule: a face carries Roblox-style square studs when it is a whole number of studs both ways (each piece of a face
  is first covered with whole-stud squares on the lattice that fits it best), any other face is drawn smooth.
- `props.py`: the props and the palette (the hub's own colour names; new ones marked: `leafShade`, `stoneShade`,
  `rockTop`, `rock`, `rockShade`, `flowerPink`, `accent`, `accentBar`) and each prop's Studio setup.
- `make_stud_texture.py`: `StudOverlay.png`, our own square stud (128 px = one stud), drawn here, no third-party pixels.
- `build.py` (headless Blender): one mesh per colour per prop, renders, `out/PropKit.glb`, `out/manifest.json`,
  `out/studio/<Prop>.json` (for the Studio preview).

### Why a SurfaceAppearance (measured in Studio, 2026-12-02)

Studs come from ONE image in a `SurfaceAppearance` with `AlphaMode = Overlay` on every studded MeshPart: clear pixels
show `MeshPart.Color`, so one image serves every colour, and identical SurfaceAppearances batch. UVs run one unit
per stud and the texture tiles. `MeshPart.TextureID` with the same image does NOT work (clear pixels render black,
`Color` is ignored). A stud normal map read too faintly. On green, tan and white the overlay matched Roblox's own
`Studs` surface (the stud animals' look).

## Build and check

```
py stats.py                                    # every prop in plain Python: triangles, smooth faces, loose pieces
blender -b --factory-startup --python build.py -- "<ABSOLUTE>/out"   # meshes, renders, GLB, manifest
py check_glb.py <out>                          # re-opens the GLB: names, parents, UVs, no vertex colours, texture alpha
py make_studio_data.py <out>                   # studio/PropKitData.luau (refuses a GLB that failed the check)
py sheet.py <out>                              # out/render/sheet.png
py old_kit_export.py                           # today's block props as JSON, for before/after in the preview
```

## In Studio

- **Preview before any import:** `studio/PropKitPreview.luau` builds the kit from `out/studio/*.json` as EditableMesh
  MeshParts with the overlay as an EditableImage (serve this folder on 127.0.0.1; see the file's header). Preview
  place: `studio/PropKit_Preview.rbxl` (built by Rojo from `studio/preview.project.json`, the world place's lighting
  and checker tile). Limits seen: these preview meshes cast no shadows; a lineup of *cloned* EditableMesh parts left
  one Studio window drawing nothing, so the preview builds every copy fresh.
- **After Max's import:** see `IMPORT.md`. `studio/PropKitSetup.luau` turns the import into
  `ServerStorage.PropKit.Templates` (colours, the shared stud SurfaceAppearance, collision as today's hub, pivot at
  the footprint's middle on the ground, front -Z); `S.check()` re-measures every template.

## Collision and shadows (as today's hub)

Only the fence collides: posts and rail bays as MeshParts with `CollisionFidelity = Box` (a post is a box; a bay
collides as one slab from 1 to 4 studs up). The gate's meshes do not collide: its two posts are one mesh, and a box
round it would close the opening (precise collision trips the hub's budget warning), so the hub's swap puts an unseen
box on each post and on each pair of rail stubs. Trees, bushes, lamps and benches do not collide, exactly like the
block props they replace; the hub's 18 timed walks were measured that way, with the block props and with the kit.

Shadows follow the block hub's habit, set per prop in `props.py` (`shadow`, and `no_shadow` for single colours): the
fence posts cast one, the rails, the posts' caps and the gate's rail stubs do not, small parts (under 2 studs), flat
sheets and Neon never do. A change to these rules needs no Blender run and no new import: `py make_studio_data.py
<out>` rewrites `studio/PropKitData.luau` from `props.py`, then the kit is set up again (`S.run` on the import, or
`S.fromAssets`), and `S.check()` says which templates still follow the old rules.

## The hub swap (2026-12-02; `IMPORT.md` section 3 has the measurements)

`Config.Hub.props.use` makes the hub generator clone these templates instead of building its block props: the 16
kit models wherever `Art.place` puts them, and every plot's fence, gate, trough and hay. Off (the default), the hub
builds part for part as before. The switch is on since 2026-12-02 (the real hub), so a hub build needs the
templates in its place (`ServerStorage.PropKit.Templates`).

- `art/world/gen/PropSwap.luau`: the swap (`hubswap/gen/` is the working copy it was written in; not in git).
- `hubswap/apply_hub_swap.py <gen dir> [--check]`: the nine edits to `HubBuild.luau` and the `Config.Hub.props` block
  in `WorldConfig.luau`, as exact-string edits that can be applied again.
- `hubswap/pairs.py`: the before/after sheets in `out/review/hubswap/`.
- `studio/asset_ids.json`: every uploaded mesh's asset id and the one stud image, so the templates can be made in
  any place without a new import (`PropKitSetup.fromAssets`).

## The biome kits (2026-12-02, Max: "create the models for the different biomes also, like the sakura tree for the blossom biome")

The four built biomes' prop kits (`gen/ConfigB01..B04.luau`, `kit` and `kitLift`), same names, sizes, colours and
pivots (`Art.pivotBottom`: the bottom middle of the rows' box) as the world session's block models:

| Kit | GLB | Props | Triangles |
|---|---|---|---|
| Blossom Valley | `out/biome1/BlossomValley.glb` | 21 (with the Great Blossom Tree) | 15,394 |
| Crystal Falls | `out/biome2/CrystalFalls.glb` | 13 | 5,078 |
| Wafer Cliffs | `out/biome3/WaferCliffs.glb` | 13 | 1,768 |
| Glow Circuit | `out/biome4/GlowCircuit.glb` | 20 (with `kitLift`'s RoofPad and VentTall) | 3,162 |

- `biome_kits.py` voxelises every block row of a kit model onto the half-stud grid (rotated rows too) and reads the
  colours from the biome's `colors` and the bible palette (`pop`, `glow`, `glowNeon`, `oreNeon`, ...), as
  `BiomeBuild.colors` does. Neon rows stay Neon (smooth), rows with `t` keep their transparency.
- `biome_organics.py` draws the organic ones again: the sakura trees (S, M, L, XL, the lantern tree: each lobe a
  deep-pink underside, the light and white-pink tones by the crown's height; S and L crowns put their layer faces on
  even heights, M and XL on odd ones, the world session's rule so crowns in a grove never share a face plane), the
  teal trees with glowing fruit, the crystals (smooth upright prisms with stepped points and Neon tips on a studded
  rock), the fern, the boulder stack, the cloud.
- **The Great Blossom Tree**, Blossom Valley's lead landmark (about 110 studs over its terrace), from the generator's
  own numbers (`lead`: trunk, fork, branches, limbs, 16 clumps round the Heart, lanterns under the clumps and on twigs,
  Neon cores) as one model of 9,954 triangles; `PropKitSetup` adds its point light. Origin: the trunk's foot; front
  (LookVector) = the side facing the pit.
- Build: `blender -b --factory-startup --python build.py -- "<ABS>/out/biome1" --kit=biome1` (biome1 .. biome4);
  `py stats.py --kit=biome1`; `check_glb.py` and `make_studio_data.py` on `out/biomeN` (writes
  `studio/PropKitData_<Key>.luau`).
- Not made: biomes 5 to 10 (not built yet; three of them have no bible entry). The other hero landmarks (pagoda, moon
  gate, mill, cake tower, reactor, ...) stay generated.
