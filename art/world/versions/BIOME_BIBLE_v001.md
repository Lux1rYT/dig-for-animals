# Biome bible: Dig for Animals, the Vertical Biome World (CP1 draft)

Date: 2026-11-27. Follows `art/WORLD_BRIEF.md` section 8. Status: **a proposal waiting for Max at CP1.** No biome is built.

**Read this first.** Images 3 to 5 of the brief (the reference game's hub and its 21 zones) were not available today. So every "how it differs from the reference game" line below says what is ours, but it has **not** been compared with that game. I will redo those lines when the frames are in `art/refs/world/`.

**Heights** assume the recommended band height of 128 studs (120 open, 8 for the trim band). With 192, multiply every height by 1.5. Cliffs stand only on the rings 64, 96, 128 and 160 studs from the pit centre, where our tile fits the 24 sides exactly (see `WORLD_DESIGN.md`, section 5).

**What a digger sees** shapes every entry: the dig floor hides everything below eye level, so each biome puts its first impression high (ceiling, skyline, things that hang or float) and its small detail low (Measured, `CP1_TESTS.md`).

**Dark biomes and the tile.** The vault measured that a texture stops reading on surfaces darker than about 0.06 luminance. Neon Grid, Ember Core and Void Isles go below that on purpose: their walls carry glow lines, cracks and specks instead of the tile. The check in section 3 flags them.

**Names.** The brief's names were working titles. Where I kept one, an alternative is given; where I changed one, the working title is in the table.

## 1. The launch set and its order

| # | Biome | Working title in the brief | Key | One line |
|---|---|---|---|---|
| 1 | **Blossom Valley** | Blossom Valley (kept; alternative: Petal Steps) | bright, warm | A sunny garden valley of rose-stone terraces where every tree is in bloom and lanterns hang in the air. |
| 2 | **Crystal Falls** | Crystal Falls (kept; alternative: Prism Falls) | dark, cool | A cool, dark cavern forest where giant pastel crystals grow from floor to ceiling and the water glows. |
| 3 | **Sugar Stacks** | Candy | bright, warm | A bakery canyon: cliffs of wafer and biscuit, icing that drips off every ledge, and chocolate running down the walls. |
| 4 | **Giant's Garden** | new (one of the brief's starting points) | mid, green | You are tiny, under a giant's vegetable patch: carrots and roots hang from the ceiling and a watering can as big as a house pours a waterfall. |
| 5 | **Neon Grid** | Neon Grid (kept; alternative: Glow Circuit) | dark, cool | A buried machine city of stacked dark blocks where light runs along every edge. |
| 6 | **Jelly Sea** | new (one of the brief's starting points) | bright, cool | A sunlit underground sea with no water to swim in: jellyfish drift up like lanterns and kelp towers reach a rippling ceiling of light. |
| 7 | **Ember Core** | Lava Wasteland | dark, warm | The middle of the planet: black rock, rivers of lava, and thin towers with lit windows where someone is still working. |
| 8 | **Star Side** | Space | mid blue rock on a dark sky, cool | You have dug out through the far side of the planet. There is no wall any more: asteroids, a moon base and a ringed planet hang in open space. |
| 9 | **Pillow Clouds** | new (from two of the brief's starting points: cloud kingdom and pillow dreamland) | bright, soft | Past the stars you fall asleep: banks of white cloud, a giant moon lamp, and toys the size of buildings in a pastel bedtime sky. |
| 10 | **Void Isles** | Void Isles (kept; alternative: Hush Isles) | dark, cool | The end of the dig: small dark islands floating in a purple-pink sea of stars, with tall silent obelisks and a tower far away. |

### Why this order

- The story is kept: Ember Core is the planet's core, Star Side is the far side of the planet, and Void Isles is the last biome.
- The suggested order had Blossom Valley, Crystal Falls and Candy next to each other, all pastel pink. Here Crystal Falls is pushed to its dark teal side and Sugar Stacks to wafer, cream and mint, so the three read as rose, dark teal, tan.
- Every border changes brightness: bright, dark, bright, mid, dark, bright, dark, mid, bright, dark. The one soft step (Ember Core to Star Side, dark to mid) flips from warm red-brown to cool blue-violet.
- The three new biomes sit where the chain needed them: a green one between tan and navy, a bright aqua one between navy and black-red, and a near-white one between the two starry biomes.
- Each biome owns one accent hue that no other biome uses (checked in section 3).

### The colour chain

![The chain strip](biome_chain_strip_v001.png)

One column per biome, top to bottom as in the world: backdrop bands, cap, checker cliff, accent, glow. The numbers behind it (Oklab steps at every border) are printed by `palette_check.py`; the result is in section 3.

## 2. The biomes

### 1. Blossom Valley

*A sunny garden valley of rose-stone terraces where every tree is in bloom and lanterns hang in the air.*

- **Position:** 1 of 10. The first biome under the surface, so it is the one every new player sees. It has to be the friendliest.
- **Shape language:** Rounded and bottom-heavy: wide stepped roofs, squat lantern posts, broad tree crowns. Safe and calm.
- **First sight** (at the top of the band, where the player sees only what is high): A ceiling of pink blossom crowns with strings of glowing paper lanterns, and the stepped roofs of the pagoda and the great tree's top crown at eye level across the pit.

**Palette**

| Role | Hex |
|---|---|
| Cliff checker A / B | `#D88CA3` / `#BF7C90` |
| Cap | `#8FD46B` |
| Accent (owned by this biome) | `#FF5C8A` |
| Glow | `#FFC65A` |
| Backdrop bands, top first | `#FFF1CF`, `#FFE0B0`, `#FBC3A8`, `#E7A0B4`, `#B584B8` |

**Dig blocks** (for the scripting session): base `#D88CA3`, checker alternate `#BF7C90`, special ore **Petal Jade** `#7EE0B0`: a rose block with square mint-green gems set in a flower shape

**Cross-section** (heights are studs above the bottom of a 128-stud band; cliffs stand on the 64, 96, 128 and 160 rings)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Lower terrace | +12 | 64 – 96 | turquoise ponds, footbridges, stone lanterns, animal spots |
| Middle terrace | +36 | 96 – 128 | blossom orchard, tea tables, banner poles |
| Back wall | +36 to +88 | at 128 | 52 studs of mossy rose cliff: three waterfalls, carved stairs, vine curtains, round windows |
| Balcony | +88 | 128 – 160 | the four landmarks; their roofs and crowns reach the ceiling |

A classic amphitheatre. It is the reference profile the others depart from.

**Hero landmarks** (one per quarter)

- **Lantern Pagoda** (north, about 60 studs): five stacked square roofs, each smaller than the one below, with a lantern at every corner
- **Moon Bridge Gate** (east, about 50 studs): a stepped arch bridge between two rock towers, with a round moon window under it
- **Great Blossom Tree** (south, about 70 studs): a thick segmented trunk and five flat pink crowns stepping up like plates
- **Waterwheel House** (west, about 45 studs): a small mill with a slow blocky wheel under the west waterfall

**Prop kit:** small blossom tree; stone lantern; arched footbridge; pond slab with lily pads; bamboo fence piece; tea table with cushions; banner pole; mossy boulder stack; paper lantern string; stepping stones.

**Flow features:** three waterfalls from the balcony lip to the ponds; one curtain of flowering vines the full height of the back wall.

**Floating elements:** paper lanterns on strings across the gallery; slow swirls of flat pink petals; two or three small cloud blocks.

**Ceiling:** Branches and flat blossom crowns in three pinks, with lanterns hanging 8 to 20 studs down. Warm cream sky panels show between them.

**Backdrop:** Cream to peach to mauve bands with stepped mountain silhouettes and two far pagoda outlines.

**Ambience:** starts from the vault recipe "Golden hour". Softer than the recipe: more ambient light so nothing goes dark, golden haze, no long shadows. Particles: falling petals; lantern sparkle near the landmarks.

**Animals that could live here** (ideas only, no models)

- **Petal Koi**: a pond fish with blossom-shaped scales that hops from pool to pool
- **Tea Panda**: a small red panda that never puts its teacup down
- **Blossom Deer**: a fawn whose antlers are two little trees in bloom
- **Lantern Moth**: a round moth with a glowing paper belly
- **Moss Turtle**: a slow turtle with a tiny garden growing on its shell

**Not this:** no realistic curved roofs or thin detail; no dragons, warriors or temple guardians; no dark shrine mood.

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): Ours is a wall of terraces seen from below, with landmarks on a balcony and a blossom ceiling; the landmark set and the animals are our own.

### 2. Crystal Falls

*A cool, dark cavern forest where giant pastel crystals grow from floor to ceiling and the water glows.*

- **Position:** 2 of 10. The first dark biome. After the pink valley the drop in brightness and the switch to teal make the border obvious.
- **Shape language:** Tall, thin and faceted: pillars, shards, long falls. Mysterious, never scary.
- **First sight** (at the top of the band, where the player sees only what is high): Glowing crystal chandeliers hanging from a dark leaf ceiling, and the tops of four crystal pillars that run the full height of the band.

**Palette**

| Role | Hex |
|---|---|
| Cliff checker A / B | `#1E6068` / `#1B555C` |
| Cap | `#34B39A` |
| Accent (owned by this biome) | `#C9A6FF` |
| Glow | `#5FF5E1` |
| Backdrop bands, top first | `#B9A8EC`, `#6E93B4`, `#2C7480`, `#18525E`, `#0E3640` |

**Dig blocks** (for the scripting session): base `#1E6068`, checker alternate `#1B555C`, special ore **Rainbow Quartz** `#C9A6FF`: a teal block with a lilac crystal corner that glows faintly

**Cross-section** (heights are studs above the bottom of a 128-stud band; cliffs stand on the 64, 96, 128 and 160 rings)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Wide lower terrace | +8 | 64 – 128 | glowing pools, flower meadow, crystal clusters, animal spots |
| Back wall | +8 to +72 | at 128 | 64 studs of dark teal rock with crystal veins and three glowing waterfalls |
| Balcony | +72 | 128 – 160 | the crystal forest and the landmarks |
| Pillars | +8 to the ceiling | at about 112 | four crystal pillars, 112 studs tall |

Only two levels, so the back wall is the tallest in the world. The pillars stand free in the gallery, in view from the first second to the last.

**Hero landmarks** (one per quarter)

- **Prism Spire** (north, about 70 studs): a stack of crystal blocks, each turned a little, fading from aqua to lilac to pink
- **Twin Falls Arch** (east, about 50 studs): a rock arch with a waterfall on each side and a pool under it
- **Geode Hall** (south, about 45 studs): a giant cracked geode, dark outside, lilac crystals inside
- **Crystal Organ** (west, about 60 studs): a row of crystal pipes of stepped heights that light up one after another

**Prop kit:** crystal cluster, small; crystal cluster, large; teal fern; glow-flower patch; lily pad; crystal lantern; hanging crystal; pond rim stones; reed perch; stepping crystal.

**Flow features:** four full-height crystal pillars; three glowing waterfalls down the back wall; one beam of light through the Prism Spire.

**Floating elements:** glowing dragonflies on slow loops; small crystal shards that turn in the air; sparkle motes over the pools.

**Ceiling:** Dark teal leaf slabs with clusters of glowing crystals hanging 10 to 24 studs down.

**Backdrop:** Lilac at the top to deep teal at the bottom, with far crystal silhouettes and a thin glowing waterline.

**Ambience:** starts from the vault recipe "Crystal cave". Ambient raised so the dark never hides the floor; glow comes from the water and the crystals. Particles: sparkles over water; slow drifting motes.

**Animals that could live here** (ideas only, no models)

- **Prism Dragonfly**: a dragonfly whose wings are four thin crystal slabs
- **Geode Snail**: plain grey shell outside, sparkling crystals inside
- **Glimmer Newt**: a newt with a glowing stripe that likes waterfalls
- **Quartz Hedgehog**: a hedgehog with pastel crystal spikes
- **Chime Bat**: a small bat whose ears ring like glass

**Not this:** no pink-dominant walls (pink is Blossom Valley's); no smooth organic crystal shapes; no gloom: it must stay readable on a phone.

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): Ours is dark teal with full-height pillars and a hanging-crystal ceiling; the reference game's crystal zone was not seen.

### 3. Sugar Stacks

*A bakery canyon: cliffs of wafer and biscuit, icing that drips off every ledge, and chocolate running down the walls.*

- **Position:** 3 of 10. Bright again after the dark crystals. Cream, caramel and mint, not pink, so it does not repeat the first biome.
- **Shape language:** Round, fat and stacked: tiers, drips, blobs. The safest and silliest biome.
- **First sight** (at the top of the band, where the player sees only what is high): A ceiling of white icing with long drips and giant candy canes hanging down, the candles of the Layer Cake Tower, and cotton-candy clouds floating at eye level.

**Palette**

| Role | Hex |
|---|---|
| Cliff checker A / B | `#F3CC8E` / `#D7B57E` |
| Cap | `#FFF4F8` |
| Accent (owned by this biome) | `#4FE0C4` |
| Glow | `#FFB3D1` |
| Backdrop bands, top first | `#FFF8E8`, `#FFEBC8`, `#FFD9A8`, `#F5BE8A`, `#D99A6A` |

**Dig blocks** (for the scripting session): base `#F3CC8E`, checker alternate `#D7B57E`, special ore **Mint Crystal** `#4FE0C4`: a wafer block with a square mint sweet pressed into it

**Cross-section** (heights are studs above the bottom of a 128-stud band; cliffs stand on the 64, 96, 128 and 160 rings)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Lower terrace | +8 | 64 – 96 | gumdrop garden, a chocolate stream, animal spots |
| Middle terrace | +44 | 96 – 128 | cookie plaza, marshmallow stacks |
| Back wall | +44 to +92 | at 128 | 48 studs of wafer with icing drips, biscuit doors and three chocolate falls |
| Balcony | +92 | 128 – 160 | the landmarks, like decorations on top of a cake |

Three tall tiers like a layer cake. The uneven lip of every cap is the icing dripping, so the style rule and the theme are the same thing.

**Hero landmarks** (one per quarter)

- **Layer Cake Tower** (north, about 70 studs): three square tiers with icing and glowing candles on top
- **Sweet Dispenser** (east, about 55 studs): a giant blocky sweet machine with a glass cube full of coloured blocks
- **Chocolate Fountain** (south, about 50 studs): three stacked trays with chocolate falling from one to the next
- **Lollipop Grove** (west, about 60 studs): three giant square lollipops on striped sticks

**Prop kit:** gumdrop, small; gumdrop, large; lollipop tree; candy-cane post; wafer fence; sprinkle patch; cookie stepping stone; marshmallow stack; jelly cube; cupcake.

**Flow features:** three chocolate falls; four candy-cane pillars the full height of the band; long icing drips from the ceiling.

**Floating elements:** cotton-candy cloud blocks in pink and blue; wrapped sweets hanging from little balloons; drifting sprinkles.

**Ceiling:** Thick white icing with drips of many lengths, sprinkles, and candy canes hanging like hooks.

**Backdrop:** Cream to caramel bands with far cake and biscuit silhouettes.

**Ambience:** starts from the vault recipe "Bright cartoon". Warm and soft, a little more bloom on the icing. Particles: falling sprinkles; sugar sparkle on the icing.

**Animals that could live here** (ideas only, no models)

- **Jelly Cub**: a wobbly see-through bear cub that bounces instead of walking
- **Mallow Sheep**: a sheep made of marshmallows that squashes flat when it sits
- **Cookie Crab**: a crab with a biscuit for a shell and chocolate-chip eyes
- **Sprinkle Hamster**: a hamster with cheeks full of sprinkles that it leaves everywhere
- **Toffee Toad**: a sticky golden toad that stretches when it jumps

**Not this:** no pink-dominant cliffs; no branded sweets or mascots; no glossy realistic food.

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): Ours is a vertical layer cake in wafer, cream and mint with a dripping icing ceiling; the reference game's candy zone was not seen.

