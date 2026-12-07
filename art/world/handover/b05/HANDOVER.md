# Biome 5 (Sudsy Springs) hand-over to the dev place (2026-12-05)

Max accepted biome 5 on 2026-12-05 ("Accept, go to 6-10"). Source: the world place
`art/world/studio/DigForAnimals_World.rbxl`. The game-code chat writes the dev place; the world session wrote this list
and has not touched the dev place.

## What changes

Checked read-only on 2026-12-05: biomes 1-4, their markers and the Surface are identical in both places (same counts
and the same part signature), so only these move.

| Where | World place | Dev place today |
|---|---|---|
| `Workspace.World.Biomes.B05_SudsySprings` | new, 2,094 instances | missing |
| `Workspace.World._Markers.B05_SudsySprings` | new, 28 (DigVolume Biome 5, Top -528, Bottom -656) | missing |
| `Workspace.World.Shared` | 198: rail 89, ruler 71, NotchBack 20, BottomCap 14 at Top -656 | 163: rail 72, ruler 57, NotchBack 16, BottomCap at -528 |
| `ReplicatedStorage.WorldKit.SudsySprings` | new, 29 (the kit Biome05 clones from) | missing |
| `ReplicatedStorage.WorldAmbience.BiomeZones` | adds `SudsySprings` top -528 | 4 zones |
| `ReplicatedStorage.WorldReveal.BiomeRevealData` | 5 biomes | 4 biomes |
| `ServerStorage.WorldGen` | newer modules (edit-time only) | older copies |

The bottom cap moves from -528 to -656, so `WorldBottomCap` becomes -656.

## Steps (in the dev place, edit mode)

1. The generator server is already running on `127.0.0.1:34999` (serving `art/world/gen`). Check
   `http://127.0.0.1:34999/Biome05.luau` answers.
2. Paste `art/world/gen/_load.luau` once. It replaces every `ServerStorage.WorldGen` module with the repo's copy and
   adds `ConfigB05` and `Biome05`. Your `WorldGen.Dev` is 18,393 characters and the repo's is 17,992: if you edited
   it, keep a copy first.
3. `require(game.ServerStorage.WorldGen.Dev).run("biome", 5)`: builds `Biomes.B05_SudsySprings`,
   `_Markers.B05_SudsySprings` and `WorldKit.SudsySprings`.
4. `require(game.ServerStorage.WorldGen.Dev).run("shared")`: rebuilds `World.Shared` (rail, ruler, notch panels,
   the bottom cap at -656, the next-biome marker over Glow Circuit's last 12 studs).
5. Replace the Source of `ReplicatedStorage.WorldAmbience.BiomeZones` and
   `ReplicatedStorage.WorldReveal.BiomeRevealData` with the two files in this folder (generated in the world place;
   the first four reveal entries are the same as yours).
6. `require(game.ServerStorage.WorldGen.Dev).run("checks", true)`: expect ALL CHECKS PASS and the self-test 8 of 8.
7. Compare signatures with the script below. Then `HttpEnabled` off (`Dev.run("httpOff")` or by hand) and save.

Expected signatures (world place, 2026-12-05):

```
Biomes.B05_SudsySprings 2094/-36194.148
_Markers.B05_SudsySprings 28/1220.589
Shared 198/-7138.009
WorldKit.SudsySprings 29/542.767
```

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
	"Biomes.B05_SudsySprings " .. sig(w.Biomes.B05_SudsySprings),
	"_Markers.B05_SudsySprings " .. sig(w._Markers.B05_SudsySprings),
	"Shared " .. sig(w.Shared),
	"WorldKit.SudsySprings " .. sig(RS.WorldKit.SudsySprings),
}, "\n")
```

## GameConfig.Biomes row 5

World values only:
- id `B05`, name `Sudsy Springs` (the DigVolume marker's BiomeName);
- band: world Y -528 to -656 (ceiling -536); level lines at -570.667 and -613.333;
- dig blocks (bible): base `#6A8A80`, ore the Fizz Gem `#8F45D8`; the debris was sent earlier (soap chips, foam,
  violet crumbs);
- the lighting preset `SudsySprings` (already in).

Not the world's: `powerRequired`, `levelPower`, `swings`, `densPerBiome`, `luck` and the animal tiers.
`GameConfig.FutureBiomes[1]` (B05) holds placeholders with crystal animals. The roster for a bathhouse biome is Max's
call.

## Not part of this

- `gen/DropShots.luau` is a capture tool for the world place only.
- Max's open call: `Drop.reach intoStuds` 10 or 20-25 (the +110 stop is a 10-stud slot).
