# Biome 8 (Star Side) hand-over to the dev place (2026-12-08)

Max chose the hand-over after seeing the sheet ("Hand over, go to 9", through the master chat, 2026-12-08). Blind
council 8.75 at the first build, the bar of 8.5 met (`research/phase3/b08_sample_council_v001.md`). Source: the world
place `art/world/studio/DigForAnimals_World.rbxl`. The game-code chat writes the dev place; the world session wrote
this list and has not touched the dev place. Nothing is committed.

Polish for later (noted, not done): a bigger or brighter nose at level I, and a lighter rim on the station, the
asteroid base and the planet so they part from the navy.

## What changes

The dev place has biomes 1-7 (biome 7's hand-over matched every signature on 2026-12-08). Only these move:

| Where | World place | Dev place today |
|---|---|---|
| `Workspace.World.Biomes.B08_StarSide` | new, 1,573 instances (1,432 parts, 10 lights, 23 emitters) | missing |
| `Workspace.World._Markers.B08_StarSide` | new, 28 (DigVolume "Star Side", Top -912, Bottom -1040; 9 AnimalSpots) | missing |
| `Workspace.World.Shared` | 303: the bottom cap at Top -1040, the rail, ruler and notch panels down to biome 8 | 268, bottom cap at -912 |
| `ReplicatedStorage.WorldKit.StarSide` | new, 8 | missing |
| `ReplicatedStorage.WorldAmbience.BiomeZones` | adds `StarSide` top -912 (file in this folder) | 8 zones |
| `ReplicatedStorage.WorldAmbience.BiomeAmbience` | adds the `StarSide` preset (the repo's `gen/BiomeAmbience.luau`) | no StarSide |
| `ReplicatedStorage.WorldReveal.BiomeRevealData` | 8 biomes (file in this folder; the first seven entries are the same as yours) | 7 biomes |
| `ServerStorage.WorldGen` | newer modules: `ConfigB08`, `Biome08`, WorldConfig (`B08`, `BuiltBiomes` 8, nextMarker neon[8]), BiomeAmbience | older copies |

The bottom cap moves from -912 to -1040, so `WorldBottomCap` becomes -1040. BiomeBuild did not change for biome 8.

## Steps (in the dev place, edit mode)

1. The generator server serves `art/world/gen` on `http://127.0.0.1:34997/`. Check
   `http://127.0.0.1:34997/Biome08.luau` answers. If it does not, start it:
   `python -I -m http.server 34997 --bind 127.0.0.1 --directory "D:/roblox obs/dig-for-animals/art/world/gen"`.
2. Paste `art/world/gen/_load.luau` once (it adds `ConfigB08` and `Biome08`). If you edited `WorldGen.Dev`, keep a copy
   first.
3. `require(game.ServerStorage.WorldGen.Dev).run("biome", 8)`.
4. `require(game.ServerStorage.WorldGen.Dev).run("shared")`: the bottom cap at -1040, the next-biome marker over Star
   Side's last 12 studs.
5. Replace the Source of `ReplicatedStorage.WorldAmbience.BiomeZones` and `ReplicatedStorage.WorldReveal.BiomeRevealData`
   with the two files in this folder, and the Source of `ReplicatedStorage.WorldAmbience.BiomeAmbience` with
   `art/world/gen/BiomeAmbience.luau`.
6. `require(game.ServerStorage.WorldGen.Dev).run("checks", true)`: expect ALL CHECKS PASS and the self-test 8 of 8.
   Optional: `Dev.actions.edges()` prints `L1 clear; L2 clear; L3 clear` for B01-B08.
7. Compare signatures (the same `sig` as biome 6's hand-over), then `HttpEnabled` off and save.

Expected signatures (world place, 2026-12-08, measured and saved):

```
Biomes.B08_StarSide 1573/-74443.355
_Markers.B08_StarSide 28/-0.480
Shared 303/-16451.955
WorldKit.StarSide 8/141.764
```

Unchanged (check only): `Biomes.B07_UpsideOutback 1508/-66426.089`.

## GameConfig.Biomes row 8 and the soil

World values only:
- id `B08`, name `Star Side` (the DigVolume marker's BiomeName);
- band: world Y -912 to -1040 (ceiling -920); level lines at -997.333 and -954.667;
- dig blocks (bible): base `#31374C`, ore the Comet Nugget `#00F5E4`;
- the lighting preset `StarSide` (step 5).

Not the world's: `powerRequired`, `levelPower`, `swings`, `luck`, the animal tiers and the roster: Max's call. The soil
(`FloorLooks.soil.byBiome[8]`) is open; the world chat's suggestion: a dark slate-blue Basalt or Slate near the dig
base, with the crack contrast checked.

## Not part of this

- `gen/DropShots.luau` is a capture tool for the world place only.
- Biome 9 (Cheddar Moon) starts after this hand-over.
