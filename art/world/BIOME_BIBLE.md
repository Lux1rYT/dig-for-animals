# Biome bible: Dig for Animals, the Vertical Biome World (CP1, v002)

Date: 2026-11-27. Follows `art/WORLD_BRIEF.md` section 8. Status: **Biomes 1 and 2 are built (Phase 2, 2026-11-30); their entries below carry an "As built" note where the build differs from the plan.** Max took the CP1 decisions on 2026-11-30 (first note below). The three swapped-in biomes still need full entries, and names and themes still wait for the reference frames (Max, 2026-11-30: build biomes 1 and 2 without them; anything too close to the reference game is redone once the frames arrive).

**Max's decisions at CP1 (2026-11-30).** The pit is round, radius 64. Biome height is 128 studs. Each player digs on an own floor across the whole pit. The launch set takes the panel's three swaps: Sudsy Springs for Giant's Garden (biome 5), Upside Outback for Jelly Sea (biome 7) and Cheddar Moon for Nebula Nest (biome 9). Lead landmarks of about 100 studs stand. The three new biomes have no full entry yet (section 4 has their look, two colours and three landmarks). Until those are written, checked for colour and names, and compared with the reference frames, sections 1 to 3 still show the earlier ten, and biomes 5, 7 and 9 below are the ones being replaced. Biomes 1 to 4, the first to be built, do not change.

**v002, after the CP1 council.** The order, every palette, the lead landmarks, several names and the cross-sections changed. v001 is kept in `versions/`. What changed and why is in `WORLD_DESIGN.md`, section 14.

