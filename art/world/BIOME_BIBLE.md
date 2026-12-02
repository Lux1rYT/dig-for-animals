# Biome bible: Dig for Animals, the Vertical Biome World (CP1, v003)

Date: 2026-11-27. Follows `art/WORLD_BRIEF.md` section 8. Status: **Biomes 1 to 4 are built (Phase 2 and CP3a, 2026-11-30 to 2026-12-02); biomes 1 and 2 carry an "As built" note where the build differs from the plan.** Max took the CP1 decisions on 2026-11-30 (first note below). v003 (2026-12-02) writes the full entries of the three swapped-in biomes (5 Sudsy Springs, 7 Upside Outback, 9 Cheddar Moon), gives Star Side an aqua accent and glow, lifts Ember Core's wall, and rewrites the lines of Star Side and Void Isles that still described the old neighbours. All names are working names until the reference frames arrive (Max, 2026-11-30 and CP2).

**Max's decisions at CP1 (2026-11-30).** The pit is round, radius 64. Biome height is 128 studs. Each player digs on an own floor across the whole pit. The launch set takes the panel's three swaps: Sudsy Springs for Giant's Garden (biome 5), Upside Outback for Jelly Sea (biome 7) and Cheddar Moon for Nebula Nest (biome 9). Lead landmarks of about 100 studs stand. Their full entries are in v003 (2026-12-02), so sections 1 to 3 now show the launch set. They are checked for colour (section 3, in the model) and for names (web, `research/name_check_v003.json`), but not yet against the reference frames. Biomes 1 to 4, the first to be built, do not change.

**v002, after the CP1 council.** The order, every palette, the lead landmarks, several names and the cross-sections changed. v001 is kept in `versions/`. What changed and why is in `WORLD_DESIGN.md`, section 14.

