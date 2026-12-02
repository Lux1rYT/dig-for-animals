# Critique of the three swapped-in biome entries (v001, 2026-12-02)

Scope: `entry_b05.json`, `entry_b07.json`, `entry_b09.json` and their notes, judged against `ENTRY_BRIEF.md`, the bible
(rules, neighbours, the "Swapped" cautions), the CP3b design rules, FIX3 Rule 1, the reveal spec and the world rubric.

**How the numbers were made.** The hold camera comes from `Shots.PARAMS` and `Shots.player`: band bottom 0, ceiling
+120, camera at +11.74, 12.07 studs north of the pit centre, pitched 25.4 degrees up, 70-degree field. So the frame
runs from 9.6 below level to 60.4 above, and 51 degrees each side at 16:9 (63 at the ends of the 12-degree pan).
Top-floor sight lines use FIX3 Rule 1: the lowest visible point is +96.3 at ring 128 and +92.4 at ring 160. Colours
are Oklab L and distances from `palette_check.lch` and `palette_check.dist`. Azimuths: N 0, E 90, S 180, W 270; in the
hold frame east is on the left.

**Counts (blocker / major / minor):** Sudsy Springs 0 / 4 / 5. Upside Outback 0 / 6 / 6. Cheddar Moon 0 / 4 / 6.

---

## 5. Sudsy Springs (`entry_b05.json`)

**1. [major] `ceiling`, `lead.look` (colours): the white ceiling outshines the lead, and the crown sits on it.**
- Problem: the lead is a violet tub under a "mostly lilac" foam heap. The ceiling is white tile with white skylights
  and white foam puffs. In a bright biome the lead must be the lightest mass (CP3b rule 5); here it is darker than the
  wall, and the ceiling is the lightest field in the frame.
- Evidence: Oklab L: violet `#8F45D8` 0.558, an accent-hued lilac (`#C9A0F0`) 0.77, mint wall 0.846, white `#F4FAF7`
  0.980. In the hold frame the ceiling fills 32 to 55 degrees up, the middle of the top third. The sight line over the
  crown (+114, 36.5 degrees) lands on the ceiling at about ring 134, among the foam puffs that "gather under it".
  Blossom Valley lost W4 for this (FIX3: make the ceiling "a clear value step darker" than the tree; `ConfigB01`: the
  old ceiling "was lighter than the tree"). A pastel lilac bubble bath is also the young read the panel warned of.
- Fix: make the foam mostly white (cap colour), with lilac only in the shaded undersides of the lobes. Make the ceiling
  the mint wall colour with its tile and the skylights white Neon. Keep ceiling foam out of 150 to 210 degrees.

**2. [major] `floating`, `first_sight`: foam puffs and solid bubbles float loose in mid-air.**
- Problem: "foam puffs within 20 studs of the ceiling: clusters of white balls with flat undersides" and "giant
  bubbles rising slowly from the pools: solid pale-mint balls" are free parts in the air; `first_sight` has them drift.
- Evidence: CP3b rules 6 and 7 ("Nothing floats loose unless the bible says the biome floats"; "nothing moves"). The
  rubric's hard gate: "No floating or buried props (raycast-checked)". This biome does not float.
- Fix: grow each foam puff from the ceiling or a shower pipe (touching it, tagged as hanging). Make the big bubbles
  half-sunk domes on the pools, and rising bubbles particles only.

**3. [major] notes ("Compass hint"), `heroes`: the top floor gets two of the four compass pieces.**
- Problem: the plan is "N the landing, E the biggest shower head, S the foam crown, W the Big Tap's handles if the tap
  moves nearer west, or else a second shower head". The landing is not a piece. A second shower head repeats E's
  shape. The tap is at 225, and moving it to W takes it out of the reveal, where it is the right-hand hero (42 degrees).
- Evidence: FIX3 Rule 1 (a piece within 12 degrees of each direction, at least 14 by 24 studs in the strip, its own
  silhouette and dominant colour, N beside the landing). From the top floor the Bottle Huddle (top +92; the line is
  +96.0 to +92.4 on the shelf) and the Great Plug (top +48; the line is +99.6) do not show at all. Only the crown
  passes (17.5 by about 30 studs). The palette gives few colours (mint wall, white, violet), so they must be planned.
