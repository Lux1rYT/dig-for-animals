# Leaderboards: reference check and our motifs (v001)

2026-12-01. For Max's "top money", "top playtime" and "top diggers" boards, to be built with the stand kit.
Files read only. "computed" = my arithmetic; "guess" = my judgement.

**Tags.** img1-3: Max's `1.png`, `2.webp`, `3.png` (all opened). Vault notes *Dig for Animals - ...*: Brief,
Training (*Training, Luck and Auto-Smash*), Stands (*Stands and Rebirth Landmark*), Shovels, Style (*Style Study*),
Plan (*Technical Plan*), CP1/CP2/P3 (*World CP1*, *CP2*, *Phase 3*). Repo: WB `art/WORLD_BRIEF.md`,
Bible `art/world/BIOME_BIBLE.md`, WC `art/world/gen/WorldConfig.luau`, KC `art/world/kit/kit_config.py`.

## 1. The references

img1: three flat portrait boards in thick yellow frames. img2: four free-standing brick boards. img3: two dark green
brick boards. img2 and img3 share layout, fonts and player names: probably one game (guess).

**Words to avoid.** Titles: MOST ANIMALS, TOP MONEY, LUCKIEST CATCH [img1]; SHINY HUNTERS, RAREST CATCH, MOST MONEY
SPENT, MOST MONEY [img2]; TOTAL PULL UPS, HOURS PLAYED [img3]. Subtitles [img1]: "Animals caught", "Total money
earned", "Best catch's earnings". Columns [img2, img3]: SHINIES, ODDS, ROBUX, CASH, PULL UPS, HOURS. Footer [img1]:
"Updates every 2 minutes". Tag [img2]: DINO HUNTER. **Max's "top money" is img1's title word for word: not usable.**

**Generic (we may use):** a title naming the stat; a top-10 list (place, name, value); gold, silver and bronze for
places 1 to 3; a value column with short suffixes (ours: "+2.7K coins" [Training]); a footer line; headshots; column
labels; an accent colour per board; studs on brick faces ([Style]; our kit paints them [KC `DECAL`]).

**Distinctive (do not copy):**
- img1 frame: a flat rectangle with an even, thick yellow stud border, the same on every board, round a navy panel.
- img1 header: a colour strip (gold, lime, purple) with two diagonal gloss streaks; a big glossy icon top left (blue
  paw print, green banknote stack, four-leaf clover); the title beside it, a small subtitle below.
- img1 rows: separate gradient pills (yellow, silver-white, orange, then blue): place, round headshot, name, value;
  money in green with "$".
- img2/img3 silhouette: a free-standing "marquee" in one brick colour with modelled studs: a small block on top, a
  wide header plaque with inward-sloping lower corners, a tall screen frame with studded side pillars, a pinched
  waist, a splayed stepped foot [img2] or a block foot [img3].
- img2/img3 titles: huge white capitals with a thick black outline, overhanging the plaque [img2] or on a red or
  purple banner in a dark green header [img3].
- img2/img3 screen: deep navy; a tinted "# PLAYER <STAT>" row; places 1 to 3 on brown, grey and rust tints; plain
  navy rows 4 to 10, no avatars; a last pill with the viewer's place ("1,000+") and value (guess); names in a casual,
  hand-drawn-looking face.
- Pairings: green for money (img1, img2); purple for HOURS PLAYED [img3] and LUCKIEST CATCH [img1]; teal RAREST
  CATCH; mustard MOST MONEY SPENT; red TOTAL PULL UPS.
- Content: banknotes [img1], "$" [img1, img2], a Robux-spent board and yellow "1 in N" odds [img2].

**Rules for the designer:**
1. Stand on the stands' 2 x 2 brick posts or the ring's dug-in plinth and rope fence [Stands], not a marquee on a foot
   or a flat yellow stud frame. A stall slot allows 16 x 16 x 21 studs [KC `SLOT`].
2. Frame in the kit's wood and brick browns; the board's colour only on the awning, cloth and a trim band, as on the
   stands [KC `STANDS`, `STALL`].
3. Emblem on top of the sign, as on the stands (an anvil; a paw-print coin) [Stands]. No corner icon, no subtitle.
4. Parchment faces `#EFE3C4` [KC `PALETTE`] with dark GothamBold (40, 36, 30), like the hub's signs [`gen/Art.luau`;
   WC `signText`], not a navy screen. The Studio council called the parchment plate the "clearest win"; ten rows need
   far bigger plates than the stands' first signs (letters about 0.75 studs) [Stands].
5. Money not green (green is the plots' [WC `StationGroups`]); playtime not purple (the power group's).
6. Coins, never "$" or banknotes: our currency is Coins [Plan], shown with a coin icon [Style].
7. A diggers board of animals dug up (proposed in `leaderboard_game_stats_v001.md`) is img1's MOST ANIMALS stat: no
   "Most Animals", no "caught", no corner paw icon.

