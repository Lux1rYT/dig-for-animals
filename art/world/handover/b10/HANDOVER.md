# Biome 10 (Void Isles) hand-over to the dev place (2026-12-12)

Max chose the hand-over for launch after seeing the round 2 sheet ("Hand it over for launch", through the master
chat, 2026-12-12). Blind council history 5.8, 6.7, 7.9 (per-criterion median), under the bar of 8.5 after both fix rounds
(`research/phase3/b10_sample_council_v001.md`); Max accepted it as is. Frames: `screens/drop_b10_v003/DROP_b10_sheet_hud_v003.jpg`.
Source: the world place `art/world/studio/DigForAnimals_World.rbxl`. The game-code chat writes the dev place; the world
session wrote this list and has not touched the dev place. Nothing is committed.

Polish for after launch (Max, 2026-12-12; noted, not done): composition. Foreground in the lower third of the stop
frames (big moonstone rubble or a glow pool beside the animal, off the box and out of the HUD); the landmarks lower and
nearer the centre at the deeper stops, where the HUD band crops the Steps (+43.7, +1). The shallowest stop (+100) is
still sparse.

## Simpler than biome 9's

Biome 10 is the last biome, and `art/world/gen` is already in its 10-biome state (`WorldConfig.BuiltBiomes = 10`, the
`VoidIsles` preset in `BiomeAmbience`). So this hand-over uses `gen` as it is and `Dev.run`, with no swapped modules.
`BiomeBuild`, `Dev` and `_load` have not changed since biome 9's hand-over. This flow was run in the world place on
2026-12-12 (Dev.run from `gen`, then shared, checks, edges and both installs): ALL CHECKS PASS, the self-test 8 of 8,
edges clear on all ten biomes, and the signatures below. Copies of the two modules as they were then are in this folder
for the record (`WorldConfig.luau`, `BiomeAmbience.luau`); they are the same as `gen`'s on 2026-12-12.

## What changes

