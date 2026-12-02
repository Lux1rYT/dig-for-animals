# Fix round 3: first build and measurements (2026-12-02, 07:55)

The files are the four fixers' output before code review: `gen/Biome01-04.luau` and `ConfigB01-04.luau`. The state
before the round is in `research/phase3/impl/pre_fix3/`. They were built in the world place
(`DigForAnimals_World.rbxl`, opened again after Studio's 07:44 update) and not saved.

## Build (`Dev.run("biome", n)`)

| Biome | Parts / instances | Round 2 | Lights | Emitters |
|---|---|---|---|---|
| Blossom Valley | 2,877 / 3,403 | 3,005 / 3,526 | 7 | 17 |
| Crystal Falls | 2,376 / 2,854 | 2,631 / 3,132 | 11 | 22 |
| Wafer Cliffs | 2,237 / 2,647 | 2,342 / 2,732 | 10 | 10 |
| Glow Circuit | 2,974 / 3,491 | 2,819 / 3,327 | 10 | 26 |

All four built without an error. The built world is 13,815 parts / 16,609 instances.

## Checks (`Dev.run("checks", true)`)

Everything passes except two prop overlaps:
- **Crystal Falls:** `Heroes.CrystalOrgan` x `Props.WallGroup3`. The organ is centred at 330 degrees, ring 121,
  46 wide; the new wall group is at 343.7, ring 123.9, 22.8 wide. They share about 2.5 degrees.
- **Glow Circuit:** `Heroes.DockCrane` x `Props.13_RoofScreens_284.VentTall`. The crane's mast stands at 275
  degrees, ring 116; the vent is at 275, ring 121.5.

The budgets give no warnings. Lights stay at 12 or fewer per biome, none with shadows. Markers are complete; Crystal
Falls has 9 animal spots, inside the 8 to 12 range. The self-test finds 7 of 7 planted faults.

## Compass pieces, from the real top-level camera

The capture camera is `Shots.pose("centre")`: the default player camera, 12.07 studs behind and 3.24 above the head
of a character at the pit centre, on the top floor, facing the piece's direction. The measurement:
- samples points every 1.5 studs on every face of every part tagged `Element = "compass"`, by `Direction`;
- counts a point as seen when it is above the floor's edge line from that camera and a ray reaches it (parts with
  CanQuery on block, as in BandTests);
- converts to pixels in the 1358 x 753, 70-degree frame at 10.76 px per degree.

| Biome | Dir | Seen | Visible height x width (degrees) | Pixels |
|---|---|---|---|---|
| Blossom Valley | N | 68% | 7.0 x 15.3 | 75 x 164 |
| | E | 99% | 9.6 x 14.5 | 104 x 156 |
| | S | 93% | 11.0 x 43.5 | 118 x 468 |
| | W | 70% | 8.6 x 13.4 | 93 x 144 |
| Crystal Falls | N | 81% | 9.0 x 11.4 | 97 x 122 |
| | E | 100% | 7.6 x 16.6 | 82 x 178 |
| | S | 99% | 9.6 x 24.9 | 103 x 268 |
| | W | 95% | 8.2 x 23.7 | 89 x 255 |
| Wafer Cliffs | N | 66% | 6.8 x 10.0 | 73 x 108 |
| | E | 100% | 8.1 x 21.4 | 87 x 230 |
| | S | 84% | 9.8 x 22.6 | 105 x 243 |
| | W | 83% | 8.8 x 13.5 | 95 x 146 |
| Glow Circuit | N | 60% | 7.4 x 10.5 | 80 x 113 |
| | E | 100% | 8.9 x 15.6 | 96 x 167 |
| | S | 71% | 10.3 x 22.9 | 111 x 246 |
| | W | 93% | 9.1 x 17.9 | 97 x 192 |

Every piece meets the brief's minimum of 6 x 10 degrees and 60% seen. The north pieces are the tightest, because the
landing covers part of them. All the pieces sit between 2.3 degrees under and 8 degrees over the frame's centre line:
the one strip the top floor sees.

**Correction (v2 of the measurement, 08:30).** v1 let rays pass through parts with CanQuery off, so it overrated
the pieces behind the landing (found by the Glow Circuit review). v2 switches CanQuery on for every opaque part
(Transparency under 0.5) of World.Biomes and World.Shared during the measurement, then restores it: 6,857 parts,
all restored. Only the north pieces change:

| Biome | N seen, v1 | N seen, v2 | What hides it (share of the piece's points) |
|---|---|---|---|
| Blossom Valley | 68% | 67% | landing hang post 13%, floor edge 13% |
| Crystal Falls | 81% | 80% | hang post 9%, deck 6%, left name plate 3% |
| Wafer Cliffs | 66% | **57%** | hang post 22%, left name plate 17% |
| Glow Circuit | 60% | **57%** | hang post 26%, right rail post 5%, right name plate 4% |

The Wafer Cliffs and Glow Circuit north pieces fall under the brief's 60%. Both fixers have it, along with their
reviews' findings. The tool is `scratchpad/tools/compass_measure_v2.luau`.

Still to come: the Blossom Valley and Crystal Falls reviews, the fixers' answers to all four reviews and to the two
overlaps, a rebuild, the checks, the captures and the re-score.
