# The reference world in Blender

`DigForAnimals_World.blend` is the world built in Studio for CP2 (`art/world/studio/DigForAnimals_World.rbxl`,
everything under `Workspace.World` as saved 2026-11-30 15:31) rebuilt in Blender part for part, with the brick
kit's modelled stands (`art/world/kit/out/game/`) standing in their five slots. Made 2026-12-01 at Max's request.

It is a copy for looking, rendering and art work. The game world stays generated in Studio from `art/world/gen/`
(the source of truth); nothing done in this file flows back to Roblox by itself. One big Blender world would not
go into Roblox as meshes anyway (20,000 triangles per mesh, collision, streaming and the checker tile that runs
across parts).

## What is in it

- **Every part of the built world: 8,059** (Surface 3,614; Blossom Valley and Crystal Falls 4,330; Shared 58;
  `_Markers` 57), in its exact place, size, colour and material: 7,492 blocks, 564 wedges, 3 cylinders. The parts
  of one Roblox Model are one Blender object with its origin at the model's pivot (nested models are parented);
  loose parts are one object per folder; folders are collections (`World` > `Surface`, `Biomes`, `Shared` ...).
  Each object keeps its Roblox path (`rbx_path`) and the model's attributes and tags as custom properties.
- **The checker tile:** the four tile images (`art/world/textures/`) on the same 668 faces, with the same
  `StudsPerTile` and offsets as in Studio, so the checker runs across parts as it does in the game.
- **Colour** per face from the part's colour (the face-corner attribute `Col`, linear RGBA with A = 1 - Transparency);
  `SmoothPlastic` is a matte principled material with no specular (Roblox's presets have `EnvironmentSpecularScale`
  0; a sheen greyed the dark Crystal Falls floors), `Neon` an emission (1.5 times brighter than its colour, as Roblox
  draws it). On a tiled face the tile is mixed over the raw sRGB colour (`ColRaw`) and the result decoded to linear,
  as Roblox draws a Texture; a transparent part shows one layer.
- **Shadows as in Studio:** parts with `CastShadow` off (clouds, hills, cliffs, fences, ropes, the ground, most of the
  rim, every biome part) are built into separate objects named `... (no shadow)` with Blender's shadow visibility off;
  texts, icons, sign backings and the stands' outline and glow meshes cast none. The sun is 0.1 degree wide, so a
  shadow stays crisp 300 studs down, as Studio's do (the rim masts' streaks on the first floor, the fence posts on the
  second).
- **Texts:** the 88 SurfaceGui labels (stall signs, nameplates, depth plates, the biome map) as text objects on
  their faces, sized to fill their box like `TextScaled` and broken into lines as Roblox wraps (`roblox_wrap`: at the
  biggest size that fits, each word on the current line if it fits; Gotham is narrower than Arial Black, setting
  `gotham_width` 0.82, which gives all eleven line breaks seen in the Studio captures, such as "Coming Soon / Here"
  and "Pet Shop Here" on one line).
- **Icons:** the 12 stall icons (BillboardGuis) as pill cards with a white rim that turn to the active camera
  (a Copy Rotation constraint on `ShotCamera`), 25.5 studs above the grass. In the file they always show;
  `render_views.py` hides the ones Studio would not draw from the shot's camera and keeps their rim 3 pixels wide.
  Studio hides an icon when the part it hangs on (`rbx_adornee`) lies deeper than `MaxDistance` (110) along the
  camera's view direction: that fits every icon in the captures where the candidate rules differ, while the straight
  distance from the camera, the icon's own depth and a point 40 studs ahead each fail some.
