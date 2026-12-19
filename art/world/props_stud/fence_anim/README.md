# Fence build animation (fence levels 2-6)

Max, 2026-12-18: "Create an animation like these when the fences get upgraded" (video 1 of
`Research/TikTok study 2026-12-17`). This folder is a drop-in for game code. It was written by the props chat's side
session. Nothing here touches `src/`, the dev place or the published place.

**Status: reviewed, run in a test copy only (2026-12-18).** It ran in a scratch copy of
`build/vfx-ref/VFX_RefTest.rbxl` on Part stand-ins of fence levels 1 and 2 (built from `fences.py`). It has not run
in the game, with the real fence meshes, or on a phone.

## Files

| File | What it is |
|---|---|
| `FenceBuild.luau` | The animation (client ModuleScript), `play(plotModel, fence, gate)` or `play(opts)`. Install beside `FxKit` in `StarterPlayerScripts/Client/Controllers/`. |
| `FenceBuildConfig.luau` | Every number it uses. Fold it into `GameConfig.Plot.fences.build`, or install it as `ReplicatedStorage/Game/FenceBuildConfig`. |
| `export_preview.py` | Turns `fences.py`'s pieces into boxes, written to `FencePreviewData.luau` (test bench only). |
| `preview.luau` | The test bench: it builds level 1 -> 2 stand-ins in a copy of the VFX test place, plays the animation, and freezes it for stills. Never ship it. |

The stills and the motion sheet are in `art/world/props_stud/out/fence_anim/`: `fence_build_stills.jpg` (six beats), `motion_sheet.jpg` (42 frames, 0.03-4.30 s), `still_level5_colours_T+0.25.jpg` (level 5 cyan with its dark ring edge).

## What it does (one effect clock, 4.4 s)

| Time (s) | Beat |
|---|---|
| 0.00-0.45 | Anticipation. Dust runs round the plot, the old fence sinks (only if the client still sees it), and the gate shivers. |
| 0.45-2.67 | Build. Every piece rises out of the ground in turn: from the gate round both sides to the back middle, mirrored, with an overshoot. Each piece gets a puff of dust at its foot and 4 sparkles at its top. |
| 2.55-2.92 | The plot's gate hops up 1.4 studs and slams down. If the fence has its own piece named `*Gate*`, that piece drops from 8 studs above instead. |
| 2.92 (T) | The hit. A white flash on fence and gate, a pool of light over the paddock, a light column at the gate, a ring of light born at the fence line that runs out over the grass, sparkles rising along all four sides, and dust thrown out of the gate. |
| to 4.40 | Settle. All the effects are then destroyed, and every piece stands exactly where the server put it (checked: 0.0000 studs off, none hidden). |

- **Level-agnostic.** It reads the pieces of whatever fence it gets: the direct children (Models or BaseParts). Folders are opened. Parts at Transparency 1 (collision boxes) are left alone. Meshes whose centres lie within 2.5 studs rise as one piece: a post's or a corner landmark's colour meshes. Bays stand 4 studs from posts, so they rise on their own. So the props chat can change the looks without touching this file. It was tested on round-1 stand-ins. The round-2 kit (21 posts, 4 corner landmarks, A/B bays) has not run through it yet.
- **Colours per level** are in the config: 2 yellow, 3 orange, 4 pink, 5 cyan with a dark ring edge, 6 gold.
- **Peak particle count** is about 90-100, counted from the code. The build makes 6 particles per piece, about 80 alive at once. The hit adds about 70.
- **Textures** come only from `VfxTextures`: `star4`, `puff`, `glow`, `ringShock`, `ringGlow`. The last two are our own ring drawings, already uploaded under SlopLab. No new uploads.
- **No timers.** It uses `FxKit.animate` only (no `task.delay` or `Debris`), so `FxKit.setTimeScale(0)` freezes it.

## How FenceController calls it

