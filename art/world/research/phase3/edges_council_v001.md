# Floor-edge fix, biomes 1-4: blind council (2026-12-05)

- **The ask (Max, through the master chat):** "create so u cant see the edge of the "mud" floor/circle on the different
  levels on each biome ... Make it connect to the biomes "wall" so it looks good and u just dont see the edge."
- **Method:** Standard tier, three fresh blind seats (Art Director, Player Advocate, Skeptic). Each opened all 22
  frames with the HUD zones marked, and read `edges_council_evidence_v001.md`. World rubric W1-W6 (0-2 each), weights
  3/3/2/2/1/1; median per criterion. Totals below are recomputed from the seats' criterion scores (the Art Director's
  own sums were off for B01, B02 and B03).
- **Frames:** `art/world/screens/edges_v001/hud/`, sheets `EDGE_B0N_sheet_hud_v001.jpg` (B03: `_v002` after round 2).
  The game's stop pose (tilt 15, side 5), 4-stud stand-in, stops +100, +93, +60, +17 plus the old step heights (B01
  +4, B03 +65 in place of +60, B04 +48), and one fall per biome.
- **Hard gates:** FloorEdges clear on every level of B01-B05 (`intoStuds` 20); WorldChecks ALL CHECKS PASS, self-test
  8 of 8; overlaps 0 in each biome.

## The edge question

| Seat | Verdict | Edges it saw |
|---|---|---|
| Art Director | "mostly met", 21 of 22 clean | B03 +100: a thin white line under the three candles; B03 +65: a cream-and-orange ledge strip at the dirt line |
| Player Advocate | "yes, met" | none; minor slivers at the dirt line (B03 +100 white line, B01 +4 cream strip, B01 +93 white slab, B04 +93 thin platforms) |
| Skeptic | "mostly met", 21 of 22 clean | B03 +65 and the B03 fall: a cream/orange ledge just over the dirt; B03 +100 white line; B04 +93 and +48 cyan hairlines |

Every seat: B01, B02 and B04 run the dirt into a wall at every stop. B03 was the exception.

## Scores (stops and fall together)

| Biome | Art Director | Player Advocate | Skeptic | Median W1-W6 | Median total |
|---|---|---|---|---|---|
| B01 Blossom Valley | 2 2 2 1 1 1 = 8.3 | 2 1 2 2 1 1 = 7.9 | 1 1 2 1 1 1 = 5.8 | 2 1 2 1 1 1 | **7.1** |
| B02 Crystal Falls | 2 1 2 2 1 1 = 7.9 | 1 1 2 2 1 1 = 6.7 | 1 1 2 2 1 1 = 6.7 | 1 1 2 2 1 1 | **6.7** |
| B03 Wafer Cliffs | 2 2 2 1 2 1 = 8.8 | 2 2 2 1 1 1 = 8.3 | 1 1 2 1 1 1 = 5.8 | 2 2 2 1 1 1 | **8.3** |
| B04 Glow Circuit | 1 1 2 2 1 1 = 6.7 | 1 1 2 2 1 1 = 6.7 | 1 1 2 2 1 1 = 6.7 | 1 1 2 2 1 1 | **6.7** |

Read with care: this is the first time biomes 1-4 were scored with the game's stop camera. Their CP3a scores were for
the old views. So these numbers rate the biomes at the stop, not the edge fix alone. The bar is 8.5; none meets it.
What the seats agree costs the points:
- **Level I stops (+100, +93) are sparse** in B01, B02 and B04: the 20-stud band between the dirt and the ceiling holds
  little (B02: a crown and a burst; B04: a dark band with a hung ring). B02's shelf moving down to 42.667 buried its
  trees at level I, so this got worse there.
