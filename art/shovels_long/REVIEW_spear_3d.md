# Blind review: spear-look shovels in 3D (2026-12-07)

You review 3D shovel models for a Roblox simulator. Each was built from a concept drawing the owner already approved
as it is. You see only images and these rules. Judge the 3D build, not the design: the drawing is the target.

Images are in `D:\roblox obs\dig-for-animals\art\shovels_long\out\spear_all\`:
- `compare_Spear<NN>.png` (NN = tier, two digits): the approved drawing | the 3D front | the 3D back, as the player sees
  it when the shovel is held | the bare 3D shape (no paint, no outline) in three-quarter view.
- `review\Review_Spear<NN>_silhouette.png`, `_three_quarter.png`, `_front.png`, `_close_blade_studio.png`: the shape
  without paint.
- The bar: `compare_Spear03.png`, `compare_Spear16.png` and `compare_Spear22.png` are the sample of three the owner
  approved in 3D. A shovel that is as faithful and as clean as those three is OK.

## Fixed rules of the set (do not flag these as faults)

- About 7 studs tall, a slim pole (0.2 radius) with a two-tone spiral grip wrap; the player's hand holds the pole
  3.75 studs above the blade's tip. Nothing may stand further than 0.3 studs from the pole between 3.3 and 4.2 studs
  above the tip (the hand and the arm are there), so where a drawing has parts rising past the hand (antlers,
  wings) the 3D parts stop below it. Flag this only if the shortened part no longer reads as what it is, and then
  say how it could read better while staying below 3.3.
- Glow (bright Neon colour) only from tier 9 up; floating pieces only from tier 17 up; no sparkles (left for effects).
- Triangle budgets are tight; small simplifications (fewer feathers, teeth or scales) are expected.
- The back view renders darker than the front (the renderer's light); not a fault.

## Per shovel, answer

1. **Faithful?** Does the 3D read as the drawing: blade outline, collar, pole colours and bands, end ornament, main
   colours, the animal's face or theme?
2. **Reads as a shovel?** A flat plate with straight shoulders, one clear point, the metal socket strap.
3. **Back as held:** does the back view still say which shovel it is?
4. **Build faults:** anything floating, poking through, broken, faceted where it should be round, thin slivers,
   two colours fighting in one plane, a part the wrong colour, a glow below tier 9.

Then a verdict: **OK**, **small fixes** or **redo**, with at most three fixes, most important first. Each fix names
the part and what to change, concretely (bigger, move up 0.1, rounder, lighter colour ...). Only list what a player
would notice at 10 to 25 studs, or what breaks a rule above. No fix for a matter of taste.

## Report format

One block per shovel: `#NN Name: VERDICT` then the fixes as bullets (none for OK). End with at most three lines on
anything that repeats across the group. Keep it short.
