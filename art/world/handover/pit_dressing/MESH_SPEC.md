# Pit dressing as Blender meshes: spec for the props chat (world chat, 2026-12-18)

Max, through the master chat: "The digging stuff around the digging site. Make the models in blender instead."
The props chat builds the meshes, and Max imports them under SlopLab. The world chat then swaps them into
`gen/PitDressing.luau`, keeping the folder (`World.Surface.PitDressing`), the spots and the check. The part version
(PitDressing v6) stays in the dev place until the swap is in. It stays for launch unless the swap fits before
Saturday's final staging file.

All numbers below were measured in the world place on 2026-12-18 (PitDressing v6). They match the dev place.

## The frame every piece is built in

- 1 Blender unit = 1 stud.
- The pivot is at the bottom centre of the piece's bounding box.
- Front (Roblox -Z) faces the pit centre. +X runs along the rim, +Y is up, and +Z points away from the pit.
- One mesh per piece is enough. Plots 4-6 use the mirror image of the layout on plots 1-3. Roblox cannot mirror a
  mesh, so the swap places the same mesh there (as it is, or turned 180 degrees). Each heap and the hole must
  therefore read well from every side.
- No scripts, tags, lights or sounds in the models. The swap sets Anchored on and CanCollide, CanQuery, CanTouch and
  CastShadow itself. A texture (TextureID or SurfaceAppearance) is fine.

## Pieces to model

The sizes are the bounding boxes of today's part versions. Stay within about 10% of them: the spots were placed so the
pieces clear the plot masts, the stair barriers, the rails and the paths.

### 1. HeapBig: a stepped spoil heap with a shovel stuck in it (6 in the world)

Box 10.5 wide (X) x 13.9 tall (Y) x 9.3 deep (Z). The dirt heap itself is 9.5 x 8.5 x 8; the shovel makes up the rest
of the height. The heap stands on the rim top (y 0.5), with its centre 71 studs from the pit's axis.

Today's parts. Positions are part centres, in the pivot frame:

| Part | Size | Centre | Yaw | Colour |
|---|---|---|---|---|
| Tier1 | 9.5 x 1.8 x 8.0 | (0.31, 0.90, 0.63) | 0 | (112,74,46) |
| Tier2 | 7.4 x 1.8 x 6.2 | (-0.19, 2.70, 0.93) | 6 | (128,86,54) |
| Tier3 | 5.4 x 1.8 x 4.4 | (0.71, 4.50, 0.53) | -7 | (142,97,61) |
| Tier4 | 3.6 x 1.6 x 3.0 | (0.11, 6.20, 0.83) | 10 | (156,108,68) |
| Cap | 2.0 x 1.0 x 1.6 | (0.61, 7.50, 0.63) | -12 | (156,108,68) |
| 3 clods | about 1 x 0.9 x 1 | (4.51, 0.50, 3.63), (-4.69, 0.40, -0.57), (1.81, 0.45, -3.97) | various | (98,64,40) |
| ShovelBlade | 2.2 x 2.2 x 0.35 | (1.51, 6.16, 0.91) | tilt x 8, z -20 | steel (140,145,150) |
| ShovelHandle | 0.6 x 7.0 x 0.6 | (2.95, 10.07, 1.46) | tilt x 8, z -20 | wood (204,142,105) |
| ShovelGrip | 1.9 x 0.5 x 0.5 | (4.14, 13.32, 1.91) | tilt x 8, z -20 | wood (204,142,105) |

- The shovel's blade tip sits in the third tier. The shovel leans 20 degrees along the rim, and its grip is about
  13-14 studs above the rim, so it reads as a shovel from the spawn 40 studs away.
- Emitters: clods and dust pop off the top. Please put an Attachment named `Pop` on the heap's top, at about
  (0.6, 8.0, 0.6) in the pivot frame. The swap puts today's emitters on it. If there is no attachment, the swap puts
  it there itself.

### 2. HeapSmall: a smaller stepped heap (6)

Box 7.7 x 4.6 x 5.9. It stands on the rim top, 68.3 studs from the axis, on the plot mast's side.

