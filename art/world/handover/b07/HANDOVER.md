# Biome 7 (Upside Outback) hand-over to the dev place (2026-12-08)

Max chose the hand-over after a last pass on biome 7 ("One last pass", through the master chat, 2026-12-08: "the
hand-over follows whatever the score is"). Blind councils: 5.0 first build, 5.0 after fix round 1, 5.0 after the design
pass, 5.0 after the last pass (red-earth underside, studded crown) (`research/phase3/b07_sample_council_v001.md`). Source: the world place
`art/world/studio/DigForAnimals_World.rbxl`. The game-code chat writes the dev place; the world session wrote this list
and has not touched the dev place. Nothing is committed.

## What changes

The dev place has biomes 1-6 (biome 6's hand-over matched every signature on 2026-12-07). Only these move:

| Where | World place | Dev place today |
|---|---|---|
| `Workspace.World.Biomes.B07_UpsideOutback` | new, 1,508 instances (1,320 parts, 9 lights, 20 emitters) | missing |
| `Workspace.World._Markers.B07_UpsideOutback` | new, 28 (DigVolume "Upside Outback", Top -784, Bottom -912; 9 AnimalSpots) | missing |
| `Workspace.World.Shared` | 268: the bottom cap at Top -912, the rail, ruler and notch panels down to biome 7 | 233, bottom cap at -784 |
| `ReplicatedStorage.WorldKit.UpsideOutback` | new, 7 | missing |
| `ReplicatedStorage.WorldAmbience.BiomeZones` | adds `UpsideOutback` top -784 (file in this folder) | 7 zones |
| `ReplicatedStorage.WorldAmbience.BiomeAmbience` | adds the `UpsideOutback` preset (the repo's `gen/BiomeAmbience.luau`) | no UpsideOutback |
| `ReplicatedStorage.WorldReveal.BiomeRevealData` | 7 biomes (file in this folder; the first six entries are the same as yours) | 6 biomes |
| `ServerStorage.WorldGen` | newer modules: `ConfigB07`, `Biome07`, `BiomeBuild` (an optional `untiledCliffs` key), WorldConfig (`B07`, `BuiltBiomes` 7, nextMarker neon[7]), BiomeAmbience | older copies |

The bottom cap moves from -784 to -912, so `WorldBottomCap` becomes -912. The `BiomeBuild` change leaves biomes 1-6 as
they are: biomes 5 and 6 were rebuilt with it in the world place to the same signatures.

## Steps (in the dev place, edit mode)

1. The generator server serves `art/world/gen` on `http://127.0.0.1:34997/`. Check
   `http://127.0.0.1:34997/Biome07.luau` answers. If it does not, start it:
   `python -I -m http.server 34997 --bind 127.0.0.1 --directory "D:/roblox obs/dig-for-animals/art/world/gen"`.
2. Paste `art/world/gen/_load.luau` once (it adds `ConfigB07` and `Biome07`). If you edited `WorldGen.Dev`, keep a copy
   first.
3. `require(game.ServerStorage.WorldGen.Dev).run("biome", 7)`.
4. `require(game.ServerStorage.WorldGen.Dev).run("shared")`: the bottom cap at -912, the next-biome marker over Upside
   Outback's last 12 studs.
5. Replace the Source of `ReplicatedStorage.WorldAmbience.BiomeZones` and `ReplicatedStorage.WorldReveal.BiomeRevealData`
   with the two files in this folder, and the Source of `ReplicatedStorage.WorldAmbience.BiomeAmbience` with
   `art/world/gen/BiomeAmbience.luau`.
6. `require(game.ServerStorage.WorldGen.Dev).run("checks", true)`: expect ALL CHECKS PASS and the self-test 8 of 8.
   Optional: `Dev.actions.edges()` prints `L1 clear; L2 clear; L3 clear` for B01-B07.
7. Compare signatures (the same `sig` as biome 6's hand-over), then `HttpEnabled` off and save.

Expected signatures (world place, 2026-12-08, measured and saved):

```
Biomes.B07_UpsideOutback 1508/-66426.089
_Markers.B07_UpsideOutback 28/382.019
Shared 268/-12929.350
WorldKit.UpsideOutback 7/130.012
```

Unchanged (check only): `Biomes.B05_SudsySprings 2094/-36194.148`, `Biomes.B06_EmberCore 2671/-109819.058`.

## GameConfig.Biomes row 7 and the soil

World values only:
- id `B07`, name `Upside Outback` (the DigVolume marker's BiomeName);
- band: world Y -784 to -912 (ceiling -792); level lines at -869.333 and -826.667;
- dig blocks (bible): base `#8E6A55`, ore `#22B33A`;
- the lighting preset `UpsideOutback` (step 5).

Not the world's: `powerRequired`, `levelPower`, `swings`, `luck`, the animal tiers and the roster: Max's call. The soil
(`FloorLooks.soil.byBiome[7]`) is open; the world chat's suggestion: a red-earth Sand or Ground matching the land's
underside (158, 78, 52), with the crack contrast checked.

## Not part of this

- `gen/DropShots.luau` is a capture tool for the world place only.
- Biome 8 starts after this hand-over.