- **Lights:** the 10 PointLights of the landmarks and landings, the sun from Studio's Surface preset, and the sky.
- **The stands:** `UpgradeHubStand` in the Upgrade slot (Station5), `SellHubStand` in Sell1, Sell2 and Sell3
  (Station2, Station6, Station10) and `RebirthLandmark` (the Go-Again Ring) in the Rebirth slot (Station12), each a
  collection instance of the GLB imported once (`Hidden` > `Stand kit`). Each stands on the ground at the slot's
  `spot.cframe` (read from the stall's Platform) with the kit's lift, its counter towards the ring path (checked with
  the GLB's `MarkO`/`MarkF`), with the station's short word ("SELL", "UPGRADE": the word of the stall's icon, as the
  kit's boards carry it, `kit/IMPORT.md` "Signs") on both faces of its board (sockets `SignFace`, `SignBack`) and on
  the word plate of the back panel's pit face (`PanelWord`), sized as Roblox's `TextScaled` sizes one line, and its
  lanterns, forge and brazier lit (sockets `Light_*`, values from `kit_config.STUDIO`). The GLBs are read when
  the file is built: after the kit changes them, build again (4 seconds). The
  generated parts of those five stalls are in `Hidden` > `Replaced by stands`; their prompt pads, attendant marker,
  foot props and icon stay, as `kit/IMPORT.md` says.
- **Hidden** (excluded from the view layer, switch them on in the outliner): invisible parts (markers, colliders),
  the replaced stall parts, empties where the 35 particle emitters are, and the stand kit sources.

Axes as in the kit's `build_hub_scene.py`: Roblox (X, Y, Z) becomes Blender (X, -Z, Y), so x is east, y north,
z up; 1 unit = 1 stud. The camera `ShotCamera` stands at the first CP2 shot (plot 4's gate).

## Not carried over

Particle emitters (empties mark them), anything moving, the ambience script's light per depth (the scene has the
Surface preset; `render_views.py` sets each biome's preset per shot), Atmosphere fog, bloom and colour grading,
UIStroke outlines on text, Studio's skybox, Gotham (texts use Windows' Arial Black, linked, not packed; on a machine
without it Blender falls back to its own font), sound, and `World._Test` (CP1's test scenes, the test floor, the
dummy).

## How it was made, and how to make it again

1. `export_world.luau`, run with `execute_luau` (Edit) on a **copy** of the world place (it switches
   `HttpEnabled` on and off and applies the ambience presets in turn), posts JSON to `receive_export.py` on
   `127.0.0.1:35111`: `export/parts_01.json` to `parts_12.json`, `export/models.json`, `export/world.json`.
   `export/floors.json` is the test dig floor as `Shots.floor` builds it, for the comparison renders only.
2. Build (about 4 seconds):

   ```
   blender -b --factory-startup --python build_world_blend.py -- <export_dir> <out.blend> --stands <kit/out/game>
   ```

3. Comparison renders from the CP2 shots, and the stands from the ring path:

   ```
   blender -b DigForAnimals_World.blend --factory-startup --python render_views.py -- <out_dir> WCP2_hub_gate_v001 ...
   blender -b DigForAnimals_World.blend --factory-startup --python render_views.py -- <out_dir> --extra
   ```

   `renders/` holds them (`BL_<shot>.png` beside Studio's `screens/cp2/<shot>.jpg`); `renders/v006` is the latest.

## Checked

Two blind review rounds (2026-12-01; picture comparers, a stands reviewer and a code reviewer, each finding tried
by an adversarial verifier) compared the renders with the Studio captures. Projected into the shot cameras, the
export matches the captures to the pixel. Fixed after the first round: icons drawn beyond Studio's draw distance,
`CastShadow` ignored, texts and icons casting shadows, wedge faces wound inside out, the tile mixed in linear instead
of sRGB. Fixed after the second: the icon rule above (six icons in three views had been wrong), the sun's width
(thin far shadows had vanished), the plastic's sheen, the stands' words (the long label hid behind the roof from the
pit side; the kit uses the short word), the glow meshes' shadows, the line breaks, and speckled soft shadows (128
samples, 3 shadow rays). Measured on `renders/v006` against the captures (mean difference over the frame, 0-255):
the six biome views improved (Crystal Falls 33.0 to 17.2, 26.8 to 18.8, 27.6 to 19.5; Blossom Valley 27.2 to 21.5,
25.9 to 22.7, 22.7 to 19.7); seven hub views stayed within 0.7 either way; the plan and the two rim-down views moved
1.7 to 2.7 further away (to 29.6, 25.1, 25.1): there the shadows are now crisp like Studio's, a sharp edge counts more
for a small misalignment, and the sheen had brightened them towards Studio's brighter tone. Left as differences of the two renderers: Studio's tone curve and grading (brighter
sunlit colours, near-black Crystal Falls floors), its sky, fog and bloom, Gotham, and its shadow maps' softer edges
close to the camera.

If these meshes are ever exported as GLB for Roblox, strip their colour attributes first (`Col`, `TileTint`):
Roblox multiplies vertex colours into textures (vault: *LihFolk library lessons*).
