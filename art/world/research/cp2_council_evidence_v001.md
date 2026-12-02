# CP2 council: evidence sheet (the same for every seat)

> Correction, added after the council (2026-11-30, from the claim check of CP2_REPORT.md); the seats saw the sheet
> without it. The phone pictures (`WCP2_phone_*`) are saved at 1000 x 562 pixels, not 667 x 375 as written below:
> Studio's simulator drew them at 667 x 375 and the capture scaled them up, so text on a real small phone is about a
> third smaller than in the files. The counts below are from before the landing change; the final build has Blossom
> Valley 1,865 / 2,304 and Crystal Falls 2,465 / 3,006 (parts / instances). Fix both before any re-score.

Date 2026-11-30. A Roblox simulator world for phones first: a round pit 128 studs wide with a surface hub round it and
themed "biome" rings stacked under it, each 128 studs tall. A player digs down on a floor that spans the whole pit, so
from that floor they look outward and upward at the biome's terraces, walls and ceiling. They never walk in the
biome; it is scenery. Built so far (the "vertical slice"): the surface hub, biome 1 "Blossom Valley", biome 2
"Crystal Falls", the elevator rail and depth ruler, and the lighting presets. No gameplay scripts exist: no digging,
no animals, no NPCs, no moving parts; signs and markers stand where scripts will act later. Everything is made of
anchored blocks (Roblox parts) with one tile texture; there are no meshes.

## The question

Does this built slice meet the quality bar of a good mobile Roblox simulator world? Score it with the rubric below
from the pictures and the measured numbers, name what holds it back, and say what you could not judge from stills.

## Rubric: world / zone / level (score each criterion 0, 1 or 2)

| # | Criterion | Weight | 0 | 1 | 2 |
|---|---|---|---|---|---|
| W1 | Composition and focal point from the player's view | 3 | none | weak | strong |
| W2 | Navigation readability (paths, landmarks, sight lines) | 3 | lost | ok | obvious |
| W3 | Style cohesion (materials, palette, asset style) | 2 | mixed | minor clashes | cohesive |
| W4 | Lighting and atmosphere mood | 2 | default | tuned | striking |
| W5 | Detail density (no empty flats, no clutter) | 1 | empty or cluttered | uneven | balanced |
| W6 | Scale against the R15 avatar | 1 | wrong | mostly right | right |

Score out of 10 = sum(weight x score) / 24 x 10. The bar is 8.5.

Hard gates (a failed gate fails the slice whatever the score): no floating or buried props and no unintended
overlaps; the main path walkable with no invisible blockers and a safe spawn; static parts anchored and decoration
without collision; within the budget for phones.

## Pictures (read each one; paths are absolute)