**Short form** (game code's proposed entry point): `FenceBuild.play(plotModel, fence, gate)`.

- The frame comes from `fence:GetPivot()`. PlotService pivots `Level<n>` to the plot frame, and the round-2 kit (`fences_v2/KIT.md`) builds it so.
- The level comes from `plotModel:GetAttribute("FenceLevel")`.
- FxKit and the config are found beside the module.
- `gate` may be the gate model, which hops and slams, or a `Vector3` (only where it stands).

The bench ran this derived path: the frame from the pivot and the level from the attribute.

**Long form**, with the sound and the clean-up hooks. Replace `FenceController.play`'s body (uncommitted, "reviewed, not run") from `playing[fence] = true` down to the end of its final `task.delay(...)` with:

```lua
playing[fence] = true
local arch = model:FindFirstChild("GateArch", true)
local gate = model:FindFirstChild("FenceGate") or (arch and arch.Parent ~= model and arch.Parent) or arch
handles[fence] = FenceBuild.play({
	fence = fence,
	frame = frame, -- World.plotFrame(index): paddock middle on the ground, -Z toward the gate
	gate = gate, -- the template's gate (PropSwap's Hub.props.fence.gateModel "FenceGate")
	level = model:GetAttribute("FenceLevel") or 2,
	fx = FxKit,
	config = GameConfig.Plot.fences.build,
	onHit = function()
		Sfx.play("HomeThump", if World.owner(index) == Players.LocalPlayer then 1 else 0.5)
	end,
	onDone = function()
		playing[fence] = nil
		handles[fence] = nil
	end,
})
```

Also add these:

- `local FenceBuild = require(script.Parent:WaitForChild("FenceBuild"))`
- `local FxKit = require(script.Parent:WaitForChild("FxKit"))`
- `local handles = {}`
- Before a new `play` on the same plot: `if handles[old] then handles[old].stop() end`. `stop()` snaps every piece home and visible, puts the gate back, and removes every effect at once.

`play()` hides the pieces on its first line. Call it in the same frame the new fence is seen, as `watch` already does.

## Options for game code

- **The old fence sinking.** `PlotService.showFence` destroys the old fence and clones the new one in the same step, so the client never sees the old one sink. For the sink beat, the server would keep the old fence about 0.4 s longer, for example by parenting it to the plot under another name and destroying it after 0.4 s. FenceController would then pass it as `old = ...`. The animation never destroys it: it sinks it, leaves it hidden, and puts it back in place. Without `old`, beat 1 is the dust and the gate shiver alone. That reads fine.
- **Sounds.** `onHit` is the thump. `onPop(index, position)` fires for every piece, about 50 in 2 s. If a pop sound is wanted, play every third pop, or one sound per mirrored pair.
- **The "BUILDING..." lock** on the upgrade button for 4.4 s (the clip does this) is a GUI and game-code decision. The animation exposes `handle.done()`.

## Re-run the test bench

1. Run `py -B export_preview.py` (after `fences.py` changes).
2. Run `python -I "C:\Users\Bruh\.claude\skills\oneshot-vfx\scripts\pack_sources.py" <this folder> fence_anim`.
3. Copy `build/vfx-ref/VFX_RefTest.rbxl` to a scratch folder and open the copy with `RobloxStudioBeta.exe -task EditFile -localPlaceFile <copy>`.
4. In `execute_luau` (Edit), set the workspace attribute `FxStills` (or `FxSlow`), then run `loadstring(game:GetObjects("rbxasset://oneshot_vfx/fence_anim.rbxmx")[1]:FindFirstChild("preview.luau").Source)()`.

The test place's FxKit is older than the game's (it has no `hasTexture`) and its VfxTextures has no ring drawings, so the bench passes the ring ids raw.

## Coverage: every element, and the still that shows it

| Element (from the TikTok study) | When | Seen in |
|---|---|---|
| Old fence goes away first | 0-0.35 s | `still_0` (0.27 s, sinking), motion sheet cells 0.03-0.27 |
| A short empty pause with dust round the plot | 0.27-0.5 s | motion sheet cells 0.39-0.50 |
| Pieces rise mirrored from the gate, overshoot | 0.45-2.67 s | `still_1` (1.44 s), motion sheet rows 2-4 |
| A sparkle burst on each piece as it lands | with each piece | `still_1`, `still_2` |
| Dust at each piece's foot | with each piece | motion sheet (small white puffs). It reads weakly on grass. |
| The gate hops up, then slams (the clip's arch drop) | 2.55-2.92 s | `still_2` (2.74 s: gap under the gate's legs) |
| White flash on the new fence and the gate | T | `still_3` (T+0.06) |
| Light over the whole paddock | T to T+0.35 | `still_3` |
| Beam up at the gate | T to T+0.55 | `still_3`, `still_4` |
| Ground ring tinted to the level, born at the fence | T to T+0.7 | `still_3` to `still_5`, `still_level5_colours_T+0.25` |
| Sparkles rising along all four sides | T to T+1.3 | `still_4`, `still_5` |
| Dust thrown out of the gate | T to T+0.9 | `still_4`, `still_5` |
| Settled, clean, fence exactly home | T+1.0 onward | `still_6`. Checked in code: 0.0000 studs off, 0 parts hidden, effects folder gone. |

**Fix round (one, done).** These were the 3 biggest gaps against the clip's hit frame:

1. The sparkles were specks. Their sizes were about doubled.
2. The clip's whole-plot white flash was missing. Added the light pool.
3. The ring started at the plot's middle, and the column was a hairline. The ring now starts at the fence line (r 22 -> 62), and the glow is wider.

**Still open:**

- The gate dust reads a little grey-green on grass.
- The clip's "BUILDING..." button lock is GUI work.
- Not run on a phone, and not run with the real meshes.