| Part | Size | Centre | Yaw | Colour |
|---|---|---|---|---|
| Tier1 | 6.6 x 1.6 x 5.6 | (0.42, 0.80, -0.16) | 0 | (112,74,46) |
| Tier2 | 4.8 x 1.6 x 3.8 | (0.72, 2.40, -0.36) | -7 | (128,86,54) |
| Tier3 | 3.0 x 1.4 x 2.4 | (0.22, 3.90, 0.04) | 10 | (142,97,61) |
| 2 clods | 1.0 x 0.8 x 0.9, 0.8 x 0.7 x 0.8 | (-3.18, 0.40, 1.44), (3.32, 0.35, 2.44) | 25, -20 | (98,64,40) |

### 3. Hole: a half-dug hole with a ring of clods and a little spoil (6)

Box 8.1 x 0.9 x 6.2. It lies flat on the rim top, 76.5 studs from the axis.
- Today it is a dark disc 4.2 across, (52,36,26), at (-1.02, 0.06, -0.09).
- 7 clods, each about 0.9-1.3 x 0.6-0.9 x 0.8-1.2, sit in a ring of radius 2.5 round the disc. Colours (98,64,40) and
  (128,86,54).
- One spoil lump, 2.2 x 0.9 x 1.8, sits at (2.78, 0.45, 0.71).
- Keep it low, at 0.9 tall or less. Players walk round it (nothing collides).
- A mesh may sink up to 0.3 into the rim top to look dug in. The rim top is solid, so nothing shows through.

### 4. Spill: dirt hanging down the pit wall below each plot's arrival (6)

Box 15.0 wide x 7.2 tall x 2.4 deep. The pivot is at the bottom centre, y -4.9 in the world.
- Five vertical slabs hang from the lip top (y 1.5) down the wall, 0.9 thick. Each is centred 0.75 in front of the
  pivot (toward the pit):
  - 3.0 wide, 4.0 deep, centred at x -6.0
  - 3.6 wide, 6.5 deep, centred at x -2.6
  - 2.4 wide, 3.0 deep, centred at x 0.6
  - 3.2 wide, 5.5 deep, centred at x 3.4
  - 2.2 wide, 2.5 deep, centred at x 6.4
  - Colours (125,85,55) and (108,72,46) alternate.
- Two lumps lie on the lip top behind the wall face (z +0.3 in the pivot frame):
  - 2.6 x 0.8 x 1.8, centred at x -2.6
  - 2.2 x 0.7 x 1.6, centred at x 3.4
- The wall here is flat, one side of a 24-sided pit: 16.85 long, its face 64 studs from the axis. The spill must not
  be wider than the side.
- Dust rises up the wall from in front of the deepest slab. Please put an Attachment named `Dust` at about
  (-2.6, -1.6, -2.55) in the pivot frame, or leave it to the swap.
- This is the piece the opposite plot's spawn looks at across the pit. It should read as an earth bank from about
  130 studs away.

### 5. WallSpill: lighter dirt down the other walls (18 in the world)

The same idea as Spill, on the walls with no plot and no stair. Lumps on the lip are optional. Today's widths x
drops, with their slab counts:

- 4 at 14.6 x 5.0 (4 slabs)
- 4 at 14.4 x 4.8 (4 slabs)
- 4 at 12.3 x 4.4 (3 slabs)
- 1 at 11.3 x 4.8 (3 slabs)
- 5 short ones beside stairs: 7.8 x 4.4, 7.3 x 4.4, 6.6 x 4.2, 6.3 x 4.5 and 3.4 x 3.5

What the swap needs is three meshes: one about 14.5 x 5, one about 12 x 4.5, and one about 7 x 4.4 for the sides
beside a stair. The narrow one also covers the 3.4-wide spot. The pivot is at the bottom centre of the box, with the
wall face at the box's back. Use the same colours as Spill.

## Hard limits: the swap's check refuses a mesh that breaks these

- **Into the pit:** below the rim top (y 0.5), no point may stand more than 0.55 studs out from the wall face toward
  the pit. That keeps the climb, the walks, the throws and the catches clear. Above the rim top there is no limit.
