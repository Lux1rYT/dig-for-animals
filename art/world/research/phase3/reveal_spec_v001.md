# Biome reveal: spec v001 (2026-12-02)

Max's decision on the CP3a report (2026-12-02): **"Reveal camera"**. The CP3a councils rate every biome strong from
the raised look on the bottom floor and weak from the top floor, where a player first sees it. This spec turns the
strong view into the first view.

## The shot

When a player's floor first enters a biome, a short camera move plays once and can be skipped:

| Phase | Time | What the camera does |
|---|---|---|
| Dive | 1.2 s, ease in-out | From the player's camera, down the pit's axis to the bottom floor's raised look toward the lead (south). It passes the player's own floor, which is hidden for this player only. |
| Hold | 1.8 s | A slow pan from 12 degrees east of south to 12 degrees west of it. The biome's name shows as a banner, fading in over 0.3 s. |
| Return | 0.9 s, ease in-out | Back to the player's camera; the player's floor shows again. |

- The total is 3.9 s.
- The hold pose is `Shots.pose("raised", index, "bottom", 180)`: the default player camera on the bottom floor, its look
  lifted about 35 degrees. That is the frame of `WCP3_bNN_bottom_raised_S`, which every CP3a seat rated strong.
- The dive passes the pit's axis, inside the dig cylinder (radius 64), which is empty, so nothing crosses the camera
  except the player's own floor.
- From the top floor the biome's lead is under the floor, so tilting the camera up is not enough. The camera has to go
  into the biome.

## Rules (vault: Cameras and Cutscenes; Motion Sensitivity and Camera Comfort; Input; Reward Moments)

- **Once per biome per player.**
  - The prototype keeps a session table.
  - The game keeps a profile flag (`BiomesSeen`), so it never replays.
- **Skippable** from 0.5 s on: tap the skip button, click, or press any key or button (one ContextActionService
  binding with a touch button). The first 0.5 s ignores input, so the held dig button doesn't skip it at once.
- **Reduced motion:** with `GuiService.ReducedMotionEnabled`, there is no move. The camera cuts to the hold pose, holds
  1.8 s with the banner, and cuts back.
- **Camera:**
  - `CameraType.Scriptable`, driven from `RunService:BindToRenderStep` at `RenderPriority.Camera + 1`.
  - Afterwards: unbind, then restore the field of view, `CameraType.Custom` and `CameraSubject`.
  - Restore at once on `Humanoid.Died` or `Player.CharacterRemoving`.
  - A watchdog restores the camera if the reveal runs 2 s past its length.
- **Controls:** off during the reveal, with the walk speed and jump saved and put back. The game port uses its lock
  state instead.
- **Own floor:** hidden with `LocalTransparencyModifier` (local only), and put back on every exit path.
- **Banner:** the biome's name in the plates' font (GothamBlack) in the plate colours, kept inside the centre 60% of
  the width for phones. The GUI session can restyle it.
- **Streaming:**
  - The hold pose is at most about 200 studs from the character: the band is 128 tall and the rings reach 160 out.
    The world streams 320 studs at the least, so the biome is in when the reveal starts.
  - The game port can add a server `RequestStreamAroundAsync` before the trigger.

## The prototype in the world place

- `gen/BiomeReveal.luau`: the shot's poses from `WorldConfig` (edit time, for captures) and the runtime player of the
  shot. Installed into `ReplicatedStorage.WorldReveal` with a data module of the bands generated from `WorldConfig`, as
  `AmbienceTools.install` does for the ambience.
- `gen/BiomeRevealPreview.client.luau`: the LocalScript (StarterPlayerScripts).
  - It watches the character's height and plays the reveal the first time the character is below a biome's ceiling.
  - Its own floor is the test floor (`World._Test.TestFloor`) in the prototype, and the player's dig layer in the
    game.
- `Dev.run("revealInstall")` installs both. In a play test, `Dev.run("revealTest", i)` (server) moves the test floor
  to biome i's top floor and drops the character on it. `Dev.run("revealShot", i, phase)` parks the edit camera on a
  frame of the shot, for captures.

## What it does not change

The biomes' art. The councils' weak first view is the reason for this, and the re-score judges the first view as the
reveal plus the top-floor views after it.

## v2 after the static review, and the play tests (2026-12-02)

An adversarial static review found no blockers and seven majors. All are fixed in the code:
1. **The floor's texture.** A part's transparency does not hide its Texture. The floor, its decals and textures now
   hide only while the camera is under the floor's top, so the floor does not vanish at the start.