### 4. Giant's Garden

*You are tiny, under a giant's vegetable patch: carrots and roots hang from the ceiling and a watering can as big as a house pours a waterfall.*

- **Position:** 4 of 10. The first of the three new biomes. Green is the hue the chain was missing between tan and navy.
- **Shape language:** Huge and friendly: everyday garden things at fifty times their size, bottom-heavy and round-cornered.
- **First sight** (at the top of the band, where the player sees only what is high): Giant orange carrots, white roots and a flowerpot's underside poking through a soil ceiling, and the faces of giant sunflowers at eye level.

**Palette**

| Role | Hex |
|---|---|
| Cliff checker A / B | `#4FA85C` / `#469551` |
| Cap | `#A6E85A` |
| Accent (owned by this biome) | `#F2DC1A` |
| Glow | `#E8FF7A` |
| Backdrop bands, top first | `#DFF7FF`, `#BEEBD2`, `#8ED6A0`, `#5DB57A`, `#3E8E62` |

**Dig blocks** (for the scripting session): base `#4FA85C`, checker alternate `#469551`, special ore **Sun Seed** `#F2DC1A`: a leafy block with one big yellow seed in the middle

**Cross-section** (heights are studs above the bottom of a 128-stud band; cliffs stand on the 64, 96, 128 and 160 rings)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Lower terrace | +20 | 64 – 96 | vegetable rows, snail paths, a seed-packet sign, animal spots |
| Hedge wall | +20 to +84 | at 96 | 64 studs of clipped hedge close to the pit, with bird-house doors, hanging tools and a hose |
| High plateau | +84 | 96 – 160 | a deep lawn with the landmarks standing on it |