## 2. Motif inventory

| Motif | In the game | Fits |
|---|---|---|
| Round pit | One shared pit, radius 64; a hazard-striped rim [WB 0, 6.2; CP1] | Diggers: hazard trim |
| Biomes | Ten stacked bands, bright and dark alternating [Bible 1]: Blossom Valley `#E6A9B6`, Crystal Falls `#1C5A55`, Wafer Cliffs `#F3CC8E`, Glow Circuit `#22366A`, Sudsy Springs `#86E3B8`, Ember Core `#4A3436`, Upside Outback `#6EC6F5`, Star Side `#3F4C8F`, Cheddar Moon `#FFCF3F`, Void Isles `#4E2E7C` [WC `mapRows`]. Working names [CP2]; 1 to 4 built [P3] | Diggers: a player's deepest band as a colour chip |
| Dig Tower | A 96-stud red winch tower; its "BIOME MAP" has one coloured row per biome, one big word each, "? ? ?" until found [WB 6.5; WC] | Diggers. The hub's own list language |
| Lantern | Fuel times each dive, 50 to 80 s [Brief 2; Training] | Playtime: strong |
| Dens, snacks | Glowing dens, coaxed with a timing tap; snacks (Carrot to Golden Truffle) add luck [Brief 2-3; Training] | Weak. Catch boards are the references' |
| Coins | Animals earn coins a second [Brief 2; Plan]; burrows became plots [WB 0]; the Sell stand has coin stacks and a gold paw-print coin [Stands; `kit/stand_layouts.py`] | Money: strong |
| Boulder Smash | Hold E to auto-smash; 12 boulders, Dirt Clod to Nebula Rock; only Dig Power opens depth [Training] | Diggers (if Dig Power) |
| Shovels | 24 chunky outlined shovels, Twig Scoop to Prism Crown; luck x1 to x2.5 [Shovels; Training] | Diggers: crossed shovels |
| Winch | The tower's wheel; the rope pulls you up when the lantern runs out [Brief 2; WC] | Playtime: the wheel as a dial (guess) |
| Record, ruler | Deepest depth, "the future leaderboard value" [Plan]; ruler ticks every 16 studs, plates every 64 [WB 7.5] | Diggers: a depth rail |
| Stand look | Awning of 7 stripes (colour, white) in three stepped tiers, torn fringe, mud splats; 2 x 2 brick posts; parchment plates; roof emblem; outline `#1E130B`; studs painted into a baked texture [kit `README.md`; KC; Stands] | All three |
| Go-Again Ring | Ten purple bricks round a gold up-arrow; one gold inlay lights per rebirth, a star at ten; dug-in plinth, rope fence, bone ribs [Stands; KC `REBIRTH`] | Any: ten slots for ten places |
| Bones | A skull crate, fossil bones and fossil paw prints [`kit/stand_layouts.py`] | Diggers: a find on the base |

## 3. Working titles

Max wrote "top money", "top playtime", "top diggers". The hub slot already reads "Top Diggers Board", icon "TOP"
[WC `Stations`], and the greybox board "TOP DIGGERS" [`src/Shared/ArtConfig.luau`]: ours, and no reference uses it.
Max's first brief named "deepest dig" and "richest burrow" boards [Brief 4]. The CP2 review faulted stalls labelled
twice [`art/world/research/cp2_review_v001.md`], so the boards should not repeat the slot's sign (guess).

- **Money:** Deep Pockets; Coin Hoard; Treasure Heap; Richest Burrows (Max's word; burrows became plots).
- **Playtime:** Lantern Keepers; Longest Shifts; Clocked In; Old Moles; Pit Regulars.
- **Diggers:** Top Diggers (ours); Finders Keepers (animals dug up); Deepest Diggers (depth); Boulder Breakers
  (Dig Power).
- **Roof words:** HOARD, SHIFTS, DEEPEST. One big word reads on a phone [WC `mapRows`].
- **Never:** "Gold Diggers" (an insult), "Top Money", "Most ...", "... Catch", "Hours Played", "Time Played".

None is web-checked: run the bible's name check before locking [Bible].

## 4. Limits

- The images are small (the largest 1160 x 412 pixels, computed); small text may be misread. Player names are not
  recorded; the references' fonts are not named.
- Dig Power gates the old seven layers [Training]; the world has ten biomes [WB]. Which list a diggers board shows is
  open (guess).
- Every value comes from the server [Brief 9]. The vendored `vendor/lihfolk-systems/src/Server/Leaderboard.luau`
  ("The profile is the truth"; "reviewed, not run in Studio") was not reviewed here.
