# Greybox measurements: walks and views (CP1)

Measured 2026-11-27 in the place file `art/world/studio/DigForAnimals_World.rbxl`, on the five greyboxes under
`Workspace.ReferenceWorld.Concepts`. Nothing here is estimated unless it says so.

## How the walks were timed

- Play Solo, the real character, default `WalkSpeed` 16.
- The character walks with `Humanoid:MoveTo` from waypoint to waypoint (markers named `Route_*`). A client script
  times it with `os.clock` and adds up the ground distance each frame. A leg ends when the character is within
  2.5 studs of the marker, so each time is about 0.15 s shorter than centre to centre.
- Builder versions: B and C were walked on `greybox_builder_v003`; A, D and E on `v004`. v004 only lowers the plot
  borders from 1.2 to 0.8 studs, which changes no bridge route.
- **The Studio navigation tool (`character_navigation`) was checked, not used.** On open ground in A it agreed
  with my walker: 5.17 s over its own 80.0-stud path (15.5 studs/s), against 4.60 s over 73.3 studs
  (15.9 studs/s). On a bridge route in C it stopped 82 studs short and its request timed out, so it cannot be
  used for B, C, D or E.

## Walk times

Targets from the brief: spawn to first dig under 10 s; hub to any plot 8 s or less (128 studs).

| Route | A. Ant Farm Cliff | B. Twin Canyon | C. Hex Well | D. Amphitheatre | E. Facing Gallery |
|---|---|---|---|---|---|
| Spawn (on the plot) to own dig site | 0.48 s | 0.48 s | 0.48 s | not walked (same plot) | not walked (same as A) |
| Hub to plot 1 | 7.62 s (122 studs) | 7.30 s (116) | 6.38 s (100) | 7.82 s (125) | same as A |
| Hub to plot 2 | 5.78 s (92) | 5.45 s (87) | 6.38 s (100) | not walked (same radius) | same as A |
| Hub to plot 3 | 4.60 s (73) | 6.18 s (99) | 6.40 s (100) | 7.80 s (125) | same as A |
| Hub to plot 4 | 4.60 s (73) | 7.30 s (116) | 6.38 s (100) | 7.80 s (125) | same as A |
| Hub to plot 5 | 5.77 s (92) | 5.45 s (87) | 6.40 s (100) | not walked (same radius) | same as A |
| Hub to plot 6 | 7.60 s (121) | 6.18 s (99) | 6.37 s (100) | 7.80 s (125) | same as A |
| **Slowest hub to plot** | **7.62 s** | **7.30 s** | **6.40 s** | **7.82 s** | 7.62 s |
| Plot to the next plot | not walked (40 studs apart, about 2.5 s) | 3.68 s (59) | 6.37 s (102) | not walked (38 apart) | as A |
| Plot to the farthest plot | not walked (200 apart, about 12.5 s) | 14.77 s (235), through the hub | 12.80 s (202), through the hub | not walked | as A |
| Hub to the viewing spot | **32.40 s (518)**, round the side ridge | 0 s (the hub floor is the viewing spot) | 0 s (the hub floor) | about 2 s (the overlook is on the hub) | 10.37 s (166), middle bridge |
| A plot to the viewing spot | not walked | 5.5 to 7.3 s | 6.4 s | 7.8 s | 7.17 s from plot 3; 14.13 s from plot 6 |

Every concept meets "hub to any plot in 8 s". D has the least slack (0.2 s). In E, plots and hub are the same as A.

One wrong turn, kept for the record: on v003, concept A's walk from the hub got stuck, because my greybox plot
borders were 1.2 studs high and fenced each plot off from the hub side. A character only steps over 1 stud.
v004 lowers them to 0.8.

## What a player can see

Method: `view_measure_v002.luau`, Edit mode. From where the **default Roblox camera** would be (12.5 studs behind
and above the head), a ray goes to a point every 8 studs down each plot's shaft strip, and to a stand-in "diver"
block on each shaft (at 40, 110, 180, 250, 330 and 420 studs deep). A point counts when nothing solid is in the
way and it is inside the camera's 70-degree vertical view. Rays pass through glass.

- **Level** = the camera tilted 20 degrees down, turned toward that shaft (how players usually hold it).
- **Steep** = tilted 60 degrees down (a deliberate look into the depth).
- **Down** = straight down from above the character.

"Length seen" is the share of all six shafts' length. "Layers" lists how much of each layer's shaft is seen.