The tall wall is on the 96 ring, close to the pit, so this biome feels big and near after the wide open Sugar Stacks.

**Hero landmarks** (one per quarter)

- **Watering Can Falls** (north, about 60 studs): a tilted giant watering can pouring a waterfall over the hedge wall
- **Sunflower Tower** (east, about 70 studs): three giant sunflowers with square faces that slowly turn
- **Flowerpot Stack** (south, about 50 studs): three terracotta pots stacked crooked, a small tree in the top one
- **Pumpkin House** (west, about 45 studs): a giant pumpkin with a door, windows and a curling stalk chimney

**Prop kit:** giant carrot top; cabbage; garden-gnome hat marker; snail shell rock; seed packet sign; clothes-peg post; toadstool; trowel stuck in the ground; plant label; pebble stack.

**Flow features:** the watering-can waterfall; a garden hose that winds the full height of the wall; two bean stalks from the lower terrace to the ceiling.

**Floating elements:** dandelion seeds drifting up; big slow bumblebee blocks; fireflies near the hedge.

**Ceiling:** Dark soil with giant carrots, radishes and pale roots hanging down, and the round underside of a flowerpot.

**Backdrop:** Pale sky at the top to deep leaf green, with giant grass blades and a far garden fence in silhouette.

**Ambience:** starts from the vault recipe "Bright cartoon". Green-tinted ambient, clear air, sun shafts through the leaves done with light-coloured beams. Particles: dandelion seeds; fireflies.

