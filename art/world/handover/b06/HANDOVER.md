# Biome 6 (Ember Core) hand-over to the dev place (2026-12-07)

Max accepted biome 6 on 2026-12-07 ("Accept, go 7-10"), after two fix rounds (blind council 5.8, 6.3, then 7.1;
`research/phase3/b06_fix2_council_v001.md`). Source: the world place `art/world/studio/DigForAnimals_World.rbxl`.
The game-code chat writes the dev place; the world session wrote this list and has not touched the dev place.
Nothing is committed.

## What changes

The dev place already has biomes 1-5 and the 2026-12-07 edge hand-over (all signatures matched). Only these move:

| Where | World place | Dev place today |
|---|---|---|
| `Workspace.World.Biomes.B06_EmberCore` | new, 2,671 instances (2,217 parts, 11 lights, 25 emitters) | missing |
| `Workspace.World._Markers.B06_EmberCore` | new, 28 (DigVolume "Ember Core", Top -656, Bottom -784; 11 AnimalSpots) | missing |
| `Workspace.World.Shared` | 233: the bottom cap at Top -784, the rail, ruler and notch panels down to biome 6 | 198, bottom cap at -656 |
| `ReplicatedStorage.WorldKit.EmberCore` | new, 13 (the kit Biome06 clones from) | missing |
| `ReplicatedStorage.WorldAmbience.BiomeZones` | adds `EmberCore` top -656 (file in this folder) | 6 zones |
| `ReplicatedStorage.WorldAmbience.BiomeAmbience` | adds the `EmberCore` preset (the repo's `gen/BiomeAmbience.luau`) | no EmberCore |
| `ReplicatedStorage.WorldReveal.BiomeRevealData` | 6 biomes (file in this folder; the first five entries are the same as yours) | 5 biomes |
| `ServerStorage.WorldGen` | newer modules: `ConfigB06`, `Biome06`, and `BiomeBuild` (backdrop bands take `neon = true`), WorldConfig (`B06`, `BuiltBiomes` 6, nextMarker neon[6]), BiomeAmbience | older copies |

The bottom cap moves from -656 to -784, so `WorldBottomCap` becomes -784. The `BiomeBuild` change leaves biomes 1-5
as they are: biome 5 was rebuilt with it in the world place to the same signature.

## Steps (in the dev place, edit mode)

1. The generator server serves `art/world/gen` on `http://127.0.0.1:34997/`. Check
   `http://127.0.0.1:34997/Biome06.luau` answers. If it does not, start it:
   `python -I -m http.server 34997 --bind 127.0.0.1 --directory "D:/roblox obs/dig-for-animals/art/world/gen"`.
2. Paste `art/world/gen/_load.luau` once. It replaces every `ServerStorage.WorldGen` module with the repo's copy and
   adds `ConfigB06` and `Biome06`. If you edited `WorldGen.Dev`, keep a copy first.
3. `require(game.ServerStorage.WorldGen.Dev).run("biome", 6)`: builds `Biomes.B06_EmberCore`, `_Markers.B06_EmberCore`
   and `WorldKit.EmberCore`.
4. `require(game.ServerStorage.WorldGen.Dev).run("shared")`: rebuilds `World.Shared` (the bottom cap at -784, the
   next-biome marker over Ember Core's last 12 studs).
5. Replace the Source of `ReplicatedStorage.WorldAmbience.BiomeZones` and `ReplicatedStorage.WorldReveal.BiomeRevealData`
   with the two files in this folder, and the Source of `ReplicatedStorage.WorldAmbience.BiomeAmbience` with
   `art/world/gen/BiomeAmbience.luau` (it holds every preset; EmberCore is new).
6. `require(game.ServerStorage.WorldGen.Dev).run("checks", true)`: expect ALL CHECKS PASS and the self-test 8 of 8.
   Optional: `Dev.actions.edges()` prints `L1 clear; L2 clear; L3 clear` for B01-B06.
7. Compare signatures with the script below (the same `sig` as before). Then `HttpEnabled` off and save.

Expected signatures (world place, 2026-12-07, measured and saved):

```
Biomes.B06_EmberCore 2671/-109819.058
_Markers.B06_EmberCore 28/562.992
Shared 233/-9775.920
WorldKit.EmberCore 13/138.672
```

Unchanged (check only): `Biomes.B05_SudsySprings 2094/-36194.148` and biomes 1-4 as in `handover/edges/HANDOVER.md`.

```lua
local function sig(root)
	local n, s = 0, 0
	for _, d in root:GetDescendants() do
		n += 1
		if d:IsA("BasePart") then
			local p = d.Position
			s += p.X * 0.37 + p.Y * 0.11 + p.Z * 0.53 + d.Size.X + d.Size.Y * 0.7 + d.Size.Z * 0.3 + d.Color.R * 3 + d.Color.G * 5 + d.Color.B * 7
		end
	end
	return string.format("%d/%.3f", n, s)
end
local w, RS = workspace.World, game:GetService("ReplicatedStorage")
return table.concat({
	"Biomes.B06_EmberCore " .. sig(w.Biomes.B06_EmberCore),
	"_Markers.B06_EmberCore " .. sig(w._Markers.B06_EmberCore),
	"Shared " .. sig(w.Shared),
	"WorldKit.EmberCore " .. sig(RS.WorldKit.EmberCore),
}, "\n")
```

## GameConfig.Biomes row 6 and the soil

World values only:
- id `B06`, name `Ember Core` (the DigVolume marker's BiomeName);
- band: world Y -656 to -784 (ceiling -664); level lines at -741.333 and -698.667;
- dig blocks (bible): base `#262020`, ore `#FF4A1F`;
- the lighting preset `EmberCore` (step 5).

Not the world's: `powerRequired`, `levelPower`, `swings`, `luck`, the animal tiers and the roster: Max's call.

The soil (`GameConfig.FloorLooks.soil.byBiome[6]`) is still open (Max sees it first). The world chat's suggestion: a
dark ash Basalt, or the built-in CrackedLava material, with the crack contrast checked as for biomes 1-5.

## Not part of this

- `gen/DropShots.luau` is a capture tool for the world place only.
- Biome 7 is in work; nothing of it is in the world place yet.