**Reference frames still missing.** Images 3 to 5 of the brief (the reference game's hub and its 21 zones) were never in `art/refs/world/`. So no biome, landmark or name here has been compared with that game. The brief says to stop when an image is missing, and the council's Skeptic agreed: **please do not approve biome names or themes until the frames are checked.** Sizes, the order logic and the style can be decided without them.

**Heights** assume a band height of 128 studs (120 open, 8 for the trim band). Max chose 128 on 2026-11-30 (with 192 every height would be multiplied by 1.5). Cliffs stand only on the rings 64, 96, 128 and 160 studs from the pit centre, where our tile fits the 24 sides exactly and closes round the ring by itself (measured at 64 and 160).

**First sight rule (measured).** A digging player sees only what is above their floor. When they enter a band, they see the biome above, the trim band, the top of this biome's backdrop, its lead landmark's top, and anything hanging within about 20 studs of the ceiling (88% of the hanging stand-ins were in view; slabs floating 30 or more studs below the ceiling were not seen at all). So every biome must have: a ceiling treatment, things hanging within 20 studs of it, and a lead landmark that reaches it.

**One lead landmark per biome.** It is about 96 to 108 studs tall at band height 128 and reaches up to just under the ceiling, at least 1.5 times the next tallest landmark (full-height flow features such as Crystal Falls' pillars, waterfalls or kelp are thin connectors and are not counted); the other three landmarks are 40 to 64 studs. This goes beyond the brief's 30 to 80 studs on purpose (worldbuilding skill: the hero is at least 1.5 times anything else). With band height 192 the lead would be about 160 studs.

**The checker is modelled, not hand-picked.** Each wall has one colour; our tile darkens every other square by 15% (soft tile, bright walls; 11.5% before the rendered check) or 26% (strong tile, mid and dark walls). The second shade in each palette is computed from that, and every wall passes a minimum step. The strong tile on dark walls was checked in Studio (screenshot `WCP1_swatch_dark_biomes_close_v001.jpg`); all ten real palettes are shown in Studio in `WCP1_palette_walls_left_v4.jpg` and `WCP1_palette_walls_right_v4.jpg`.

**Names.** The brief's names were working titles. Where I kept one, an alternative is given. New this time: Neon Grid is close to a well-known film look, so I propose **Glow Circuit**; the ores Rainbow Quartz and Star Chip became Glimmer Shard and Comet Nugget, the animals Tea Panda and Jelly Cub became Origami Chick and Jam Hippo, and the Forge Spire landmark was removed, all because they were close to existing characters or items.

**Where a lead landmark can stand (checked).** A band has 120 studs of open height, so a lead of about 100 studs must start within about 16 studs of the band's bottom: on the lowest terrace, the sea bed, a low island, or hanging from the ceiling (Ember Core's crucible). Five leads in the first v002 draft stood on terraces too high for that; they were moved.

**Animal spots are spread over the height (second council).** The brief asks for 8 to 12 animal spots per biome on lower terraces and in alcoves. Spots only on the lowest terrace are below a digger's eye line for most of the band, so each biome puts about four on its lowest terrace (seen close up at the end of the band) and four to eight in alcoves of its main wall at three heights (or on islands at several heights in Star Side and Void Isles), so at any depth some are just above eye level.

**Lead landmarks differ in silhouette class (second council: six of ten were towers).** Canopy, hanging chandelier, stepped mound, stacked rings, round cluster, hanging bowl, hanging wheel, tower, diagonal, spiral: only Star Side's rocket is a tower. Three hang from the ceiling (Crystal Falls, Ember Core, Upside Outback), which also makes them the first thing a digger sees. The two neighbours among them differ in kind: a bowl hanging on chains, and a windmill growing down out of the ground overhead.

**Name check (web searches, 2026-11-27).** Two agents checked 63 place and item names and all 50 animals against existing games, films, shows and brands. Everything rated high or medium was renamed or changed: the ores Void Shard, Blue Pearl, Sky Drop and Sun Seed; the landmarks Coral Castle and Lollipop Grove, and the Prism Spire (a flow feature now falls through the Glimmer Crown instead); the biome Sugar Stacks (a slot-machine title); 17 animals; and Cinder Newt kept its name with a new look (ember freckles). Several of the 17 animals matched pets in the Roblox animal game Catch And Tame, a genre neighbour worth watching. A second pass (one agent, web searches, 2026-11-27) checked the 31 replacement names: 27 were clear and four were still too close to something, so they were renamed again: Crystal Chandelier (an item in Terraria) is now the Glimmer Crown, Square Pops (lollipop products) the Checker Lollies, Broken Stair (one letter from Brokenstar, a villain in the Warriors cat books, and an idiom) the Tumbledown Steps, and Mood Jelly (a Bliss product line) the Huetide Jelly. I searched each new name once and found nothing. The records are `research/name_check_v001.json` (first pass) and `research/name_recheck_v001.json` (second pass).

**Reference image 12 (2026-11-29).** Max's picture of the world as a layered block shows these ten biomes, by these names and in this order, with a square pit. It does not show the panel's three swaps (section 4). The colours on its strata follow this bible's chain. `screens/cp1/WCP1_strata_look_full.jpg` is the same view built in Studio from this bible's colours and the world's real sizes. Nothing in this bible changes with the pit's shape except where a profile says "ring": on a square pit a ring is a square band at the same distance from the pit wall.

## 1. The launch set and its order

| # | Biome | Brief's title | Key | Main wall | Lead landmark | One line |
|---|---|---|---|---|---|---|
| 1 | **Blossom Valley** | Blossom Valley (kept; alternative: Petal Steps) | bright, warm | 128 | Great Blossom Tree (108, canopy) | A sunny garden valley of blush-stone terraces where every tree is in bloom and lanterns hang in the air. |
| 2 | **Crystal Falls** | Crystal Falls (kept; alternative: Prism Falls) | dark, cool | 160 | Glimmer Crown (96, hanging) | A cool, dark cavern forest where giant pastel crystals grow from floor to ceiling and the water glows. |
| 3 | **Wafer Cliffs** | Candy (renamed twice: 'Sugar Stacks' is the title of a slot-machine game) | bright, warm | 96 | Layer Cake Tower (110, stepped mound) | A bakery canyon: a tall wall of stacked wafer and cake layers, icing dripping off every ledge, chocolate running down. |
| 4 | **Glow Circuit** | Neon Grid (renamed: the brief's name and look are close to a well-known film) | dark, cool | 128 | Ring Reactor (108, stacked rings) | A buried toy machine city of chunky dark blocks, with lit windows, screens and humming lights. |
| 5 | **Sudsy Springs** | new (the panel's swap for Giant's Garden) | bright, cool | 160 | Overflowing Tub (108, round cluster) | A giant's mint-tiled bathhouse kept warm by the lava below: warm pools, shower heads overhead, giant bottles and a bubble bath that has foamed all the way up to the ceiling. |
| 6 | **Ember Core** | Lava Wasteland | dark, neutral | 96 | Great Crucible (100, hanging bowl) | The middle of the planet: black rock, a ring of lava, and a giant crucible hanging from the ceiling, pouring. |
| 7 | **Upside Outback** | new (the panel's swap for Jelly Sea) | bright, warm | 128 | Topsy Windmill (104, hanging wheel) | The far side of the world, upside down: sunny gum-tree bushland hangs from the ceiling, and the terraces below it are white clouds in a bright blue sky. |
| 8 | **Star Side** | Space | dark (black sky, dark blue rock) | floating | Launch Rocket (104, tower (the only one)) | You have fallen out through the bottom of the far side's sky into open space. The undersides of its clouds are your ceiling, with an aqua glow at their edge; below them, asteroids, a ring station and a rocket hang in open space. |
| 9 | **Cheddar Moon** | new (the panel's swap for Nebula Nest) | bright, warm | 128 | Great Wedge (106, diagonal) | Out of the planet and across open space, the dig breaks into the last solid ground before the Void: a hollow moon made of cheese. You dig down one of its giant holes, where sunny yellow cliffs are full of smaller round holes with a mouse house in each, long stretchy strings of melted cheese hang from the holey crust, and deep blue space shows through the moon's broken side. |
| 10 | **Void Isles** | Void Isles (kept; alternative: Hush Isles) | dark, cool | floating | Tumbledown Steps (104, spiral) | The end of the dig: small dark islands floating in a purple sea of stars, with tall silent obelisks and a tower far away. |

### Why this order

- **Brightness alternates at every border:** bright, dark, bright, dark, bright, dark, bright, dark, bright, dark. The smallest brightness step between neighbours is 0.34 in Oklab lightness (Upside Outback to Star Side).
- **No three warm or three cool biomes in a row.** The first council found cool runs at 4-5-6 and 8-9-10 in v001; they are gone. One cool pair remains (Glow Circuit and Sudsy Springs; the v003 swaps removed the second): strict warm and cool alternation is not possible with these themes, so brightness alternates instead, which the vault allows "where the theme allows".
- **The story is kept and made literal:** you dig down past a bathhouse warmed by the lava below (Sudsy Springs) to Ember Core (the planet's core), come out of the far side's ground, which hangs upside down over a sky (Upside Outback), fall out through that sky into open space (Star Side), land in a hollow moon of cheese (Cheddar Moon), and reach the end (Void Isles).
- **Glow Circuit (the brief's Neon Grid) moved up one place** (fourth instead of fifth) so a bright biome (Sudsy Springs) sits between it and Ember Core; **Upside Outback** sits between the core and space as the far side's land, which removes the weak dark-to-dark border Ember Core to Star Side that two seats flagged.
- **Shape language changes at every border:** horizontal tiers, tall facets, vertical stacks, a grid, soft round tubs and foam, jagged steps, land hanging upside down over cloud, floating rocks, a solid holey wall and a slope, scattered flat islands.
- **The main wall stands at a different depth in neighbours** (rings 128, 160, 96, 128, 160, 96, 128, floating, 128, floating), so neighbouring cross-sections never match.

### The colour chain

![The chain strip](biome_chain_strip_v003.png)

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

### 5. Sudsy Springs

*A giant's mint-tiled bathhouse kept warm by the lava below: warm pools, shower heads overhead, giant bottles and a bubble bath that has foamed all the way up to the ceiling.*

- **Position:** 5 of 10. The bright, round, steamy break between the dark, square machine city above and the dark, jagged core below. From Glow Circuit the border goes from grid and dark to round and bright. Toward Ember Core, warm pipes, steam and a glow deep in the Great Plug's drain hint at the lava that heats the water.
- **Shape language:** Soft and round: tubs, bottles, foam balls, bubbles, domes, arches and curved pipes, made from balls, cylinders and rounded blocks. The terraces stay flat and the checker stays on the walls and ceiling, but nothing big is a box. Glow Circuit above is square blocks on a grid; Ember Core below is jagged steps and spikes.
- **First sight** (at the top of the band): A mint tiled ceiling with round skylights glowing white and shower heads on thin curved pipes, sprinkling droplets, with foam puffs growing from the tiles. Four pieces mark the directions: in the south the white crown of the Overflowing Tub's foam, with its violet bath bomb, 4 studs under the ceiling; in the east the biggest shower head, in deep teal; in the west a violet towel on a heated rail; in the north a giant bath thermometer beside the landing. Steam rises past the player.

**Palette**

| Role | Hex |
|---|---|
| Wall (part colour) and tile | `#86E3B8`, soft tile |
| Tile's dark square (computed) | `#72C19C` |
| Cap | `#F4FAF7` |
| Accent (owned by this biome) | `#8F45D8` |
| Glow | `#E6FFF5` |
| Backdrop bands, top first | `#FAFFFC`, `#E3F8EF`, `#C2EDDC`, `#97DCC4`, `#6CC6AB` |

**Dig blocks** (for the scripting session): base `#6A8A80`, alternate `#5A756D` (computed), special ore **Fizz Gem** `#8F45D8`: a grey-green block with one round violet gem in the middle, dotted with tiny white bubbles. The floor is at least 0.10 away from the wall in Oklab, so the player always sees where wall ends and floor begins.

**Cross-section** (heights in studs above the bottom of a 128-stud band; main wall: 160)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Pool deck | +8 | 64 – 128 | calm tiles in deck mint (#C2EDDC, the palette's middle backdrop band) with a white lip at the pit edge, so the white foam stays the lightest mass; round warm pools of solid mint water with glowing white middles and half-sunk bubble domes; bath stools, wash buckets and rolled towels; the Overflowing Tub in the south, the Great Plug and its drain in the east; four animal spots by the pools |
| Soap steps | +8 to +32 | at 128 | 24 studs of giant soap bars with rounded edges, white and pale lilac (#E5D6F9, a secondary colour from the accent's hue), with foam puffs along their tops; the tap's stream and the violet soap fall spill down them |
| Bath shelf | +32 | 128 – 160 | a long shelf like the edge of a giant bath, its top in deck mint like the pool deck: the Bottle Huddle, the round pool under the Big Tap, rolled towels and round soap dishes |
| Tile wall | +32 to the ceiling | at 160 | the backdrop ring: 88 studs of mint tile shaped as an arcade of tall round-topped arches, whose heads (+100 to +116) are painted with the far halls; two warm pipes curve up it, the Big Tap juts out in the south-west and the heated towel rail in the west; three story groups on round-edged ledges at +56 to +88, each one big piece, two middle and a few small: the Bottle Racks (west), the Towel Shelf (north-west) and the Soap Dish Ledge (north-east); six round porthole alcoves for animals at three heights (+48, +72, +96), away from the groups |

A wide, open hall: the main wall stands at the far ring and is also the backdrop, so the tub, the bottles and the tap stand free in the steam and are seen whole. Floors stay flat and calm, and everything standing on them is round. Nothing floats, and nothing stands over the landing at the north. Compass pieces from the top floor: S the lead's white crown and violet bath bomb; E the biggest shower head (24 studs across, deep teal, at about ring 116); W a violet towel, about 28 studs wide, on a heated rail held out from the tile wall so it hangs at about ring 150 (+96 to +118); N a giant bath thermometer on a white plaque, hung beside the landing.

**Landmarks**

- **Lead: Overflowing Tub** (about 108 studs, round cluster): a giant violet bathtub with a white rolled rim on four round feet, 56 studs long and 24 wide, standing on the pool deck in the south (180 degrees) with its long side to the pit and its middle on ring 110 (98 to 122). A lumpy heap of foam balls, 12 to 40 studs across, bulges up out of it in round lobes (about 60 studs wide over the tub and 36 at the crown, never in even tiers). The foam is white (the cap colour), with lilac (#D0AAFC, a secondary colour from the accent's hue) only in the shaded undersides of the lobes, so the heap is the lightest mass in the hall. It leans back over the soap steps to a white crown 4 studs under the ceiling, where a violet bath bomb sits half sunk, fizzing; foam spills over the rim onto the deck. From the bottom floor's raised look it fills the middle of the frame from the deck to just under the ceiling, against plain mint ceiling: no foam, shower heads or skylights from 150 to 210 degrees
- **Bottle Huddle** (about 60 studs): five giant bath bottles, 36 to 60 studs tall, huddled on the bath shelf in the south-east: round shoulders, dome and pump caps, white, lilac and violet, with round mint labels and no words; one has tipped over the shelf's edge and pours a slow violet soap fall down the soap steps
- **Big Tap** (about 44 studs): a giant white tap jutting out of the tile wall high in the south-west, its two round handles (one mint, one violet) about 14 studs under the ceiling; its curved spout pours a solid pale-mint stream about 30 studs down into a round warm pool on the bath shelf
- **Great Plug** (about 40 studs): a giant violet rubber plug pulled out of a huge round drain in the east of the pool deck, leaning on its rim against the soap steps, its white ball chain trailing over the deck; steam rises through the drain's grate of round holes, and a warm glow shows deep below it (the lava under the bathhouse)

**Prop kit:** rolled towel; soap bar with rounded edges; violet bath bomb; shampoo bottle with a dome cap; pump bottle; half-sunk bubble dome; round warm pool with a foam edge; round bath stool; wash bucket; curved steam pipe; bottle rack on a round-edged ledge; round soap dish.

**Flow features:** the Big Tap's solid pale-mint stream, from its spout into the shelf pool, then over the soap steps to the deck; a steam plume from the Great Plug's drain, from the deck to the ceiling; two warm pipes, white with mint joints, curving from the deck up the tile wall to the ceiling and puffing steam at each bend; the tipped bottle's slow violet soap fall down the soap steps.

**Floating and hanging:** five to seven shower heads, hanging from the ceiling on curved pipes 1 to 2 studs thick and sprinkling droplets, none within 20 degrees of the landing or from 150 to 210 degrees: white ones 10 to 16 studs across, and the east compass head, 24 across at about ring 116, tilted toward the pit, in deep teal (#3F9278, a secondary colour from the wall's hue) with glowing white holes; foam puffs that grow from the ceiling tiles or a shower pipe, touching it, none from 150 to 210 degrees: clusters of white balls, some with a violet bath bomb fizzing in them; the north compass piece, a giant bath thermometer hung on two short cords beside the landing (about ring 130, 11 degrees east of north, +98 to +118, clear of the rail, the deck and the name plates): a white plaque with a round top, about 28 studs wide and 20 tall, with a fat lilac tube lying across it, mint tick marks and a violet bulb that glows; nothing floats loose: big bubbles are half-sunk domes on the pools, and rising bubbles are particles only.

**Ceiling:** Mint tiles in the wall colour, with the wall's soft checker, and round skylights glowing white in the glow colour. The shower heads, the foam puffs and the thermometer hang from it. From 150 to 210 degrees it stays plain mint tile, so the lead's white crown stands out against it.

**Backdrop:** The ring-160 tile wall is the backdrop ring: the heads of its arches (+100 to +116) are painted with far bathhouse halls in the five backdrop bands, steamy white at the top to deep mint at the bottom, with round dome outlines.

**Ambience:** starts from the vault recipe "Bright cartoon". Tuned into a steam bath: a thin mint-white haze (kept thin, so the far wall stays mint and never washes to white or cream), a cool white ambient, and one warm light deep in the Great Plug's drain as the only warm note. Steam is particles, not fog. At most eight lights, shadows off, all on the lead and the heroes; the skylights and the pools' middles glow as lit parts. Particles: small rising bubbles (particles only, never loose parts); steam puffs from the pools, the pipes and the drain; droplets under the shower heads; violet fizz round the bath bombs.

**Animals that could live here** (ideas only, no models)

- **Sauna Penguin**: a penguin wrapped in a towel who came all the way from the ice for the hot pools and refuses to go home
- **Cucumber Sloth**: a sloth lying back with two cucumber slices over its eyes, far too relaxed to move
- **Lather Bear**: a big bear covered head to toe in bath foam, like a walking cloud, who strolls between the pools as if it owns the place
- **Shower Walrus**: a walrus in a shower cap that sings very loudly in the steam
- **Suds Otter**: an otter that floats on its back and scrubs its belly with a tiny soap bar

**Not this:** no toilet or anything that could read as one: no bowl with a seat or lid, no tank, no pull chain from the ceiling, no swirl at the drain, no plungers; no rubber ducks or baby bath toys: this is a giant's steamy spa, not a toddler's bath time; no cream walls: the walls and ceiling lead with mint, and white stays on lips, trim and foam; no big boxes or grids: every landmark is round, and the checker stays flat on the walls and ceiling; nothing floats loose and nothing moves: foam grows from the ceiling or a pipe, bubbles are half-sunk domes or particles; no see-through water: water and bubbles are solid or particles, with at most three see-through parts in any view; no lava colours except the small warm glow deep in the drain; no words, brands or logos on the bottles; no grime or gross jokes: everything is clean and shiny.

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): Ours is a giant's steamy bathhouse warmed by the lava below, led by a tub whose foam reaches the ceiling; no bath or water zone of the reference game was seen.

### 6. Ember Core

*The middle of the planet: black rock, a ring of lava, and a giant crucible hanging from the ceiling, pouring.*

- **Position:** 6 of 10. The planet's core and the story's turning point. The only biome that should feel a little dangerous, never scary.
- **Shape language:** Sharp, stepped and top-heavy, but friendly: jagged tops, overhangs, short stout spires with warm windows. Still right-angled blocks.
- **First sight** (at the top of the band): The Great Crucible hanging from a cracked rock ceiling on four chains, glowing fissures round it, embers rising past the player.
- **Wall motif** (the wall is too dark for the tile alone): glowing stepped cracks in the walls

**Palette**

| Role | Hex |
|---|---|
| Wall (part colour) and tile | `#5E4648`, strong tile |
| Tile's dark square (computed) | `#463435` |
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

### 7. Upside Outback

*The far side of the world, upside down: sunny gum-tree bushland hangs from the ceiling, and the terraces below it are white clouds in a bright blue sky.*

- **Position:** 7 of 10. 7 of 10, just past the core. You dug through the middle of the planet and came out of the far side's ground, so everything here is upside down, and the sky below you is the way out into space (Star Side). Bright, warm daylight between the dark core and the dark of space.
- **Shape language:** Turned over and calm: one solid, flat-bottomed land mass overhead whose every feature points down (trees, fence posts, roofs, the windmill), over soft stepped banks of cloud. Long flat lines (the land's face, the cloud tops, the horizon) crossed by things hanging straight down, and four square notches in the hanging cliff where the sky shows through. Still square blocks: clouds are stacked puffy blocks, never smooth. After Ember Core's jagged spires that point up, here everything points down; before Star Side's pieces floating in belts, here the land is one unbroken mass and nothing floats.
- **First sight** (at the top of the band): The far side's ground right overhead: mid sand and red-earth tracks with clumps of gum trees, fence posts and a drum mailbox, all hanging with their tops pointing down. To the south the Topsy Windmill's cream tower grows down out of it beside its stock tank, and through four notches in the hanging cliff the warm horizon and bright blue sky show below.

**Palette**

| Role | Hex |
|---|---|
| Wall (part colour) and tile | `#EEA67C`, soft tile |
| Tile's dark square (computed) | `#CA8D69` |
| Cap | `#F8E3C4` |
| Accent (owned by this biome) | `#22B33A` |
| Glow | `#FFF6DC` |
| Backdrop bands, top first | `#F9E3C6`, `#CDEBFA`, `#9AD8F7`, `#68BFF0`, `#3D9DE0` |

**Dig blocks** (for the scripting session): base `#8E6A55`, alternate `#795A48` (computed), special ore **Gumleaf Opal** `#22B33A`: a red-earth block with a vivid green opal seam that flashes like sun through gum leaves. The floor is at least 0.10 away from the wall in Oklab, so the player always sees where wall ends and floor begins.

**Cross-section** (heights in studs above the bottom of a 128-stud band; main wall: 128)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Cloud bank | +8 | 64 – 96 | the lowest terrace, untiled, in a cloud white (#F8FDFF, a secondary colour): flat-topped cloud blocks with stepped puffy edges, puffy blocks over its face at the pit edge too (so no sandstone or checker shows), small cloud puffs resting on it, four animal spots |
| Cloud sea | +2 | 96 – 160 | a lower sea of untiled cloud tops in the same cloud white, reaching out to the sky, so the deep blue shows above it from every depth; two sun shafts rise through gaps in it |
| Near bushland | +120 (the ceiling, facing down) | 64 – 128 | the far side's ground right overhead, a step darker than the cap (mid sand and red earth, L 0.70 to 0.75): at most eight gum clumps, the windmill and its stock tank, the homestead, the Bottle Tree, the ute and the windsock, all pointing down. Kept clear: 165 to 195 degrees inside ring 128 (round the windmill), 345 to 15 degrees inside ring 90 (the landing) and the notch sectors |
| Hanging cliff | +60 to +120 | at 128 | the main wall: 60 studs of sunlit sandstone hanging from the ceiling, with a pale sand band along its lower edge and grass tufts, a fence and small gums pointing down from it; animal alcoves at +68, +84 and +100, two at each height, between the notches |
| Far plain | +60 (facing down) | 128 – 160 | the far side's open plain, upside down and solid back to the outer wall, with a hanging treeline and fence against the sky under the cliff |
| Sky notches | +112 (the land's edge there) | 128 – 160 | four notches, each one side of the ring wide (about 34 studs at ring 128, 42 at ring 160), at about 45, 140, 220 and 315 degrees, clear of the landing and the compass pieces. They cut the cliff and the far plain up to +112 with sky behind, so the top floor sees the horizon and blue through them (about +92 to +112 at ring 160). The Homestead and the Bottle Tree hang in front of two of them, so the reveal shows both against sky |

The world turned over: land on top, sky below. The land is one solid mass from the pit's edge to the outer wall; the notches cut only its lower part, so nothing overhead can read as a floating rock. For the land, the floor column gives the height of its downward face. From the pit the upper half of the view is land and the lower half is sky; the windmill's wheel hangs still where they meet.

**Landmarks**

- **Lead: Topsy Windmill** (about 104 studs, hanging wheel): A giant outback windmill hanging upside down on the south side of the pit. Its tower grows down out of the ground overhead at ring 94, in a clear patch (no gums from 165 to 195 degrees inside ring 128): four chunky cream legs (the cap colour), 24 studs apart at the ground and 6 apart at the head, with three levels of cross braces, a ladder, and a railed platform just above the head (where a normal windmill has it below). Under the head hangs a still 56-stud wheel of 18 vivid green blades with white tips round a white hub at +44. The wheel spans +16 to +72 and is centred near ring 92; its lowest blade is 8 studs above the cloud bank and its nearest blade at about ring 70. The head is turned about 55 degrees toward the east, so the green tail vane (a 27-stud boom and an 18 by 14 vane, reaching about ring 125) shows beside the wheel on the right of the reveal frame; budgies perch along it. The stock tank (the S compass piece) sits on the ground beside the tower's root. From the bottom floor's raised look the windmill fills the middle of the frame from 2 to 46 degrees up: the wheel's upper third is against the sandstone cliff, the rest against the sky's light and mid blues, and the cream tower leads the eye up into the ground overhead. Solid legs and an upright wheel: no chains, no bowl, nothing turns. Value exception, kept on purpose: the green wheel (Oklab L 0.67) is the frame's one dark shape. It is 0.12 darker than the cliff (0.785), 0.10 to 0.18 darker than the sky behind its lower part (0.77 to 0.85), 0.08 darker than the far plain behind its hub (0.75) and 0.26 darker than the cream legs (0.925); against the cliff's darker tile square (0.696) it reads by hue. Cream blades (0.973) would merge with the cream legs, the clouds (0.99) and the horizon band (0.926), so the dark silhouette is the stronger read, and nothing else in the frame is darker.
- **Hanging Mesa** (about 64 studs): The W compass piece, at about 270 degrees: a flat-topped hill turned over. A straight-sided block about 40 studs wide hangs 64 studs from the ceiling in front of the hanging cliff (rings 96 to 124). A 4-stud shadow gap separates its back from the cliff, so it reads as a hill and not a bump in the wall; it is joined to the ceiling all along its top. Its sides are red earth from the dig colour's family (#A6694B, L 0.58, 0.21 darker than the cliff) with vertical runnels, never level stripes (those are Wafer Cliffs' layers). Its bottom face is the pale sand rim (the cap colour), with small white-trunked gums pointing down and one warm-white Neon lamp on a short post.
- **Bottle Tree** (about 56 studs): At about 220 degrees, ring 110, in front of a sky notch, so it stands against sky at the right edge of the reveal frame (36 degrees right of centre). It grows down from the ceiling: a fat pale grey trunk shaped like a bottle (#D3C9BD, L 0.84), with stepped bulges, narrowing to a short neck and a round crown of light green leaves (#66CB79, L 0.76) that points at the clouds, its bottom at +64. Budgies perch in it. Its greens stay lighter than the wheel's, so the wheel is still the frame's one dark shape.
- **Roof-Down Homestead** (about 50 studs): At about 140 degrees, ring 110, in front of a sky notch, so it stands against sky at the left edge of the reveal frame (36 degrees left of centre). It hangs from the ceiling: an outback farmhouse whose short stumps go up into the ground, with white walls, a wide veranda all round with its posts pointing down, green window frames and a green veranda rail with budgies on it, a faded red-earth corrugated roof (#C59174, L 0.70) and a chimney pointing at the clouds, its bottom at +70. A small rainwater tank hangs beside it with its cone roof down, and warm lamps glow under the veranda. The red roof against the pale horizon (0.926) makes the upside-down read.

**Prop kit:** gum clump: three gums with white trunks, two or three branches showing and wide, irregular crowns of three or four stepped pale-sage blocks (#A1B99B), saltbush at their roots; at most eight clumps; fence run with posts pointing down; drum mailbox on a post; rainwater tank, cone roof down; big upside-down ute (the E compass piece, no brand); windsock mast (the N compass piece); red-earth track slab; saltbush and dry grass tuft; sandstone boulder pile; row of perched budgies; cloud puff (three sizes), resting on cloud or a gum crown.

**Flow features:** the windmill's pipe running across the ground overhead to its stock tank and on to the homestead's rainwater tank; two warm sun shafts slanting up from the sun below through gaps in the cloud sea (the only see-through parts); a red-earth track winding across the ground overhead from the ute past the homestead to the windmill, with a fence along it.

**Floating and hanging:** nothing floats loose: budgies perch in rows on the windmill's vane, the fences, the Bottle Tree and the veranda rail; cloud puffs rest on the cloud bank or snag on a gum crown (a few within 20 studs of the ceiling), never alone in the air; gum leaves drifting up toward the land are particles, not parts.

**Ceiling:** The far side's ground, upside down. It is a step darker than the cap, so it never becomes the brightest field: mid sand (#C4A988, L 0.75) with red-earth tracks (#C59174, L 0.70), saltbush and dry grass. Gums hang 12 to 24 studs down in at most eight clumps of three, with white trunks, two or three branches showing and wide, irregular pale-sage crowns: never a thin stalk under a round ball. No gums from 165 to 195 degrees inside ring 128, in front of the notches, or anywhere from 345 to 15 degrees inside ring 90 (the landing, the rail and the north plates). Fence runs point their posts down, and a drum mailbox hangs by the track. The four compass pieces sit in the top-floor strip, each with one warm-white Neon accent. S: the windmill's stock tank, a closed corrugated drum 28 across and 16 deep in silver grey (#D5DBE3, L 0.89) with a green band, on the ground on the east side of the tower's root, tagged with the cream tower root so the two read together. E: a big upside-down ute, 30 long and 14 deep, in the accent green with a white stripe, its wheels on the ground overhead and Neon headlights. N: a stout white mast hanging 18 studs from the ground beside the landing (about 10 degrees, ring 100), with a fat white windsock with green rings held out to the east and a Neon lamp at its tip. W: the Hanging Mesa. It is all one piece with the hanging cliff and the far plain.

**Backdrop:** Sky only, no far land: five bands from the top down. The warm pale horizon (about +100 to +120) shows through the notches, right under the land's edge there; then pale blue (+76 to +100), light blue (+44 to +76) and mid blue (+16 to +44), which fill the sky under the main land and sit behind the windmill's wheel; the deepest blue is only in the bottom 16 studs. Flat white cloud banks. A warm-white sun with a soft ring sits low in the deepest blue to the south-west, so it comes into the reveal's pan beside the windmill without lighting it from behind.

**Ambience:** a new recipe, "Sun below". Bright cartoon turned over. The warmest light falls on faces that point down, so the ground overhead reads as sunlit and never as a dark cave roof, while its own colour keeps it a step darker than the cap. Cloud tops get a cooler, softer light; no global shadows; a thin pale-blue haze so the far sky fades while the land stays crisp. Glow comes from Neon (the sun, the compass pieces' lamps, the veranda lamps); real lights: the landing's and two under the veranda. Nothing moves: no scripts in the biome, only particles. Particles: gum leaves drifting up toward the land (they fall the far side's way); soft cloud wisps at the cloud bank's edge; a slow glitter round the sun below.

**Animals that could live here** (ideas only, no models)

- **Dizzy Wombat**: a round wombat that dug all the way through from our side and is still a bit dizzy
- **Flip Koala**: a koala that naps hanging from an upside-down gum and thinks everyone else is the wrong way up
- **Stilt Emu**: a long-legged emu that cannot fly but strides across the clouds anyway, very proudly
- **Loop Budgie**: a bright green budgie that flies loops and always lands the wrong way up
- **Brolly Lizard**: a frilled lizard that opens its frill like an umbrella and floats gently down onto the clouds

**Not this:** never call it, or anything in it, 'the Upside Down' (a TV show's name); no loose floating land, rocks, birds or clouds: the land is one solid mass and everything else perches or rests (Star Side's floating rocks are just below); no chains, bowls or pouring from the ceiling (Ember Core's crucible hangs just above); nothing moves and nothing falls from the land: the wheel is still, birds perch, and there are no waterfalls, so nothing looks the right way up; no flags, brand logos or mascots, no famous film or TV characters, no boxing kangaroo; no real sacred or famous places (no Uluru) and no Aboriginal art patterns or cultural objects as decoration; no orange-red sand: the ground is mid sand and red-brown earth, so it never echoes Ember Core's lava; no checker on the clouds (a white tiled look is Sudsy Springs'); no sky blue on any part (it is Cheddar Moon's accent): blue stays in the backdrop.

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): Ours is the far side of our own planet, reached by digging through the core: its land hangs overhead as one solid mass, the floor is cloud, and the lead is an upside-down windmill. The reference game's zones were not seen.

### 8. Star Side

*You have fallen out through the bottom of the far side's sky into open space. The undersides of its clouds are your ceiling, with an aqua glow at their edge; below them, asteroids, a ring station and a rocket hang in open space.*

- **Position:** 8 of 10. Black space after Upside Outback's bright sky. The first biome with no cliffs.
- **Shape language:** Clean and floating: boxes, dishes, rings, in three staggered belts; emptiness only in the backdrop.
- **First sight** (at the top of the band): The bottom of the far side's sky as the ceiling (the undersides of white cloud banks thinning to an aqua glow at their edge), the nose of the Launch Rocket and satellites hanging just under it.

**Palette**

| Role | Hex |
|---|---|
| Wall (part colour) and tile | `#3F4C8F`, strong tile |
| Tile's dark square (computed) | `#2F386A` |
| Cap | `#D6DAEC` |
| Accent (owned by this biome) | `#00F5E4` |
| Glow | `#33E8FF` |
| Backdrop bands, top first | `#070A1C`, `#0B1030`, `#131A4A`, `#1F2A6E`, `#33408F` |

**Dig blocks** (for the scripting session): base `#31374C`, alternate `#242938` (computed), special ore **Comet Nugget** `#00F5E4`: a dark rock block with a small aqua ice lump inside. The floor is at least 0.10 away from the wall in Oklab, so the player always sees where wall ends and floor begins.

**Cross-section** (heights in studs above the bottom of a 128-stud band; main wall: floating)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Near belt | +10 to +30 | 66 – 100 | small asteroids near the pit with craters, flags and animal spots, with more on islands higher up |
| Ring Station | +60 | 120 – 150 | a ring of modules circling the whole gallery like a broken necklace, the solid thing at every depth |
| High belt | +90 to +110 | 110 – 160 | satellites, dishes and comet trails |

No terraces and no cliffs. Three belts at staggered heights plus the Ring Station give something to look at from every depth. The nearest rocks still keep outside the dig cylinder.

**Landmarks**

- **Lead: Launch Rocket** (about 104 studs, tower (the only one)): a chunky rocket with a pointed nose and big flared fins (so it never reads as a stepped skyscraper) on a gantry rising from the biggest asteroid, which floats low (about +10), its nose just under the ceiling, engine glowing
- **Asteroid Base** (about 60 studs): stepped cube domes and an antenna on a big asteroid, joined by tubes
- **Wheel Station** (about 55 studs): a square wheel of modules with solar panels, standing still
- **Dish Field** (about 40 studs): five dishes of stepped sizes on one asteroid, all pointing at the pit

**Prop kit:** asteroid, small; asteroid, medium; crater slab; satellite; solar panel; flag; dish; cargo pod; moon buggy; ice chunk.

**Flow features:** a tether cable the full height of the band with lights along it; two diagonal comet trails; the rocket's engine glow as a light column.

**Floating and hanging:** everything: small debris, tools, a lost boot; satellites within 20 studs of the ceiling; twinkling star blocks.

**Ceiling:** The bottom of the far side's sky seen from below: the undersides of white cloud banks, thinning to an aqua glow at their edge, with dark space beyond them.

**Backdrop:** Near-black navy with star specks, one teal-violet nebula band and a ringed planet half behind it.

**Ambience:** starts from the vault recipe "Readable night". Clear air with almost no haze, so far objects stay sharp; ambient high enough to read the blue rock. Particles: slow star twinkle; dust behind the comets.

**Animals that could live here** (ideas only, no models)

- **Crater Bunny**: a rabbit that jumps too far in the low gravity
- **Orbit Owl**: an owl that circles the same spot and never lands
- **Asteroid Armadillo**: it rolls up and looks exactly like a rock
- **Rocket Hamster**: a hamster whose wheel is a little thruster
- **Comet Kitten**: a white kitten with a long sparkling tail

**Not this:** no aliens with guns, no real space brands or flags; no purple-pink sky (that is Void Isles); no clutter in the backdrop.

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): It is open space under the far side's sky, with the sky's cloud banks as the ceiling and a ring station round the pit. The reference game was not seen.

### 9. Cheddar Moon

*Out of the planet and across open space, the dig breaks into the last solid ground before the Void: a hollow moon made of cheese. You dig down one of its giant holes, where sunny yellow cliffs are full of smaller round holes with a mouse house in each, long stretchy strings of melted cheese hang from the holey crust, and deep blue space shows through the moon's broken side.*

- **Position:** 9 of 10. 9 of 10, and the last solid ground before the Void. The one solid, sunny biome between two dark floating ones: Star Side above is open space with floating rocks, Void Isles below is small dark islands in a sea of stars, and here you are inside a hollow cheese moon whose wall stands round the pit on ring 128 (neither neighbour has a wall).
- **Shape language:** Solid, heavy and holey, set on a slant: thick flat-faced cheese blocks and one giant wedge, all standing on the ground and full of round holes in three sizes, with long diagonals (the wedge's slope, stretched strings). Star Side above is floating boxes, dishes and rings; Void Isles below is scattered flat islands and obelisks; here everything stands on solid ground. Still right-angled blocks: only the holes are round.
- **First sight** (at the top of the band): The moon's holey crust seen from inside as the ceiling, its big round holes showing deep blue space and the small white sun, strings of melted cheese sagging between them with blue mouse lanterns, and four tops round the strip: the Great Wedge's cream top block (S), the Cheese Crane's jib (N), a rind-brown stack of mouse houses (E) and a moonglow lantern post (W).

**Palette**

| Role | Hex |
|---|---|
| Wall (part colour) and tile | `#FFCF3F`, soft tile |
| Tile's dark square (computed) | `#D9B036` |
| Cap | `#FFF0B3` |
| Accent (owned by this biome) | `#3FA9FF` |
| Glow | `#E8F0FF` |
| Backdrop bands, top first | `#3E4686`, `#46509A`, `#5260A6`, `#6474B4`, `#7E8CC4` |

**Dig blocks** (for the scripting session): base `#8F7A4A`, alternate `#7A683F` (computed), special ore **Sky Vein** `#3FA9FF`: a dusty brown block of old rind with thin branching veins of sky blue running through it, like the blue in blue cheese. The floor is at least 0.10 away from the wall in Oklab, so the player always sees where wall ends and floor begins.

**Cross-section** (heights in studs above the bottom of a 128-stud band; main wall: 128)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Hole floor | +8 | 64 – 128 | the floor of the giant hole: cream with shallow round dimples, a small mouse colony of holey cheese blocks (east and west, never in front of the wedge), four animal spots; the Great Wedge stands here on the south side |
| Hole wall | +8 to +64 | at 128 | 56 studs of yellow cheese cliff full of round holes in three sizes (the biggest dark ones between 150 and 210 degrees, behind the wedge's lower slope), a mouse house in every big one, with blue rope ladders, antenna masts and small rope winches; three animal alcoves (+20, +36, +52) |
| Colony ledge | +64 | 128 – 160 | a ledge inside the hole with deep blue space beyond it, through the moon's broken side: cream with round dimples; on it the Cheese Crane (N, about 12 degrees, beside the landing), a rind-brown stack of mouse houses (E), the Big Stretch (about 140 degrees), the Hole Hotel (about 220) and a tall moonglow lantern post (W) |

Inside a giant hole in a hollow moon: a bright cheese wall close round the pit, a ledge on top, and beyond the ledge the moon's broken side open to deep blue space. The yellow carries the brightness and the cream wedge is the lightest mass. Holes are always round, made two cheap ways in two darker, warmer shades computed from the wall colour. A face hole is two flat Cylinder parts on the wall: a disc of darker cheese with a smaller disc of deep shadow set high inside it, so a lit crescent shows at the bottom (2 parts; 8, 14 or 24 studs across). A deep hole, for alcoves and mouse houses, is a square gap in the wall blocks with a 45-degree wedge in each corner (an octagon) and a dark disc at the back (5 parts). All the holes come to about 300 parts. Animal spots, 11 in all: four on the hole floor, three wall alcoves (+20, +36, +52), two flats in the Hole Hotel (+76, +92), one on the Cheese Crane's stand (+80) and one in a deep hole in the Big Stretch's ceiling lump (+104).

**Landmarks**

- **Lead: Great Wedge** (about 106 studs, diagonal): a giant wedge of cheese on the hole floor (+8) on the south side, its face square to the pit (rings 100 to 110) and its back on about ring 118, with the floor in front of it kept clear. Its tall end, at about 188 degrees, ends in a flat-topped block about 26 wide from +96 to +114 (6 studs under the ceiling). From that block the slope runs down east at about 55 degrees to its foot at about 141 degrees, all inside ring 128: one smooth face (wedge parts, never steps). The triangle face is the cap cream, the lightest mass in the biome, with a band of darker golden rind along the slope and up the tall end; the wall's biggest dark holes sit behind its lower slope. Big round holes in its face hold mouse houses with sky-blue doors and lit windows, and a sky-blue lantern hangs from the top block. lead.angle about 172 (the wedge's middle): the pan climbs the slope from east to west, and the top block is the S compass piece.
- **Big Stretch** (about 56 studs): on the ledge at about 140 degrees, where the ceiling sags into a lump and stretches down to a cheese mound on the ledge: a bundle of melted cheese strings joins them, thin in the middle like an hourglass, with mice climbing it. A deep hole in the lump holds an animal spot (+104). It stands in the left of the reveal frame.
- **Hole Hotel** (about 44 studs): on the ledge at about 220 degrees, a chunky stack of two holey cheese blocks, the top one set on a slant; every hole is a mouse flat with a blue door and a lit window, with antenna masts and small rope winches, and two flats are animal spots (+76, +92). It comes into the right of the reveal frame as the pan ends.
- **Cheese Crane** (about 52 studs): on the ledge at about 12 degrees, just east of the landing (never in front of the rail notch or the deck): a sky-blue crane on a stepped cream stand, its jib reaching east and lifting a holey cheese block on a rope, with an animal spot on its stand (+80). Its jib and block are the N compass piece.

**Prop kit:** holey cheese block (small and large); round hole, face or deep (flat discs, corner wedges); mouse house front (blue door, lit round window); blue rope ladder; antenna mast; blue space helmets on hooks; small rope winch; moonglow lantern (blue frame, white Neon); cheese string (two or three sagging pieces); dimple (two flat discs); mouse figure (sitting, waving or climbing).

**Flow features:** four long strings of melted cheese from holes in the ceiling down to the hole floor, at about 50, 110, 250 and 310 degrees (never between 140 and 220), sagging a little, with mice climbing them; the Big Stretch's bundle of strings from the ledge up to the ceiling; one pale shaft of sunlight from the sun hole onto the Great Wedge (the only see-through part).

**Floating and hanging:** short cheese strings sagging between the ceiling's holes, 8 to 20 studs down; blue mouse lanterns hanging on those strings within 20 studs of the ceiling; cheese crumbs drifting slowly up in the low gravity (particles).

**Ceiling:** The moon's crust seen from inside: yellow cheese with big round holes, so many that almost half of it is sky. Each hole is a deep blue disc with stars, in the backdrop's top band or lighter, never near-black. The biggest sits right behind the Great Wedge's top block (about ring 128) and holds the small white sun off to one side. Short strings of melted cheese sag between the holes 8 to 20 studs down with blue mouse lanterns on them, and at about 140 degrees the crust sags into the Big Stretch's lump.

**Backdrop:** Space seen through the moon's broken side: deep blue at the top to a soft periwinkle at the bottom (the Void's light from below), lifted well off black, with star specks and one small far cheese moon. No planet and no nebula (those are Star Side's).

**Ambience:** a new recipe, "Moon day". A new recipe made from Bright cartoon: the same high ambient light, so the yellow walls carry the brightness, but a cool white top light (the small sun overhead, seen through the crust), almost no haze so the deep blue sky stays deep and the far wall stays sharp, a little more contrast, and bloom only on the Neon sun and lanterns. It keeps the underground rule (no global shadows, the sun straight overhead). It differs from Readable night (Star Side) by its bright walls, and from Bright cartoon by its blue sky, cool light and clear air. Glow comes from Neon (the sun, lantern panes and mouse-house windows), with about six real lights. Particles: cheese crumbs drifting slowly up; puffs of moon dust where the mice hop; a slow twinkle of stars in the ceiling's holes.

**Animals that could live here** (ideas only, no models)

- **Moon Mouse**: a grey-lilac mouse in an open round space helmet who never lets go of its wedge of cheese
- **Swiss Moo**: a stocky little cow whose spots are round holes; the mice say the whole moon began as her milk
- **Stretch Pup**: a dachshund puppy that stretches like melted cheese when it yawns
- **Dust Chinchilla**: a round grey chinchilla that rolls in moon dust and comes out sparkling
- **Lookout Puffin**: a puffin that nests in a round hole in the wall and keeps watch from it, its orange beak poking out

**Not this:** no crackers, no knife, no grater or other kitchen tools, and no robot on the moon (a cheese moon with crackers is the joke of A Grand Day Out, a Wallace and Gromit film); no famous cartoon mice (no Jerry, Mickey, Speedy and the like): plain original mice, never yellow, with no gloves or shorts, and no arched mouse holes in a skirting board; no telescope (Moon Mouse, a 2024 picture book, has a mouse watching Earth through one from the moon); no mousetraps, cages or chain-reaction machines (the board game Mouse Trap), and no washing lines or socks (they read young); no square holes (on yellow they read as a sponge), no red spots (pizza) and no near-black sky; no cake layers or icing drips (Wafer Cliffs), no rings, dishes or rockets (Star Side), no floating islands (Void Isles).

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): Ours is the inside of a hollow cheese moon between space and the Void, with a giant cream wedge as the lead and a mouse colony in its holes. The reference game was not seen.

### 10. Void Isles

*The end of the dig: small dark islands floating in a purple sea of stars, with tall silent obelisks and a tower far away.*

- **Position:** 10 of 10. The last biome. Under it is only the sealed floor with the locked hatch.
- **Shape language:** Scattered and flat-topped: low floating islands with wide gaps of starry sky between them, short obelisks, slabs and a broken stair. Only the far backdrop tower is tall.
- **First sight** (at the top of the band): The cheese moon's underside above, dusty rind with round holes glowing warm yellow, the top of the Tumbledown Steps stopping in mid-air, islands and drifting cubes hanging at every height.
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

**Ceiling:** The cheese moon's underside seen from below: dusty rind with round holes glowing warm yellow, thinning into a starfield at the edge.

**Backdrop:** Near-black at the top through purple to a violet glow at the bottom, with star specks and one far tower silhouette (the brief's far tower lives here, not as a landmark).

**Ambience:** starts from the vault recipe "Void". Lifted from the recipe's brightness so islands and players always read; heavy haze fades the far islands. Particles: slow star dust; specks that pulse on the obelisks.

**Animals that could live here** (ideas only, no models)

- **Drift Manta**: a small manta that swims through the air between islands
- **Star Moth**: a moth with wings like a piece of night sky
- **Amethyst Tortoise**: a tortoise with a crystal cluster for a shell
- **Starlit Kitten**: a black kitten whose eyes are two stars
- **Echo Owl**: an owl that answers a second after you speak

**Not this:** no tall dark humanoid creatures (the mood image has some; they are not ours to use); no horror; no solid cliffs.

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): Ours is the bottom of a dug world, lit from above by the cheese moon's glowing holes, with a broken stair and a far tower. The reference game was not seen.

## 3. Colour chain check (palette_check.py v3)

```
#  biome                 wall     L     C  hue  key    temp    tile    step    lum  floor   ore  cap+
1  Blossom Valley     #E6A9B6  0.80  0.07    5  bright warm    soft   0.089  0.486   0.28  0.34 +0.06
2  Crystal Falls      #1C5A55  0.43  0.06  188  dark   cool    strong 0.077  0.082   0.11  0.48 +0.23
3  Wafer Cliffs       #F3CC8E  0.86  0.09   79  bright warm    soft   0.099  0.642   0.30  0.26 +0.07
4  Glow Circuit       #22366A  0.35  0.09  266  dark   cool    strong 0.060  0.040   0.11  0.60 +0.43
5  Sudsy Springs      #86E3B8  0.85  0.11  163  bright cool    soft   0.096  0.635   0.25  0.25 +0.13
6  Ember Core         #5E4648  0.42  0.03   13  dark   neutral strong 0.075  0.072   0.17  0.47 +0.06
7  Upside Outback     #EEA67C  0.79  0.10   51  bright warm    soft   0.090  0.469   0.23  0.24 +0.14
8  Star Side          #3F4C8F  0.44  0.11  273  dark   cool    strong 0.081  0.082   0.12  0.55 +0.45
9  Cheddar Moon       #FFCF3F  0.87  0.16   89  bright warm    soft   0.100  0.662   0.30  0.26 +0.08
10 Void Isles         #4E2E7C  0.38  0.13  299  dark   cool    strong 0.068  0.050   0.11  0.43 +0.15

Borders (upper -> lower): dL, hue gap, chroma step, distance of the walls; how many of the three differ
  Blossom Valley   -> Crystal Falls    dL 0.37  hue 177  dC 0.01  dist 0.39  2 of 3  ok
  Crystal Falls    -> Wafer Cliffs     dL 0.44  hue 109  dC 0.03  dist 0.46  2 of 3  ok
  Wafer Cliffs     -> Glow Circuit     dL 0.52  hue 173  dC 0.00  dist 0.55  2 of 3  ok
  Glow Circuit     -> Sudsy Springs    dL 0.50  hue 103  dC 0.01  dist 0.52  2 of 3  ok
  Sudsy Springs    -> Ember Core       dL 0.43  hue 150  dC 0.08  dist 0.45  2 of 3  ok
  Ember Core       -> Upside Outback   dL 0.36  hue  38  dC 0.07  dist 0.37  2 of 3  ok
  Upside Outback   -> Star Side        dL 0.34  hue 138  dC 0.01  dist 0.40  2 of 3  ok
  Star Side        -> Cheddar Moon     dL 0.43  hue 177  dC 0.05  dist 0.51  2 of 3  ok
  Cheddar Moon     -> Void Isles       dL 0.49  hue 150  dC 0.03  dist 0.56  2 of 3  ok

Accents: hue; the nearest accent by hue within two places; distance to neighbours' colours and own wall
  Blossom Valley   #F2286E  hue    8  nearest within two  66 (Crystal Falls)  tightest neighbour colour 0.34 (Crystal Falls cap)  own wall 0.23
  Crystal Falls    #C9A6FF  hue  302  nearest within two  41 (Wafer Cliffs)  tightest neighbour colour 0.12 (Blossom Valley cliff)  own wall 0.40
  Wafer Cliffs     #2F7BFF  hue  261  nearest within two  41 (Crystal Falls)  tightest neighbour colour 0.22 (Glow Circuit glow)  own wall 0.39
  Glow Circuit     #FFA022  hue   66  nearest within two  32 (Ember Core)  tightest neighbour colour 0.11 (Wafer Cliffs cliff)  own wall 0.51
  Sudsy Springs    #8F45D8  hue  303  nearest within two  42 (Wafer Cliffs)  tightest neighbour colour 0.24 (Ember Core cap)  own wall 0.42
  Ember Core       #FF4A1F  hue   34  nearest within two  32 (Glow Circuit)  tightest neighbour colour 0.18 (Upside Outback cliff)  own wall 0.31
  Upside Outback   #22B33A  hue  145  nearest within two  41 (Star Side)  tightest neighbour colour 0.26 (Star Side glow)  own wall 0.26
  Star Side        #00F5E4  hue  186  nearest within two  41 (Upside Outback)  tightest neighbour colour 0.17 (Cheddar Moon glow)  own wall 0.47
  Cheddar Moon     #3FA9FF  hue  247  nearest within two  61 (Star Side)  tightest neighbour colour 0.17 (Star Side glow)  own wall 0.35
  Void Isles       #D93CFF  hue  319  nearest within two  72 (Cheddar Moon)  tightest neighbour colour 0.39 (Cheddar Moon glow)  own wall 0.33

Temperatures: Blossom=warm Crystal=cool Wafer=warm Glow=cool Sudsy=cool Ember=neutral Upside=warm Star=cool Cheddar=warm Void=cool

0 problem(s)
```

**Calmer dig floors (2026-12-01, Max's CP2 decision 2).** The CP2 council found the floor, half of every level view, the most saturated surface in Blossom Valley and near-black in Crystal Falls. Every dig base keeps its hue; its Oklab chroma is at most half the old value and at most 0.6 of its wall's; bright floors sit at least 0.15 under their wall on screen, dark floors are lifted as far as the 0.10 floor-to-wall rule allows. The floor pattern is the same overlay at 2-stud squares. The note below describes the floors before this change. The swapped-in biomes 5, 7 and 9 (v003) follow the same rule: chroma at most 0.6 of the wall's, and 0.23 to 0.28 under their walls in the model.

**Checked on rendered pixels (2026-11-27, `research/render_check_v001.md`).** The colour rules above are a model. Sampled from Studio captures under the hub lighting, for the per-biome rules (checker, floor, ore, cap) the model held for the five dark biomes but not for the five bright ones. Before the changes, 11 rendered failures: the soft tile's checker at 0.049 to 0.058 on all five bright walls (rule 0.06), so the soft tile went from 11.5 % to 15 %; the floors of Blossom Valley, Wafer Cliffs and Nebula Nest only 0.05 to 0.07 from their walls (rule 0.10), because a floor's top face catches more light than a wall; the ores of Jelly Sea (0.18) and Nebula Nest (0.19, wide view) under 0.20; and Nebula Nest's white cap only +0.02 above its near-white wall (rule +0.05). The three floors are now darker and earthier: a first fix made them more saturated and loud; the darker ones measured better for Blossom Valley and Wafer Cliffs and slightly worse for Nebula Nest (0.13 against 0.14), all above 0.10. Nebula Nest's wall is now `#E8CBA2` (cap +0.066) and Blossom Valley's cap `#B2F088` (+0.068; it had fallen under the line only after the stronger tile). Neon brightens and saturates: the strongest channels rise about 1.4 to 1.9 times and clip, and at lower scales the weakest falls to zero; eight of the ten glows rendered as plain yellow, cyan or magenta, six of them more than 15 degrees off their intended hue. Every glow and ore is now a Neon part colour (the colour times a measured scale, 0.5 to 1.0) whose rendered hue stays within 14 degrees (glows, close view) or 15 degrees (ores) of the intended one, in Oklch hue; the glow rules are checked on the measured render (`glow_neon.rendered`). After the changes the rules measured on rendered pixels pass (checker step, floor, ore, cap, glow hue, glows alike, no magenta glow), with small margins (0.008 to 0.09; caps measured in the wide view only), under one lighting preset and one wall orientation. The Neon part colours printed in each palette table are the colour times the scale, rounded to hex; `BiomePalette.luau` exports them exactly. Six relational rules fail on rendered colours although they pass in the model: the accents of Blossom Valley and Ember Core (0.08 apart, rule 0.10), Crystal Falls' accent against Blossom Valley's wall (0.09, rule 0.10), the accents of Jelly Sea and Star Side (0.18, rule 0.20), Nebula Nest's accent against Star Side's cap (0.13, rule 0.15) and its own wall (0.19, rule 0.20), and the walls of Star Side and Void Isles (hue gap 24, rule 25). Three involve the biomes the panel would swap, and the swaps (v003) replace those colours; the other three are for the next palette pass. The palettes of 5, 7 and 9 and Star Side's new accent and glow are checked in the model only; each gets a rendered check when it is built. Two near-misses that no rule tests stay on that check's list: Star Side's aqua accent is 0.07 from Sudsy Springs' mint wall (three places apart), and Upside Outback's sandstone is 0.09 from Wafer Cliffs' wall (four places apart).

**Ember Core's wall lifted (v003, 2026-12-02).** The CP3b spec's light model, checked by its critic, found the old wall `#4A3436` rendering at about Oklab L 0.32, with the dig floor only 0.089 from it (rule 0.10); Glow Circuit's wall had to be lifted after its council for the same reason. The wall is now `#5E4648` (L 0.42, still the dark key): the floor sits 0.17 from it and every chain rule still passes in the model. Not yet checked on rendered pixels.

## 4. Backlog for weekly updates (ranked by the panel)

**How the panel ran (2026-11-27).** Four designers with different lenses wrote 40 ideas. A curator merged look-alikes (23 kept) and dropped two that were Blossom Valley in another colour. Three blind judges (Player, Art Director, Skeptic) scored the 23, plus my four candidates for the open places, on six criteria of 0 to 10: reads in a second, uses the full height, contrast with its neighbours, originality, animals, and cost to build. A score is the sum of the six medians, out of 60. The table leaves out my launch ten; their scores are below.

**The panel disagrees with three of my launch picks.** For each open place, the panel's top score beat my candidate. Place A is biome 5, the bright break between Glow Circuit and Ember Core: **Sudsy Springs 49** against Giant's Garden 39. Place B is biome 7, just past the core: **Upside Outback 49** against Jelly Sea 39. Place C is biome 9, between Star Side and Void Isles: **Cheddar Moon 47** against Pillow Clouds 37 and my Nebula Nest 34. For B and C all three judges named the same idea as their own pick. For A they split: the Art Director picked Sudsy Springs, the Player Advocate Stompy Jungle (39) and the Skeptic Capy Swamp (44). My candidates lost most on originality (Giant's Garden 3, Jelly Sea 2) and Nebula Nest on reading in a second (3).

**Swapped: Max's decision of 2026-11-30.** All three swaps keep the story: a bathhouse warmed by the lava below, the far side's land hanging upside down just past the core, and a moon made of cheese on the way out through space. Their main wall colours also keep the chain's rules: bright and dark still alternate at every border, and no three biomes in a row are warm or cool (checked with `palette_check.py`'s brightness and temperature functions on the panel's colours). Accents, glows, floors and full entries are written in v003 (2026-12-02). Star Side's accent and glow changed from yellow and amber to aqua, so no yellow sits next to Cheddar Moon's yellow wall. The panel's cautions go with them. Sudsy Springs should lead with mint, so it does not echo Wafer Cliffs' cream, and its see-through water and bubbles must stay cheap on phones. Upside Outback's hanging land must be one solid mass fixed to the wall, so it does not look like Star Side's floating rocks. Cheddar Moon needs round holes (square holes on yellow read as a sponge) and no crackers or knife (the cheese moon with crackers is the joke of *A Grand Day Out*, a Wallace & Gromit film).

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
- v003 (2026-12-02): the three swapped-in entries. Their palettes were chosen first and together, because the colour rules are relational (a duck-yellow accent for Sudsy Springs was tried and failed two rules). One agent per biome then drafted the entry from the panel's backlog item and cautions. A web name check covered every new name (`research/name_check_v003.json`), and an adversarial critic read all three entries (`research/phase3/swap_entries_critique_v001.md`: no blockers, 14 majors, 17 minors); every finding was applied or decided, and the decisions are listed at the end of that file.
