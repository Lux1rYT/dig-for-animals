# Floor-edge fix for biomes 1-4: hand-over to the dev place (2026-12-05)

Max (through the master chat, 2026-12-05): "create so u cant see the edge of the "mud" floor/circle on the different
levels on each biome ... Make it connect to the biomes "wall" so it looks good and u just dont see the edge."

Source: the world place `art/world/studio/DigForAnimals_World.rbxl`. The game-code chat writes the dev place; the world
session wrote this list and has not touched the dev place. The files are committed in `3383b04` (pushed).

**Status (2026-12-07): released.** Max accepted the flattened B03 cake wall as it is, through the master chat ("Go with
your picks"), so this hand-over goes to the game-code chat now. The dark +58 stripe (caveats) stays as it is.

## What changed

Terraces moved so that at every stop a terrace top is under the stop's dirt or at least 8 studs above it. `GroundFill`
then always runs the dirt into a wall. Props on a terrace moved with it.

Stop depths used (the final rule, Max 2026-12-05 "lets do first level"; `GameConfig.Drop.reach`): level I's stop is
`firstLevelStuds` 20 under the crust ceiling (+100 to +86.3); levels II and III are `intoStuds` 10 under their top line
(+75.3 to +43.7, +32.7 to +1). Round 2 (below) fixed the two steps these depths showed that the trial (20 everywhere)
hid.

| Biome | Terrace floors (studs over the band's bottom), was -> now | Other config changes |
|---|---|---|
| B01 Blossom Valley | deck 8 -> 0, middle 36 -> 42.667 (round 2), balcony 88 -> 85.333 | waterfalls and (round 2) the Great Blossom Tree carry `LF_AllowBury` (the audit reads the ground at the middle of their box; the pond and the tree's root sit on the deck); round 2: the rock buttresses 42 tall each (were 56 and 32), the three niches' feet 6.667 higher |
| B02 Crystal Falls | lower 8 -> 0, shelf 64 -> 42.667 | far-wall rock bands 12/12/12 -> 18/18/21.333 (`rockTop` 57.333, the spires stay at +100); wall crystal group at 64: ledge 26 -> 20 |
| B03 Wafer Cliffs | lower 8 -> 0, plateau 72 -> 74 -> 85.333 (round 2) | backdrop back3 16 -> 14; Dispenser cage 12 -> 10 and the three lollies' heads 2 lower over the plateau (every crown stays at its band); after the council: the icing band 68 -> 70 (on the plateau's lip again) and the Layer Cake Tower's bottom tier 20 -> 28 (its top stays at band 112). Round 2 (plateau at 85.333): backdrop 14/18/14 -> 10.667/12/12; icing band 70 -> 81.333; the Sweet Dispenser's body 12 shorter (cabinet 14 -> 10, cage 10 -> 6 with the gumball pile two rows deep, dome steps 4 -> 2, jars 16 -> 12; three more gumballs Neon in place of the dropped row) so its knob still ends at band 117.3; the giant lolly's head top 44 -> 32 over the plateau (its stick 12 shorter, the head stays at band 94 to 118) |
| B04 Glow Circuit | street 4 -> 0, rooftops 52 -> 42.667, deck 100 -> 85.333 | backdrop sky1/sky2 4/4 -> 10.667/12 (the horizon band stays 12) |

B03 cake wall (after round 2; Max: "looks good but fix it up a bit"): nine of the eleven cake-wall layers sat 0 to 8
studs over the dirt at some stop, where their 2-stud body and 2.5-stud lip read as a shelf over the dirt: the five with
bottoms at +20 to +36 (Fountain 20, Court 20 and 36, Shop 24, Garden 28) at level III and in the fall, and the four at
+48 to +56 (Garden 48, Court 52, Fountain 56, Shop 56) at level II's deeper stops (+43.7 to about +62; seen at +58).
They are 0.6 deep now, lips flush, drips 0.6 deep. Their colours, heights, lips, under-strips and drips stay; nothing
moved. The two at +38 (Fountain) and +40 (Shop) stay 2 deep: level III's dirt stays 5.3 or more under them, and level
II's dirt meets them only on its last 0.3 studs (+43.7 to +44). How: a layer's optional 6th value in `ConfigB03` `wall.sectors[..].layers` is its own depth;
`Biome03.layerDepth` reads it (cake wall, drips, and the shelves that stand on a layer).

Files: `gen/ConfigB01.luau` to `gen/ConfigB04.luau`, `gen/Biome01.luau`, `gen/Biome03.luau` (the cake wall), and the
new scan `gen/FloorEdges.luau` (edit-time only; `Dev.actions.edges(index?, wide?)`; it reads `firstLevelStuds` and
`intoStuds` from `ReplicatedStorage.Game.GameConfig` when present, else 20 and 10). The old copies are in
`art/world/versions/*_pre_edges_2026-12-05.luau` (before round 1), `*_pre_edges2_2026-12-05.luau` (before round 2)
and `*_pre_cakeflat_2026-12-05.luau` (ConfigB03 and Biome03 before the cake wall).

## Steps (in the dev place, edit mode)

1. **Port 34997, not 34999 (2026-12-07):** another chat's file server (shovel set-up files) now holds 34999, so the
   world chat serves `art/world/gen` on `http://127.0.0.1:34997/` while it works. Check
   `http://127.0.0.1:34997/ConfigB01.luau` answers. If it does not, start it:
   `python -I -m http.server 34997 --bind 127.0.0.1 --directory "D:/roblox obs/dig-for-animals/art/world/gen"`.
2. Paste `art/world/gen/_load.luau` once (it and `Dev` now use 34997; a `Server` attribute on
   `ServerStorage.WorldGen` overrides the port). It replaces every `ServerStorage.WorldGen` module with the repo's copy
   (adds `FloorEdges`). If you edited `WorldGen.Dev` in the dev place, keep a copy first.
3. `local Dev = require(game.ServerStorage.WorldGen.Dev)`, then `Dev.run("biome", 1)` to `Dev.run("biome", 4)`:
   rebuilds `Biomes.B0N_*`, `_Markers.B0N_*` and `WorldKit.*` for each.
4. `Dev.run("checks", true)`: expect ALL CHECKS PASS and the self-test 8 of 8.
5. Optional: `Dev.actions.edges()` should print `L1 clear; L2 clear; L3 clear` for B01 to B05.
6. Compare signatures with the script below (the same `sig` as biome 5's hand-over). Then `HttpEnabled` off and save.

Expected signatures (world place, 2026-12-05, after round 2 and the cake wall; measured and saved):

```
Biomes.B01_BlossomValley 3348/59721.228
_Markers.B01_BlossomValley 28/2694.360
Biomes.B02_CrystalFalls 2810/3806.275
_Markers.B02_CrystalFalls 28/2221.543
Biomes.B03_WaferCliffs 2606/-25703.679
_Markers.B03_WaferCliffs 28/1977.531
Biomes.B04_GlowCircuit 3478/-107109.485
_Markers.B04_GlowCircuit 28/1531.369
WorldKit.BlossomValley 182/3294.907
WorldKit.CrystalFalls 100/1360.087
WorldKit.WaferCliffs 173/2432.844
WorldKit.GlowCircuit 177/2037.280
```

Unchanged (check only): `Biomes.B05_SudsySprings 2094/-36194.148`, `WorldKit.SudsySprings 29/542.767`,
`Shared 198/-7138.009`.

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
local out = {}
for _, n in { "B01_BlossomValley", "B02_CrystalFalls", "B03_WaferCliffs", "B04_GlowCircuit" } do
	table.insert(out, "Biomes." .. n .. " " .. sig(w.Biomes[n]))
	table.insert(out, "_Markers." .. n .. " " .. sig(w._Markers[n]))
end
for _, k in { "BlossomValley", "CrystalFalls", "WaferCliffs", "GlowCircuit" } do
	table.insert(out, "WorldKit." .. k .. " " .. sig(RS.WorldKit[k]))
end
return table.concat(out, "\n")
```

## Not changed

- `WorldAmbience.BiomeZones`, `WorldReveal.BiomeRevealData`, `World.Shared`, the Surface, biome 5.
- No game code. `GroundFill` finds the walls by raycast at run time, so it needs nothing.

## Caveats

- Every terrace in B01, B03 and B04 is now on a level line (0, 42.667, 85.333). B02's shelf is on 42.667; it could not
  go higher, as its tallest pieces would reach the ceiling (its underside is +120).
- The scan sees a step at the dirt, not a proud band on a wall: it looks down from above, and on B03 the icing band at
  the plateau's lip is the first thing it meets. The cake layers were checked by the band rule and by eye instead.
- B03's flat layers keep their colours, so where the dirt stops inside or just under one (for example the dark
  chocolate Fountain layer at a +58 stop) a painted stripe still runs along the dirt's edge. There is no step any more;
  whether the stripe itself reads as an edge is Max's call (the before and after shows it).
- Captures: `art/world/screens/edges_v003/` (B03 at every stop and the fall, after the cake wall) and
  `CAKE_B03_before_after_v001.jpg` there; the round-2 set for B01-B04 is `screens/edges_v002/`.
- AnimalSpot markers on moved terraces moved with them (same count, 28 markers per biome).
