# The snowy hub: hand-over to game code (world chat, 2026-12-17)

Max picked the snowy hub for Dec 24 on 2026-12-09. The real Christmas kit is now on hub v2 in the world place, checked
and saved there with the switch off. Nothing is in the dev place yet, and nothing is committed. It stays off the
Dec 20 launch build.

Frames: `screens/xmas_hub_v002/` (thumbnail, tree, gate, plot, inside a plot, overview; desktop, 2026-12-17).

## Who does what

| # | Step | Who | When |
|---|---|---|---|
| 1 | Put the two world pieces below in the dev place, run the checks, save, say "done" | World chat, on game code's go through the master | Dec 21, after the launch build is out |
| 2 | Patch `AmbienceController` (text below) | Game code (its file) | Dec 21-23 |
| 3 | Call the switch when the Christmas window opens and closes | Game code | Dec 21-23 |
| 4 | Look at it on a phone | Max, with the staging file | before Dec 24 |

## What goes into the dev place (step 1)

1. `ReplicatedStorage.WorldAmbience.BiomeAmbience`, replaced by `gen/BiomeAmbience.luau` (20,108 characters, checksum
   1664663493). It is the copy the dev place has now (18,580) plus one block, `Ambience.seasons.Winter`. Every preset is
   unchanged.
2. `ServerStorage.WorldXmas`:
   - `XmasHub`, the switch (10,296 characters, checksum 1046356931);
   - `_Christmas`, the baked set, parked there while off: 2,173 instances, signature `2173/20375.746`.

The checksum is `k = (k * 31 + byte) % 2147483647` over the source with LF line ends.

The set is baked in the dev place from the SlopLab asset ids, as the hub kit was. That needs `PropKitData_Xmas` in
`PropKitCode`, `XmasHub` and `XmasDressing` in `WorldGen`, `PropKitSetup.fromAssets`, then `XmasHub.bake` and
`XmasHub.install`. The dev place's hub has the same signature as the world place's (`5379/83377.355`, read 2026-12-17),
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
- moves `_Christmas` into `Workspace.World`;
- sets the attribute `Season = "Winter"` on `ReplicatedStorage.WorldAmbience`.

Expected report: `christmas on: 262 ground parts, 72 bunting parts, dressing in (449 caps, 156 lights, 4 placed), season
Winter`.

Two things to know:
- Nothing in `_Christmas` collides, touches or answers raycasts. Players can walk through the tree.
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

The stalls, the leaderboard and the Dig Tower have no snow on their roofs: the kit has caps for the hub's props only.
