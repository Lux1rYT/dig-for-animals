# The snowy hub: hand-over to game code (world chat, 2026-12-17; roof snow added 2026-12-18)

Max picked the snowy hub for Dec 24 on 2026-12-09. The real Christmas kit is now on hub v2 in the world place, checked
and saved there with the switch off. Nothing is in the dev place yet.

**Changed again 2026-12-18 (later), plan from Max through the master chat:** Christmas is no longer in the Dec 20
launch build. It goes into a separate publish on Dec 21-22, after the switch to the new place, and the dev-place write
happens then, on game code's go. The fence levels go into the dev place first (Sat Dec 19, `../fences/`). That changes
what the Christmas chunks expect, so before the Christmas write the chunks must be made again and rehearsed on a copy of
the dev place as it stands then:
- the plots lose Expansion2 (Surface 5379 instances becomes 5325, World parts 23784 become 23730), so chunk 10's exact
  off-restore values and chunk 08's contract baseline (PlotExpansion 12, ropes 8, stakes 8) change: the contract
  baseline is now PlotExpansion 6, ropes 4, stakes 4 (`handover/launch/hub_contract_check.luau`);
- today's fence and its bunting carry the tag PlotFence, and game code hides them on fence levels 2 to 6. The
  Christmas snow caps on the fence (`SnowCap_FencePost`, `SnowCap_FenceRails`) and the fence lights hang on that
  template fence, so on a plot at level 2 or more they would float where the hidden fence was. `XmasHub` also hides
  and shows the bunting, which game code now hides too. Both need a decision before Dec 21: caps and lights per fence
  level, or none on the plot fences.