- **Lowest point:** y -6.0 at most, which is 2 studs above the pit floor (-8). Today's deepest slab ends at -4.9.
- **Stairs:** each stair's steps run on into the sides next to it, set into the wall. A wall mesh must not cover
  them. That is why the short WallSpill exists.
- **Budget:** today it is 248 parts and 18 emitters in all. Keep the 42 pieces (24 plot pieces and 18 wall spills)
  light for phones. One rough guide is about 1,500 triangles for HeapBig and 600 for each other piece, so about
  30,000 in all.

## Colours and look

- The dirt steps from dark to light: (112,74,46), (128,86,54), (142,97,61), (156,108,68).
- Clods are (98,64,40) and the hole is (52,36,26).
- The wall spill is (125,85,55) and (108,72,46).
- The shovel is steel (140,145,150) and wood (204,142,105).
- The pit floor (game code's run-time RestFloor) becomes dirt brown (120,86,60) with game code's next code sync.
- The pit wall behind the spills is now dark earth (84,58,40), with the soft tile.
- The rim top and the lip stay as they are.
- Match the props chat's house style for the hub props. The pieces sit right beside the plot fences and the stalls.

## Cameras used for the pictures

Both pictures are of Plot 1, with field of view 70.
- **Spawn view:** camera at (66.5, 12, -115.2), looking at (0, -6, 0). That is about 10 studs behind Plot 1's spawn
  and 11.5 above it. The spawn's top is at (61.5, 0.6, -106.5).
- **Pit-edge view:** camera at (30, 9, -56), looking at (-25, -5, 40). It stands on the rim at Plot 1's arrival and
  looks across the pit at Plot 4's spill.

Pictures, in `art/world/handover/pit_dressing/`:
- `dev_before_plot1_spawn.jpg`, `dev_after_plot1_spawn.jpg` and `dev_after_plot1_close.jpg`: before and after the
  part dressing went in.
- `inner_walls/in_dev_place/`: before and after the dark-earth wall, taken in Play with the clock at 13.5.

## Where each piece stands (pivot position and yaw, world)

| Plot | HeapBig | HeapSmall | Hole | Spill |
|---|---|---|---|---|
| 1 | (28.68, 0.5, -64.26) 156.2 | (42.10, 0.5, -53.98) 142.4 | (20.13, 0.5, -73.91) 164.0 | (32.35, -4.9, -56.03) 150.0 |
| 2 | (69.99, 0.5, -7.30) 96.2 | (67.80, 0.5, 9.47) 82.4 | (74.07, 0.5, -19.52) 104.0 | (64.70, -4.9, 0.00) 90.0 |
| 3 | (41.32, 0.5, 56.97) 36.2 | (25.70, 0.5, 63.45) 22.4 | (53.94, 0.5, 54.38) 44.0 | (32.35, -4.9, 56.03) 30.0 |
| 4 | (-41.32, 0.5, 56.97) -36.2 | (-25.70, 0.5, 63.45) -22.4 | (-53.97, 0.5, 54.36) -44.0 | (-32.35, -4.9, 56.03) -30.0 |
| 5 | (-69.99, 0.5, -7.30) -96.2 | (-67.80, 0.5, 9.47) -82.4 | (-74.06, 0.5, -19.56) -104.0 | (-64.70, -4.9, 0.00) -90.0 |
| 6 | (-28.68, 0.5, -64.26) -156.2 | (-42.10, 0.5, -53.98) -142.4 | (-20.09, 0.5, -73.92) -164.0 | (-32.35, -4.9, -56.03) -150.0 |

## What the world chat needs back

- The asset ids or the imported model names, one per piece: HeapBig, HeapSmall, Hole, Spill, WallSpill wide, medium
  and narrow (7 in all). Each should keep its pivot at the bottom centre and its front (-Z) toward the pit.
- The size of each mesh as imported, so the swap can check it against the boxes above.
- The swap itself is the world chat's job. It goes into PitDressing.luau, then a rehearsal on a dev copy (the check,
  ALL CHECKS PASS and the walks), then the dev place on game code's hand-over.