**Animals that could live here** (ideas only, no models)

- **Dotty Ladybird**: a ladybird the size of a dog that counts its own spots
- **Sprout Mole**: a mole with a seedling growing on its head
- **Lettuce Snail**: a snail that carries a whole lettuce instead of a shell
- **Bumble Pup**: a round puppy with bee stripes and tiny wings
- **Hedge Hog**: a hedgehog shaped like a clipped hedge, with a flower on top

**Not this:** no fairy-tale giant character; no jungle (that is a different biome idea); no realistic plants.

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): A scale joke, not a nature zone: everything is a household garden object made huge. The reference game was not seen.

### 5. Neon Grid

*A buried machine city of stacked dark blocks where light runs along every edge.*

- **Position:** 5 of 10. The darkest biome so far. After the green garden the border is as hard as a light switch.
- **Shape language:** Rectilinear and gridded: cubes on cubes, rings, antennas. Industrial but tidy.
- **First sight** (at the top of the band, where the player sees only what is high): A circuit-board ceiling with glowing traces, the antenna tops of the towers, and drones hovering at eye level.

**Palette**

| Role | Hex |
|---|---|
| Cliff checker A / B | `#1A2A52` / `#172549` |
| Cap | `#24407A` |
| Accent (owned by this biome) | `#FFA51A` |
| Glow | `#29E6FF` |
| Backdrop bands, top first | `#0A1022`, `#0F1A38`, `#152650`, `#1C3470`, `#2A4C9A` |

**Dig blocks** (for the scripting session): base `#1A2A52`, checker alternate `#172549`, special ore **Chip Ore** `#29E6FF`: a dark block with a glowing cyan circuit line across it

**Cross-section** (heights are studs above the bottom of a 128-stud band; cliffs stand on the 64, 96, 128 and 160 rings)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Street | +4 | 64 – 96 | light strips in the floor, vending cubes, cable pylons, animal spots |
| Rooftops | +52 | 96 – 128 | vents, small screens, parked drones |
| Skyline deck | +100 | 128 – 160 | antenna tops and the upper halves of the towers |

Three even steps of 48, like city blocks. The towers start on the street and pass through all three levels, so each one is seen at every depth.

**Hero landmarks** (one per quarter)

- **Core Ring Tower** (north, about 75 studs): a tower with three square glowing rings floating round it at different heights
- **Signal Stack** (east, about 60 studs): stacked server cubes with blinking amber windows and a dish on top
- **Arcade Gate** (south, about 50 studs): a huge arch whose face is a screen of big glowing squares
- **Drone Dock** (west, about 55 studs): a tower of landing shelves with drones leaving and coming back

**Prop kit:** light post; cable pylon; vent block; small screen sign; battery cube; antenna; pipe run; hover pad; crate stack; neon arrow.

**Flow features:** four light strips that run down the walls from ceiling to street; one fall of glowing squares down the north wall; two light columns beside the elevator rail.

**Floating elements:** hovering drones (a body and four slabs); glowing square rings; slowly turning holo-cubes.

**Ceiling:** Dark panels with glowing cyan traces like a circuit board, and bundles of cables hanging down.

**Backdrop:** Near-black to navy bands with a far city silhouette and rows of tiny lit windows.

**Ambience:** starts from the vault recipe "Neon city". Ambient kept above the recipe's level so the dark blocks never crush to black on a phone. Particles: rising light squares; drone blink lights.