- **Half of every stop frame is flat dirt** (the game's floor; fixed, but it weighs on W1 and W5).
- **B04's floor is near-black**, so the wall and the floor run together.
- **Props on a buried terrace stick out of the dirt** as clipped bases (B01 +4, B02 +60 and +17, B04 +93 and +60).
  None reads as an edge; all three seats call them clutter at the dirt line.

## Round 2 (B03 only)

Two changes, then B03 rebuilt, scanned (L1, L2, L3 clear) and recaptured at +100, +65 and the fall:
- The icing band on the plateau's wall: bottom 68 to 70. It sits over the plateau's lip again (the plateau went from
  72 to 74 and had left it 2 studs low), now 4.7 or more over every level II stop.
- The Layer Cake Tower's bottom tier: 20 to 28, so its top tier ends at +108 (8 over the +100 stop) and the candles
  at 112, where they were designed.

The Skeptic's re-check of round 2 (the same seat, the three new frames against the old):
- **+100:** the white line is gone; the cake's top tier and candles now read as the cake. Clean.
- **+65:** the icing now sits on a visible wafer wall about 5-8 studs over the dirt: "wall, then ledge, with no lip
  at the dirt". Clean.
- **Fall:** still a lip at lower left (screen x 0-250, y 470-580): an orange layer just over the dirt rim with a thin
  wafer strip under it. That is the cake wall's own proud layers at +20 to +28 (Shop, Court, Fountain), inside level
  III's stop range. Not fixed: see below.
- Its B03 score: 2 1 2 1 1 1 = 7.1 (was 5.8). With the other two seats' round-1 scores the B03 median stays 8.3.

## Open (for Max)

1. **B03's cake-wall layers.** They are proud bands at fixed heights (+20 to +62) on the plateau's cliff, so at many
   level II and III stops one sits just over the dirt or is cut by it. On a 74-stud cliff the only height where a proud
   band is never within 8 studs over the dirt nor cut by it is +30.7 to +43.7. The fix moves every proud layer there
   and makes the others flat colour bands (or drops them): it changes the approved look of the cake wall (CP3 B03-05
   and B03-12 made them proud so they read as ledges, not paint).
2. **Biomes 1-4 at the stop camera score 6.7-8.3**, under the 8.5 bar, for reasons the edge fix did not cause (sparse
   level I band, flat floor, B04's dark floor). Biome 5 reached 8.8 by building for the stop camera (CP3B_BRIEF v3
   lessons 1-4). A re-dress pass of biomes 1-4 for the stop camera would be its own task.
3. With `intoStuds` 10, B01 level III +28.7 to +32.7 and B03 level II +66.3 to +73.3 would show a step again.

## Round 2: the final stop depths (2026-12-05, later)

- **Why:** Max chose "lets do first level": level I keeps the deeper stop (`firstLevelStuds` 20, +100 to +86.3), levels II
  and III went back to `intoStuds` 10 (+75.3 to +43.7, +32.7 to +1). The master chat asked for a re-scan with these
  depths read from `GameConfig`, a fix of any step, re-captures and a report.
- **Scan** (`gen/FloorEdges.luau`, now reading both numbers from `ReplicatedStorage.Game.GameConfig`): B01 level III
  +28.7 to +32.7 (the middle terrace at 36) and B03 level II +66.3 to +73.3 (the plateau at 74). Everything else clear.
- **Fixes:**
  - B01: middle terrace 36 to 42.667. The rock buttresses are 42 tall each, so their tops sit in a gap between two
    levels' stops; at 56 they reached 13 studs into the balcony's groves. The niches' feet are 6.667 higher. The Great
    Blossom Tree is tagged `LF_AllowBury`: its box's middle is over the middle terrace's edge; its root stands on the
    deck (measured 0.0).
  - B03: plateau 74 to 85.333. Backdrop 10.667/12/12, icing band 81.333. The Sweet Dispenser's body is 12 shorter so
    its knob still ends at band 117.3. The giant lolly's stick is 12 shorter.
- **Measured:** B01 to B05 clear on every level; ALL CHECKS PASS, self-test 8 of 8; Biomes signatures changed only for
  B01 and B03.
- **Frames:** 19 at the stop pose, in `screens/edges_v002/` (sheets `EDGE_B01_sheet_hud_v002.jpg`,
  `EDGE_B03_sheet_hud_v002.jpg`, `EDGE_B02B04_sheet_hud_v002.jpg`): B01 and B03 at +100, +93, +75, +60, +32, +17 and
  the fall (B03 also +70, the old step); B02 and B04 at the new shallowest stops +75 and +32.
- **Quick tier, one blind Skeptic seat:** "dirt meets the wall in every frame, so there is no visible dirt rim."
  - It also marked lines "1 to 5 studs up" in B01 II/III, B02 III and B04 as mild edges. Those lines are terrace caps
    measured 10.3 or more over the dirt; the seat's scale ignored that the wall is about ten times farther away than
    the stand-in box.
  - Its worst item stands: at B03 +32, +17 and in the fall, the cake wall's proud layers run as rails a few studs over
    the dirt (and one touches it in the fall).
  - Request met: B01 mostly, B02 mostly, B03 mostly, B04 yes. Confidence medium; B02 and B04 had two frames each.
- **B03's cake-wall layers (open item 1) are now a level III stop issue, not only the fall.** With these depths no 4-stud
  proud band on that cliff can avoid the dirt: the only stop-free window is +32.7 to +43.7, and a band there still sits
  within 8 studs of one level's dirt. The full fix is to flatten the eight layers (`proud` 2 to 0, no lip overhang),
  keeping their colours and drips. That is the "paint, not ledges" look CP3 turned down (B03-05, B03-12), so it is
  Max's call.

## B03 cake wall (2026-12-05, after round 2)

Max: "looks good but fix it up a bit". The five cake-wall layers with bottoms at +20 to +36 are 0.6 deep with flush
lips (were 2 deep, lips 2.5), and so are the four at +48 to +56, found by the band rule and seen at a +58 stop from the
fall camera (the scan cannot see them: its down-ray meets the icing band first). No council round was run on this change: it is a depth change only, measured (scan clear
on every level of B01-B05, checks pass, self-test 8 of 8) and shown to Max as a before and after
(`screens/edges_v003/CAKE_B03_before_after_v001.jpg`). The round-1 Skeptic objection about the fall view (proud layers
at +20..+28) is the one this answers. Zoomed, the before frame shows the lit 2.5-stud shelf tops; the after frame shows
only the painted stripes.