**Changed 2026-12-18:** Christmas goes into the Dec 20 launch build (Max, through the master chat: "lets try to
publish it earlier than 23 december"). The game's clock keeps it shut until Dec 24 00:00 Swedish time. The dev-place
write is due Sat Dec 19, 10:00, when game code hands the place over. The run order and the paste-ready chunks are in
`dev_install/` (`DEV_INSTALL.md`). Blossom Valley v2 stays out of this build. Rehearsed in full on 2026-12-18 on a
copy of the dev place file (2026-12-17 15:31): every step gave the expected values (bake `2432/25110.698`, both
BiomeAmbience copies changed only by the `seasons` block with every other value compared, HUB CONTRACT OK, 49 PASS and
8 FOUND, 18 of 18 walks with the switch on, off-restore exact), and the copy saved and read back.

On 2026-12-18 Max answered "Yes, add snow" (through the master chat): the six stalls, the four modelled stands
(three Sell, one Upgrade), the leaderboard and the Dig Tower now have snow on their roofs. It is part of the baked
`_Christmas` set, so the same switch puts it in and takes it out. It is built from plain parts with the kit's stud
overlay image, which is already in the place: **nothing new to import**.

Frames: `screens/xmas_hub_v002/` (thumbnail, tree, gate, plot, inside a plot, overview; desktop, 2026-12-17) and
`screens/xmas_hub_v003/` (the roofs: stalls on and off, a Sell stand, the leaderboard, the Dig Tower; 2026-12-18).

## Who does what

| # | Step | Who | When |
|---|---|---|---|
| 1 | Put the pieces below in the dev place (`dev_install/DEV_INSTALL.md`), run the checks, save, say "done" | World chat, when game code hands the place over | Sat Dec 19, 10:00 |
| 2 | Patch `AmbienceController` (text below) | Game code (its file) | before the Dec 20 build |
| 3 | Call the switch when the Christmas window opens (Dec 24 00:00 Swedish time) and closes | Game code | before the Dec 20 build |
| 4 | Look at it on a phone | Max, with the staging file | before Dec 24 |

## What goes into the dev place (step 1)

1. `ReplicatedStorage.WorldAmbience.BiomeAmbience`, replaced by `gen/BiomeAmbience.luau` (20,108 characters, checksum
   1664663493). It is the copy the dev place has now (18,580) plus one block, `Ambience.seasons.Winter`. Every preset is
   unchanged.
2. `ServerStorage.WorldXmas`:
   - `XmasHub`, the switch (10,688 characters, checksum 469182456);
   - `_Christmas`, the baked set, parked there while off: 2,432 instances, signature `2432/25110.698`. Without its
     `Roofs` folder it is the set of 2026-12-17 (`2173/20375.746`); `Roofs` holds 189 parts and 57 stud textures (259
     instances with the folder).

The checksum is `k = (k * 31 + byte) % 2147483647` over the source with LF line ends.

The set is baked in the dev place from the SlopLab asset ids, as the hub kit was. That needs `PropKitData_Xmas` in
`PropKitCode`, `XmasHub`, `XmasDressing` and `XmasRoofs` (17,087 characters, checksum 22277851; edit time only, the
game never requires it) in `WorldGen`, `PropKitSetup.fromAssets`, then `XmasHub.bake` and `XmasHub.install`. The bake
report ends with `roof snow: 12 roofs, 57 faces, 189 parts, 259 instances` and no `FAULTS`; `XmasRoofs.check` must
say `ROOF SNOW OK: 11 stations and the tower, 189 parts, 57 stud textures`. The dev place's hub has the same signature as the world place's (`5379/83377.355`, read 2026-12-17),
so the result must match the numbers here. If the hub changes before then, the caps must be baked again, which is the
same step.

## The switch (step 3, server only)

```lua
local xmas = game:GetService("ServerStorage"):FindFirstChild("WorldXmas")
local hub = xmas and xmas:FindFirstChild("XmasHub")
if hub then
	require(hub).set(true) -- false when the window closes; returns a one-line report; calling it twice changes nothing
end
```

`set(true)` does four things, and `set(false)` undoes them all:
- colours 262 ground parts white (by name; each part keeps its own colour in an attribute while the snow is on);
- hides the 72 bunting parts on the plots' front fences, because the fence lights lie in the same place;
- moves `_Christmas` (the caps, the lights, the tree, the gifts and the roof snow) into `Workspace.World`;
- sets the attribute `Season = "Winter"` on `ReplicatedStorage.WorldAmbience`.

Expected report: `christmas on: 262 ground parts, 72 bunting parts, dressing in (449 caps, 156 lights, 4 placed, 189 roof
parts), season Winter`.

Two things to know:
- Nothing in `_Christmas` collides, touches or answers raycasts. Players can walk through the tree. The roof snow
  casts no shadow either.
- If game code recolours a plot's `Grass` at run time, do it before `set(true)` or not at all while it is on:
  `set(false)` puts back the colour the part had when the snow came on.

## AmbienceController (step 2)

Status: run 2026-12-17 in the world place, in Play. The repo's controller of that day plus these two blocks (comments
stripped, with stand-ins for `GameConfig`, `Sky` and `SkyLight`) ran on the client while the real switch was called on
the server. Not run in the game itself.

| Moment | ClockTime | Brightness | Exposure | Haze |
|---|---|---|---|---|
| before | 13.5 | 3.0 | 0 | 0 |
| `set(true)` | 14.6 | 2.4 | -0.2 | 0.6 |
| a Snowfall event on top (test look: Brightness 1.5) | 14.6 | 1.5 | -0.2 | 0.6 |
| event over, `set(false)` | 13.5 | 3.0 | 0 | 0 |

After the loop that fills `base` from the event looks, and before `surfaceLook`:

```lua
	-- Seasons (BiomeAmbience.seasons, the Christmas update): a look laid over the Surface preset while the world's
	-- Season attribute names it. A running sky event's look mixes over it, as it does over the plain preset.
	local seasonFolder = folder :: Instance
	local plainBase: Preset = base
	local function seasonBase(): Preset
		local name = seasonFolder:GetAttribute("Season")
		local look = type(name) == "string" and Ambience.seasons and Ambience.seasons[name]
		if not (plainBase and look) then
			return plainBase
		end
		local out: Preset = {}
		for _, group in GROUPS do
			out[group] = table.clone(plainBase[group])
			for key, value in look[group] or {} do
				out[group][key] = value
			end
		end
		return out
	end
	base = seasonBase()
```