**Animals that could live here** (ideas only, no models)

- **Pixel Fox**: a dark fox whose tail is a row of glowing squares
- **Byte Beetle**: a beetle with a tiny screen on its back that shows its mood
- **Circuit Gecko**: a gecko with glowing lines that sticks to any wall
- **Lamp Owl**: an owl whose eyes are two warm amber lamps
- **Cable Ferret**: a long ferret that hides in bundles of wires

**Not this:** no characters in glowing suits, no vehicles or logos from the mood image; no pure black: walls stay dark navy; no glow on more than about a sixth of any object.

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): Ours is a vertical city with towers that pass through three levels and a circuit ceiling; amber replaces orange as the accent so orange stays with Ember Core. The reference game's neon zone was not seen.

### 6. Jelly Sea

*A sunlit underground sea with no water to swim in: jellyfish drift up like lanterns and kelp towers reach a rippling ceiling of light.*

- **Position:** 6 of 10. A bright, open breath between the two darkest solid biomes. Aqua against navy above and black-red below.
- **Shape language:** Soft blocks that sway: domes made of stepped cubes, tall wavy kelp, bubbles. Calm and floaty.
- **First sight** (at the top of the band, where the player sees only what is high): A bright rippling ceiling like the surface of the sea seen from below, jellyfish floating at every height, and the tops of the kelp towers.

**Palette**

| Role | Hex |
|---|---|
| Cliff checker A / B | `#3FC6D8` / `#38AFBF` |
| Cap | `#BFF6EC` |
| Accent (owned by this biome) | `#6ADB2E` |
| Glow | `#FF9BE6` |
| Backdrop bands, top first | `#E6FFFA`, `#A6F0EA`, `#6FD8E0`, `#3FB0D0`, `#2A7FB8` |

**Dig blocks** (for the scripting session): base `#3FC6D8`, checker alternate `#38AFBF`, special ore **Jelly Pearl** `#FF9BE6`: an aqua block with a soft pink pearl that wobbles

**Cross-section** (heights are studs above the bottom of a 128-stud band; cliffs stand on the 64, 96, 128 and 160 rings)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Sea bed | +8 | 64 – 128 | sand ripples, shells, sea grass, rock pools, animal spots |
| Reef wall | +8 to +60 | at 128 | 52 studs of stepped coral shelves with windows and little caves |
| Reef shelf | +60 | 128 – 160 | the landmarks; kelp and jellies fill the 60 studs above it |

A low, wide profile with a lot of open air above it, because here the air itself is the show.

**Hero landmarks** (one per quarter)

- **Kelp Cathedral** (north, about 80 studs): six kelp towers that lean together into a pointed arch
- **Coral Castle** (east, about 60 studs): blocky coral towers in three colours with round windows
- **Sunken Bell** (south, about 45 studs): an old diving bell on chains, with warm light in its windows
- **Giant Clam Stage** (west, about 40 studs): a clam that opens slowly to show a glowing pearl

**Prop kit:** sea grass tuft; shell; starfish; coral block, small; coral block, tall; bubble vent; sand ripple slab; anchor; old diving helmet; rope post.

**Flow features:** four kelp towers the full height of the band; three columns of rising bubbles; light shafts falling from the ceiling.

**Floating elements:** jellyfish lanterns that bob up and down; shoals of small flat fish blocks; single big bubbles.

**Ceiling:** A bright sheet with slow moving ripples of light, like the sea surface from below.

**Backdrop:** Pale foam at the top to deep blue, with far reef silhouettes and one distant whale shape.

**Ambience:** starts from the vault recipe "Bright cartoon". Aqua-tinted, thick soft haze so the far wall fades like water. Particles: rising bubbles; light ripples on the sea bed.

**Animals that could live here** (ideas only, no models)

- **Lantern Jelly**: a jellyfish that glows brighter when it is happy
- **Bubble Seahorse**: a seahorse that rides in its own bubble
- **Puff Pup**: a pufferfish with floppy ears that inflates when surprised
- **Hermit Hat Crab**: a crab that wears a different hat instead of a shell every day
- **Ribbon Otter**: an otter wrapped in a strip of kelp like a scarf

**Not this:** no swimming or terrain water; no dark deep-sea mood; no pirates or treasure story.

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): An underwater look built in open air, with the animals floating in the gallery itself. The reference game is a fishing game, so this biome most needs a check against its water zones once the frames arrive.

### 7. Ember Core

*The middle of the planet: black rock, rivers of lava, and thin towers with lit windows where someone is still working.*

- **Position:** 7 of 10. The core of the planet and the story's turning point. The only biome that should feel a little dangerous.
- **Shape language:** Sharp, stepped and top-heavy: jagged tops, overhangs, thin spires. Still built from right-angled blocks.
- **First sight** (at the top of the band, where the player sees only what is high): A cracked rock ceiling with glowing fissures, the lit tips of dark spires, and embers rising past the player.

**Palette**

| Role | Hex |
|---|---|
| Cliff checker A / B | `#3B2A2C` / `#342527` |
| Cap | `#6B4A3E` |
| Accent (owned by this biome) | `#FF4A1F` |
| Glow | `#FF8A1F` |
| Backdrop bands, top first | `#3A1512`, `#6E2414`, `#A8401A`, `#D9641E`, `#F29A3A` |

**Dig blocks** (for the scripting session): base `#3B2A2C`, checker alternate `#342527`, special ore **Ember Stone** `#FF4A1F`: a black block with a glowing crack through it

