# Phase 3, fix round 3 (the last): brief for the fix agents (2026-12-02)

Read this whole brief first, then `IMPL_BRIEF.md` and `FIX2_BRIEF.md` in the same folder. Their rules still hold:
- file ownership;
- code style, `--!strict`, seeded randomness;
- no magic numbers;
- the compile check in Studio;
- a short report.

Where this brief differs from them, this brief wins.

## What happened

Fix round 2 was built and checked: every world check passes, there are 0 prop overlaps, and the self-test finds 7 of
7. A blind council (Art Director, Player Advocate, Skeptic) then scored 61 pictures against the world rubric. The
pictures are in `art/world/screens/cp3_fix2/`; the result is in `research/phase3/cp3a_council_v001.md`.

| Biome | W1 composition | W2 navigation | W3 cohesion | W4 lighting | W5 detail | W6 scale | Score |
|---|---|---|---|---|---|---|---|
| Blossom Valley | 1 | 1 | 2 | 1 | 1 | 1 | 5.8 |
| Crystal Falls | 1 | 1 | 2 | 2 | 1 | 2 | 7.1 |
| Wafer Cliffs | 1 | 1 | 1 | 1 | 1 | 1 | 5.0 |
| Glow Circuit | 2 | 1 | 2 | 2 | 1 | 1 | 7.9 |

The bar is 8.5, so W1 to W4 must reach 2 in every biome. The weights are 3/3/2/2/1/1, and the score is
sum(weight x median) / 24 x 10. This is the last fix round the plan allows.

Read your biome's section of the council file and open the pictures it cites:
- your biome's four `top_level` views and its phone top view;
- the four `bottom_raised` views.

## The one problem all 12 seat reports name

1. **The first view on digging in shows no landmark.** From the top floor the biome is a thin strip of small props
   above a dig floor that fills about half the frame. Each hero reads well only from the middle and bottom floors.
2. **The four directions look alike.** E, S and W show the same name plate over a ring of similar props; only north
   (the elevator rail and landing) stands out. The rubric's W2 asks "which way is which".

The dig floor is the player's own dig layer; nobody changes it in this round. The fix is in the strip above it.

## Rule 1 (W1 and W2): four compass pieces per biome, one per direction, big, in the top-floor strip

**The geometry:**
- The top test floor is at `L.ceiling - 16`. The eye is 7.74 studs above it (8.26 under the ceiling), at the pit
  centre.
- The floor's edge at ring 64 hides everything below the line from the eye through it. At ring `r` the lowest
  visible point is `L.ceiling - 16 + 7.74 * (1 - r / 64)`:
  - ring 96: 3.9 under the floor;
  - ring 128: 7.7 under;
  - ring 160: 11.6 under.
- The highest visible point is the ceiling. So at ring 128 the strip is about 24 studs tall.
- Angles follow `Kit.frame`: N 0, E 90, S 180, W 270 degrees. The elevator rail, the landing and two name plates
  are at N; the other plates are on the sides at 90, 180 and 270.

**The rule, for each of N, E, S and W:**
- One compass piece centred within 12 degrees of the direction, at rings 96 to 150.
- **Size:** at least 14 studs of its height and 24 studs of its width inside the visible strip. That is about 6 by
  11 degrees at ring 128; the vault's Level Design Principles ask for 3 to 5 degrees at the least, and "below 2 it is
  a speck on a phone".
- **Different:**
  - each direction's piece has a different silhouette and a different dominant colour from your biome's palette;
  - a 12-year-old can name it in two words ("the tree", "the gate");
  - the four colours must also differ in value or hue strongly enough to tell apart on a phone.
- **S is the biggest and brightest:** the lead landmark's own top (crown, candles, top ring) rising into the strip,
  or a part of the lead hung there.
- **N is beside the landing,** never in front of the rail notch or the landing deck. Keep the rail's line, the
  landing and the north plates clear.
- **Kinds of piece:**
  - a hero (or the lead) whose top rises into the strip;
  - a big piece standing on the top terrace's cap;
  - a big piece hung from the ceiling 2 to 16 studs down, visibly hung by a cord, chain, stalk or cable 1 to 2 studs
    thick.

    Hanging pieces carry `LF_AllowFloat` like the hanging pieces you have, and nothing floats.
- **Value and accent:** the body is saturated and a clear value step from the wall behind it, with one Neon accent.
  Phones below quality 4 have no shadows, so value and colour must carry it.
- **Tags:** every part of a compass piece gets `Element = "compass"` and the attribute `Direction` (`"N"`, `"E"`,
  `"S"` or `"W"`). The world session measures them from the top floor and expects:
  - at least 60% not hidden by the world's shape (`BandTests.views`);
  - at least 6 by 10 degrees from the top-floor eye.
- **Use what is there:** a compass piece may replace or enlarge small pieces now in the strip (identity pieces from
  round 2 that read as specks). Remove what it replaces; do not stack a new piece over an old one.

## Rule 2 (W5): fill the empty wall flats, thin the clutter

The seats name big bare tile fields on the middle and upper walls (rings 96 to 160, heights between the terraces),
and clutter low at the rim.
- Add two or three mid-scale story groups to the bare wall bands your biome's seats name. Use odd-numbered groups:
  one big piece, two middle, a few small. Put them on ledges or wall-mounted, never floating.
- Thin the clutter they name.

## Your biome (from the seats' reports; the council file has the full text)

**Blossom Valley** (`fix-b01`):
- Rule 1: S is the Great Blossom Tree's crown. Give it more height, or move it out to a ring where more of it
  shows: 17% of the lead is seen from the top floor now. E and W come from the existing heroes (the pagoda's roof
  tiers, the mill, the moon gate, the pavilion; your choice), raised and enlarged into the strip.