- Fix: keep the tap at SW. S: the white crown with the violet bath bomb. E: the biggest shower head, 24 wide, in a deep
  teal derived from the wall (about `#3F9278`, L 0.60). W: a towel rail on the tile wall (+96 to +118) with a hanging
  violet towel. N: a bath thermometer on a white plaque, lilac tube and violet bulb, beside the landing.

**4. [major] `profile.levels[3]` (Tile wall): an 88-stud bare tile wall, and nothing named west and north.**
- Problem: the main wall is 88 studs of mint tile at ring 160 with an arch relief, two pipes, the tap and six
  portholes. Every named piece stands between east and south-west; from about 250 degrees through north to 60 degrees
  only the landing is named.
- Evidence: the ring-160 wall is about 1,000 studs round, so about 88,000 square studs of tile carry about ten pieces.
  CP3b rule 3 and FIX3 Rule 2: no big bare tile fields on the middle and upper walls; odd-numbered story groups on
  ledges. Crystal Falls, the other main-wall-160 biome, scored W5 1 for "big empty dark tile fields". The drafter's own
  doubt 4.
- Fix: add three wall story groups at +56 to +88 in the W, NW and NE thirds (each: one big towel shelf, two bottle
  racks, a few soap dishes, on ledges) and name them in the profile.

**5. [minor] `backdrop`: the far bathhouse backdrop has nowhere to go.**
- Problem: the tile wall runs from +32 to the ceiling at ring 160, and the entry also has a "steamy white to deep mint"
  backdrop with far domes.
- Evidence: in the shared builder the backdrop is the ring-160 surface itself, "flat colour bands from the last terrace
  to the ceiling" (`BiomeBuild`); Crystal Falls splits it into tiled rock bands and haze bands. With the wall reaching
  the ceiling, the backdrop and its five palette bands never show.
- Fix: say the ring-160 wall is the backdrop ring, and paint the far halls into the arch heads (+100 to +116, backdrop
  bands with dome outlines). That also breaks up the tile field (finding 4).

**6. [minor] palette use (lilac): "lilac" and "pale lilac" have no values, and lilac drifts toward the reserved pink.**
- Evidence: CP3b rule 4 (secondary colours go in config with a comment; never pink: hue 330 to 25 at chroma 0.08 or
  more). A stock lilac (`#C8A2C8`) sits at hue 326, chroma 0.068, four degrees from the band.
- Fix: derive both from the accent's hue (303): lilac about `#D0AAFC` (L 0.80, C 0.12), pale lilac about `#E5D6F9`
  (L 0.90, C 0.05). Write them into the entry.

**7. [minor] `ceiling`, `floating`: the shower heads have no count or size.**
- Evidence: CP3a: Blossom Valley's hanging lanterns "crowd the ceiling" and were "oversized against the avatar", and
  FIX3 halved them. The entry says only "giant round shower heads ... the biggest in the east".
- Fix: state five to seven heads, 10 to 16 studs across (the E compass head 24), each on a 1 to 2 stud pipe, none
  within 20 degrees of the landing.

**8. [minor] `animals`: two animal jokes are already taken.**
- Evidence: Scrubhog (a hedgehog whose spines are brush bristles) repeats Crystal Falls' Quartz Hedgehog (a hedgehog
  with crystal spikes). Soakybara is the signature of the backlog's Capy Swamp (rank 5, "capybaras soaking with oranges
  on their heads").
- Fix: swap the Scrubhog for a non-spiny animal (for example a penguin that came for the hot pools, in a towel), and
  keep Soakybara only if Capy Swamp leaves the backlog.