**Cross-section** (heights are studs above the bottom of a 128-stud band; cliffs stand on the 64, 96, 128 and 160 rings)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Crust | +12 | 64 – 96 | cooled plates, a lava channel, ember vents, animal spots |
| Lava river | +36 | 96 – 128 | a ring of slow lava with stepping slabs and a broken bridge |
| Back wall | +36 to +76 | at 128 | 40 studs of black rock with glowing cracks and three lava falls |
| Spire field | +76 | 128 – 160 | spires 30 to 44 studs tall whose lit tips touch the ceiling |

The lowest balcony in the world, so the spires on it are long and thin. Lava on the middle terrace lights the back wall from below.

**Hero landmarks** (one per quarter)

- **Forge Spire** (north, about 80 studs): the tallest spire, with rows of lit windows and a glowing top
- **Lavafall Dam** (east, about 50 studs): a cracked dam wall with lava pouring from three spouts
- **Ember Bridge** (south, about 60 studs): a broken stone bridge over the lava river, held up by chains
- **Obsidian Crown** (west, about 45 studs): a ring of stepped black spikes round a lava pool

**Prop kit:** small spire; basalt column stack; ember vent; cracked slab; chain post; lava pool slab; ash pile; caged lantern; smoke stack; glowing crack block.

**Flow features:** three lava falls down the back wall; two heavy chains from the ceiling to the crust; two columns of smoke.

**Floating elements:** rising embers; rock chunks with glowing undersides; flat dark ash clouds.

**Ceiling:** A rock lid split by glowing orange fissures, with blocky stalactites hanging down.

**Backdrop:** Dark smoke at the top to a bright orange glow at the bottom, with far spires in silhouette.

**Ambience:** starts from the vault recipe "Lava". Light comes from below; ambient stays high enough to read the black rock. Particles: rising embers; heat shimmer near the falls; slow smoke.

**Animals that could live here** (ideas only, no models)

- **Cinder Newt**: a small newt with a tail like a lit match
- **Magma Tortoise**: a tortoise whose shell is cooled lava plates with glowing gaps
- **Ash Bat**: a grey bat that leaves a little puff of soot when it lands
- **Coal Mole**: a mole with a headlamp that hoards glowing stones
- **Lava Crab**: a crab that carries a bowl of lava on its back and never spills it

**Not this:** no skulls, bones or horror; no red-on-red: rock stays black, lava carries the colour; no smooth flowing meshes.

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): Ours is the planet's core with a lava ring, a low balcony of thin lit spires and a fissured ceiling; the reference game's volcano zone was not seen.

### 8. Star Side

*You have dug out through the far side of the planet. There is no wall any more: asteroids, a moon base and a ringed planet hang in open space.*

- **Position:** 8 of 10. The first biome with no cliffs. Cool blue-violet after the hot core.
- **Shape language:** Clean and floating: boxes, dishes, rings, with lots of empty space between them.
- **First sight** (at the top of the band, where the player sees only what is high): The underside of the planet you just left: a rocky lid with glowing cracks round the hole. Below it, the top of a rocket, a turning station and stars in every direction.

**Palette**

| Role | Hex |
|---|---|
| Cliff checker A / B | `#6A74BE` / `#5E67A8` |
| Cap | `#C3C9F0` |
| Accent (owned by this biome) | `#F2F5FF` |
| Glow | `#FFE08A` |
| Backdrop bands, top first | `#070A1C`, `#0B1030`, `#131A4A`, `#1F2A6E`, `#33408F` |

**Dig blocks** (for the scripting session): base `#6A74BE`, checker alternate `#5E67A8`, special ore **Star Chip** `#FFE08A`: a moon-rock block with a small gold star inside

**Cross-section** (heights are studs above the bottom of a 128-stud band; cliffs stand on the 64, 96, 128 and 160 rings)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Near belt | +10 to +30 | 64 – 100 | small asteroids close to the pit, some with craters, flags and animal spots |
| Middle belt | +50 to +70 | 96 – 140 | larger asteroids carrying the base and the launch pad |
| High belt | +90 to +110 | 110 – 160 | the station, satellites and comet trails |

No terraces and no cliffs. Three belts of asteroids at staggered heights do the same job: something to look at from every depth. The nearest rocks still keep outside the dig cylinder.

**Hero landmarks** (one per quarter)

- **Moon Base** (north, about 60 studs): stepped cube domes and an antenna on the biggest asteroid, joined by tubes
- **Launch Rocket** (east, about 70 studs): a chunky rocket on a gantry, with a glowing engine
- **Ringed Planet** (south, about 80 studs): a blocky globe with a flat ring, half behind the backdrop
- **Wheel Station** (west, about 60 studs): a square wheel of modules with solar panels that slowly turns

**Prop kit:** asteroid, small; asteroid, medium; crater slab; satellite; solar panel; flag; dish; cargo pod; moon buggy; ice chunk.

**Flow features:** a tether cable the full height of the band with lights climbing it; two diagonal comet trails; the rocket's engine glow as a light column.

**Floating elements:** everything: small debris, tools, a lost boot; slowly turning satellites; twinkling star blocks.

**Ceiling:** The planet's underside: dark rock with orange glowing cracks, because the biome above is the core.

**Backdrop:** Near-black navy with glowing star specks and one teal-violet nebula band.

**Ambience:** starts from the vault recipe "Readable night". Clear air with almost no haze, so far objects stay sharp; ambient high enough to read grey rock. Particles: slow star twinkle; dust behind the comets.

**Animals that could live here** (ideas only, no models)

- **Moon Hopper**: a rabbit in a tiny bubble helmet that jumps too far
- **Orbit Owl**: an owl that circles the same spot and never lands
- **Asteroid Armadillo**: it rolls up and looks exactly like a rock
- **Rocket Hamster**: a hamster whose wheel is a little thruster
- **Comet Kitten**: a white kitten with a long sparkling tail

