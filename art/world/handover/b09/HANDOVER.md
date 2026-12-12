# Biome 9 (Cheddar Moon) hand-over to the dev place, with biome 1's "Move the three" (2026-12-11)

Max chose the hand-over for launch after seeing the round 2 sheet and the soil comparison ("Hand it over for launch",
and the soils "Dark rock 9 + lavender 10", through the master chat, 2026-12-11). Blind council history 5.8, 7.1, 5.8,
under the bar of 8.5 after both fix rounds (`research/phase3/b09_sample_council_v001.md`); Max accepted it as is.
Source: the world place `art/world/studio/DigForAnimals_World.rbxl`. The game-code chat writes the dev place; the world
session wrote this list and has not touched the dev place. Nothing is committed.

Polish for after launch (noted, not done): the top level reads as a thin band in the top stops; the right wall repeats
one hole shape. The soil's crack contrast is low (see the soil section).

## Biome 10 is not part of this

The world place already holds biome 10 (Void Isles, in fix round 1; its own hand-over is due about Dec 14-15), and
`art/world/gen` already carries it: `WorldConfig` there says `BuiltBiomes = 10`, and `BiomeAmbience` there has the
`VoidIsles` preset. Run as it is, `gen` would build the rail, the ruler and the bottom cap down to -1296 with nothing
under biome 9. So this hand-over brings its own 9-biome copies of those two modules (in this folder), and the steps
use `Dev.actions.*` instead of `Dev.run` (`Dev.run` reloads every module from the server first, which would bring the
10-biome copies back). This flow was run in the world place on 2026-12-11 with biome 10 set aside: ALL CHECKS PASS
and the signatures below. The world place was then put back to 10 biomes and saved.

## What changes