After `local lastIndex, lastT, lastLook = 0, -1, ""`:

```lua
	seasonFolder:GetAttributeChangedSignal("Season"):Connect(function()
		base = seasonBase()
		lastT = -1 -- written again at the next read
	end)
```

Without step 2 the snow still works, but it looks blown out under the normal Surface light. The light changes at once
when the switch is called, with no fade. The biomes keep their own light.

## Checks run in the world place (2026-12-17, the snow on)

| Check | Result |
|---|---|
| Kit from the SlopLab ids (19 props, 34 meshes) | clean: sizes match, nothing collides |
| Hub contract | HUB CONTRACT OK |
| WorldChecks | ALL CHECKS PASS, 49 lines, self-test 8 of 8 (again after the bunting change) |
| Walks | 18 of 18 PASS (before the bunting change, which only hides parts that never collided) |
| Caps on their props | 449 of 449, widest overhang 0.43 studs |
| Tree and gifts | clear of every hub prop; the tree and one gift pile stand 0.2 studs into the ring path |
| On, then off | hub signature the same as before, transparency, shadows and attributes included; nothing left behind |
| The switch in Play | `set(true)` took 15 ms on the server; the client got all 2,173 instances, 262 snowed parts and no visible bunting |
| Cost while on | +1,095 parts (3,505 to 4,600), +2,173 instances, 34 meshes, 18 shadow casters, no lights |

Not checked: a phone, graphics quality 1, and a server with players in it.

## The roof snow (2026-12-18)

`gen/XmasRoofs.luau`, called by `XmasHub.bake`. Plain parts, colour `cloud` (250, 252, 255) like the caps,
SmoothPlastic, the kit's stud overlay (`rbxassetid://94357049351382`, one tile per stud) on the tops, no shadows, and
nothing collides, touches or answers raycasts. The lumps are seeded by the station's name, so a rebuild gives the same
parts.

| Roof | Snow |
|---|---|
| The six generated stalls | one slab over the striped awning, lumps on its low edge, a strip on the sign board |
| Sell (3) and Upgrade | the three roof tiers (lumps on the eave), the two back post caps, the small awning over the pit window, the sign board's top, the emblem's plinth |
| The leaderboard | the two header rows on each of the three boards, lumps on the front rows |
| The Dig Tower | a slab on the head, lumps on all four edges, two low drifts |
| The Rebirth ring | none (no roof) |

The stalls' striped awnings are covered completely; only the coloured valance shows. Max chose that on 2026-12-18
(through the master chat: "Keep full snow"), so the roof snow is final as built, frames `screens/xmas_hub_v003/`.

The stand faces were measured from the stands' GLBs (`art/world/kit/out/game`), in each MeshPart's own axes. If a stand
is re-imported with another size, the bake leaves that face bare and lists it under `FAULTS`; it must then be measured
again.

## Checks run in the world place (2026-12-18, the snow on, roof snow included)

| Check | Result |
|---|---|
| Roof snow | `ROOF SNOW OK: 11 stations and the tower, 189 parts, 57 stud textures`; no faults; the rest of the set unchanged (`2173/20375.746` without `Roofs`) |
| Hub contract | HUB CONTRACT OK (no tags in `_Christmas`) |
| WorldChecks | ALL CHECKS PASS, 49 lines, self-test 8 of 8 |
| Walks (Play) | 18 of 18 PASS; the client got all 189 roof parts |
| On, then off | hub signature `5379/83377.355` with transparency, shadows, collisions and attributes the same as before; `Workspace.World` back to 23,890 parts; nothing left behind |
| Twice on, twice off | the second call changes nothing (0 ground parts, 0 bunting parts) |
| Cost while on | +1,284 parts (3,505 to 4,789: 1,095 from the kit set, 189 roof snow), +2,432 instances, 34 meshes, 18 shadow casters, no lights, 57 textures of one image |