The dev place has biomes 1-9 (biome 9's hand-over, 2026-12-11). Only these move:

| Where | World place | Dev place today |
|---|---|---|
| `Workspace.World.Biomes.B10_VoidIsles` | new, 1,368 instances (1,247 parts, 9 lights, 24 emitters, 28 textures) | missing |
| `Workspace.World._Markers.B10_VoidIsles` | new, 28 (DigVolume "Void Isles", Biome 10, Top -1168, Bottom -1296, Radius 64, Sides 24; 9 AnimalSpots) | missing |
| `Workspace.World.Shared` | 361 (296 parts): the bottom cap at Top -1296 (Bottom -1304, PitFloor), the rail, ruler and notch panels down to biome 10 | 338, bottom cap at -1168 |
| `ReplicatedStorage.WorldAmbience.BiomeZones` | adds `VoidIsles` top -1168 (file in this folder) | 10 zones |
| `ReplicatedStorage.WorldAmbience.BiomeAmbience` | adds the `VoidIsles` preset (`gen/BiomeAmbience.luau`) | the 9-biome copy |
| `ReplicatedStorage.WorldReveal.BiomeRevealData` | 10 biomes (file in this folder; the first nine entries are the same as yours) | 9 biomes |
| `ServerStorage.WorldGen` | newer modules: `ConfigB10`, `Biome10`, WorldConfig (`B10`, `BuiltBiomes` 10), BiomeAmbience | the 9-biome copies |

The bottom cap moves from -1168 to -1296, so `WorldBottomCap` becomes -1296: the end of the pit. Biome 10 builds no
`ReplicatedStorage.WorldKit` entry (nothing to copy). No other biome is rebuilt.

## Steps (in the dev place, edit mode)

1. The generator server serves `art/world/gen` on `http://127.0.0.1:34997/`. Check
   `http://127.0.0.1:34997/Biome10.luau` answers. If it does not, start it:
   `python -I -m http.server 34997 --bind 127.0.0.1 --directory "D:/roblox obs/dig-for-animals/art/world/gen"`.
2. `HttpEnabled` on. If you edited `WorldGen.Dev`, keep a copy first. `Dev.run` reloads every module in `Dev.MODULES`
   from the server as fresh ModuleScripts, which replaces biome 9's 9-biome WorldConfig and BiomeAmbience.
3. Build:
   ```lua
   local Dev = require(game.ServerStorage.WorldGen.Dev)
   print(Dev.run("biome", 10))
   print(require(game.ServerStorage.WorldGen.Dev).actions.shared())
   ```
   (Require `Dev` again after `Dev.run`: the reload makes a fresh Dev.) Expect `biome 10 rebuilt ... 1247 parts, 1368
   instances` and `shared elements rebuilt: 296 parts, 361 instances`. Check
   `require(game.ServerStorage.WorldGen.WorldConfig).BuiltBiomes` is 10.
4. Replace the Source of `ReplicatedStorage.WorldAmbience.BiomeZones` and `ReplicatedStorage.WorldReveal.BiomeRevealData`
   with the two files in this folder, and the Source of `ReplicatedStorage.WorldAmbience.BiomeAmbience` with
   `gen/BiomeAmbience.luau`. (Or, as the world chat did, `Dev.actions.ambienceInstall()` and
   `Dev.actions.revealInstall()`, if your copies of those two modules carry nothing of yours.)
5. `print(Dev.actions.checks(true))`: expect ALL CHECKS PASS and the self-test 8 of 8. `print(Dev.actions.edges(10))`:
   `B10: L1 clear; L2 clear; L3 clear`.
6. Compare signatures (the same `sig` as before), then `HttpEnabled` off and save.

```lua
local function sig(root) local n, s = 0, 0
  for _, d in root:GetDescendants() do n += 1
    if d:IsA("BasePart") then local p = d.Position; s += p.X*0.37 + p.Y*0.11 + p.Z*0.53 + d.Size.X + d.Size.Y*0.7 + d.Size.Z*0.3 + d.Color.R*3 + d.Color.G*5 + d.Color.B*7 end end
  return string.format("%d/%.3f", n, s) end
```

Expected signatures (world place, measured 2026-12-12):

```
Biomes.B10_VoidIsles 1368/-104356.337
_Markers.B10_VoidIsles 28/-928.297
Shared 361/-23325.117
```

Unchanged (check only): `Biomes.B09_CheddarMoon 1598/-111382.636`, `_Markers.B09_CheddarMoon 28/-409.932`,
`Biomes.B01_BlossomValley 3348/59344.724`, `_Markers.B01_BlossomValley 28/2694.360`, `Biomes.B08_StarSide
1573/-74443.355`, `_Markers.B08_StarSide 28/-0.480`.

File checks (bytes / the world chat's position-weighted byte sum, to confirm a paste): `BiomeZones.luau`
689/2590540, `BiomeRevealData.luau` 7634/21038452, `gen/BiomeAmbience.luau` 18580/72462813.

## GameConfig.Biomes row 10

World values only:
- id `B10`, name `Void Isles` (the DigVolume marker's BiomeName);
- band: world Y -1168 to -1296 (ceiling -1176); level lines at -1210.667 and -1253.333;
- dig blocks (bible): base `#342B44`, alternate `#262032`, special ore the Dusk Fleck `#D93CFF` (as Neon: part colour
  `#6C1E80`, which renders as `#BC01F2`, measured);
- the lighting preset `VoidIsles` (step 4).

Not the world's: `powerRequired`, `levelPower`, `swings`, `luck`, the animal tiers and the roster: Max's call.

The soil `[10]` (light lavender Slate, (158,144,200), Max 2026-12-11) is already in `GameConfig.FloorLooks.soil` (biome
9's hand-over). The bible's dig blocks are dark purple; the stop floor the player sees is the soil, which Max chose
light so it steps away from the dark void. If anything in the game draws the dig blocks where the soil floor shows,
the soil should win there.

## Not part of this

- `gen/DropShots.luau` is a capture tool for the world place only.
- The polish listed at the top, and biome 9's (the level I band, the repeated hole shape).