The dev place has biomes 1-8 (biome 8's hand-over, 2026-12-08). Only these move:

| Where | World place (9-biome state) | Dev place today |
|---|---|---|
| `Workspace.World.Biomes.B09_CheddarMoon` | new, 1,598 instances (1,444 parts, 12 lights, 22 emitters) | missing |
| `Workspace.World._Markers.B09_CheddarMoon` | new, 28 (DigVolume "Cheddar Moon", Biome 9, Top -1040, Bottom -1168; 9 AnimalSpots) | missing |
| `Workspace.World.Biomes.B01_BlossomValley` | rebuilt, 3,348: three placements turned for the Great Blossom Tree | 3,348, the old placements |
| `Workspace.World.Shared` | 338: the bottom cap at Top -1168 (with biome 10's teaser cracks), the rail, ruler and notch panels down to biome 9 | 303, bottom cap at -1040 |
| `ReplicatedStorage.WorldAmbience.BiomeZones` | adds `CheddarMoon` top -1040 (file in this folder) | 9 zones |
| `ReplicatedStorage.WorldAmbience.BiomeAmbience` | adds the `CheddarMoon` preset (`BiomeAmbience.luau` in this folder) | no CheddarMoon |
| `ReplicatedStorage.WorldReveal.BiomeRevealData` | 9 biomes (file in this folder; the first eight entries are the same as yours) | 8 biomes |
| `ServerStorage.WorldGen` | newer modules: `ConfigB01`, `ConfigB09`, `Biome09`, WorldConfig (`B09`, `BuiltBiomes` 9, nextMarker neon[9]), BiomeAmbience; `ConfigB10` and `Biome10` come along unused | older copies |

The bottom cap moves from -1040 to -1168, so `WorldBottomCap` becomes -1168. BiomeBuild did not change for biome 9.
Biome 9 builds no `ReplicatedStorage.WorldKit` entry (nothing to copy).

**Biome 1, "Move the three"** (Max, 2026-12-11, for launch): `ConfigB01` turns three placements so the props chat's
voted Great Blossom Tree fits at biome 1's lead: LipGarden 182 -> 181, GroveT2 213 -> 223, BambooGroup 210 -> 213
(the props chat's numbers; they clear the tree by a stud). The tree itself is not part of this; it comes with the
props chat's hero swap, which also brings the lip guard for the tree's low left lantern.

## Steps (in the dev place, edit mode)

1. The generator server serves `art/world/gen` on `http://127.0.0.1:34997/`. Check
   `http://127.0.0.1:34997/Biome09.luau` answers. If it does not, start it:
   `python -I -m http.server 34997 --bind 127.0.0.1 --directory "D:/roblox obs/dig-for-animals/art/world/gen"`.
2. **Check biome 1 first.** Step 5 deletes and rebuilds `Biomes.B01_BlossomValley`. Its signature should be
   `3348/59721.228` (the `sig` below). If it is anything else, the dev place has edits in biome 1 that the rebuild
   would wipe: stop and tell the world chat.
3. Paste `art/world/gen/_load.luau` once (it adds `ConfigB09`, `Biome09`, `ConfigB10` and `Biome10`). If you edited
   `WorldGen.Dev`, keep a copy first.
4. **Right after, before anything requires WorldGen:** replace `ServerStorage.WorldGen.WorldConfig` and
   `ServerStorage.WorldGen.BiomeAmbience` with **fresh** ModuleScripts of the same names whose Source is this folder's
   `WorldConfig.luau` and `BiomeAmbience.luau`: destroy the old one, then create a new one and parent it to WorldGen.
   Setting the Source of the loaded one is not enough: `require` caches a module by instance. Then check
   `require(game.ServerStorage.WorldGen.WorldConfig).BuiltBiomes` is 9.
5. Build with the actions, **not** `Dev.run`:
   ```lua
   local Dev = require(game.ServerStorage.WorldGen.Dev)
   print(Dev.actions.biome(9))
   print(Dev.actions.biome(1))
   print(Dev.actions.shared()) -- the bottom cap at -1168, the next-biome marker over Cheddar Moon's last 12 studs
   ```
   Expect `biome 9 rebuilt ... 1444 parts, 1598 instances`, `biome 1 rebuilt ... 2847 parts, 3348 instances` and
   `shared elements rebuilt: 279 parts, 338 instances`.
6. Replace the Source of `ReplicatedStorage.WorldAmbience.BiomeZones` and `ReplicatedStorage.WorldReveal.BiomeRevealData`
   with the two files in this folder, and the Source of `ReplicatedStorage.WorldAmbience.BiomeAmbience` with this
   folder's `BiomeAmbience.luau` (not `gen`'s, which has biome 10's preset).
7. `print(Dev.actions.checks(true))`: expect ALL CHECKS PASS and the self-test 8 of 8. `print(Dev.actions.edges(9))`:
   `B09: L1 clear; L2 clear; L3 clear`.
8. Compare signatures (the same `sig` as biome 6's hand-over), then `HttpEnabled` off and save.

```lua
local function sig(root) local n, s = 0, 0
  for _, d in root:GetDescendants() do n += 1
    if d:IsA("BasePart") then local p = d.Position; s += p.X*0.37 + p.Y*0.11 + p.Z*0.53 + d.Size.X + d.Size.Y*0.7 + d.Size.Z*0.3 + d.Color.R*3 + d.Color.G*5 + d.Color.B*7 end end
  return string.format("%d/%.3f", n, s) end
```

Expected signatures (world place, 9-biome state, 2026-12-11, measured):

```
Biomes.B09_CheddarMoon 1598/-111382.636
_Markers.B09_CheddarMoon 28/-409.932
Biomes.B01_BlossomValley 3348/59344.724   (before step 5: 3348/59721.228)
Shared 338/-20510.928
```

Unchanged (check only): `_Markers.B01_BlossomValley 28/2694.360`, `Biomes.B08_StarSide 1573/-74443.355`,
`_Markers.B08_StarSide 28/-0.480`.

## GameConfig.Biomes row 9

World values only:
- id `B09`, name `Cheddar Moon` (the DigVolume marker's BiomeName);
- band: world Y -1040 to -1168 (ceiling -1048); level lines at -1082.667 and -1125.333;
- dig blocks (bible): base `#8F7A4A`, alternate `#7A683F`, special ore the Sky Vein `#3FA9FF`;
- the lighting preset `CheddarMoon` (step 6).

Not the world's: `powerRequired`, `levelPower`, `swings`, `luck`, the animal tiers and the roster: Max's call.

## The soils (Max, 2026-12-11: "Dark rock 9 + lavender 10")

For `GameConfig.FloorLooks.soil.byBiome`. The game draws a stop's floor in the biome's soil and the crust overhead in
the soil of the biome above, so biome 9's soil is also the crust over biome 10's top level. The rule both councils
pointed to: the floor fills about half of every stop frame, so it has to step away from the backdrop (dark under
biome 9's bright cheese, light under biome 10's dark void). Max picked the colours; shades follow Ember Core's ratios
(dark x0.52, mid x0.735, light x1.29, capped at 255), as Star Side's did. The stones' third colour is an accent, as
Star Side's cyan is; those are the world chat's suggestion.

```lua
[9] = { -- Cheddar Moon: dark moon rock Slate (Max, 2026-12-11: "Dark rock 9"). A dark floor under the bright cheese.
	material = "Slate",
	color = { 104, 100, 112 },
	shade = { dark = { 54, 52, 58 }, mid = { 76, 74, 82 }, light = { 134, 129, 144 } },
	stones = { material = "SmoothPlastic", colors = { { 124, 120, 134 }, { 80, 77, 88 }, { 226, 186, 72 } } }, -- the last: cheese crumbs
},
[10] = { -- Void Isles: light lavender Slate (Max, 2026-12-11: "lavender 10"). A light floor under the dark void.
	material = "Slate",
	color = { 158, 144, 200 },
	shade = { dark = { 82, 75, 104 }, mid = { 116, 106, 147 }, light = { 204, 186, 255 } },
	stones = { material = "SmoothPlastic", colors = { { 176, 164, 214 }, { 112, 100, 150 }, { 200, 90, 235 } } }, -- the last: the ore's violet
},
```

Measured on the world chat's stand-in floor: no. Estimated (Slate renders about 0.8 of its colour; the cracks
near-black): biome 9 floor to crack **about 2.4:1** (Star Side's is 6.06:1), floor to the cheese wall about 3.8:1;
biome 10 floor to crack about 4.3:1, floor to the void about 3.4:1. **Check biome 9's cracks in play.** If they do
not show, lift the colour toward (124, 120, 134) and tell the world chat. `[10]` can go in now; biome 10's row comes
with its own hand-over.

## Not part of this

- `gen/DropShots.luau` is a capture tool for the world place only.
- Biome 10 (Void Isles) follows in its own hand-over (about Dec 14-15). It will bring the 10-biome `WorldConfig` and
  `BiomeAmbience`, the bottom cap at -1296, and biome 10's zones and reveal entry.