**Reference frames still missing.** Images 3 to 5 of the brief (the reference game's hub and its 21 zones) were never in `art/refs/world/`. So no biome, landmark or name here has been compared with that game. The brief says to stop when an image is missing, and the council's Skeptic agreed: **please do not approve biome names or themes until the frames are checked.** Sizes, the order logic and the style can be decided without them.

**Heights** assume a band height of 128 studs (120 open, 8 for the trim band). Max chose 128 on 2026-11-30 (with 192 every height would be multiplied by 1.5). Cliffs stand only on the rings 64, 96, 128 and 160 studs from the pit centre, where our tile fits the 24 sides exactly and closes round the ring by itself (measured at 64 and 160).

**First sight rule (measured).** A digging player sees only what is above their floor. When they enter a band, they see the biome above, the trim band, the top of this biome's backdrop, its lead landmark's top, and anything hanging within about 20 studs of the ceiling (88% of the hanging stand-ins were in view; slabs floating 30 or more studs below the ceiling were not seen at all). So every biome must have: a ceiling treatment, things hanging within 20 studs of it, and a lead landmark that reaches it.

**One lead landmark per biome.** It is about 96 to 108 studs tall at band height 128 and reaches up to just under the ceiling, at least 1.5 times the next tallest landmark (full-height flow features such as Crystal Falls' pillars, waterfalls or kelp are thin connectors and are not counted); the other three landmarks are 40 to 64 studs. This goes beyond the brief's 30 to 80 studs on purpose (worldbuilding skill: the hero is at least 1.5 times anything else). With band height 192 the lead would be about 160 studs.

**The checker is modelled, not hand-picked.** Each wall has one colour; our tile darkens every other square by 15% (soft tile, bright walls; 11.5% before the rendered check) or 26% (strong tile, mid and dark walls). The second shade in each palette is computed from that, and every wall passes a minimum step. The strong tile on dark walls was checked in Studio (screenshot `WCP1_swatch_dark_biomes_close_v001.jpg`); all ten real palettes are shown in Studio in `WCP1_palette_walls_left_v4.jpg` and `WCP1_palette_walls_right_v4.jpg`.

**Names.** The brief's names were working titles. Where I kept one, an alternative is given. New this time: Neon Grid is close to a well-known film look, so I propose **Glow Circuit**; the ores Rainbow Quartz and Star Chip became Glimmer Shard and Comet Nugget, the animals Tea Panda and Jelly Cub became Origami Chick and Jam Hippo, and the Forge Spire landmark was removed, all because they were close to existing characters or items.

**Where a lead landmark can stand (checked).** A band has 120 studs of open height, so a lead of about 100 studs must start within about 16 studs of the band's bottom: on the lowest terrace, the sea bed, a low island, or hanging from the ceiling (Ember Core's crucible). Five leads in the first v002 draft stood on terraces too high for that; they were moved.

**Animal spots are spread over the height (second council).** The brief asks for 8 to 12 animal spots per biome on lower terraces and in alcoves. Spots only on the lowest terrace are below a digger's eye line for most of the band, so each biome puts about four on its lowest terrace (seen close up at the end of the band) and four to eight in alcoves of its main wall at three heights (or on islands at several heights in Star Side and Void Isles), so at any depth some are just above eye level.

**Lead landmarks differ in silhouette class (second council: six of ten were towers).** Canopy, hanging chandelier, stepped mound, stacked rings, diagonal, hanging bowl, arch, tower, round cluster, spiral: only Star Side's rocket is a tower. Two hang from the ceiling (Crystal Falls, Ember Core), which also makes them the first thing a digger sees.

**Name check (web searches, 2026-11-27).** Two agents checked 63 place and item names and all 50 animals against existing games, films, shows and brands. Everything rated high or medium was renamed or changed: the ores Void Shard, Blue Pearl, Sky Drop and Sun Seed; the landmarks Coral Castle and Lollipop Grove, and the Prism Spire (a flow feature now falls through the Glimmer Crown instead); the biome Sugar Stacks (a slot-machine title); 17 animals; and Cinder Newt kept its name with a new look (ember freckles). Several of the 17 animals matched pets in the Roblox animal game Catch And Tame, a genre neighbour worth watching. A second pass (one agent, web searches, 2026-11-27) checked the 31 replacement names: 27 were clear and four were still too close to something, so they were renamed again: Crystal Chandelier (an item in Terraria) is now the Glimmer Crown, Square Pops (lollipop products) the Checker Lollies, Broken Stair (one letter from Brokenstar, a villain in the Warriors cat books, and an idiom) the Tumbledown Steps, and Mood Jelly (a Bliss product line) the Huetide Jelly. I searched each new name once and found nothing. The records are `research/name_check_v001.json` (first pass) and `research/name_recheck_v001.json` (second pass).

**Reference image 12 (2026-11-29).** Max's picture of the world as a layered block shows these ten biomes, by these names and in this order, with a square pit. It does not show the panel's three swaps (section 4). The colours on its strata follow this bible's chain. `screens/cp1/WCP1_strata_look_full.jpg` is the same view built in Studio from this bible's colours and the world's real sizes. Nothing in this bible changes with the pit's shape except where a profile says "ring": on a square pit a ring is a square band at the same distance from the pit wall.

## 1. The launch set and its order

| # | Biome | Brief's title | Key | Main wall | Lead landmark | One line |
|---|---|---|---|---|---|---|
| 1 | **Blossom Valley** | Blossom Valley (kept; alternative: Petal Steps) | bright, warm | 128 | Great Blossom Tree (108, canopy) | A sunny garden valley of blush-stone terraces where every tree is in bloom and lanterns hang in the air. |
| 2 | **Crystal Falls** | Crystal Falls (kept; alternative: Prism Falls) | dark, cool | 160 | Glimmer Crown (96, hanging) | A cool, dark cavern forest where giant pastel crystals grow from floor to ceiling and the water glows. |
| 3 | **Wafer Cliffs** | Candy (renamed twice: 'Sugar Stacks' is the title of a slot-machine game) | bright, warm | 96 | Layer Cake Tower (110, stepped mound) | A bakery canyon: a tall wall of stacked wafer and cake layers, icing dripping off every ledge, chocolate running down. |
| 4 | **Glow Circuit** | Neon Grid (renamed: the brief's name and look are close to a well-known film) | dark, cool | 128 | Ring Reactor (108, stacked rings) | A buried toy machine city of chunky dark blocks, with lit windows, screens and humming lights. |
| 5 | **Giant's Garden** | new (from the brief's starting points) | bright, cool | 160 | Leaning Sunflowers (104, diagonal) | You are tiny under a giant's vegetable patch: roots and carrots hang from the ceiling and giant garden things lean and tip all around. |
| 6 | **Ember Core** | Lava Wasteland | dark, neutral | 96 | Great Crucible (100, hanging bowl) | The middle of the planet: black rock, a ring of lava, and a giant crucible hanging from the ceiling, pouring. |
| 7 | **Jelly Sea** | new (from the brief's starting points) | bright, cool | open | Kelp Cathedral (104, arch) | The ocean on the far side of the planet, seen from inside with no water to swim in: jellyfish drift up like lanterns and kelp reaches a rippling ceiling of light. |
| 8 | **Star Side** | Space | dark (black sky, dark blue rock) | floating | Launch Rocket (104, tower (the only one)) | You have dug out through the bottom of the planet. Its underside is your ceiling, with the ocean's light leaking through; below it, asteroids, a ring station and a rocket hang in open space. |
| 9 | **Nebula Nest** | new (replaces Pillow Clouds after the council; see section 4) | bright, warm | 128 | Star Egg Clutch (100, round cluster) | Past the planet, before the void: a warm star nursery where baby stars hatch from giant glowing eggs on banks of cream cloud. |
| 10 | **Void Isles** | Void Isles (kept; alternative: Hush Isles) | dark, cool | floating | Tumbledown Steps (104, spiral) | The end of the dig: small dark islands floating in a purple sea of stars, with tall silent obelisks and a tower far away. |

### Why this order

- **Brightness alternates at every border:** bright, dark, bright, dark, bright, dark, bright, dark, bright, dark. The smallest brightness step between neighbours is 0.32 in Oklab lightness (Jelly Sea to Star Side).
- **No three warm or three cool biomes in a row.** The first council found cool runs at 4-5-6 and 8-9-10 in v001; they are gone. Two cool pairs remain (Glow Circuit and Giant's Garden, Jelly Sea and Star Side): strict warm and cool alternation is not possible with these themes, so brightness alternates instead, which the vault allows "where the theme allows".
- **The story is kept and made literal:** you dig down to Ember Core (the planet's core), then through the far side of the planet, which is an ocean (Jelly Sea), then out through the planet's underside into open space (Star Side), past a star nursery (Nebula Nest), to the end (Void Isles).
- **Glow Circuit (the brief's Neon Grid) moved up one place** (fourth instead of fifth) so a bright biome sits between it and Ember Core; **Jelly Sea** sits between the core and space as the far side's ocean, which removes the weak dark-to-dark border Ember Core to Star Side that two seats flagged.
- **Shape language changes at every border:** horizontal tiers, tall facets, vertical stacks, a grid, tilted giant objects, jagged steps, swaying kelp, floating rocks, soft solid banks, scattered flat islands.
- **The main wall stands at a different depth in neighbours** (rings 128, 160, 96, 128, 160, 96, open, floating, 128, floating), so neighbouring cross-sections never match.

### The colour chain

![The chain strip](biome_chain_strip_v002.png)

One column per biome, top to bottom as in the world: backdrop bands, cap, the wall with our tile's dark square (computed), the dig floor with its ore, the accent, the glow. The same palettes on real walls in Studio: `screens/cp1/WCP1_palette_walls_left_v4.jpg` and `_right_v4.jpg`.

## 2. The biomes

### 1. Blossom Valley

*A sunny garden valley of blush-stone terraces where every tree is in bloom and lanterns hang in the air.*

- **Position:** 1 of 10. The first biome under the surface, so every new player sees it. The friendliest and the only pink one.
- **Shape language:** Horizontal tiers: wide, low, layered. Stacked roofs, long terraces, long bridges; the lead tree's crowns are rounded blocky clumps.
- **First sight** (at the top of the band): Pink blossom crowns spread under the ceiling with strings of paper lanterns hanging from them; the top crown of the Great Blossom Tree and the pagoda's roof tips across the pit.

**Palette**

| Role | Hex |
|---|---|
| Wall (part colour) and tile | `#E6A9B6`, soft tile |
| Tile's dark square (computed) | `#C4909B` |
| Cap | `#B0DE96` |
| Accent (owned by this biome) | `#F2286E` |
| Glow | `#FFC65A`; Neon part colour `#80632D` (x0.5), renders as `#E68F00` (measured) |
| Backdrop bands, top first | `#FFF1CF`, `#FFE0B0`, `#FBC3A8`, `#E7A0B4`, `#B584B8` |

**Dig blocks** (for the scripting session): base `#796266`, alternate `#675357` (computed), special ore **Petal Jade** `#7EE0B0` (as Neon: part colour `#529272`, renders as `#44FEBF`, measured): a dusty mauve block with square mint gems set in a flower shape. The floor is at least 0.10 away from the wall in Oklab, so the player always sees where wall ends and floor begins.

**Cross-section** (heights in studs above the bottom of a 128-stud band; main wall: 128)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Lower terrace | +8 | 64 – 96 | turquoise ponds, footbridges, stone lanterns, animal spots |
| Middle terrace | +36 | 96 – 128 | blossom orchard, tea tables, banner poles |
| Back wall | +36 to +88 | at 128 | 52 studs of blush-stone cliff: three waterfalls, carved stairs, vine curtains, round windows; animal alcoves at three heights |
| Balcony | +88 | 128 – 160 | three landmarks; the lead tree rises from the lower terrace through the gap between the terraces |

The classic amphitheatre the other biomes depart from.

**As built (Phase 2, 2026-11-30):** The three landmarks stand on the middle terrace (Lantern Pagoda at 55 degrees, Moon Bridge Gate at 125, Waterwheel House at 290), not on the balcony: the balcony has 32 studs under the ceiling and they are 35 to 56 tall. The balcony carries blossom trees, bamboo fences and lanterns in front of the backdrop. The Great Blossom Tree stands at 190 degrees, 86 studs out, its crowns kept 66 studs or more from the pit's axis. Waterfalls at 90, 235 and 290 degrees; the waterwheel does not turn (no scripts). Kit: 13 models (three sizes of blossom tree, stone lantern, footbridge, pond, bamboo fence, tea table, banner pole, boulder stack, stepping stones, flower patch, cloud). After the CP2 picture review: the ceiling has our soft tile and is a step darker than the walls; a configured 14 blossom crowns (was 20; 10 are placed, the keep-out zones skip the rest) with clear sky round the lead tree's top, and no branch bars between them; no ceiling lantern hangs more than 14 studs, so they all clear the top dig floor (one lantern of the lead tree hangs on a 16-stud string); the Moon Bridge Gate's rail posts are dark red, not the accent pink. After the council: the landing's underside carries the tile and a glowing edge. 1,865 parts, 2,304 instances, 5 point lights (4 on landmarks, 1 at the landing), 16 particle emitters (final build). Phase 3 (2026-12-01, Max's decisions on the CP2 fixes): the lower terrace drops from +12 to +8 for the close view; the cap is the calmer #B0DE96 so the lead is the lightest mass; the lead tree's flat crowns become rounded clumps; places, ceiling and first sight as in research/phase3/fix_b01_b02_spec_v002.md.

**Landmarks**

- **Lead: Great Blossom Tree** (about 108 studs, canopy): a short thick trunk from the lower terrace and five rounded blocky clumps of pink blossom: a wide low clump, a mid clump, two side lobes and a deep stepped dome that rises just under the ceiling
- **Lantern Pagoda** (about 60 studs): five stacked square roofs, each smaller than the one below, a lantern at every corner
- **Moon Bridge Gate** (about 50 studs): a stepped arch bridge between two rock towers, with a round moon window under it
- **Waterwheel House** (about 45 studs): a small mill with a slow blocky wheel under the west waterfall

**Prop kit:** small blossom tree; stone lantern; arched footbridge; pond slab with lily pads; bamboo fence piece; tea table with cushions; banner pole; mossy boulder stack; paper lantern string; stepping stones.

**Flow features:** three waterfalls from the balcony lip to the ponds; one curtain of flowering vines the full height of the back wall.

**Floating and hanging:** paper lanterns on strings within 20 studs of the ceiling; slow swirls of flat pink petals; two or three small cloud blocks.

**Ceiling:** Clustered by place: one big lantern in each place's own shape, blossom puffs and paper lanterns, all paler than the lead; warm sky panels between them.

**Backdrop:** Cream to peach to mauve bands with stepped mountain silhouettes and two far pagoda outlines.

**Ambience:** starts from the vault recipe "Golden hour". Tuned by eye on the built biome (2026-11-30): no global shadows (the shells cast none, so the hub's shadows would fall through the pit), the sun straight overhead, a high warm ambient light (232, 214, 208) that carries the walls, golden haze. Particles: falling petals; lantern sparkle near the landmarks.

**Animals that could live here** (ideas only, no models)

- **Petal Koi**: a pond fish with blossom-shaped scales that hops from pool to pool
- **Origami Chick**: a chick that looks folded from pink paper and unfolds when it flaps
- **Bonsai Fawn**: a fawn with two tiny bonsai pines for antlers
- **Paperglow Moth**: a round moth with a glowing paper belly
- **Terrace Turtle**: a turtle with a tiny terraced rock garden and a stone lantern on its shell

**Not this:** no realistic curved roofs or thin detail; no dragons, warriors or temple guardians; no dark shrine mood.

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): Ours is a wall of terraces seen from below, with a blossom ceiling and a lead tree that reaches it; the landmark set and the animals are our own.

### 2. Crystal Falls

*A cool, dark cavern forest where giant pastel crystals grow from floor to ceiling and the water glows.*

- **Position:** 2 of 10. The first dark biome. After the blush valley the drop in brightness and the switch to teal make the border obvious.
- **Shape language:** Tall, thin and faceted: free-standing pillars, shards, long falls. Mysterious, never scary.
- **First sight** (at the top of the band): The body of the Glimmer Crown and glowing crystal clusters hanging from a dark leaf ceiling, and the tips of four crystal pillars.

**Palette**

| Role | Hex |
|---|---|
| Wall (part colour) and tile | `#1C5A55`, strong tile |
| Tile's dark square (computed) | `#15433F` |
| Cap | `#2FA88E` |
| Accent (owned by this biome) | `#C9A6FF` |
| Glow | `#4CF0B8`; Neon part colour `#319C78` (x0.65), renders as `#00FFD1` (measured) |
| Backdrop bands, top first | `#B9A8EC`, `#6E93B4`, `#2C7480`, `#18525E`, `#0E3640` |

**Dig blocks** (for the scripting session): base `#293836`, alternate `#1E2928` (computed), special ore **Glimmer Shard** `#C9A6FF` (as Neon: part colour `#836CA6`, renders as `#E6A7FF`, measured): a dark teal block with a lilac crystal corner that glows faintly. The floor is at least 0.10 away from the wall in Oklab, so the player always sees where wall ends and floor begins.

**Cross-section** (heights in studs above the bottom of a 128-stud band; main wall: 160)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Wide lower terrace | +8 | 64 – 128 | glowing pools, a flower meadow, crystal clusters, animal spots |
| Pillars | +8 to the ceiling | at 96 to 140 | four free-standing crystal pillars, 112 studs tall |
| Upper shelf | +64 | 128 – 160 | the crystal forest and three landmarks |
| Back wall | +64 to the ceiling | at 160 | 56 studs of dark teal rock with crystal veins and three glowing waterfalls; animal alcoves at three heights |

The deepest cavern in the world: the main wall is at the far ring, so the free-standing pillars stand in open air and are in view from the first second to the last.

**As built (Phase 2, 2026-11-30):** The Crystal Organ (about 64 studs, 67 with its glowing tip) stands on the lower terrace against the wall on ring 128 at 330 degrees: the shelf has 56 studs under the ceiling. Twin Falls Arch (255 degrees) and Geode Hall (90) stand on the shelf. The far wall is rock with our tile for its lower 36 studs and two haze bands above (the five backdrop bands, top first), with spire silhouettes on the haze. Two waterfalls at 45 and 195 degrees; the third runs under the Twin Falls Arch and over the shelf's lip in two falls. The Glimmer Crown hangs at 165 degrees, 104 studs out, over a glowing pool; a see-through shaft of light runs through its strands. Pillars at 30, 112, 214 and 287 degrees, 106 to 112 studs out, in four thicknesses (0.85 to 1.12 of the base). The organ does not light up pipe by pipe and the dragonflies hang still (no scripts). Kit: 11 models (two crystal clusters, teal fern, glow-flower patch, pool with lily pads and rim stones, crystal lantern, reed perch, stepping crystals, two teal trees, dragonfly); hanging crystals are built by the ceiling pass. After the CP2 picture review: no near-black colours (rock, trunks, alcove recesses and the trim lightened) except the nameplate plates (10, 34, 40), which still render black; the ceiling has our strong tile; the falls use a dimmer Neon so they keep a shape, and start under a light rock lip with foam; the Glimmer Crown hangs on thick pale chains with glowing links, has diamond jewels and four spires on its band; the wall crystals grow from rock sockets. After the council: the landing's underside carries the tile and a glowing edge. 2,465 parts, 3,006 instances, 5 point lights (4 on landmarks, 1 at the landing), 19 particle emitters (final build).

**Landmarks**

- **Lead: Glimmer Crown** (about 96 studs, hanging): a giant upside-down crown of crystal blocks hanging from the ceiling on three chains; its body is 40 studs across and its crystal strands hang 96 studs down, ending just above the lower terrace
- **Twin Falls Arch** (about 50 studs): a rock arch with a waterfall on each side and a pool under it
- **Geode Hall** (about 45 studs): a giant cracked geode, dark outside, lilac crystals inside
- **Crystal Organ** (about 60 studs): a row of crystal pipes of stepped heights that light up one after another

**Prop kit:** crystal cluster, small; crystal cluster, large; teal fern; glow-flower patch; lily pad; crystal lantern; hanging crystal; pond rim stones; reed perch; stepping crystal.

**Flow features:** four full-height crystal pillars; three glowing waterfalls down the back wall; one beam of light falling through the Glimmer Crown's strands.

**Floating and hanging:** glowing dragonflies on slow loops; small crystal shards turning within 20 studs of the ceiling; sparkle motes over the pools.

**Ceiling:** Dark teal leaf slabs with clusters of glowing crystals hanging 10 to 20 studs down.

**Backdrop:** Lilac at the top to deep teal at the bottom, with far crystal silhouettes and a thin glowing waterline.

**Ambience:** starts from the vault recipe "Crystal cave". Tuned by eye on the built biome (2026-11-30): no global shadows, the sun straight overhead, a high and nearly neutral ambient light (150, 168, 188) so the pastel crystals keep their colours; the walls stay dark by their own colour; glow comes from Neon water and crystals. Particles: sparkles over water; slow drifting motes.

**Animals that could live here** (ideas only, no models)

- **Prism Dragonfly**: a dragonfly whose wings are four thin crystal slabs
- **Geode Snail**: plain grey shell outside, sparkling crystals inside
- **Glimmer Newt**: a newt with a glowing stripe that likes waterfalls
- **Quartz Hedgehog**: a hedgehog with pastel crystal spikes
- **Chime Bat**: a small bat whose ears ring like glass

**Not this:** no pink-dominant walls (pink is Blossom Valley's); no smooth organic crystal shapes; no gloom: it must stay readable on a phone.

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): Ours is dark teal with free-standing full-height pillars and a hanging-crystal ceiling; the reference game's crystal zone was not seen.

### 3. Wafer Cliffs

*A bakery canyon: a tall wall of stacked wafer and cake layers, icing dripping off every ledge, chocolate running down.*

- **Position:** 3 of 10. Bright again after the dark crystals; cream and caramel with candy-blue sweets, not pink.
- **Shape language:** Vertical stacks: tall narrow towers of layers, candy-cane pillars, stacked macaroon columns. Round-cornered and silly.
- **First sight** (at the top of the band): The three candle flames of the Layer Cake Tower, a sponge ceiling with icing pours in clusters, and the crooks of tall candy canes hooking the ceiling.

**Palette**

| Role | Hex |
|---|---|
| Wall (part colour) and tile | `#F3CC8E`, soft tile |
| Tile's dark square (computed) | `#CFAD79` |
| Cap | `#F3E6D4` |
| Accent (owned by this biome) | `#2F7BFF` |
| Glow | `#9A5CFF`; Neon part colour `#643CA6` (x0.65), renders as `#9D0CFF` (measured) |
| Backdrop bands, top first | `#FFF8E8`, `#FFEBC8`, `#FFD9A8`, `#F5BE8A`, `#D99A6A` |

**Dig blocks** (for the scripting session): base `#916F59`, alternate `#7B5E4C` (computed), special ore **Cobalt Candy** `#2F7BFF` (as Neon: part colour `#2662CC`, renders as `#0194FE`, measured): a caramel block with a square of blue rock candy pressed into it. The floor is at least 0.10 away from the wall in Oklab, so the player always sees where wall ends and floor begins.

**Cross-section** (heights in studs above the bottom of a 128-stud band; main wall: 96)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Lower terrace | +8 | 64 – 96 | gumdrop garden, a chocolate stream, animal spots |
| Cake wall | +8 to +72 | at 96 | 64 studs of stacked wafer and cake layers close to the pit, with icing drips at every layer, biscuit doors and three chocolate falls; animal alcoves at three heights |
| High plateau | +72 | 96 – 160 | the landmarks, like decorations on top of a cake |

The tallest, closest wall in the world: a layer cake seen from the inside. The uneven lip of every layer is dripping icing, so the style rule and the theme are the same thing. Changed 2026-12-01 with Max's OK: the plateau at +72 (48 studs under the ceiling) so its landmarks fit.

**Landmarks**

- **Lead: Layer Cake Tower** (about 110 studs, stepped mound): five cake tiers rising from the lower terrace in front of the cake wall, white and candy blue in turn, a 24-stud top tier with three tall candles whose flames sit just under the ceiling: a stepped mound, not a tower
- **Sweet Dispenser** (about 44 studs): a giant blocky sweet machine with an open cage full of blue and cream blocks
- **Chocolate Fountain** (about 44 studs): three stacked trays with chocolate falling from one to the next and over the cake wall
- **Checker Lollies** (about 44 studs): three giant checkered lollipops on striped sticks

**Prop kit:** gumdrop, small; gumdrop, large; lollipop tree; candy-cane post; wafer fence; sprinkle patch; cookie stepping stone; macaroon stack; rock-candy cluster; cupcake.

**Flow features:** three chocolate falls down the cake wall into basins; four standing candy canes the full height of the band, their crooks hooking the ceiling; icing pours from the ceiling.

**Floating and hanging:** cotton-candy cloud blocks within 20 studs of the ceiling; wrapped sweets on little balloons; drifting sprinkles.

**Ceiling:** A sponge ceiling with five icing pours in clusters, sprinkles, and the crooks of the standing candy canes.

**Backdrop:** Caramel bands at the top to cream at the foot, with far cake and biscuit silhouettes.

**Ambience:** starts from the vault recipe "Bright cartoon". Warm and soft, a little more bloom on the icing. Particles: falling sprinkles; sugar sparkle on the icing.

**Animals that could live here** (ideas only, no models)

- **Jam Hippo**: a tiny hippo that wallows in a jar of jam and leaves sticky footprints
- **Mallow Sheep**: a sheep made of marshmallows that squashes flat when it sits
- **Cookie Crab**: a crab with a biscuit for a shell and chocolate-chip eyes
- **Sprinkle Hamster**: a hamster with cheeks full of sprinkles that it leaves everywhere
- **Toffee Toad**: a sticky golden toad that stretches when it jumps

**Not this:** no pink-dominant cliffs; no branded sweets or mascots; no glossy realistic food.

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): Ours is one tall layer-cake wall close to the pit with a dripping icing ceiling, in cream, caramel and candy blue; the reference game's candy zone was not seen.

### 4. Glow Circuit

*A buried toy machine city of chunky dark blocks, with lit windows, screens and humming lights.*

- **Position:** 4 of 10. The darkest solid biome so far; after the cake wall the border is as hard as a light switch.
- **Shape language:** Rectilinear but toy-like: stacked cubes with rounded-corner screens, dishes, antennas, rings. Glow lines run only along edges, every two tiles, never a grid over every surface.
- **First sight** (at the top of the band): A circuit-board ceiling with glowing traces and hanging cable bundles, the top ring of the Ring Reactor hanging from it, drones hovering within 20 studs of the ceiling.
- **Wall motif** (the wall is too dark for the tile alone): cyan glow lines along edges every two tiles, amber lit windows

**Palette**

| Role | Hex |
|---|---|
| Wall (part colour) and tile | `#22366A`, strong tile |
| Tile's dark square (computed) | `#19284E` |
| Cap | `#9FB8D8` |
| Accent (owned by this biome) | `#FFA022` |
| Glow | `#29E6FF`; Neon part colour `#147380` (x0.5), renders as `#00CBEB` (measured) |
| Backdrop bands, top first | `#0A1022`, `#0F1A38`, `#152650`, `#1C3470`, `#2A4C9A` |

**Dig blocks** (for the scripting session): base `#1D2434`, alternate `#151B26` (computed), special ore **Chip Ore** `#29E6FF` (as Neon: part colour `#29E6FF`, renders as `#01FFFF`, measured): a dark block with a glowing cyan line across it. The floor is at least 0.10 away from the wall in Oklab, so the player always sees where wall ends and floor begins.

**Cross-section** (heights in studs above the bottom of a 128-stud band; main wall: 128)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Street | +4 | 64 – 96 | light strips in the floor, vending cubes, cable pylons, animal spots |
| Rooftops | +52 | 96 – 128 | vents, small screens, parked drones |
| Skyline deck | +100 | 128 – 160 | antenna tops and the upper halves of the towers |

Three even steps of 48, like city blocks. Towers start on the street and pass through all three levels.

**Landmarks**

- **Lead: Ring Reactor** (about 108 studs, stacked rings): three giant glowing square rings stacked one above another round a short core block, from the street to the ceiling; the top ring hangs from the ceiling on cables, and you can see through all three
- **Signal Stack** (about 60 studs): stacked server cubes with blinking amber windows and a dish on top
- **Screen Gate** (about 50 studs): a huge arch whose face is a screen of big glowing squares showing a slow pattern
- **Drone Dock** (about 55 studs): a tower of landing shelves with drones leaving and coming back

**Prop kit:** light post; cable pylon; vent block; rounded screen sign; battery cube; antenna; pipe run; hover pad; crate stack; satellite dish.

**Flow features:** four light strips that run down the walls from ceiling to street; one fall of glowing squares down the north wall; two light columns beside the elevator rail.

**Floating and hanging:** hovering drones (a body and four slabs); glowing square rings; slowly turning cubes.

**Ceiling:** Dark panels with glowing cyan traces like a circuit board, and bundles of cables hanging 10 to 20 studs down.

**Backdrop:** Near-black to navy bands with a far city silhouette and rows of tiny amber windows.

**Ambience:** starts from the vault recipe "Neon city". Ambient kept above the recipe's level so the dark blocks never crush to black on a phone. Particles: rising light squares; drone blink lights.

**Animals that could live here** (ideas only, no models)

- **Blinktail Fox**: a dark fox whose tail is a row of blinking squares
- **Byte Beetle**: a beetle with a tiny screen on its back that shows its mood
- **Glowline Gecko**: a gecko with glowing lines that sticks to any wall
- **Lamp Owl**: an owl whose eyes are two warm amber lamps
- **Cable Ferret**: a long ferret that hides in bundles of wires

**Not this:** no characters in glowing suits, no vehicles or logos from the mood image; no glowing grid over every surface; no pure black: walls stay dark navy; no glow on more than about a sixth of any object.

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): Ours is a toy-like machine city with towers through three levels and a circuit ceiling; glow only on edges; the reference game's neon zone was not seen.

### 5. Giant's Garden

*You are tiny under a giant's vegetable patch: roots and carrots hang from the ceiling and giant garden things lean and tip all around.*

- **Position:** 5 of 10. The bright green breath between the navy machine city and the dark core.
- **Shape language:** Diagonal and tilted: everyday garden objects fifty times too big, leaning, tipped and fallen. The only biome where big shapes are not upright.
- **First sight** (at the top of the band): Giant carrots, beetroots and pale roots poking down through a soil ceiling, and the tilted faces of three giant sunflowers.

**Palette**

| Role | Hex |
|---|---|
| Wall (part colour) and tile | `#6BC25A`, soft tile |
| Tile's dark square (computed) | `#5BA54C` |
| Cap | `#B2EC64` |
| Accent (owned by this biome) | `#9B4FC8` |
| Glow | `#C8F03C`; Neon part colour `#64781E` (x0.5), renders as `#93D400` (measured) |
| Backdrop bands, top first | `#DFF7FF`, `#BEEBD2`, `#8ED6A0`, `#5DB57A`, `#3E8E62` |

**Dig blocks** (for the scripting session): base `#6D594A`, alternate `#5D4C3F` (computed), special ore **Sunny Pip** `#F2DC1A` (as Neon: part colour `#F2DC1A`, renders as `#FFFE01`, measured): a soil block with one big yellow seed in the middle. The floor is at least 0.10 away from the wall in Oklab, so the player always sees where wall ends and floor begins.

**Cross-section** (heights in studs above the bottom of a 128-stud band; main wall: 160)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Vegetable rows | +12 | 64 – 96 | giant beet and carrot tops, snail paths, a seed-packet sign, animal spots |
| Hedge step | +12 to +36 | at 96 | a low clipped hedge with bird-house doors; animal alcoves at three heights |
| Lawn | +36 | 96 – 160 | a deep lawn with the giant objects leaning against the back wall |
| Back wall | +36 to the ceiling | at 160 | a tall garden fence of planks with a garden hose winding up it; animal alcoves at three heights |

The main wall is at the far ring, so the leaning giant objects have room and the digger sees them whole rather than a flat green wall.

**Landmarks**

- **Lead: Leaning Sunflowers** (about 104 studs, diagonal): three giant sunflowers rooted in the vegetable rows, their stalks leaning 20 to 30 degrees back over the hedge, the tallest head just under the ceiling, square faces tilted toward the pit
- **Watering Can Falls** (about 60 studs): a giant watering can tipped on its side, pouring a waterfall over the hedge
- **Leaning Rake Bridge** (about 55 studs): a giant rake fallen across the lawn at an angle, its teeth a row of steps
- **Flowerpot Stack** (about 50 studs): three terracotta pots stacked crooked with a small tree in the top one

**Prop kit:** giant carrot top; giant beetroot; cabbage; snail shell rock; seed packet sign; clothes-peg post; toadstool; trowel stuck in the ground; plant label; pebble stack.

**Flow features:** the watering-can waterfall; a garden hose winding the full height of the back wall; two bean stalks from the vegetable rows to the ceiling.

**Floating and hanging:** dandelion seeds drifting up; big slow bumblebee blocks within 20 studs of the ceiling; fireflies near the hedge.

**Ceiling:** Dark soil with giant carrots, beetroots and pale roots hanging 8 to 20 studs down, and the round underside of a flowerpot.

**Backdrop:** Pale sky at the top to deep leaf green, with giant grass blades and a far garden fence in silhouette.

**Ambience:** starts from the vault recipe "Bright cartoon". Green-tinted ambient, clear air, sun shafts through the leaves done with light-coloured beams. Particles: dandelion seeds; fireflies.

**Animals that could live here** (ideas only, no models)

- **Tally Ladybird**: a ladybird the size of a dog that keeps counting its own spots
- **Sprout Mole**: a mole with a seedling growing on its head
- **Lettuce Snail**: a snail that carries a whole lettuce instead of a shell
- **Bumble Pup**: a round puppy with bee stripes and tiny wings
- **Topiary Hog**: a hedgehog clipped into a neat cube like a garden hedge

**Not this:** no giant character; no jungle; no realistic plants; no upright tidy rows: big things lean.

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): A scale joke with tilted giant garden objects, not a nature zone. The reference game was not seen.

### 6. Ember Core

*The middle of the planet: black rock, a ring of lava, and a giant crucible hanging from the ceiling, pouring.*

- **Position:** 6 of 10. The planet's core and the story's turning point. The only biome that should feel a little dangerous, never scary.
- **Shape language:** Sharp, stepped and top-heavy, but friendly: jagged tops, overhangs, short stout spires with warm windows. Still right-angled blocks.
- **First sight** (at the top of the band): The Great Crucible hanging from a cracked rock ceiling on four chains, glowing fissures round it, embers rising past the player.
- **Wall motif** (the wall is too dark for the tile alone): glowing stepped cracks in the walls

**Palette**

| Role | Hex |
|---|---|
| Wall (part colour) and tile | `#4A3436`, strong tile |
| Tile's dark square (computed) | `#372628` |
| Cap | `#7A5446` |
| Accent (owned by this biome) | `#FF4A1F` |
| Glow | `#FF5A0A`; Neon part colour `#FF5A0A` (x1.0), renders as `#FF6D00` (measured) |
| Backdrop bands, top first | `#3A1512`, `#6E2414`, `#A8401A`, `#D9641E`, `#F29A3A` |

**Dig blocks** (for the scripting session): base `#261F20`, alternate `#1C1718` (computed), special ore **Ember Stone** `#FF4A1F` (as Neon: part colour `#FF4A1F`, renders as `#FF3300`, measured): a black block with a glowing crack through it. The floor is at least 0.10 away from the wall in Oklab, so the player always sees where wall ends and floor begins.

**Cross-section** (heights in studs above the bottom of a 128-stud band; main wall: 96)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Crust | +12 | 64 – 96 | cooled plates, ember vents, animal spots |
| Black wall | +12 to +60 | at 96 | 48 studs of black rock close to the pit, with glowing cracks and three lava falls; animal alcoves at three heights |
| Lava ring | +60 | 96 – 128 | a ring of slow lava with stepping slabs and a broken bridge |
| Spire field | +76 | 128 – 160 | short stout spires, 24 to 40 studs, with warm lit windows |

A close, low wall with the lava ring above it, lit from below; the crucible hangs over the pit side of the lava ring.

**Landmarks**

- **Lead: Great Crucible** (about 100 studs, hanging bowl): a giant stepped iron bowl, about 30 studs across, hanging from the ceiling on four chains with its rim 8 studs under the ceiling; its lava fall pours over the pit side of the lava ring and down the black wall onto the crust (+12), about 80 studs of glow from top to bottom
- **Lavafall Dam** (about 50 studs): a cracked dam wall with lava pouring from three spouts
- **Ember Bridge** (about 60 studs): a broken stone bridge over the lava ring, held up by chains
- **Obsidian Crown** (about 45 studs): a ring of stepped black spikes round a lava pool

**Prop kit:** stout lantern spire; basalt column stack; ember vent; cracked slab; chain post; lava pool slab; ash pile; caged lantern; smoke stack; glowing crack block.

**Flow features:** the crucible's lava fall, from the bowl down the black wall to the crust; three lava falls down the black wall; two heavy chains from the ceiling to the crust.

**Floating and hanging:** rising embers; rock chunks with glowing undersides within 20 studs of the ceiling; flat dark ash clouds.

**Ceiling:** A rock lid split by glowing orange fissures, with blocky stalactites hanging 8 to 20 studs down and the crucible's chains.

**Backdrop:** Dark smoke at the top to a bright orange glow at the bottom, with far stout spires in silhouette.

**Ambience:** starts from the vault recipe "Lava". Light comes from below; ambient stays high enough to read the black rock. Particles: rising embers; heat shimmer near the falls; slow smoke.

**Animals that could live here** (ideas only, no models)

- **Cinder Newt**: a small newt with glowing ember freckles along its back
- **Crust Tortoise**: a tortoise with a shell of cooled crust plates and glowing gaps
- **Ash Bat**: a grey bat that leaves a little puff of soot when it lands
- **Coal Mole**: a mole with a headlamp that hoards glowing stones
- **Ladle Crab**: a crab that carries a ladle of lava on its back and never spills it

**Not this:** no skulls, bones or horror; no single tall dark tower; no red-on-red: rock stays black, lava carries the colour; no smooth flowing meshes.

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): Ours is the planet's core with a lava ring and a hanging crucible as the lead; the reference game's volcano zone was not seen.

### 7. Jelly Sea

*The ocean on the far side of the planet, seen from inside with no water to swim in: jellyfish drift up like lanterns and kelp reaches a rippling ceiling of light.*

- **Position:** 7 of 10. Bright and open between the dark core and the dark of space; the far side's ocean in the story.
- **Shape language:** Soft blocks that sway: stepped domes, tall wavy kelp, bubbles, open water. Calm and floaty.
- **First sight** (at the top of the band): A bright rippling ceiling like the sea surface seen from below, jellyfish hanging within 20 studs of it, the arch of the Kelp Cathedral.

**Palette**

| Role | Hex |
|---|---|
| Wall (part colour) and tile | `#3FC6D8`, soft tile |
| Tile's dark square (computed) | `#36A8B8` |
| Cap | `#C8F8EE` |
| Accent (owned by this biome) | `#4CDB3E` |
| Glow | `#5B3DFF`; Neon part colour `#4931CC` (x0.8), renders as `#3601FF` (measured) |
| Backdrop bands, top first | `#E6FFFA`, `#A6F0EA`, `#6FD8E0`, `#3FB0D0`, `#2A7FB8` |

**Dig blocks** (for the scripting session): base `#D9D0B5`, alternate `#B8B19A` (computed), special ore **Ripple Pearl** `#2E7FD6` (as Neon: part colour `#2566AB`, renders as `#009EFF`, measured): a sand block with a big blue pearl half buried in it. The floor is at least 0.10 away from the wall in Oklab, so the player always sees where wall ends and floor begins.

**Cross-section** (heights in studs above the bottom of a 128-stud band; main wall: open)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Sea bed | +8 | 64 – 128 | sand ripples, shells, sea grass, rock pools, animal spots |
| Reef shelves | +8 to +44 | 112 – 160 | gentle stepped coral shelves with windows and little caves |
| Far reef | +44 | at 160 | a low far reef wall, 40 studs; the rest is open water up to the ceiling |

No tall wall at all: the most open biome with a floor. Its show is the air: jellyfish, kelp, bubbles and light.

**Landmarks**

- **Lead: Kelp Cathedral** (about 104 studs, arch): six kelp towers rising from the sea bed and leaning together into a pointed arch just under the ceiling
- **Coral Chimneys** (about 60 studs): a cluster of blocky coral chimneys in three colours with round windows, bubbles rising from their tops
- **Sunken Bell** (about 45 studs): an old diving bell hanging on chains, warm light in its windows
- **Giant Clam Stage** (about 40 studs): a clam that opens slowly to show a glowing blue pearl

**Prop kit:** sea grass tuft; shell; starfish; coral block, small; coral block, tall; bubble vent; sand ripple slab; anchor; old diving helmet; rope post.

**Flow features:** kelp towers the full height of the band; three columns of rising bubbles; light shafts falling from the ceiling.

**Floating and hanging:** jellyfish lanterns bobbing within 20 studs of the ceiling; shoals of small flat fish blocks; single big bubbles.

**Ceiling:** A bright sheet with slow moving ripples of light, like the sea surface from below.

**Backdrop:** Pale foam at the top to deep blue, with far reef silhouettes and one distant whale shape.

**Ambience:** starts from the vault recipe "Bright cartoon". Aqua-tinted, thick soft haze so the far reef fades like water. Particles: rising bubbles; light ripples on the sea bed.

**Animals that could live here** (ideas only, no models)

- **Huetide Jelly**: a jellyfish whose colour drifts slowly like a tide, brightest when it is happy
- **Fishbowl Seahorse**: a seahorse that rides in its own round bubble
- **Huff Puffer**: a round puffer that huffs up into a cube when surprised
- **Wardrobe Crab**: a crab that keeps its own shell and swaps hats every day
- **Ribbon Otter**: an otter wrapped in a strip of kelp like a scarf

**Not this:** no swimming or terrain water; no dark deep-sea mood; no pirates or treasure story; no pink jellyfish (pink is Blossom Valley's).

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): An underwater look built in open air, with the animals floating in the gallery. The reference game is a fishing game, so this biome most needs the frame check.

### 8. Star Side

*You have dug out through the bottom of the planet. Its underside is your ceiling, with the ocean's light leaking through; below it, asteroids, a ring station and a rocket hang in open space.*

- **Position:** 8 of 10. Black sky after the bright sea. The first biome with no cliffs.
- **Shape language:** Clean and floating: boxes, dishes, rings, in three staggered belts; emptiness only in the backdrop.
- **First sight** (at the top of the band): The planet's underside as the ceiling, aqua light leaking through its cracks from the ocean above, the nose of the Launch Rocket and satellites hanging just under it.

**Palette**

| Role | Hex |
|---|---|
| Wall (part colour) and tile | `#3F4C8F`, strong tile |
| Tile's dark square (computed) | `#2F386A` |
| Cap | `#D6DAEC` |
| Accent (owned by this biome) | `#FFD84A` |
| Glow | `#FFC233`; Neon part colour `#94711E` (x0.58), renders as `#FFB900` (measured) |
| Backdrop bands, top first | `#070A1C`, `#0B1030`, `#131A4A`, `#1F2A6E`, `#33408F` |

**Dig blocks** (for the scripting session): base `#31374C`, alternate `#242938` (computed), special ore **Comet Nugget** `#FFD84A` (as Neon: part colour `#A68C30`, renders as `#FEF200`, measured): a dark rock block with a small gold lump inside. The floor is at least 0.10 away from the wall in Oklab, so the player always sees where wall ends and floor begins.

**Cross-section** (heights in studs above the bottom of a 128-stud band; main wall: floating)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Near belt | +10 to +30 | 66 – 100 | small asteroids near the pit with craters, flags and animal spots, with more on islands higher up |
| Ring Station | +60 | 120 – 150 | a ring of modules circling the whole gallery like a broken necklace, the solid thing at every depth |
| High belt | +90 to +110 | 110 – 160 | satellites, dishes and comet trails |

No terraces and no cliffs. Three belts at staggered heights plus the Ring Station give something to look at from every depth. The nearest rocks still keep outside the dig cylinder.

**Landmarks**

- **Lead: Launch Rocket** (about 104 studs, tower (the only one)): a chunky rocket with a pointed nose and big flared fins (so it never reads as a stepped skyscraper) on a gantry rising from the biggest asteroid, which floats low (about +10), its nose just under the ceiling, engine glowing
- **Moon Base** (about 60 studs): stepped cube domes and an antenna on a big asteroid, joined by tubes
- **Wheel Station** (about 55 studs): a square wheel of modules with solar panels that slowly turns
- **Dish Field** (about 40 studs): five dishes of stepped sizes on one asteroid, all pointing at the pit

**Prop kit:** asteroid, small; asteroid, medium; crater slab; satellite; solar panel; flag; dish; cargo pod; moon buggy; ice chunk.

**Flow features:** a tether cable the full height of the band with lights climbing it; two diagonal comet trails; the rocket's engine glow as a light column.

**Floating and hanging:** everything: small debris, tools, a lost boot; satellites within 20 studs of the ceiling; twinkling star blocks.

**Ceiling:** The planet's underside seen from below: dark rock with aqua light leaking through its cracks from the ocean above, and coral roots poking through.

**Backdrop:** Near-black navy with star specks, one teal-violet nebula band and a ringed planet half behind it.

**Ambience:** starts from the vault recipe "Readable night". Clear air with almost no haze, so far objects stay sharp; ambient high enough to read the blue rock. Particles: slow star twinkle; dust behind the comets.

**Animals that could live here** (ideas only, no models)

- **Crater Bunny**: a rabbit in a tiny bubble helmet that jumps too far
- **Orbit Owl**: an owl that circles the same spot and never lands
- **Asteroid Armadillo**: it rolls up and looks exactly like a rock
- **Rocket Hamster**: a hamster whose wheel is a little thruster
- **Comet Kitten**: a white kitten with a long sparkling tail

**Not this:** no aliens with guns, no real space brands or flags; no purple-pink sky (that is Void Isles); no clutter in the backdrop.

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): It is a hole in the bottom of a planet, with the planet's underside as the ceiling and a ring station round the pit. The reference game was not seen.

### 9. Nebula Nest

*Past the planet, before the void: a warm star nursery where baby stars hatch from giant glowing eggs on banks of cream cloud.*

- **Position:** 9 of 10. The brightest, warmest biome, between the two dark starry ones; solid cloud terraces contrast with the floating rocks above and the floating islands below.
- **Shape language:** Round-cornered and full: nests, eggs and puffy cloud banks stacked on solid terraces; no floating, no spikes.
- **First sight** (at the top of the band): Glowing star eggs hanging in nets from a warm cloud ceiling, the Moon Mobile turning under it, newborn stars drifting up past the player.

**Palette**

| Role | Hex |
|---|---|
| Wall (part colour) and tile | `#E8CBA2`, soft tile |
| Tile's dark square (computed) | `#C5AD8A` |
| Cap | `#FFFFFF` |
| Accent (owned by this biome) | `#3FC8FF` |
| Glow | `#3FC8FF`; Neon part colour `#206480` (x0.5), renders as `#009CEE` (measured) |
| Backdrop bands, top first | `#FFF4E0`, `#FFE3C4`, `#FFD0A8`, `#F6B58C`, `#E59A82` |

**Dig blocks** (for the scripting session): base `#887059`, alternate `#745F4C` (computed), special ore **Hatch Spark** `#3FC8FF` (as Neon: part colour `#206480`, renders as `#019CEE`, measured): a tan cloud block with a blue-white spark inside. The floor is at least 0.10 away from the wall in Oklab, so the player always sees where wall ends and floor begins.

**Cross-section** (heights in studs above the bottom of a 128-stud band; main wall: 128)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Lower bank | +12 | 64 – 96 | nests, cracked shells, animal spots |
| Middle bank | +40 | 96 – 128 | egg clutches and star lanterns |
| Cloud wall | +40 to +84 | at 128 | 44 studs of stacked cloud with round nest holes and stardust falls; animal alcoves at three heights |
| Balcony | +84 | 128 – 160 | the landmarks |

Solid, soft terraces after a biome of floating rocks: the world feels like it has ground again before the void.

**Landmarks**

- **Lead: Star Egg Clutch** (about 100 studs, round cluster): three giant cracked eggs stacked in a giant nest on the lower bank, light pouring out, the top egg just under the ceiling
- **Comet Hatchery** (about 60 studs): a tower of round nests with baby comets peeking out
- **Sun Cradle** (about 50 studs): a stepped cradle holding a small sleeping sun
- **Moon Mobile** (about 45 studs): a giant mobile of moons and stars hanging from the ceiling, turning slowly

**Prop kit:** cloud bank slab, small; cloud bank slab, large; nest; star egg; cracked shell; star lantern; feather tuft; rope ladder; nursery sign; sleeping-star cushion.

**Flow features:** streams of stardust pouring like sand from the eggs down the cloud wall; two rope ladders of lanterns from the ceiling; a slow column of rising baby stars.

**Floating and hanging:** newborn stars (small glowing cubes) drifting up; feathers; small cloud puffs within 20 studs of the ceiling.

**Ceiling:** A warm cloud lid with nets of glowing eggs and the Moon Mobile hanging down.

**Backdrop:** Cream to apricot bands with far cloud towers and soft star outlines.

**Ambience:** starts from the vault recipe "Bright cartoon". Golden warmth, soft bloom; the brightest and least contrasty preset. Particles: rising star sparks; drifting feathers.

**Animals that could live here** (ideas only, no models)

- **Starling Chick**: a chick that glows when it chirps
- **Wishtail Pup**: a puppy with a sparkling tail that never stops wagging
- **Nebula Moth**: a fuzzy moth with wings like a warm cloud
- **Cloud Lamb**: a lamb made of cloud that floats when it naps
- **Hatchling Owl**: an owl still wearing half its eggshell like a hat

**Not this:** no heaven, angels or harps; no pink-dominant clouds (pink is Blossom Valley's); no sharp shapes.

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): A star nursery with hatching eggs on solid cloud banks between two floating biomes. The reference game was not seen.

### 10. Void Isles

*The end of the dig: small dark islands floating in a purple sea of stars, with tall silent obelisks and a tower far away.*

- **Position:** 10 of 10. The last biome. Under it is only the sealed floor with the locked hatch.
- **Shape language:** Scattered and flat-topped: low floating islands with wide gaps of starry sky between them, short obelisks, slabs and a broken stair. Only the far backdrop tower is tall.
- **First sight** (at the top of the band): The warm underside of the cloud banks above, the top of the Tumbledown Steps stopping in mid-air, islands and drifting cubes hanging at every height.
- **Wall motif** (the wall is too dark for the tile alone): glowing violet-magenta specks on walls and obelisks

**Palette**

| Role | Hex |
|---|---|
| Wall (part colour) and tile | `#4E2E7C`, strong tile |
| Tile's dark square (computed) | `#3A225C` |
| Cap | `#7656B8` |
| Accent (owned by this biome) | `#D93CFF` |
| Glow | `#C64CFF`; Neon part colour `#632680` (x0.5), renders as `#9C00F2` (measured) |
| Backdrop bands, top first | `#0F0A24`, `#2A1250`, `#5A1E7C`, `#7A2E96`, `#A04AA8` |

**Dig blocks** (for the scripting session): base `#342B44`, alternate `#262032` (computed), special ore **Dusk Fleck** `#D93CFF` (as Neon: part colour `#6C1E80`, renders as `#BC01F2`, measured): a dark purple block with magenta specks that pulse slowly. The floor is at least 0.10 away from the wall in Oklab, so the player always sees where wall ends and floor begins.

**Cross-section** (heights in studs above the bottom of a 128-stud band; main wall: floating)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Near islands | +8 to +40 | 66 – 92 | small islands close to the pit with amethyst clusters and animal spots, with more on islands higher up |
| Middle islands | +30 to +80 | 100 – 128 | larger islands with obelisks and the broken stair |
| Far islands | +60 to +110 | 135 – 160 | the tallest obelisks and the far edge of the broken stair |

No solid wall anywhere. Islands overlap in height so there is something at every depth; the gaps show the starry backdrop.

**Landmarks**

- **Lead: Tumbledown Steps** (about 104 studs, spiral): a spiral of floating slabs climbing from a low island (about +8) to just under the ceiling, where it stops in mid-air
- **Obelisk Row** (about 64 studs): three obelisks of rising height on one island, each with a block floating above its tip, specks glowing
- **Amethyst Heart** (about 50 studs): a giant floating crystal cluster with shards circling it
- **Root Arch** (about 45 studs): two islands joined by a hanging arch of roots

**Prop kit:** island chunk, small; island chunk, medium; short obelisk; amethyst cluster; violet grass tuft; floating slab; dark arch; magenta lantern; hanging root block; trail of floating pebbles.

**Flow features:** three pillars of violet light from island cores down into the void; two falls of slow star dust; hanging chains of root blocks.

**Floating and hanging:** everything; drifting cubes; dust motes within 20 studs of the ceiling.

**Ceiling:** The warm glowing underside of the cloud banks above, thinning into a starfield.

**Backdrop:** Near-black at the top through purple to a violet glow at the bottom, with star specks and one far tower silhouette (the brief's far tower lives here, not as a landmark).

**Ambience:** starts from the vault recipe "Void". Lifted from the recipe's brightness so islands and players always read; heavy haze fades the far islands. Particles: slow star dust; specks that pulse on the obelisks.

**Animals that could live here** (ideas only, no models)

- **Drift Manta**: a small manta that swims through the air between islands
- **Star Moth**: a moth with wings like a piece of night sky
- **Amethyst Tortoise**: a tortoise with a crystal cluster for a shell
- **Starlit Kitten**: a black kitten whose eyes are two stars
- **Echo Owl**: an owl that answers a second after you speak

**Not this:** no tall dark humanoid creatures (the mood image has some; they are not ours to use); no horror; no solid cliffs.

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): Ours is the bottom of a dug world, lit from above by warm cloud banks, with a broken stair and a far tower. The reference game was not seen.

## 3. Colour chain check (palette_check.py v3)

```
#  biome                 wall     L     C  hue  key    temp    tile    step    lum  floor   ore  cap+
1  Blossom Valley     #E6A9B6  0.80  0.07    5  bright warm    soft   0.089  0.486   0.28  0.34 +0.06
2  Crystal Falls      #1C5A55  0.43  0.06  188  dark   cool    strong 0.077  0.082   0.11  0.48 +0.23
3  Wafer Cliffs       #F3CC8E  0.86  0.09   79  bright warm    soft   0.099  0.642   0.30  0.26 +0.07
4  Glow Circuit       #22366A  0.35  0.09  266  dark   cool    strong 0.060  0.040   0.11  0.60 +0.43
5  Giant's Garden     #6BC25A  0.74  0.16  140  bright cool    soft   0.083  0.424   0.30  0.44 +0.14
6  Ember Core         #4A3436  0.35  0.03   13  dark   neutral strong 0.061  0.042   0.11  0.47 +0.13
7  Jelly Sea          #3FC6D8  0.76  0.12  208  bright cool    soft   0.087  0.464   0.17  0.33 +0.18
8  Star Side          #3F4C8F  0.44  0.11  273  dark   cool    strong 0.081  0.082   0.12  0.58 +0.45
9  Nebula Nest        #E8CBA2  0.86  0.06   76  bright warm    soft   0.097  0.625   0.30  0.29 +0.14
10 Void Isles         #4E2E7C  0.38  0.13  299  dark   cool    strong 0.068  0.050   0.11  0.43 +0.15

Borders (upper -> lower): dL, hue gap, chroma step, distance of the walls; how many of the three differ
  Blossom Valley   -> Crystal Falls    dL 0.37  hue 177  dC 0.01  dist 0.39  2 of 3  ok
  Crystal Falls    -> Wafer Cliffs     dL 0.44  hue 109  dC 0.03  dist 0.46  2 of 3  ok
  Wafer Cliffs     -> Glow Circuit     dL 0.52  hue 173  dC 0.00  dist 0.55  2 of 3  ok
  Glow Circuit     -> Giant's Garden   dL 0.39  hue 125  dC 0.07  dist 0.45  3 of 3  ok
  Giant's Garden   -> Ember Core       dL 0.38  hue 128  dC 0.13  dist 0.43  2 of 3  ok
  Ember Core       -> Jelly Sea        dL 0.41  hue 165  dC 0.08  dist 0.44  2 of 3  ok
  Jelly Sea        -> Star Side        dL 0.32  hue  65  dC 0.00  dist 0.34  2 of 3  ok
  Star Side        -> Nebula Nest      dL 0.42  hue 163  dC 0.05  dist 0.45  2 of 3  ok
  Nebula Nest      -> Void Isles       dL 0.47  hue 137  dC 0.06  dist 0.51  3 of 3  ok

Accents: hue; the nearest accent by hue within two places; distance to neighbours' colours and own wall
  Blossom Valley   #F2286E  hue    8  nearest within two  66 (Crystal Falls)  tightest neighbour colour 0.34 (Crystal Falls cap)  own wall 0.23
  Crystal Falls    #C9A6FF  hue  302  nearest within two  41 (Wafer Cliffs)  tightest neighbour colour 0.12 (Blossom Valley cliff)  own wall 0.40
  Wafer Cliffs     #2F7BFF  hue  261  nearest within two  41 (Crystal Falls)  tightest neighbour colour 0.22 (Glow Circuit glow)  own wall 0.39
  Glow Circuit     #FFA022  hue   66  nearest within two  32 (Ember Core)  tightest neighbour colour 0.11 (Wafer Cliffs cliff)  own wall 0.51
  Giant's Garden   #9B4FC8  hue  311  nearest within two  50 (Wafer Cliffs)  tightest neighbour colour 0.22 (Ember Core cap)  own wall 0.39
  Ember Core       #FF4A1F  hue   34  nearest within two  32 (Glow Circuit)  tightest neighbour colour 0.34 (Giant's Garden glow)  own wall 0.37
  Jelly Sea        #4CDB3E  hue  142  nearest within two  49 (Star Side)  tightest neighbour colour 0.21 (Star Side glow)  own wall 0.21
  Star Side        #FFD84A  hue   93  nearest within two  49 (Jelly Sea)  tightest neighbour colour 0.11 (Nebula Nest cliff)  own wall 0.53
  Nebula Nest      #3FC8FF  hue  230  nearest within two  88 (Jelly Sea)  tightest neighbour colour 0.16 (Star Side cap)  own wall 0.21
  Void Isles       #D93CFF  hue  319  nearest within two  89 (Nebula Nest)  tightest neighbour colour 0.29 (Nebula Nest glow)  own wall 0.33

Temperatures: Blossom=warm Crystal=cool Wafer=warm Glow=cool Giant's=cool Ember=neutral Jelly=cool Star=cool Nebula=warm Void=cool

0 problem(s)
```

**Calmer dig floors (2026-12-01, Max's CP2 decision 2).** The CP2 council found the floor, half of every level view, the most saturated surface in Blossom Valley and near-black in Crystal Falls. Every dig base keeps its hue; its Oklab chroma is at most half the old value and at most 0.6 of its wall's; bright floors sit at least 0.15 under their wall on screen, dark floors are lifted as far as the 0.10 floor-to-wall rule allows. The floor pattern is the same overlay at 2-stud squares. The note below describes the floors before this change. Biomes 5, 7 and 9 keep placeholder floors until their swapped entries are written.

**Checked on rendered pixels (2026-11-27, `research/render_check_v001.md`).** The colour rules above are a model. Sampled from Studio captures under the hub lighting, for the per-biome rules (checker, floor, ore, cap) the model held for the five dark biomes but not for the five bright ones. Before the changes, 11 rendered failures: the soft tile's checker at 0.049 to 0.058 on all five bright walls (rule 0.06), so the soft tile went from 11.5 % to 15 %; the floors of Blossom Valley, Wafer Cliffs and Nebula Nest only 0.05 to 0.07 from their walls (rule 0.10), because a floor's top face catches more light than a wall; the ores of Jelly Sea (0.18) and Nebula Nest (0.19, wide view) under 0.20; and Nebula Nest's white cap only +0.02 above its near-white wall (rule +0.05). The three floors are now darker and earthier: a first fix made them more saturated and loud; the darker ones measured better for Blossom Valley and Wafer Cliffs and slightly worse for Nebula Nest (0.13 against 0.14), all above 0.10. Nebula Nest's wall is now `#E8CBA2` (cap +0.066) and Blossom Valley's cap `#B2F088` (+0.068; it had fallen under the line only after the stronger tile). Neon brightens and saturates: the strongest channels rise about 1.4 to 1.9 times and clip, and at lower scales the weakest falls to zero; eight of the ten glows rendered as plain yellow, cyan or magenta, six of them more than 15 degrees off their intended hue. Every glow and ore is now a Neon part colour (the colour times a measured scale, 0.5 to 1.0) whose rendered hue stays within 14 degrees (glows, close view) or 15 degrees (ores) of the intended one, in Oklch hue; the glow rules are checked on the measured render (`glow_neon.rendered`). After the changes the rules measured on rendered pixels pass (checker step, floor, ore, cap, glow hue, glows alike, no magenta glow), with small margins (0.008 to 0.09; caps measured in the wide view only), under one lighting preset and one wall orientation. The Neon part colours printed in each palette table are the colour times the scale, rounded to hex; `BiomePalette.luau` exports them exactly. Six relational rules fail on rendered colours although they pass in the model: the accents of Blossom Valley and Ember Core (0.08 apart, rule 0.10), Crystal Falls' accent against Blossom Valley's wall (0.09, rule 0.10), the accents of Jelly Sea and Star Side (0.18, rule 0.20), Nebula Nest's accent against Star Side's cap (0.13, rule 0.15) and its own wall (0.19, rule 0.20), and the walls of Star Side and Void Isles (hue gap 24, rule 25). Three involve the biomes the panel would swap; all six are for the next palette pass.

## 4. Backlog for weekly updates (ranked by the panel)

**How the panel ran (2026-11-27).** Four designers with different lenses wrote 40 ideas. A curator merged look-alikes (23 kept) and dropped two that were Blossom Valley in another colour. Three blind judges (Player, Art Director, Skeptic) scored the 23, plus my four candidates for the open places, on six criteria of 0 to 10: reads in a second, uses the full height, contrast with its neighbours, originality, animals, and cost to build. A score is the sum of the six medians, out of 60. The table leaves out my launch ten; their scores are below.

**The panel disagrees with three of my launch picks.** For each open place, the panel's top score beat my candidate. Place A is biome 5, the bright break between Glow Circuit and Ember Core: **Sudsy Springs 49** against Giant's Garden 39. Place B is biome 7, just past the core: **Upside Outback 49** against Jelly Sea 39. Place C is biome 9, between Star Side and Void Isles: **Cheddar Moon 47** against Pillow Clouds 37 and my Nebula Nest 34. For B and C all three judges named the same idea as their own pick. For A they split: the Art Director picked Sudsy Springs, the Player Advocate Stompy Jungle (39) and the Skeptic Capy Swamp (44). My candidates lost most on originality (Giant's Garden 3, Jelly Sea 2) and Nebula Nest on reading in a second (3).

**Swapped: Max's decision of 2026-11-30.** All three swaps keep the story: a bathhouse warmed by the lava below, the far side's land hanging upside down just past the core, and a moon made of cheese on the way out through space. Their main wall colours also keep the chain's rules: bright and dark still alternate at every border, and no three biomes in a row are warm or cool (checked with `palette_check.py`'s brightness and temperature functions on the panel's colours). Accents, glows, floors and full entries are not written yet; they come before biomes 5, 7 and 9 are built. The panel's cautions go with them. Sudsy Springs should lead with mint, so it does not echo Wafer Cliffs' cream, and its see-through water and bubbles must stay cheap on phones. Upside Outback's hanging land must be one solid mass fixed to the wall, so it does not look like Star Side's floating rocks. Cheddar Moon needs round holes (square holes on yellow read as a sponge) and no crackers or knife (the cheese moon with crackers is the joke of *A Grand Day Out*, a Wallace & Gromit film).

**Look-alike warnings from the judges** (their judgement, not web-checked; backlog names have not been through the name check). Launch set: Giant's Garden reads as Roblox's Grow a Garden, *Grounded* (Xbox) and *Honey, I Shrunk the Kids* (all three judges); Jelly Sea's drifting jellyfish recall SpongeBob's Jellyfish Fields (two judges, low); Nebula Nest's baby stars must not look like *Super Mario Galaxy*'s Lumas (two judges, low). Top picks: Sudsy Springs must never have a toilet or anything like one (Skibidi Toilet, Toilet Tower Defense); Upside Outback must never be called "the Upside Down" (*Stranger Things*); Cheddar Moon drops the crackers and knife and keeps its holes round. Backlog, highest risk first: Sticky Hive (Bee Swarm Simulator, high), Safari Steps (*The Lion King*), Balloon Belt (red balloons in a dark hole, *IT*), Stompy Jungle (*The Land Before Time*'s dinosaur names, *Jurassic Park*), Hardhat Heights (*Bob the Builder*), Toybox Jumble (*Toy Story*, Poppy Playtime), Planet Squelch (*Slime Rancher*), Button Bluffs (*Kirby's Epic Yarn*, *LittleBigPlanet*), Pendulum Palace (*Super Mario 64*'s Tick Tock Clock), Purr Peaks (*Neko Atsume*), Apple Core (never a bitten apple with a leaf), and low risks for Checker Chasm, Capy Swamp and Panda Poles.

| Rank | Name | Score of 60 | Look | Two colours | Three landmarks | Panel note |
|---|---|---|---|---|---|---|
| 1 | **Sudsy Springs** | 49 | A giant white-tiled bathhouse kept warm by the lava below: shower heads in the ceiling, mint tiles, foam clouds, soap-block steps, bottle towers and rising bubbles. | `#F4FAF7`, `#86E3B8` | Overflowing Tub; Bottle Skyline; Great Plug | Brightest A break, with a spa heated by the lava below, but the tile walls repeat Glow Circuit's grid and bath time feels young. (also covers: Bubble Tub, Simmer Springs) |
| 2 | **Upside Outback** | 49 | The far side of the world, upside down: sunny gum-tree bushland hangs from the ceiling, and the terraces below it are white clouds in a bright blue sky. | `#6EC6F5`, `#F2C14E` | Hanging Mesa; Windmill Pump; Bottle Tree | 'Dig through to Australia' made real: the far side's land hangs overhead, which is exactly what you'd see coming out the other side. (also covers: Dangle Town, Topsy Town) |
| 3 | **Cheddar Moon** | 47 | A moon made of cheese: bright yellow walls full of big holes, a mouse house in every hole, and long stretchy strings of melted cheese. | `#FFCF3F`, `#FFF0B3` | The Great Wedge; Grater Tower; The Mouse Wheel | The file has two versions, scored here as one. Kids shout 'cheese!' in a second and solid sunny cliffs break the two dark floating biomes; drop the crackers. (also covers: Cheddar Crater) |
| 4 | **Ribbit Deep** | 45 | The bottom of a sunny garden pond seen from below: giant lily pads float on the ceiling, their stems trail down the whole wall, and everything is washed in bright green light. | `#4FB848`, `#F7F3B5` | Sunk Rowboat; Stone Frog; Great Lily | Best look-up view in the pool, but frog, koi and newt won't make a kid shout. (also covers: Duckfoot Deep, Wobble Reef) |
| 5 | **Capy Swamp** | 44 | A steamy green swamp of warm pools: capybaras soaking with oranges on their heads, frogs on giant lily pads, crooked stilt huts and curtains of hanging moss. | `#2E9455`, `#7ED67A` | The Big Soak; The Stuck Steamer; Stilt Town | Best animal trio in the pool, but a misty mid-green swamp is a stock zone and stands out too little between two dark biomes. |
| 6 | **Frosty Fridge** | 44 | Inside a giant fridge: white shelves for terraces, milk cartons and jam jars as tall as towers, frost and icicles at the top, and penguins who think it is the South Pole. | `#EAF4FA`, `#7CCBF2` | Milk Tower; Ice-Cube Fort; The Egg Rack | The jump from lava to fridge is funny, but it doesn't tell the far-side story and its shelves are flat, not overhead. |
| 7 | **Hardhat Heights** | 44 | The unfinished bottom of the world: a floodlit building site where yellow cranes still place the cliff blocks, with scaffolding up every wall and small islands hanging on hooks, ready to be lowered into the Void. | `#CFC8B8`, `#FFC61A` | Long Jib; Big Scoop; Mixer Tower | Builders lowering islands into the Void is a great link, but scaffolding can read as 'unfinished game' and the lattice needs many parts. |
| 8 | **Flock Block** | 43 | A city for birds: ivy-green cliffs covered in stacked birdhouses with yellow roofs, woven nests hanging from a ceiling of branches, rope perches, ladders, and flocks circling in the air. | `#2F9E57`, `#FFD23F` | Birdhouse Stack; Great Nest; Seed Silo | Charming and very vertical, but a bird 'city' of stacked boxes follows a machine city too closely. |
| 9 | **Purr Peaks** | 43 | A sunny attic the size of a canyon: giant carpeted cat trees, rope scratching posts and cardboard boxes, with cat toys dangling from the rafters. | `#F3E6CE`, `#E3AE2B` | The Great Cat Tree; Box Castle; Runaway Yarn | Cats on cat trees read instantly, but three kinds of cat are really one animal and nothing links an attic to space. |
| 10 | **Drumroll Hall** | 42 | A golden concert hall of giant instruments: organ pipes the full height of the band, piano-key ledges, harp strings and hanging bells. | `#E3A72B`, `#FFF6DF` | Grand Organ; Drum Stack; Great Bell | Golden and vertical, but organ pipes mean nothing to a 10-year-old and music has no place in the space story. (also covers: Treble Cliffs) |
| 11 | **Panda Poles** | 42 | A forest of giant bamboo: jade-green poles as tall as the whole band, pale green ledges, rope bridges, basket huts on stilts and hanging wind chimes. | `#2FA85A`, `#C4E86A` | Pan-Pipe Stair; Lookout Basket; Tip-Tap Fountain | Pandas sell it, but rows of upright poles look like bars right after Glow Circuit's grid. |
| 12 | **Pencil Peaks** | 41 | A giant school desk: cliffs of stacked paper and notebooks, colour pencils standing as pillars, rulers down the walls, and paint dripping from the ceiling. | `#FBF5E0`, `#FFC233` | Pencil Row; Compass Tower; Sharpener Mill | Reads fast and builds cheap, but it is school, and the animals are mostly paper. |
| 13 | **Button Bluffs** | 41 | A giant sewing basket: patchwork-quilt cliffs in felt green with cream lace caps, silver needle spires, thread-spool towers, and ribbons hanging from a quilted lid. | `#2E9B63`, `#FFF1CF` | Great Scissors; Spool Stack; Stitching Machine | Soft and suits the checker tile, but sewing isn't a 10-year-old's world and the felt-and-zipper look belongs to LittleBigPlanet. |
| 14 | **Beanstalk Basement** | 40 | The underside of the park's garden: leafy green hedge cliffs, giant beanstalks, and a ceiling of roots with carrots and radishes hanging down like stalactites. | `#2FA24A`, `#B5E63A` | King Carrot; Tipped Watering Can; Sunflower Lookout | Great ceiling of hanging vegetables, but 'under the lawn' belongs near the top, not above the core. (also covers: Carrot Cellar, Turnip Tunnels, Broccoli Bluffs) |
| 15 | **Pendulum Palace** | 40 | The inside of a giant golden clock: brass gear walls, ivory dials, pendulums swinging from the ceiling and weights on long chains. | `#E3B32D`, `#FFF4D6` | Grand Pendulum; Moon Dial; Hourglass Tower | 'Space, then time' is neat and a swinging pendulum grabs the eye, but clock levels are well-worn and the ruby glow drifts pink. |
| 16 | **Stompy Jungle** | 39 | A sunny fern jungle with giant dinosaur skeletons half dug out of the walls, nests of speckled eggs and baby dinos stomping about. | `#5DBB3F`, `#F3EED6` | The Long-Neck; Frill Gate; The Big Nest | The one theme that is digging itself: fossils in the cliff, baby dinos to chase and a far volcano hinting at the core. |
| 17 | **Planet Squelch** | 39 | A squelchy alien planet made of yellow-green slime: dripping goo ledges, bubbling goo pools, plants with googly eyes and flying saucers parked under a bright sky. | `#9BE22D`, `#E9FF57` | The Crashed Saucer; Peeper Plant; Burp Hill | Huge kid appeal and fits the story after space, but lime is only borderline warm (it risks three cool biomes in a row) and the goo pets lean on Slime Rancher. |
| 18 | **Checker Chasm** | 37 | A black-and-white world of giant game pieces: chess towers, toppling dominoes, floating dice and piano-key ledges, with no colour at all (the one planned break from the bright palette). | `#F0EFEA`, `#1E1E24` | Rook Keep; Knight's Head; Domino Curl | Clever, but a biome with no colour looks broken on a phone, its black merges with the dark neighbours, and checker is already the house style. |
| 19 | **Safari Steps** | 37 | Golden grass terraces under a huge low sun: flat-topped trees, one tree as fat as a house, tall termite towers and a watering hole, with spotty and stripy animals everywhere. | `#D2693A`, `#F4C94F` | The Belly Tree; Termite Towers; Balloon Dock | Lovable animals, but it is a stock flat savanna with Lion King echoes, and its orange sits right on Ember Core's lava. |
| 20 | **Pillow Clouds** | 37 | A bedtime world: banks of cream cloud, toys the size of buildings and a giant moon lamp in a warm peach sky. | `#FFF1DC`, `#FFB37A` | Moon Lamp; Pillow Fort; Music Box | Solid and warm, but bedtime toys feel babyish to 10-14s and the peach and cream drift toward Blossom Valley's pink. |
| 21 | **Sticky Hive** | 36 | Inside a giant beehive: golden wax walls made of honeycomb cells, some glowing full of honey, with brown-and-yellow striped bee doors everywhere. | `#F0A31C`, `#5C3A1E` | Crown Comb; Bee Control Tower; Pollen Mill | Instant read, but kids will call it Bee Swarm Simulator, and hex cells fight the right-angle block style. (also covers: Marching Mound) |
| 22 | **Apple Core** | 36 | The pit is the hole in a giant cored apple: cream-white fruit walls, glossy red peel on every ledge, dark seeds, worm tunnels and long curls of peel. | `#F6EFCF`, `#D62B38` | The Big Bite; Seed Houses; Wiggle Bridge | Fun pun with an apple core above the real core, but the red peel breaks slot A's no-red rule and the cream walls echo Sugar Stacks (now Wafer Cliffs). |
| 23 | **Balloon Belt** | 35 | Where every lost balloon ends up: walls of packed red balloons, hundreds of white strings hanging down, and balloon animals bobbing in a bright party sky. | `#E5333F`, `#FFF4E6` | Giraffe Twist; Party Arch; Pump Tower | Lovely 'where lost balloons go' idea with the best overhead content, but balloon animals aren't real animals and it floats like both of slot C's neighbours. (also covers: Stripey Fair) |
| 24 | **Toybox Jumble** | 30 | You have fallen into a giant toy box: cliffs of wooden alphabet blocks, a teddy as big as a house, a marble run down the wall and glow-in-the-dark stars on the ceiling. | `#F2D398`, `#2F86F6` | Giant Teddy; Ring Tower; The Wind-up Train | Reads instantly but feels babyish to 10-14s, its animals are toys, and its dark starry ceiling repeats Star Side. |

## 5. How this was made, and its limits

- The seven biomes the brief chose were written from its descriptions and the five mood images (mood, palette and shape language only; no compositions, characters or creatures were taken from them).
- New biome ideas: four designers with different lenses wrote ten ideas each (40), a curator merged them, and three blind judges scored every idea, plus my four candidates for the open places, on six criteria. The backlog ranking in section 4 is theirs; their picks for all three open places differ from mine, and section 4 says how.
- Colours were picked in a colour picker and checked with `palette_check.py` v3 (ten rules, each with its source), then checked on rendered pixels under the hub's lighting preset (`research/render_check_v001.md`): the rules measured there pass after the changes; six relational rules (accent distances, one near-duplicate wall pair) fail on rendered colours although they pass in the model, and are left for the next palette pass.
- Animal ideas are original names and one-liners. None is taken on purpose from a game, film or the mood images; the name check found 18 too close to existing work: 17 were renamed and Cinder Newt kept its name with a new look (ember freckles); the second pass renamed one more (Mood Jelly).
- Nothing here is built as art. Profiles and landmark sizes are plans.