- Value (W4): the scene is "flat pink on pink", and nothing sets the focal points apart.
  - Make the wall and ceiling tile a clear value step darker and calmer than the tree: a deeper rose or berry, not
    dusty or grey. Round 2's lesson stands: "calm is not pale".
  - Keep the lightest and most saturated pink for the tree, the pagoda roofs and the compass pieces.
- Lanterns (W5, W6): the hanging lanterns crowd the ceiling and read as "upside-down spinning tops" or stray sticks.
  They are also oversized against the avatar (`WCP3_scale_b01_bottom_edge_E`). Halve their number, make them
  smaller, hang each on a visible cord, and give them a lantern silhouette (a box body with a cap and a base), not a
  spike.
- Keep: the tree's shape, the rounded clumps (Max's decision), the waterfalls, the moon gate.

**Crystal Falls** (`fix-b02`):
- Rule 1: S is the Glimmer Crown or its crest. From the top floor it is now "a low blue lump" or a speck; make it
  bigger and brighter in the strip. E and W: the crystal gate, the geode, the organ (your choice). N: the beacon or
  another piece beside the landing.
- W5: crystal groups on the bare middle and upper wall bands (`bottom_raised_E`, `_N`). Thin the leaning pillars,
  bolts and floating frames that crowd round the hero in `bottom_raised_E` and `_W`.
- Keep: the dark tinted mood, the chandelier waterfall, the gate.

**Wafer Cliffs** (`fix-b03`):
- Rule 1: S is the cake. Its top tier and candles rise into the strip, bigger: the seats call the cake the best
  single hero of the four biomes, and none of it shows from the top floor. E, W and N: big candy identity pieces
  with different silhouettes and colours (your choice: a giant lollipop, a candy-cane arch, the dispenser's crown).
  - Max waived the 50% top-floor target for the cake's body, not for this rule.
- W3, palette:
  - The primary-colour props (red, green and blue gumballs) "fight the wafer palette". Limit the candy accents to two
    colours besides the wafer, cream and caramel family. Pick them from the cake's blue and the canes' red, or
    justify another pair.
  - The dispenser's three grey bottle bodies (`WCP3_scale_b03_bottom_edge_E`) read as unfinished. Give them a palette
    colour.
  - The untextured flat fills in `WCP3_b03_bottom_close_S` get the tile or a stripe.
- W4: give the hero a lighting moment. The candles' glow is the obvious one, within the light budget (10 lights,
  none with shadows; the phone limit is about 12).
- Keep: the cake tower, the chocolate fountain, the candy canes.

**Glow Circuit** (`fix-b04`):
- **The wall:** set `wallFallback = true` in `ConfigB04`. Max approved this fallback on 2026-12-01, without asking
  again, for a wall that renders too dark; the seats call the wall a "monotone deep blue" with "large flat navy wall
  areas".
- Rule 1: S is the reactor's top ring. It is 44% seen now; make it bigger and brighter. E, W and N: machines with
  different silhouettes (a signal mast, a dock crane, a tower; your choice), each with its own lit colour from the
  palette (the cyan and the yellow windows, plus one more if the palette allows).
  - The seats: "the four sides are hard to tell apart"; "b04_top_level_E and b04_top_level_W have no hero".
- W5: "the yellow windows are all the same pattern". Give the facades two or three window patterns, some unlit. Break
  the navy flats with mid-scale machines, pipes and panels.
- Keep: the stacked reactor tower (the strongest focal point of the set from below), the square fall, the light
  strips.

## Owners (strict)

- `fix-b01`: `gen/Biome01.luau`, `gen/ConfigB01.luau`.
- `fix-b02`: `gen/Biome02.luau`, `gen/ConfigB02.luau`.
- `fix-b03`: `gen/Biome03.luau`, `gen/ConfigB03.luau`.
- `fix-b04`: `gen/Biome04.luau`, `gen/ConfigB04.luau`.

Nobody edits `BiomeBuild.luau` this round, nor any other file (the list in `FIX2_BRIEF.md` holds). If your biome's
lighting preset must change, write the whole preset table to `research/phase3/impl/fix3_<key>_ambience.luau`, and the
world session applies it.

The state before this round is copied in `research/phase3/impl/pre_fix3/`: your reviewer diffs against it.

## Palette and budget

- The palette rules hold:
  - pink hues 330 to 25 degrees at Oklab chroma 0.08 or more belong to Blossom Valley only;
  - no near-black part colours (luminance under 0.07).

  A new colour that is not a palette role goes in your config's `colors`, with a comment.
- The budget: stay under 10,000 instances per biome (2,700 to 3,500 now), and at most 12 lights, none with shadows.
  Use Neon for glow wherever a real light is not needed.

## Compile, do not build

Compile every file you change with `loadstring` in Studio as `IMPL_BRIEF.md` says (studio
`25510f89-6ecb-45ec-a835-bc66a06aa8c9`, Edit; turn HttpEnabled back to what it was). Do not build, change the
place, save or play: the world session builds, checks, measures and captures afterwards. Set your status line to
`-- Status: reviewed, not run (2026-12-02): fix round 3.` and keep the line about what ran before.

## Report (your final message, short)

- Your four compass pieces: what each is, its direction, ring, the height and width inside the strip, and its colour.
- What you did for Rule 2 and for your biome's list, item by item, and what you did not do and why.
- New config keys, your ambience file if any, and anything the world session must do.