**Not this:** no aliens with guns, no real space brands or flags; no purple-pink sky (that is Void Isles); no clutter: space needs emptiness.

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): It is a hole in the bottom of a planet, with the core glowing through the ceiling. The reference game was not seen.

### 9. Pillow Clouds

*Past the stars you fall asleep: banks of white cloud, a giant moon lamp, and toys the size of buildings in a pastel bedtime sky.*

- **Position:** 9 of 10. The brightest biome, placed between the two starry ones so they do not blur together.
- **Shape language:** Soft blocks with no sharp tips: stacked flat slabs, cushions, big simple toys. The calmest biome.
- **First sight** (at the top of the band, where the player sees only what is high): Star and moon mobiles hanging from the ceiling on strings, the glow of the Moon Lamp, and cloud slabs floating at eye level.

**Palette**

| Role | Hex |
|---|---|
| Cliff checker A / B | `#EDEBFA` / `#D2D0DD` |
| Cap | `#FFFFFF` |
| Accent (owned by this biome) | `#6C92FF` |
| Glow | `#FFE7B0` |
| Backdrop bands, top first | `#FFE9D6`, `#FFD6E0`, `#E6CCF5`, `#C4C6F7`, `#A9B8F0` |

**Dig blocks** (for the scripting session): base `#EDEBFA`, checker alternate `#D2D0DD`, special ore **Dream Button** `#6C92FF`: a cloud block with a big blue coat button sewn on

**Cross-section** (heights are studs above the bottom of a 128-stud band; cliffs stand on the 64, 96, 128 and 160 rings)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Low cloud bank | +16 | 64 – 96 | cushions, bed-post fences, toy blocks, animal spots |
| Middle cloud bank | +48 | 96 – 128 | blanket bridges, a row of night-lights |
| High cloud bank | +88 | 128 – 160 | the landmarks |

Terraces made of stacked cloud slabs instead of rock. Their faces are soft steps, not cliffs, so this biome reads as open and airy without being empty.

**Hero landmarks** (one per quarter)

- **Moon Lamp** (north, about 60 studs): a blocky crescent moon on a stand that glows warm and hums
- **Pillow Fort** (east, about 55 studs): a castle of stacked cushions with blanket flags
- **Music Box** (south, about 50 studs): a giant open music box with a slow turning carousel of animals
- **Night-Light Tower** (west, about 70 studs): a striped tower with a soft rotating beam

**Prop kit:** cloud slab, small; cloud slab, large; cushion; bed-post; toy block; night-light; blanket bridge; star on a string; sock; alarm clock.

**Flow features:** four strings of stars from the ceiling to the low bank; a slow fall of feathers; the Night-Light Tower's beam sweeping the wall.

**Floating elements:** cloud slabs; paper boats and planes; feathers.

**Ceiling:** A pastel sky lid with mobiles of stars, moons and planets hanging on strings.

**Backdrop:** Peach to pink to periwinkle bands with far cloud towers and one very large pale moon.

**Ambience:** starts from the vault recipe "Bright cartoon". Pastel and hazy with soft bloom; the brightest and least contrasty preset. Particles: falling feathers; slow twinkles.

**Animals that could live here** (ideas only, no models)

- **Cloud Lamb**: a lamb made of cloud that floats when it falls asleep
- **Pillow Cat**: a square cat that is also a cushion
- **Yawn Sloth**: a sloth whose yawn makes everyone near it yawn
- **Blanket Bat**: a bat that wears its wings like a quilt
- **Dream Owl**: an owl with a night-cap and one eye always shut

**Not this:** no heaven, angels or harps; no pink-dominant clouds; no sharp or scary toy shapes.

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): A bedtime world, not a sky kingdom: toys, cushions and night-lights at building size. The reference game was not seen.

### 10. Void Isles

*The end of the dig: small dark islands floating in a purple-pink sea of stars, with tall silent obelisks and a tower far away.*

- **Position:** 10 of 10. The last biome. Under it is only the sealed floor with the locked hatch.
- **Shape language:** Tall, thin and far apart: obelisks, shards, broken stairs. Quiet rather than scary.
- **First sight** (at the top of the band, where the player sees only what is high): The pale glowing underside of the clouds above, tall obelisk tops with magenta specks, and islands hanging at every height.

**Palette**

| Role | Hex |
|---|---|
| Cliff checker A / B | `#3A2460` / `#332055` |
| Cap | `#6B4FA8` |
| Accent (owned by this biome) | `#F23CE0` |
| Glow | `#FF4FD8` |
| Backdrop bands, top first | `#0F0A24`, `#2A1250`, `#5A1E7C`, `#9A2E90`, `#D9508A` |

**Dig blocks** (for the scripting session): base `#3A2460`, checker alternate `#332055`, special ore **Void Shard** `#F23CE0`: a dark purple block with magenta specks that pulse slowly

**Cross-section** (heights are studs above the bottom of a 128-stud band; cliffs stand on the 64, 96, 128 and 160 rings)

| Level | Floor at | From – to | What is there |
|---|---|---|---|
| Near islands | +8 to +40 | 66 – 92 | small islands close to the pit with amethyst clusters and animal spots |
| Middle islands | +30 to +80 | 100 – 128 | larger islands with obelisks and the broken stair |
| Far islands | +60 to +110 | 135 – 160 | the tower and the tallest obelisks |

No solid wall anywhere. Islands overlap in height so there is something at every depth, and the gaps between them show the starry backdrop.

**Hero landmarks** (one per quarter)

- **The Far Tower** (north, about 80 studs): a slim stepped tower on the farthest island with one lit window at the top
- **Obelisk Row** (east, about 70 studs): three obelisks of rising height, each with a block floating just above its tip
- **Amethyst Heart** (south, about 50 studs): a giant floating crystal cluster with shards circling it
- **Broken Stair** (west, about 60 studs): a staircase of floating slabs that climbs in a spiral and stops in mid-air