Folder: `D:\roblox obs\dig-for-animals\art\world\screens\cp2\`. All are editor captures with the lighting preset a
player's camera would get at that depth. "Level" and "raised" are the default follow camera at the pit centre on a
test dig floor, looking level or about 35 degrees up. Pictures whose name starts with `WCP2_phone_` are 667 x 375
(a small phone). Pictures whose name starts with `WCP2_scale_` have an R15 dummy where the player stands.

Hub:
- `WCP2_hub_gate_v001.jpg` a new player's first view, from their plot's spawn pad
- `WCP2_hub_rim_deep_v001.jpg` at the pit rim, the pit dug down to the bottom of biome 1
- `WCP2_hub_tower_v001.jpg` the Dig Tower and its biome map (the hub's landmark)
- `WCP2_hub_thumbnail_deep_v001.jpg` three-quarter view of the whole hub
- `WCP2_hub_plan_v001.jpg` straight down
- `WCP2_hub_stall_sell_v001.jpg` one of 12 stalls
- `WCP2_hub_plot_v001.jpg` one of 6 player plots, from outside
- `WCP2_hub_gate_noshadow_v001.jpg` the first view as a phone without shadows draws it
- `WCP2_phone_hub_gate_v001.jpg`, `WCP2_scale_hub_gate_v001.jpg`, `WCP2_scale_hub_stall_sell_v001.jpg`

Biome 1, Blossom Valley (bright, warm):
- `WCP2_b01_top_level_S_v001.jpg` the first sight on digging into the biome
- `WCP2_b01_middle_raised_S_v001.jpg`, `WCP2_b01_bottom_raised_S_v001.jpg` the lead landmark's side
- `WCP2_b01_bottom_raised_N_v001.jpg`, `WCP2_b01_bottom_raised_E_v001.jpg`, `WCP2_b01_bottom_raised_W_v001.jpg`
- `WCP2_b01_bottom_close_S_v001.jpg` eight studs from the pit wall
- `WCP2_phone_b01_bottom_raised_S_v001.jpg`, `WCP2_scale_b01_bottom_edge_E_v001.jpg`

Biome 2, Crystal Falls (dark, cool):
- `WCP2_b02_top_level_S_v001.jpg` the first sight
- `WCP2_b02_middle_raised_S_v001.jpg`, `WCP2_b02_bottom_raised_S_v001.jpg` the lead landmark's side
- `WCP2_b02_bottom_raised_N_v001.jpg`, `WCP2_b02_middle_raised_E_v001.jpg`, `WCP2_b02_middle_raised_W_v001.jpg`
- `WCP2_b02_bottom_close_S_v001.jpg`

The partly dug test: `WCP2_partlydug_hole40_up_v001.jpg`, `WCP2_partlydug_hole12_up_v001.jpg` (a plug of dirt fills the pit to the surface, with a hole 40 or 12 studs wide; looking straight up from Blossom Valley's middle floor).
- `WCP2_phone_b02_bottom_raised_S_v001.jpg`, `WCP2_scale_b02_bottom_edge_E_v001.jpg`

For the quality level only (never to be matched or copied): the reference game's hub,
`D:\roblox obs\dig-for-animals\art\refs\world\02_hub-canal.webp`.

## Measured in Studio on 2026-11-30 (the builder's own checks; treat as claims you may doubt)

- Parts / instances: hub 3,614 / 4,375; Blossom Valley 1,863 / 2,299; Crystal Falls 2,463 / 3,001; shared 58 / 68.
  Rule of thumb for one dressed zone on a phone: 3,000 to 10,000 instances.
- Each biome: 5 point lights (none casts shadows), 16 and 19 particle emitters, 194 and 218 texture instances of one
  image. The toolkit's phone budget report gives no warning for any area.
- Studio scene numbers (desktop, play test): 32 to 83 draw calls and 10,000 to 39,000 triangles per view, at the hub
  gate, over the whole hub and at the bottom of each biome. Phone rule of thumb: 300,000 to 600,000 visible triangles.
  Frame time on a real phone: not measured.
- Automatic checks, all passing: 0 parts inside the dig cylinder; 0 unanchored parts; the toolkit's audit finds 0
  floating, buried or overlapping props (deliberate exceptions carry a flag: hanging and wall-mounted pieces "may
  float"; diving boards and three two-level models "may be buried"); every prop against every other prop, decoration
  included: 0 overlaps; all 6 plots identical; every plot, stall and biome carries its full set of gameplay markers.
  Seven planted failures were each found by their check.
- Walk times on the built hub (a real character at 16 studs a second on paths computed by Roblox's pathfinding,
  without jumps), for all 6 plots: plot gate to the pit rim 4.15 to 4.18 s (target 5 or less); gate to the nearest
  sell stall 2.52 to 5.90 s (target 8); gate to the farthest stall 16.67 to 17.68 s (target 20). Every route arrived.
- Line of sight from the pit centre, share of the biome's wall faces not hidden by the world's shape, at the top /
  middle / bottom of the band: Blossom Valley 25% / 57% / 67%; Crystal Falls 22% / 59% / 86%. Lead landmark seen:
  20% / 69% / 100% and 57% / 94% / 100%. Things hanging from the ceiling seen from the top floor: 71% and 96%.
- The lighting preview (one script) blends the presets by camera height across each 8-stud band between zones;
  checked at 12 heights against the presets: all values as expected.
- The biome map on the hub's tower, from each plot's spawn through the follow camera: all 11 rows clear from all 6
  plots. From the rim in front of the two plots beside the tower only 6 of 11 rows are clear (a known limit of 6
  plots round a tower).
- A first round of blind picture reviews (93 findings) led to fixes before these pictures were taken: the biome map
  shows one big word per row; stall icons are sized in the world, not on screen; Blossom Valley's ceiling has the
  tile and no loose branch bars; Crystal Falls' near-black colours, its falls and its crown were reworked. Not
  changed: the rim masts beside each plot path (asked for at CP1), the hub's two-word boards beside one-word icons, the
  even rhythm of story groups on the terraces, the size of the biome nameplates (a banner on entering a biome is
  planned for the scripting phase). The object on the far horizon of some hub views is an old test hub 4,000 studs
  away, not part of the world.
- Not measured: frame time or memory on a real phone; how it looks in motion; sound.

## Vault notes behind the rubric (short excerpts)

- World Composition and Set Dressing: one hero per view, two to four primary forms framing it, story groups of odd
  numbers instead of sprinkle, negative space on paths and round interactables; three reads (silhouette, colour
  blurred, light with props hidden), at least two must work.
- Stylized Lighting Recipes: night and dark zones are tinted, never black; phones below quality level 4 have no
  shadows, so value and colour must carry the look; real lights only at focal points, glow elsewhere is Neon.
- Zone and Biome Art Direction: each zone has one dominant hue plus neutrals and one accent no other zone uses;
  saturation goes on the hero, interactables and rewards, never on the ground.