**9. [minor] set palette (Star Side's new accent): Star Side's aqua nearly matches this wall.**
- Evidence: `#3CF0D8` is 0.056 from `#86E3B8` (hue gap 19). Two accents need 0.10 and "an accent belongs to one
  biome" (ENTRY_BRIEF rule 8), yet Star Side's ore and trims will read as this biome's wall. No rule tests an accent
  against a wall three places away, so the check passes.
- Fix: palette owner: check the aqua on a swatch beside the mint; if they read as one, move the aqua toward blue (hue
  about 200).

**Verdict:** the best reveal of the three (the lead is centred, with a hero at each edge), but fix the ceiling's value,
the loose foam and bubbles, the W and N compass pieces and the bare far wall in the entry before the spec.

---

## 7. Upside Outback (`entry_b07.json`)

**1. [major] `lead.look`, `flow_features[0]`, `profile.note`: the wheel turns.**
- Problem: "facing the pit and turning slowly"; "the windmill's wheel turning slowly"; "the windmill's wheel turns
  where they meet". The notes justify the class partly by it ("turns, which adds motion to the reveal").
- Evidence: CP3b rule 7: "no scripts in the biome: particles only, nothing moves."
- Fix: a still wheel. Delete the three phrases and let the shape carry the read (blades, vane, tower, platform).

**2. [major] `floating`, `flow_features[2]`: frozen birds and loose clouds in mid-air.**
- Problem: "green budgie flocks wheeling", "budgie flocks streaming in long green ribbons", "small white cloud puffs
  drifting under the land".
- Evidence: CP3b rules 6 and 7, and the rubric's floating-props gate. With nothing moving, a ribbon of birds is a field
  of parts stuck in the air: the floating look the panel warned of ("so it does not look like Star Side's floating
  rocks"). Birds as particles need a bird texture, and SlopLab owns assets (no new asset ids).
- Fix: budgies perch (on the vane, fences, the Bottle Tree, the veranda rail). Cloud puffs only where they touch the
  cloud bank or a gum crown. Drop the flock flow feature.

**3. [major] `heroes` (placement): no hero is in the reveal frame.**
- Problem: the Hanging Mesa is at W, the Homestead at E, and the Bottle Tree at N, behind the camera.
- Evidence: from the hold pose the Mesa is 84 degrees right and the Homestead 84 left; the frame reaches 51 degrees
  each side, 63 at the pan's ends. CP3b rule 1: "the two neighbouring heroes sit at its edges, or one in each pan
  end". The notes' frame lists only the wheel, the cliff, the clouds and the sun.
- Fix: hang the Homestead at about 140 degrees and the Bottle Tree at about 220 (ring 110, each 36 degrees off centre).
  Keep the Mesa at W. Finding 5 gives the E and N pieces.

**4. [major] `first_sight`, `profile`, `backdrop`: from the top floor there is no sky, so it reads as a cave roof.**
- Problem: `first_sight` promises "bright blue sky below", but the hanging cliff (+60 to +120 at ring 128) and the far
  plain behind it close the whole top-floor strip.
- Evidence: from the top floor the lowest visible point at ring 128 is +96.3, inside the cliff all round. What shows
  is a sand ceiling with trees hanging from it and a sandstone ring; without sky, hanging trees read as roots. The
  backdrop's "pale upside-down outlines ... along the top" sit behind the far plain (128 to 160, +60 to +120) and can
  never show.
- Fix: cut three or four notches about 40 studs wide in the cliff and the far plain at the diagonals, with the land's
  edge at about +112 there and sky (not far land) on the backdrop behind. That gives a 20-stud window (+92 to +112 at
  ring 160) of horizon and blue from the top floor.

**5. [major] compass (none planned), `heroes` (Hanging Mesa): the S piece is a lattice among gums, the Mesa is wall.**
- Problem: the notes plan no compass pieces. From the top floor the windmill shows only its tower's top 21 studs (+99
  to +120 at ring 104): four legs and braces, mostly air, "among gum trees" whose crowns hang to +96 to +108 around it.
  The wheel (+16 to +72) is out of sight. The Mesa is "a straight-sided sandstone block ... joined to the cliff and the
  ceiling all along", in the cliff's own colour and tile, so from every floor it reads as a bump in the wall.
- Evidence: FIX3 Rule 1 (S the biggest and brightest; at least 14 by 24 studs in the strip and 60% unhidden; each piece
  its own dominant colour, a clear value step from the wall behind). CP3a: thin hanging pieces read as "stray sticks".
  CP3b rule 5: heroes stand above the walls on the value ladder.
- Fix: S a corrugated stock tank, 24 to 28 wide, grey with a green band, on the ground beside the tower's root, with no
  gums from 165 to 195 degrees inside ring 128. W the Mesa with red-earth sides (dig-base family), its pale-sand rim as
  its bottom face, a 4-stud shadow gap where it meets the cliff and vertical runnels (never horizontal strata, which are
  Wafer Cliffs' layers). E the upside-down ute, enlarged, in sky blue. N a windsock mast beside the landing.

**6. [major] set (Star Side's entry): Star Side still has the ocean above it, and its ceiling repeats this one's.**
- Problem: Star Side keeps "Its underside is your ceiling, with the ocean's light leaking through", "Black sky after
  the bright sea", "aqua light leaking through its cracks from the ocean above, and coral roots poking through", and
  "a small gold lump" for an ore that is now aqua. With this entry the planet's underside is Upside Outback's ceiling,
  and its floor is cloud, so a rock ceiling under the clouds makes no sense.
- Evidence: `BIOME_BIBLE.md` lines 42, 509, 511, 513, 551 and Star Side's dig-block line; ENTRY_BRIEF rule 11.
- Fix: rewrite Star Side's ceiling and first sight as "the bottom of the far side's sky: the undersides of white cloud
  banks thinning to an aqua glow at their edge"; its one-liner and position as "after the bright sky"; its "How it
  differs" without "a hole in the bottom of a planet"; the ore as "a small aqua ice lump". Add them to the
  `star_side` texts for `merge_v003.py`.

**7. [minor] `lead.look`, palette use: the lead is the darkest mass in a pale frame, and the obvious fix is worse.**
- Evidence: Oklab L: green blades 0.670, sandstone 0.806, pale-sand cap 0.925, the pale band under the land 0.926,
  cloud white about 1.0. CP3b rule 5 wants the lead lightest. But cream blades (`#FFF6DC`) would sit only 0.047 from
  the pale band behind the hub, while green blades are 0.256 darker than it and 0.135 darker than the cliff: the dark
  silhouette is the stronger read. With "Sun below" lighting the downward faces, the sand ceiling will be the lightest
  field in the top third (Blossom Valley's ceiling problem again).
- Fix: keep the green wheel as the frame's one dark shape and write the exception, with these numbers, into the entry;
  make the tower legs cream so nothing else dark competes; set the ground overhead a step darker (mid sand and red
  earth, about L 0.70 to 0.75).

**8. [minor] `lead.look`: face-on, the wheel hides its vane and reads as a fan or a flower.**
- Evidence: the wheel faces the pit and the vane "points south", straight behind the hub, so from the hold pose the vane
  is hidden. What shows is a radial disc of 18 green blades on a lattice stalk. The outback windmill's silhouette
  (wheel and tail vane on a tower) reads from the side.
- Fix: turn the head about 30 degrees off the pit axis (toward the east) so the vane shows beside the wheel; the wheel
  loses only 13% of its width.

**9. [minor] `ceiling`: the hanging gums risk the "upside-down spinning top" read.**
- Evidence: CP3a on Blossom Valley's hanging pieces: "upside-down spinning tops or stray sticks". A thin trunk hanging
  to a round crown is that silhouette, repeated over the whole top-floor strip.
- Fix: crowns wider than tall and irregular (three or four stepped blocks), two or three branches showing, gums in
  clumps of three with saltbush at their roots, and a stated maximum count.

**10. [minor] `profile.levels[0]` and `[1]`, `not_this`: the shared shell will build the clouds as tiled sandstone.**
- Evidence: `Biome.shell` gives every terrace a cliff in `C.cliff` with our tile and a cap in the cap colour
  (`capThickness` 4). So the cloud bank's pit face (0 to +4) comes out sandstone with a checker and its cap pale sand,
  against "no checker on the clouds". Biome sessions may not edit `BiomeBuild.luau`.
- Fix: in the spec, colour the cloud terraces through `capTop` and a cloud colour key, cover the 4-stud pit face with
  cloud blocks, and ask the world session for an untiled-terrace option if that is not enough.

**11. [minor] `ceiling`, `heroes` (Bottle Tree): the landing is not kept clear.**
- Evidence: the landing hangs at N (+104, rings 64 to 84, 30 wide). Gums hang 12 to 24 studs over rings 64 to 128 with
  no clear zone, and the Bottle Tree hangs "behind the landing" at ring 110, where the deck hides it below about +101.6
  from the top floor. FIX3: the N piece goes "beside the landing"; "keep the rail's line, the landing and the north
  plates clear."
- Fix: no gums, fences or props over 345 to 15 degrees inside ring 90 (the Bottle Tree moves in finding 3).

**12. [minor] set palette: two near-twins among the warm walls.**
- Evidence: the cliff `#EDB27A` is 25.24 degrees of hue from Cheddar Moon's wall, with dL 0.067 (`palette_check` rule
  9 needs 25 within two places): a pass by 0.24 degrees, and the bible notes rules that passed in the model failed on
  rendered pixels. It is also 0.064 from Wafer Cliffs' wall (four places apart, so unchecked); both are soft-tiled tan.
- Fix: palette owner: render the three walls side by side before the bible is rebuilt.

**Verdict:** the idea reads at once in the reveal, but the plan breaks four build rules (motion, floating, reveal
heroes, compass) and hides its sky from the top floor; rework the layout before the spec.

---

## 9. Cheddar Moon (`entry_b09.json`)

**1. [major] `lead.look` (colour): the wedge is the wall's yellow, standing 8 studs in front of it.**
- Problem: the lower half of the lead merges with the hole wall.
- Evidence: the notes: "The wedge is the wall's yellow too". From the hold pose the wall's top is 20.5 degrees up and
  the wedge runs from 1.7 below level to 39 above, so its lower half, and the whole low east end of the slope, is
  yellow on yellow; only the part above 20.5 degrees has dark sky behind it. Without the lower slope the triangle reads
  as a yellow spike, not a wedge. CP3b rule 5: in a bright biome the lead is the lightest mass, and phones below
  quality 4 have no shadows to separate it.
- Fix: give the wedge's triangle face the cap cream `#FFF0B3` (L 0.953, 0.08 over the wall's 0.873), keep the rind
  band, and put the wall's biggest dark holes between 150 and 210 degrees so the lower slope has shadow behind it.

**2. [major] compass (notes), `lead.look`: the S piece is a 13-stud triangle 24 degrees off south.**
- Problem: the tall end is at x = -50, which is azimuth 204 (FIX3: within 12 degrees of 180). Above the top floor's
  sight line (+98.4 at ring 110) the 45-degree tip shows a triangle about 13.6 studs tall and 13 wide (needs 14 by 24).
  The notes' pieces are "S wedge tip, E Big Stretch lump, W Hole Hotel top, NE telescope": NE is 45 degrees off N, and
  S, E and W are all cheese yellow (each needs its own dominant colour). The Hole Hotel (top +108 on the rim) shows only
  12.7 to 14.6 studs over the line.
- Evidence: FIX3 Rule 1 (size, position, colour, "S is the biggest and brightest").
- Fix: shift the wedge east so its tall end sits at about 188 degrees, end it in a flat-topped block about 26 wide
  (+96 to +114), steepen the slope to about 55 degrees so the foot stays inside ring 128, and set `lead.angle` to the
  wedge's middle (about 172). N becomes the telescope at about 10 degrees beside the landing (sky blue); E and W come
  from finding 3.

**3. [major] `heroes` (placement): no hero is in the reveal frame.**
- Evidence: the Big Stretch (E) and the Hole Hotel (W) are 85 degrees off the hold's centre, and the telescope (NE) is
  behind the camera; the frame reaches 51 degrees each side, 63 at the pan's ends. CP3b rule 1. The notes' frame covers
  only the wedge. The four floor-to-ceiling cheese strings have no positions, and one in front of the wedge would cut it.
- Fix: put the Big Stretch at about 140 and the Hole Hotel at about 220 on the rim (37 degrees off centre). Add E and
  W rim pieces for the compass (for example E a rind-brown stack of mouse houses, W a tall moonglow lantern post in
  blue and white Neon). Keep the four strings outside 140 to 220 degrees.

**4. [major] set (Void Isles' entry): Void Isles still hangs under "cloud banks".**
- Evidence: Void Isles' first sight "The warm underside of the cloud banks above", ceiling "The warm glowing underside
  of the cloud banks above, thinning into a starfield", and "lit from above by warm cloud banks" (`BIOME_BIBLE.md`
  lines 638, 677, 693) describe Nebula Nest's cream clouds. Above it now is this biome's crater floor of cream rind.
- Fix: rewrite them as "the cheese moon's underside: dusty rind with round holes glowing warm yellow, thinning into a
  starfield at the edge", and add the three lines to the texts for `merge_v003.py`.

**5. [minor] `profile.levels[1]` (alcoves), `animals`: no animal spot shows from the middle floor up.**
- Evidence: alcoves at +20, +36 and +52 on the ring-128 wall and four spots on the crater floor (+8). From the middle
  floor (+60) the lowest visible point at ring 128 is +52.3, so for about the upper 45% of the dig no spot is in view.
  The bible spreads spots "so at any depth some are just above eye level". Ember Core shares the flaw (wall +12 to
  +60). The entry never says how many alcoves there are.
- Fix: move three or four spots up: two in the Hole Hotel's flats (+76, +92), one on the telescope's stand, one in a
  deep hole of a ceiling lump (+104). State the total (8 to 12).

**6. [minor] `backdrop`, `ceiling`: the space navies are near-black and will have to be lifted.**
- Evidence: backdrop bands 1 to 3 have luminance 0.007, 0.016 and 0.038, and the ceiling holes are "dark navy" discs
  (CP3b rule 4: no part colours under 0.07). Glow Circuit had to lift its bible backdrop (`#0A1022`) to (52, 76, 124),
  luminance 0.074 (`ConfigB04` `sky1`). The notes' "0.19 to 0.57 backdrop" contrast will not survive that.
- Fix: plan the sky with lifted navies (band 1 about `#3E4686`, luminance 0.071; the hole discs the same) and check
  the wedge and the strings against them now.

**7. [minor] `ceiling`, `profile.levels[2]`: the text puts the player inside and on top of the moon at once.**
- Evidence: the ceiling is "the moon's crust seen from inside", but the rim at +64 is "the moon's cratered top under
  the open dark sky", and the crater floor (+8) is rind with craters, which belong on an outer surface.
- Fix: pick inside: the gallery is a giant hole in a hollow moon, the rim a ledge, the dark band space seen through the
  broken side; craters become round dimples.

**8. [minor] `animals`, `dig_blocks`: three echoes of nearby biomes.**
- Evidence: Star Side, right above, has a Moon Base, a moon buggy, crater slabs and a Crater Bunny "in a tiny bubble
  helmet"; this biome's Moon Mouse wears "an open round space helmet". Rim Gecko (runs on any rim, even the ceiling)
  repeats Glow Circuit's Glowline Gecko ("sticks to any wall"). Rind Gem ("a round hole, a sky-blue gem sitting in it")
  repeats Sudsy Springs' Fizz Gem ("one round violet gem in the middle").
- Fix: ask Star Side's owner to rename the Moon Base (for example Asteroid Base) and drop the bunny's helmet, since the
  Moon Mouse is already built; swap the gecko for another animal; make the Rind Gem a blue vein through the rind.

**9. [minor] set palette (Star Side's glow): Star Side's glow is still this wall's colour.**
- Evidence: Star Side's accent moved from yellow to aqua; the old accent was 0.021 from this wall. Its glow `#FFC233`
  (rocket engine, light column) stays, 0.031 from `#FFCF3F` (hue gap 6). No rule tests a glow against a neighbour's
  wall, so the check passes.
- Fix: palette owner: move Star Side's glow toward the new aqua or a warm white.

**10. [minor] `prop_kit`, `animals`: a few details read young.**
- Evidence: "washing line with tiny socks", cream balconies and the nursery-rhyme cow push the mouse village toward a
  picture book; the panel marked Pillow Clouds and Toybox Jumble down for feeling "babyish to 10-14s".
- Fix: keep the mouse houses but dress them as a moon colony (antenna masts, blue helmets on hooks, small rope
  winches) instead of socks and balconies.

**Verdict:** kids will shout "cheese", but the lead does not read yet (the wall's yellow, a small tip off south, no
heroes beside it); recolour and reshape the wedge and move two heroes into the frame before the spec.

---

## Decisions and fixes (world session, 2026-12-02)

Each drafter revised its entry to v002 (notes: `notes_b0N.md`, section "v002 changes"). The colour findings were
the palette owner's (the world session).

**Sudsy Springs:** all of 1-8 applied as proposed.
- The foam is mostly white, with lilac only in the shaded undersides. The ceiling is mint tile with white Neon
  skylights. There is no ceiling foam from 150 to 210 degrees.
- Foam grows from the ceiling or the pipes, and the bubbles are half-sunk domes.
- Compass pieces: S crown, E teal shower head, W towel rail, N bath thermometer.
- Three wall story groups.
- The far halls are painted in the arch heads.
- Lilac `#D0AAFC` and pale lilac `#E5D6F9`.
- Five to seven shower heads.
- Sauna Penguin and Bathrobe Bear replace the Scrubhog and the Soakybara.
- 9 (palette): Star Side's aqua moved to `#00F5E4`. It is still 0.07 from this wall: no colour can be 0.10 from the
  mint and 0.20 from both of Star Side's neighbouring accents. It stays on the rendered-check list.

**Upside Outback:** 1-5 and 7-11 applied.
- The wheel is still.
- Budgies perch.
- The Homestead and Bottle Tree are in the reveal.
- Four sky notches.
- Compass pieces: S stock tank, W red-earth Mesa, E green ute, N windsock.
- The green wheel is written in as the one dark shape.
- The gums are clumped.
- The clouds are untiled.
- The landing is kept clear.
- Departures by the drafter:
  - the head turns 55 degrees, not 30, because at 30 the vane stays hidden;
  - the ute is green, not white, because white was only 0.10 from the tank.
- Stilt Emu replaces Cloud Joey (which overlapped the built Kangaroo's joey).
- 6 (Star Side's text) is in `merge_v003.py`: the ceiling is now the undersides of the far side's cloud banks.
- 12 (palette): the wall moved to `#EEA67C` (hue 51). It is now 38 degrees from Cheddar Moon's wall and 0.09 from
  Wafer Cliffs' wall.

**Cheddar Moon:** 1-3, 5, 7, 8 and 10 applied.
- The wedge has a cream face. Its tall end is at 188 degrees, with a 26-wide top block, a 55-degree slope and
  `lead.angle` 172.
- Big Stretch and Hole Hotel are in the reveal.
- Compass pieces: E mouse-house stack, W lantern post, N Cheese Crane. The crane replaces the Mouse Telescope: the
  name check found the picture book "Moon Mouse" with a mouse at a telescope.
- 11 animal spots up to the ceiling.
- A hollow moon.
- Peek Puffin replaces Rim Gecko, and the Sky Vein ore replaces Rind Gem.
- Moon-colony dressing; Swiss Moo replaces Holey Cow.
- 4 (Void Isles' text) is in `merge_v003.py`: the ceiling is the cheese moon's underside.
- 6 (palette): the backdrop was lifted off near-black (band 1 `#3E4686`, luminance 0.071).
- 9 (palette): Star Side's glow moved from amber to aqua `#33E8FF`.
- Star Side's Moon Base became Asteroid Base, and its Crater Bunny loses the bubble helmet (the built Moon Mouse wears
  one).

`palette_check.py` finds 0 problems with every change, in the model.