**Prop kit:** island chunk, small; island chunk, medium; short obelisk; amethyst cluster; violet grass tuft; floating slab; dark arch; magenta lantern; hanging root block; trail of floating pebbles.

**Flow features:** three pillars of magenta light from island cores down into the void; two falls of slow star dust; hanging chains of root blocks.

**Floating elements:** everything; drifting cubes; dust motes.

**Ceiling:** A starfield lid with the soft glowing underside of Pillow Clouds round the hole.

**Backdrop:** Near-black at the top through purple to a pink glow at the bottom, with star specks and one far tower silhouette.

**Ambience:** starts from the vault recipe "Void". Lifted from the recipe's brightness so islands and players always read; heavy haze fades the far islands. Particles: slow star dust; specks that pulse on the obelisks.

**Animals that could live here** (ideas only, no models)

- **Void Ray**: a small manta that swims through the air between islands
- **Star Moth**: a moth with wings like a piece of night sky
- **Amethyst Tortoise**: a tortoise with a crystal cluster for a shell
- **Night Kit**: a black kitten whose eyes are two stars
- **Echo Owl**: an owl that answers a second after you speak

**Not this:** no tall dark humanoid creatures (the mood image has some; they are not ours to use); no horror; no solid cliffs.

**How it differs from the reference game's nearest zone** (unchecked: the frames were not available): Ours is the bottom of a dug world, lit from above by the cloud biome, with a broken stair and a far tower as landmarks. The reference game was not seen.

## 3. Colour chain check

```
#  biome                main L  chroma   hue  key    temp     cliff luminance
1  Blossom Valley         0.72    0.10     0  bright warm           0.275
2  Crystal Falls          0.45    0.07   207  mid    cool           0.075
3  Sugar Stacks           0.86    0.09    79  bright warm           0.490
4  Giant's Garden         0.66    0.14   147  mid    cool           0.234
5  Neon Grid              0.29    0.08   266  dark   cool           0.020  (below 0.06: the tile will be faint)
6  Jelly Sea              0.76    0.12   208  bright cool           0.353
7  Ember Core             0.31    0.03    11  dark   warm           0.022  (below 0.06: the tile will be faint)
8  Star Side              0.58    0.11   276  mid    cool           0.149
9  Pillow Clouds          0.95    0.02   292  bright cool           0.640
10 Void Isles             0.32    0.10   297  dark   cool           0.024  (below 0.06: the tile will be faint)

Borders (upper -> lower): lightness step, hue step, chroma step, Oklab distance of the main colours; how many of the three differ clearly
  Blossom Valley     -> Crystal Falls      dL 0.27  dHue 154  dChroma 0.03  distance 0.31  differ in 2 of 3  ok
  Crystal Falls      -> Sugar Stacks       dL 0.41  dHue 128  dChroma 0.02  distance 0.44  differ in 2 of 3  ok
  Sugar Stacks       -> Giant's Garden     dL 0.21  dHue  68  dChroma 0.05  distance 0.25  differ in 2 of 3  ok
  Giant's Garden     -> Neon Grid          dL 0.36  dHue 119  dChroma 0.06  distance 0.41  differ in 3 of 3  ok
  Neon Grid          -> Jelly Sea          dL 0.47  dHue  58  dChroma 0.04  distance 0.48  differ in 2 of 3  ok
  Jelly Sea          -> Ember Core         dL 0.46  dHue 163  dChroma 0.09  distance 0.48  differ in 2 of 3  ok
  Ember Core         -> Star Side          dL 0.28  dHue  94  dChroma 0.09  distance 0.30  differ in 2 of 3  ok
  Star Side          -> Pillow Clouds      dL 0.36  dHue  16  dChroma 0.09  distance 0.37  differ in 2 of 3  ok
  Pillow Clouds      -> Void Isles         dL 0.62  dHue   5  dChroma 0.08  distance 0.63  differ in 2 of 3  ok

Accent hues (no two biomes should share one; within 25 degrees counts as shared)
  0 shared accent hues
```

Reading it: every one of the nine borders differs clearly in at least two of lightness, hue and chroma, and the smallest distance between two neighbours' main colours is 0.25 (the vault's threshold for large patches side by side is 0.08, rule of thumb). No two biomes share an accent hue.

Three biomes have cliffs darker than 0.06 luminance, where the vault measured that a texture stops reading: Neon Grid, Ember Core and Void Isles. That is intended. Their walls carry glowing lines, cracks and specks instead of the tile.

## 4. Backlog for weekly updates (ranked)

Scores are the median of three blind judges on six criteria (read, vertical, contrast, original, animals, build), out of 60.

| Rank | Name | Score | Look | Two colours | Three landmarks |
|---|---|---|---|---|---|

## 5. How this was made, and its limits

- The seven chosen biomes were written from the brief's descriptions and the five mood images (mood, palette and shape language only; no compositions, characters or creatures were taken from them).
- The three new launch biomes (Giant's Garden, Jelly Sea, Pillow Clouds) are my picks from the brief's own starting points, chosen for what the colour chain was missing: a green, a bright aqua and a near-white.
- A panel was set up to widen the search: four designers with different lenses write ten ideas each, a curator merges them, and three blind judges score every idea. Section 4 says how far it got.
- Colours were chosen in a colour picker and checked with `palette_check.py`. They have not been sampled under game lighting yet, which the vault says is the real test.
- Animal ideas are original names and one-liners. None is taken from a game, film or the mood images.
- Nothing here is built. Profiles and landmark sizes are plans, not measurements.