| From | Look | Shafts | Divers | Length seen | Layers 1 to 7 seen (%) |
|---|---|---|---|---|---|
| **A** spawn on plot / hub | any | 0 of 6 | 0 of 6 | 0 % | 0 0 0 0 0 0 0 |
| **A** viewing deck | level | 6 | 1 | 16 % | 100 16 0 0 0 0 0 |
| **A** viewing deck | steep | 6 | 1 | 15 % | 0 52 58 0 0 0 0 |
| **E** spawn on plot / hub | any | 0 | 0 | 0 % | 0 0 0 0 0 0 0 |
| **E** gallery glass overlook | level | 6 | 1 | 7 % | 54 0 0 0 0 0 0 |
| **E** gallery glass overlook | steep | 4 | 0 | 10 % | 20 45 4 0 0 0 0 |
| **E** gallery glass overlook | down | 4 | 0 | 7 % | 0 0 16 33 4 0 0 |
| **B** spawn on plot | level | 3 | 0 | 1 % | 10 0 0 0 0 0 0 |
| **B** standing on the dig site | steep | 3 | 0 | 4 % | 0 10 22 0 0 0 0 |
| **B** standing on the dig site | down | 3 | 1 | 12 % | 0 0 0 41 43 0 0 |
| **B** hub glass floor | level | 6 | 1 | 24 % | 75 87 8 0 0 0 0 |
| **B** hub glass floor | **steep** | **6** | **4** | **91 %** | 37 100 100 100 100 100 100 |
| **B** hub glass floor | down | 6 | 4 | 77 % | 0 41 100 100 100 100 100 |
| **C** spawn on plot | level | 5 | 1 | 3 % | 25 0 0 0 0 0 0 |
| **C** standing on the dig site | steep | 3 | 0 | 4 % | 0 8 22 0 0 0 0 |
| **C** standing on the dig site | down | 3 | 0 | 11 % | 0 0 0 35 29 12 0 |
| **C** hub glass floor | level | 6 | 2 | 24 % | 70 100 0 0 0 0 0 |
| **C** hub glass floor | **steep** | **6** | **5** | **91 %** | 37 100 100 100 100 100 100 |
| **C** hub glass floor | down | 6 | 5 | 76 % | 0 37 100 100 100 100 100 |
| **D** spawn on plot | level | 1 | 0 | 0 % | 2 0 0 0 0 0 0 |
| **D** hub (solid rock spire) | level | 6 | 0 | 1 % | 12 0 0 0 0 0 0 |
| **D** glass overlook | steep | 5 | 2 | 16 % | 27 37 12 0 0 2 33 |
| **D** glass overlook | down | 5 | 2 | 31 % | 0 31 47 39 33 33 33 |

How big the two deepest layers look from a glass hub floor (steep look): Dino Valley 2.3 degrees tall and Magma
Core 1.7 degrees tall on each shaft. The lava floor is much bigger: 21 degrees across in C, 20 in B (computed).

Angle needed to hold all six shafts in one view: A deck 45 degrees; E gallery 85; D hub 97; B hub 262; C hub 300.
A 16:9 screen shows about 102 degrees across, a phone about 113. So A, E and D can show all six in one frame;
B and C need a turn of the camera, or a look down.

### What these numbers are, and are not

- They are **line of sight**, not legibility. "Seen" means a ray reached the shaft and the point was inside the
  view. It does not mean a player can read it: the deepest bands are about 2 degrees tall, which the vault
  calls a speck on a phone.
- The **level** and **steep** looks turn the camera toward each shaft in turn, so "6 of 6" there is six looks,
  not one picture. The **down** look is one fixed camera, so its "6 of 6" is all six shafts in one frame.
- The greyboxes are bare. Real burrows, animals, rails, bridges and the avatar will block some of the view.
- The camera is a stand-in at the default 12.5 studs, in Edit mode, not a real Play camera.

### A test of one cheap fix (2026-11-27, after the council)

The council's Skeptic said the divers were specks. So in C each shaft's **dug part** was drawn as a bright line
in its owner's colour, from the rim down to the stand-in diver (`Plot<N>_DugLine`, kit `marker_progress_line`).
Screenshot `screens/CP1_C_hub_down_lines_v001.jpg`, straight down from the hub glass: one frame shows the seven
rings, the lava, and the lines at clearly different lengths (the 420-stud one almost touches the lava, the
330-stud one ends in Dino Valley). The 40-stud line is outside the frame. Two of my six test colours are both
yellow and hard to tell apart. Not checked at phone size.

## What the numbers say

1. **The ground you stand on hides the depth.** From a plot, a solid hub or a deck, a player sees the first
   layer of the far wall and little else, in every concept. The first test run showed this before any glass
   was see-through.
2. **Only a glass floor over the middle of the pit or canyon shows everything**: 91 % of every shaft and all
   seven layers with a steep look, 24 % (two layers) with a level look. An overlook that sticks 20 studs out from
   an edge (D, E) shows 10 to 31 %.
3. Even then the deepest layers are thin bands (about 2 degrees). The lava floor is the part that reads.

## Not measured

- Phones, touch, more than one player, frame rate, shadows inside a pit, or any lighting.
- Concept E's plots and hub (same geometry as A), D's plots 2 and 5, and the short plot-to-plot walks in A and D.
- Screenshots were taken on v003; v004 differs only in the height of the plot borders.