2. **Roll and whip pans.** Turning from a camera that faced away from the lead rolled up to 18 degrees and panned at up
   to about 200 degrees a second. Now yaw and pitch are eased separately into a level frame (no roll), and a turn over
   90 degrees is a cut at the start and back at the end (vault: cuts over whip pans).
3. **Reduced motion.** It is now one cut to the hold pose for 1.8 s with the banner, then a cut back.
4. **A mid-air trigger.** The trigger now needs the character on ground (FloorMaterial) for two checks in a row, not
   after a jump of over 20 studs (a teleport or a fall), and with the player's camera within 40 studs of the character.
   The first play test showed why: a reveal started from the hub's camera right after a teleport.
5. **A throw during set-up.** Set-up runs under pcall; finish() clears the busy flag and unbinds first, then restores
   each piece under pcall. The trigger calls play() under pcall and marks a biome seen only when its reveal started.
6. **The watchdog.** It is now an independent `task.delay`, which works even if frames stop.
7. **The skip.** One ContextActionService binding (Space, Return, E, the gamepad face buttons, click, tap), sunk, so a
   skip does not also jump, and typing in chat never skips. The Skip button sits in its own ScreenGui inside the
   device's safe area and shows once a skip works.

Minors fixed:
- the own avatar hides under the floor and near the head;
- the field of view blends;
- the dive is a cubic path down the axis (an even drop);
- the hold faces each biome's own lead (`lead.angle`: Blossom Valley's tree is at 190);
- revealShot needs `t`;
- revealDone also puts the editor back as cp2done does;
- revealTest stands the character on the floor, streams the spot in first, and resets the seen biomes.

**Corrections to this spec:**
- The hold frame is not exactly the rated `WCP3_bNN_bottom_raised_S`. There the dig floor was at the bottom; in the
  reveal the player's own floor is above, hidden, so the bottom of the frame shows the cliffs' base.
- `Dev.run("revealShot", i, phase, t, banner)` takes `t`, and revealTest is called without Dev.run (see `Dev.luau`).
- The world brief allows one runtime script (the ambience preview). This preview is a second one, by Max's decision
  for the reveal; the game's port replaces both.

**Play tests in the world place (2026-12-02, desktop, Studio play solo):**

| Test | Result |
|---|---|
| Full reveal, Wafer Cliffs | Starts 0.48 s after the drop, from the player's camera (12.9 studs from the root). Dives 99.6 studs to the hold. Ends after 3.97 s at the same camera, which is back to Custom. Walking and the floor are restored. |
| Facing north (the cut path) | Cuts to the lead's yaw at the start; roll 0.000 in every sample; the pan runs from look x 0.19 to -0.19. |
| Skip with Space at about 1 s (the MCP keyboard) | Ends at 0.97 s. The press is sunk: no jump, the state stays Running. |
| Death 1.27 s in | The camera is Custom at once. After the respawn the subject is the new humanoid, walking is 16, there is no banner, and the floor is visible. |
| First version, before the trigger fix | A reveal started from the hub's camera after a teleport. Fixed by the camera-near and teleport rules. |

**Not tested:** reduced motion (a user setting that scripts cannot set), the touch Skip button, gamepads, chat typing,
real phones, and streaming after a deep teleport on a real device.

## Contract with the game-scripting session (2026-12-02)

The scripting session (S1) copied the world place to `build/DigForAnimalsDev-World.rbxl`, with its checksum equal to
the 10:24 save. It calls `ReplicatedStorage.WorldReveal.BiomeRevealPlayer` directly, with a server-confirmed trigger,
and reads `ReplicatedStorage.WorldAmbience` through its own controller. Both preview LocalScripts are disabled in its
copy. Kept stable from here, or announced to that session before a change:
- `BiomeRevealPlayer.play(entry, params, ownFloor) -> boolean` and `BiomeRevealPlayer.busy() -> boolean`;
- the `Entry` and `Params` fields (the module's exported types);
- the data module `BiomeRevealData` (`{ params, biomes }`) as `BiomeReveal.install` writes it.

The world's export into another place at S5 must carry both folders, `WorldReveal` and `WorldAmbience`.

## For the game (scripting handoff)

- The dig controller triggers the reveal when the player's dig depth first crosses a biome's ceiling, with a
  server-confirmed profile flag.
- Controls go through the game's lock state.
- The HUD hides during the reveal.
- The banner moves into the GUI session's theme.
