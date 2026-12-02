# Modelling guide for the stud animals (box rig)

Written 2026-12-02 for the next 46 animals. `README.md` explains the kit and the commands. This guide says what
makes a box animal read, what already went wrong, and gives one row per new animal.

**Based on:** twelve of our animals read file by file with their sheets (Fox, Bunny, Shiba, Kitsune, Cerberus,
T-Rex, Raptor, Triceratops, Griffin, Mimic, Shark, Phoenix), measurements of the animals built so far, 40 pictures
from the owner's two reference galleries, the vault's Voxel Style notes, the LihFolk knowledge base and the web
pages in section 4. **"Ours"** marks a number measured from our own files (box volumes, box counts, silhouette
masks). It shows what our best and worst animals do; it is not a law, and nobody has tested it on players.

**Every design is original.** Other games' creatures are direction only: take the principle (proportion, layering,
how rare looks rare), never a creature's design, name or layout.

**If you only check five things:** rule 8 (the main feature is a third of the animal), rule 9 (black shape at 40
pixels), rule 4 (two eyes in the front view), rule 16 (a second tone on every big face), rule 20 (rarity is added,
not scaled).

## How to check an animal

```
py build.py --mode qa <Name>      # budget, flicker planes, loose boxes, empty joints, ground (instant)
py build.py <Name>                # then open out/<Name>/sheet.png: front, 3/4, side, back, Move pose
py zoom.py <Name> front q34       # cropped and enlarged: long animals are tiny on the sheet
py lineup.py out/_lineup/all.png  # beside its siblings
py -c "from PIL import Image; Image.open('out/Fox/sheet.png').convert('L').save('out/Fox/sheet_grey.png')"
```

The last line is the greyscale check of rule 15. The black-shape test of rule 9 uses the masks every build already
renders (`out/<Name>/render/view_<view>_mask.png`, alpha = the outline). Run this from `art/animals_stud` with the
animal's name; it writes `out/<Name>/sil40.png`: each view 40 pixels tall, shown six times larger.

```python
import sys
from PIL import Image
name = sys.argv[1]; tiles = []
for view in ('front', 'q34', 'side', 'back'):
    a = Image.open('out/%s/render/view_%s_mask.png' % (name, view)).getchannel('A')
    a = a.crop(a.getbbox())
    s = a.resize((max(1, round(a.width * 40 / a.height)), 40)).point(lambda p: 0 if p > 127 else 255)
    tiles.append(s.resize((s.width * 6, 240), Image.NEAREST))
sheet = Image.new('L', (sum(t.width + 40 for t in tiles), 280), 255); x = 20
for t in tiles: sheet.paste(t, (x, 20)); x += t.width + 40
sheet.save('out/%s/sil40.png' % name)
```

## 1. Rules that make a box animal read

Short names for the sources: **VS-Rules** = vault note *Voxel Style - Rules*; **skill text** = *Voxel Style -
Original SKILL.md.txt*; **lessons** = *LihFolk library lessons*; **owner note** = *Dig for Animals - Stud Animals
(box rig)*; LihFolk notes by short title (full titles in section 4); web pages by site name.

### Proportions and face

1. **Choose cute or fierce before the first box.** Cute (most animals): 2 to 2.3 heads tall, measured to the top of
   the skull; the head with its cheeks is the widest part, 1.2 to 1.4 times the torso, and holds 35 to 50% of the
   model's volume. Fierce (monsters, big hunters): real proportions, the head narrower than the shoulders (10 to 30%
   of the volume), unless the jaws are the main feature. Check on the front view: which is wider, head or torso?
   *From: ours (Fox 2.2 heads, 1.4 times, 36%; Bunny 2.05 heads, 44%; Shiba 2.2 heads, 46%; Griffin 10%, a Cerberus
   head 13%; T-Rex about 44% and Mimic 66% because the jaws are the feature); VS-Rules ("cute = oversized head",
   bosses "real proportions, not chibi"); LihFolk Voxel Characters (chibi 2 to 2.5 heads); Clip Studio Tips (2 to 3).*
2. **Exaggerate in pairs: big beside small.** A big head sits on a hidden neck and short legs (cute legs no taller
   than the head); big claws hang on thin arms; a tall sail rides over a low head. Everything big just reads fat.
   *From: LihFolk Proportion Exaggeration ("Exaggerate in pairs"); Clip Studio Tips (neck left out); ours (the
   Fox's neck box is 2.2 wide inside a 3.8 head, its legs 1.9 under a 2.5 head).*
3. **Cute eyes: big, low, apart.** Each eye 20 to 25% of the skull's width, the gap between them about one eye, the
   eye's bottom edge at or just under the head's mid-line. Keep the kit's `cute` eye (dark block, iris low, two
   white shines) and the blush. *From: ours (Fox 0.9 on 3.8, Bunny 0.95 on 4.0, Shiba 0.85 on 3.9); VS-Rules;
   LihFolk Chibi Rules (eyes below the middle, an iris and two catchlights); Wikipedia "Cuteness" (large head,
   large eyes, small nose and mouth).*
4. **Two eyes must show in the front view.** Animals with eyes on the sides (dinosaurs, fish, birds, lizards) have
   no face head-on. Put each eye on a bump or a corner and model it twice, on the side and on the front
   (`eyes_side` plus `eyes`, or `eyes_glow` twice). Check: count the eyes in `view_front`. *From: ours (the Raptor,
   Stegosaurus, Triceratops and Shark fronts show none; Albino Crocodile, Diamond Rhino, Gulper and Sea Serpent
   wrap them); lessons ("a face that reads from the front").*
5. **The face has the strongest contrast on the animal.** A dark eye on pale fur; `style='white'` on a dark animal
   (Panda, Byte Beetle); a pale muzzle or mask behind a dark nose; a pale animal gets dark marks. Fierce eyes: a
   dark socket, one flat glow colour as a slit, a brow, no pupil. *From: VS-Rules (eyes, "ONE flat glow colour");
   skill text ("pale creatures need dark markings"); ours (the Kitsune's white face on a white body is its weak
   point).*
6. **Nothing in front of the face.** Props go on the head, across the chest or to one side (the Capybara's orange,
   the Panda's bamboo, the Hamster's seed). Horns, crests and helmets start behind the eye line. *From: LihFolk
   Rarity Ladder ("Props covering the face ... hold props to the side"); ours.*

### Outline and the main feature

7. **Three features, ranked, in line 1 of the file.** Feature 1 gets the size. Features 2 and 3 are a colour block
   or a small shape, each two to three times smaller than the level above. *From: skill text ("2-4 signature
   traits"); the `# Traits:` line of every file of ours; LihFolk Shape Language (size contrast between levels).*
8. **Feature 1 is at least a third of the animal.** Its longest side is a third or more of the animal's longest
   side, or it is a row or a fan that spans half of it; build it 1.5 to 2 times its real share. Measure on the side
   or front view. *From: ours (Fox tail 39% and as big as the torso, Bunny ears 37%, T-Rex head about 35%,
   Triceratops frill 52%, Stegosaurus plate row 56%; the fails: Raptor quills 9%, the Capybara's orange 1% of its
   volume); LihFolk Voxel and Blocky Modeling ("One exaggerated feature, 1.5-2x realistic size"); lessons (added
   parts at a tenth of the head were invisible, at a third they read).*
9. **Black-shape test at 40 pixels, four views, then beside its siblings.** In `sil40.png` you can name the animal
   and say which way it faces in the 3/4 and side views, and feature 1 changes the outline in the front view and
   in the side view. In the lineup no two animals share both outline and main colour. *From: LihFolk Shape Language
   (four views, 30 to 40 pixel floor, roster test); LihFolk Voxel Characters ("fill the character black at 40
   pixels tall"); freegamesprites.com (lineup test); owner note (the T-Rex read as a big Raptor until the Raptor
   changed colour).*
10. **A thin flat part must face two views.** A plate, fin, frill, crest or wing vanishes when seen along its plane:
    the Stegosaurus plates (0.32 thick) are two lines from the front, the Shark's fin (0.3) too, the Triceratops
    frill is a line from the side, Griffin and Phoenix wings a bar. Make it 0.5 studs thick or more and turn it:
    lean plates outward, double a crest into a V, sweep wings back 15 to 20 degrees, tilt a frill back. Check: in
    how many views of the sheet does the feature show as an area? Two at least. *From: ours; VS-Rules (wings:
    "build separate feather/finger blocks, never flat triangles"); LihFolk Voxel Characters (limbs two cells or
    more).*
11. **Watch the front-to-side ratio.** Area of the front mask divided by the side mask. Under 0.5 the animal is a
    sliver head-on (T-Rex 0.43, Albino Crocodile 0.46, Pangolin 0.48; Stegosaurus 0.53, Raptor 0.55). Over 2 it is
    a bar from the side (Phoenix 2.2, Bat 2.1). A long animal cannot reach 1: give its thin view something instead,
    such as a wide stance, an open mouth, a sail or crest that stands above the head, eyes on the front. *From:
    ours (masks of the 66 animals built at the time); skill text (a recurring miss: "bodies too slim").*
12. **Give the top a shape.** Roblox's follow camera looks down. Something must read from above and behind: ears,
    a crest, plates, a shell pattern, back bands (the Byte Beetle's screen, the Gem Tortoise's gems, the Cookie
    Crab's chips). The sheet has no top view: judge it in the preview place. *From: LihFolk Shape Language (high
    three-quarter and top-down views, "Add a top feature"); LihFolk Chibi Rules (cute in a render is not cute from
    the follow camera).*
13. **Keep gaps open and parts apart.** Gaps between the legs and under the belly are 0.5 studs or more, so they
    survive at 40 pixels. A part clearly overlaps its neighbour or clearly clears it: a tail tip that ends exactly
    behind the head reads as a horn. *From: LihFolk Shape Language (negative space, tangents); ours (the Shiba's
    curled tail from the front, the Winged Lion's tail tuft in round 1, the T-Rex's crown).*

### Colour

14. **Count the colours.** Normal animal: two `tones()` families and at most two flat accents; the main family 60
    to 85% of what you see, the second 10 to 30%, accents under 10%. Showpiece: up to four families, one trim
    colour, one glow hue. One family above 90% reads unfinished unless the face is very strong. *From: ours by box
    volume (Fox 78/14/9, Shiba 85/14, Axolotl 65/35, Griffin 43/29/23, Mimic 69/14/13; Capybara 99, Kitsune 96 and
    Cerberus 93 are the plain ones); LihFolk Rarity Ladder (60/25/10/5); VS-Rules (16 colours or fewer).*
15. **Bright but believable.** Start from the real animal's colour and push it: saturation 0.5 to 0.85, value 0.6
    to 0.95 (Fox `ee7a2c`, Shiba `eaa24e`, Shark `4f8fc8`); grey, white and black animals keep a tint. `tones()`
    makes the other three tones: do not invent shades between them. Neighbouring families differ in value by 20
    points or more: check on the greyscale sheet. *From: ours (the council found "muddy colours" on the low
    animals; the Stegosaurus' `6f9a84` has saturation 0.28); kit `tones()` (shadows shift hue); LihFolk Voxel
    Palettes (hue shifting, greyscale check, 20 points); slynyrd.com (never high saturation with high brightness).*
16. **No bare face larger than 4 by 4 studs.** Every big surface gets a second tone, cheapest first: (a) the `loaf`
    steps (light cap, side steps) and a `belly_key` in the second family, the belly tone climbing a quarter of the
    way up the flank so the side view sees it; (b) a bib, chest or mask plate sunk 0.05; (c) three to five bands or
    patches, each 0.4 studs wide or more, uneven in size and spacing (a band box 0.07 wider than the body shows on
    both flanks and the back for one box); (d) overlapping plates with a pale rim and a dark gap; (e) a row of
    repeated shapes. *From: ours (the T-Rex's 0.7-wide band boxes read; the Kitsune's 0.2 marks and the Raptor's
    0.06-high back stripes do not; the Shark's white belly is hidden underneath; Diamond Rhino shields; Albino
    Crocodile scute row); LihFolk Voxel and Blocky Modeling ("Flat colour fields read better than tiny patterns");
    LihFolk Shape Language (vary spacing 20 to 40%); the galleries (a few wide stripes, a pale underside on nearly
    every creature).*
17. **Studs on big faces, smooth details.** Eyes, nose, mouth, blush, claws and teeth are smooth by key
    (`kit.DETAIL`); add `A.smooth()` for gems, metal, glow and any part narrower than a stud. The contrast makes
    the special material look special. *From: README; kit.py ("a cut stud on a 0.3-stud nose reads as dirt");
    LihFolk Studs and Style Kits (neon, glass and special metal stay smooth).*

### Budget

18. **Spend boxes where the eye goes.** Head and face 30 to 45% of the boxes, feature 1 15 to 30%, the torso one
    `loaf` (up to 9 boxes), legs as few as possible. Costs: `eyes()` 10 boxes a pair, `ears_tri(steps=4)` up to 14
    a pair, `legs()` 8 a pair with `toes=3` (10 with claws), `A.spike` 3 each. Toe grooves are 0.09 studs wide:
    use `toes=2` or `toes=0` on small animals. A normal animal has at most 100 boxes (1,200 triangles), a showpiece
    300 (3,600); most of ours use 40 to 85. *From: ours (boxes on the head: Fox 32%, Shiba 35%, Bunny 38%, T-Rex
    42%; Stegosaurus 14% and Geode Snail 11% are the faceless ones); kit.py; LihFolk Shape Language (put detail in
    colour blocks, not modelled bumps).*
19. **Nothing that matters under 0.25 studs.** The smallest size that still reads is the viewing distance divided
    by 170: 0.1 studs at 15 studs, 0.25 at 40, 0.6 at 100. Marks 0.4 or wider, eyes 0.7 or wider. A small animal is
    built bigger with `scale=1.15` to `1.25` (Mole, Pangolin, Platypus), not given a smaller face. *From: LihFolk
    Proportion Exaggeration (the distance table); owner note ("faces get small from 30 studs away").*

### Rarity

20. **Rarity is added, never scaled.** Each step up adds one thing to the same kind of animal. Size tiers and
    mutations are separate systems in code. *From: lessons ("not size ... one thing that changes its outline (a
    crown, a crest, an open jaw, wings), glow kept off the low tiers, and a face that reads from the front");
    owner note (council: "The Legendaries looked like scaled-up commons", "Epic animals plainer than lower
    tiers"); LihFolk Rarity Ladder (trim, glow and one extra per tier); the galleries (rare creatures wear a second
    material such as gold trim, crystals or plants, repeat one motif on every part, carry a ring or a load).*

    | Tier | Adds to the tier below | Glow | Ours |
    |---|---|---|---|
    | Common | the plain animal and its feature 1 | none | Bunny, Raptor |
    | Uncommon | a marking set or one small worn thing | none | Fox socks, Black Cat collar |
    | Rare | a second material in a few pieces | tips or one core | Crystal Deer, Geode Snail |
    | Epic | a themed layer over the body, or a held item | eyes or one feature | Honey Badger, Golden Hamster, Comet Kitten |
    | Legendary | one extra that changes the outline, and an action pose | eyes and the extra's tips | T-Rex, Mimic, Griffin |
    | Mythic, Secret | two such extras or many of one; a base to stand on | the same hue on more pieces | Kitsune, Cerberus, Burrow Wyrm |

21. **Glow: Rare and up, small, one hue.** Neon only on eyes, cores, tips, lures and small accents. One glow hue
    per animal. On the sheet it is the smallest colour area, well under a tenth. Cracks, bolts, lava and markings
    are solid bright boxes with glowing tips at most. Below Rare use a bright smooth colour (Byte Beetle). The
    design must still read with the glow key swapped for a plain colour. *From: README; VS-Rules (glow budget);
    lessons (a body in Neon loses its studs; a mint Neon rendered cyan, so pick by the render); ours (glow is 0.2
    to 3% of the volume on most, Kraken 6.5% and Huetide Jelly 7.7% at the top); LihFolk Voxel and Blocky Modeling
    (never two glow hues: Burrow Wyrm and Crystal Golem break this).*
22. **Leave the mutations their words and their landing spots.** Mutations add a crown (Golden), snow and ice
    crystals (Frozen), back crystals (Diamond), back stripes (Neon), a mane and orbiting cubes (Rainbow) and mud
    (Muddy), placed on the biggest box of the head and the biggest high box of the trunk. So: give every animal a
    `head` bone; keep the top of the head and the back able to carry them; do not make a crown, a snow cap, back
    crystals or orbiting cubes a base feature (the T-Rex and the Albino Crocodile already wear a crown: look at
    them under Golden first). Put feature 1 on the bones its move family grows at Huge size: a hopper's ears and
    hind legs, a bird's wings, a swimmer's fins and tail, a crab's claws, a strider's jaw and tail. *From: owner
    note (how mutations and sizes are built).*

### Pose and rig

23. **One action in the bind pose.** Teeth: open the jaw 15 to 30 degrees with `A.tilt` (T-Rex 16, Albino
    Crocodile 26, Gulper 32). Low animals: raise the head 10 to 15 degrees. Tails up or level, never on the
    ground. Wings raised and spread, never folded flat. Sitters sit and guards stand (Bunny, Panda, Meerkat). Add
    one asymmetry: a tongue to one side, a held thing, a head turn. `tilt` only pitches (about X); a turn needs
    `rb` or `limb`. *From: ours; lessons ("A bigger head and an open jaw are one line each in the kit"); skill text
    ("Pose with intent"); freegamesprites.com (break the mirror symmetry, leave the neutral pose).*
24. **Build on joints the clips know.** Shared bone names only and one move family. Each thing that moves alone
    has its own bone (ears, jaw, a tail chain of 2 to 4, `wing` and `wingtip`, each tentacle). Pivots sit at the
    joint's centre and are mirrored by `bone_lr`, `s` or `limbs`. Every head has its own neck box. A child part
    sinks 0.05 or more into its parent. Limbs are 0.5 studs thick or more. Anything loose (a ring, orbiting stars)
    fails the check: let it touch, or leave it to code. *From: README; clips.py (what each family drives); lessons
    ("Give every head its own neck box", "A style kit beats per-animal freedom"); LihFolk Voxel Characters
    (pivots, overlap and sleeve joints); kit `qa()`.*
25. **Checks first, sheet second, zoom third, lineup last.** `--mode qa` must be clean before any render. If the
    outline fails rule 9, change the big shapes: more detail will not fix it. *From: README; skill text ("Big
    shapes first", run, read the sheet, list defects, patch); freegamesprites.com (when several outline checks
    fail, the problem is the shape, not the detail).*

## 2. Mistakes we already made

- **Rare ones were scaled-up commons.** The first Legendaries had nothing a Common lacks; the council scored "rare
  ones look rarer" 4 (then 5). Fixed with a crown, crests, an open jaw and a bigger head, not with size (rule 20).
- **Same shape, same colour.** The T-Rex read as a big Raptor until the Raptor was recoloured (rule 9).
- **Tiny faces and muddy colours on low animals.** Mole, Pangolin, Platypus, Armadillo, Honey Badger, Drift Manta
  and Quartz Lizard were rebuilt with bigger heads, front eyes, stronger colours and `scale` 1.15 to 1.25 (rules
  4, 15, 19).
- **Glow on Commons and Uncommons** flattened the ladder; it was removed (rule 21).
- **An Epic plainer than an Uncommon:** Golden Hamster, Cave Bear and Honey Badger before their seed, mushrooms
  and honey (rule 20).
- **A head of stacked slabs read as a pyramid on legs.** Abyss Elder, round 1
  (`out/AbyssElder/review/r1_sheet.png`): flat slabs for a squid's mantle, and a dark tentacle beard lost on a dark
  chest. Rebuilt as one tall dome leaning back, with a pale beard (rules 5, 9).
- **Limbs that looked detached.** The jelly's first tentacles hung apart from the bell and the second set looked
  like legs; the Fox's head came off its body when a kit default changed (rule 24).
- **Parts hidden in one view.** The Bunny's pom tail from the front; two of Cerberus' three heads from the side;
  the Triceratops' face lost against its frill, with no eyes head-on; the Griffin's lion half behind its chest
  (rules 4, 9).
- **Thin parts that vanish edge-on:** Stegosaurus plates, the Shark's fin, every wing from the side (rule 10).
- **A tail that lands behind the head:** Shiba, Winged Lion round 1; the T-Rex's crown reads as horns from the
  front (rule 13).
- **Marks too thin, tones too close.** The Kitsune's 0.2-stud red marks on a 96% white body; the Raptor's quills
  (0.3 thick) and back stripes (0.06 high); the Bunny's cream bib on cream; the Capybara is 99% one brown (rules
  14, 16).
- **A brick with fins.** The Shark: no head shape, teeth 0.3 studs wide, its white belly under the body where no
  view sees it (rules 8, 16).
- **Added parts too small.** Crystals and a crown at a tenth of the head were invisible (rule 8).
- **Judging on the wrong picture.** The pack's own previews are darker and redder than Roblox (use `build.py`).
  Long animals are tiny on the sheet: the Albino Crocodile's gems cannot be seen without `zoom.py` (rule 25).
- **Popular art copied instead of the animal.** The Ankylosaurus built on 2026-12-02 has a fringe of long flank
  spikes, which belong to its cousins the nodosaurs (see its row below).

## 3. Cheat sheet for the next 46 animals

- **Palette** = base colours for `tones()` and `pal()`: main first, then the second family, then accents. They are
  starting points, picked so that animals of similar shape differ in hue (rule 9). Judge them on the sheet.
- **Periods** were checked on Wikipedia on 2026-12-02 (Ma = million years ago). **Start from** = copy that file for
  its rig and its leg, wing or jaw idiom, then rebuild the shapes.
- **Showpieces** (3,600 triangles): Brachiosaurus, Spinosaurus, Mosasaurus, Mammoth, Thunderbird. Rarities are the
  owner's to set: every glow below assumes Rare or higher (rule 21).
- **Rig notes** (suggestions for the animator, not tested): whales have a flat, horizontal fluke; sharks, fish and
  the Mosasaurus a vertical tail fin. Four-flipper swimmers: front pair on `wing.L/R`, rear pair on `fin.L/R` (the
  swim clip drives both). Long necks are a `neck1..n` chain. A trunk can be a `tent1..3` chain on the head (the
  idle clip sways it).
- **Already on disk.** Seven of the 46 were in `animals/` at 03:12 on 2026-12-02, built while this guide was being
  written and without it: Coelophysis, Lystrosaurus, Brachiosaurus, Allosaurus, Dilophosaurus, Ankylosaurus,
  Spinosaurus. Their rows show what the files contain. Look in `animals/` before starting any row.
- **Two crowded hues.** Of the eleven prehistoric animals then on disk, five have an orange-brown main colour (hue
  23 to 33 degrees: Raptor, Triceratops, Coelophysis, Allosaurus, Lystrosaurus) and four a green one (T-Rex,
  Stegosaurus, Dilophosaurus, Brachiosaurus). The palettes below for the rest avoid both: run the lineup (rule 9).

### Triassic, Jurassic, Cretaceous

| Animal | Period (checked) | Features, most important first | Palette | Move | Start from | Do not copy |
|---|---|---|---|---|---|---|
| Coelophysis (on disk) | Late Triassic, about 215-201 Ma | **1** whip-thin body: long S-neck, long stiff tail (half the length) **2** long narrow head, big forward-facing eyes **3** small three-fingered arms | on disk: `d9702e` rust, `f1dfb8` belly, `5a3320` stripes | stride | `Coelophysis.py` exists | Babies in its belly (disputed: the "babies" were small crocodile relatives); hunting packs (no direct evidence). It must not look like our Raptor: both are orange bipeds, so compare them in the lineup |
| Plateosaurus | Late Triassic, about 214-204 Ma | **1** long neck and small head on a bulky body, standing on two strong hind legs **2** short strong arms, grasping clawed hands, palms facing each other **3** long heavy tail held straight | `4f7fc0` steel blue, `f2ead2` belly, `2f4f8a` saddle bands | stride | Raptor.py with thick legs as in TRex.py, `neck1..2` | Walking on all fours, palms down, tail on the ground (old museum mounts) |
| Postosuchus | Late Triassic (Norian, roughly 227-208 Ma; its page gives no figure) | **1** deep skull with dagger teeth, jaw open **2** rows of bony plates down neck and back **3** hind legs much longer than the front (front about 64%), legs under the body, hips high | `9a3a4a` wine red, `e8d9b0` bone plates, `f2e2bc` belly | trot | Triceratops.py legs and tail + AlbinoCrocodile.py head and jaw | Not a dinosaur (crocodile line). Not sprawling like a crocodile. Two legs or four is unsettled: four with high hips keeps it apart from the bipeds |
| Lystrosaurus (on disk) | Late Permian to Early Triassic, about 253-248 Ma (the file says 252-247) | **1** two tusks pointing down from a short beaked face **2** barrel body on short sprawling legs, the front pair stronger (a digger) **3** eyes high and forward, stub tail | on disk: `a8714a` clay, `d9b98a` sand, `3a3a40` beak, `f4e9cc` tusks | crawl | `Lystrosaurus.py` exists | Not a dinosaur, not a lizard: a mammal-line animal. No fur (2022 skin finds: hairless, leathery); not a water animal |
| Eudimorphodon | Late Triassic, about 219-215 Ma | **1** skin wings on one long finger, 1 m across **2** long thin tail **3** short jaws crammed with teeth, fangs in front | `e8c23a` yellow, `f6ecc0` wing skin, `8a5a2a` finger ribs, `e8423a` tail tip | flap | Bat.py + a tail chain as in Raptor.py | Not a dinosaur. The diamond tail tip is borrowed from a later relative (Rhamphorhynchus); its own page mentions none: keep it small or leave it off. No feathered bird wings |
| Brachiosaurus (showpiece, on disk) | Late Jurassic, about 156-146 Ma (the file says 154-150) | **1** very long neck carried high **2** front legs longer than hind legs, back sloping down to the hips **3** small head with a bony arch over the snout | on disk: `7fae6e` sage, `e8d9a8` belly, `4f7a48` patches, `d9934a` arch | trot | `Brachiosaurus.py` exists | Rearing on its hind legs ("unsuited" for it); wading with snorkel nostrils. Most popular pictures are really Giraffatitan |
| Allosaurus (on disk) | Late Jurassic, about 155-143 Ma | **1** a pair of short horns over the eyes **2** big narrow skull, many teeth, jaw open **3** three-fingered hands with big claws, long tail | on disk: `b5652e` rust-brown, `ecd9b0` belly, `5a3220` stripes, `e0522a` horns | stride | `Allosaurus.py` exists | T-Rex's build (two fingers, huge head); 12 m giants (old estimate: 7.5-9 m) |
| Dilophosaurus (on disk) | Early Jurassic, about 195-184 Ma (the file says 193) | **1** two thin arched crests side by side on the head **2** a notch in the upper jaw behind the snout tip **3** slender 6-7 m hunter | on disk: `3e6b46` deep green, `e8dca0` belly, `d8aa3a` spots, `c8322e` crests | stride | `Dilophosaurus.py` exists; its crests are 0.24 thick (rule 10) | The neck frill, the venom spitting and the dog size: all invented for a novel and its film |
| Archaeopteryx | Late Jurassic, about 151-148 Ma | **1** feathered wings with three clawed fingers at the bend **2** long bony tail feathered down both sides **3** small toothed jaws, feathered legs | `30364f` blue-black, `3fb6c4` wing sheen, `f2efe6` belly, `d9703a` face | flap | Bat.py rig + feather rows as in Griffin.py | A beak (it had teeth); a fan tail; "the first bird" as a fact. Its colours are unknown: one feather was black |
| Plesiosaurus | Early Jurassic, about 200-193 Ma | **1** long neck, small head **2** four long paddles **3** broad body, short tail | `3a9bb0` sea teal, `f5f0dc` belly, `2a6f86` spots | swim | Shark.py + a `neck1..2` chain | Not a dinosaur. A swan neck held up or coiled (it was stiff: carry it near level); crawling ashore or laying eggs (live young at sea) |
| Pterodactyl | Late Jurassic, about 151-148 Ma (Pterodactylus) | **1** long straight jaws with about 90 small teeth **2** short tail, wings on one long finger, 1 m across **3** low soft crest along the back of the head | `7fa0d8` grey-blue, `e6ecf5` wing skin, `ff6a4a` crest, `f2d9a0` jaws | flap | Bat.py | Not a dinosaur. Pteranodon's long bony crest and toothless beak; giant size; bat-style wings (an old restoration); a long tail |
| Ankylosaurus (on disk) | Late Cretaceous, about 68-66 Ma | **1** tail club on a stiff handle **2** wide low body roofed with rows of bony plates **3** broad head with small horns at the back corners, beak | on disk: `6a6236` olive, `d6c08a` armour, `ba5a32` club knobs | trot | `Ankylosaurus.py` exists | Long spikes sticking out of the flanks: "not known from Ankylosaurus" (a nodosaur trait); removed from the file on 2026-12-02 (low keeled plates now). An arched back, a dragging tail |
| Spinosaurus (showpiece, on disk) | Late Cretaceous, about 100-94 Ma | **1** tall sail down the back **2** long low crocodile snout with cone teeth **3** short hind legs, deep paddle tail | on disk: `2f8a8a` teal, `e6d7a8` belly, `ff7650` and `9a1b2b` sail | stride | `Spinosaurus.py` exists | The film look: long running legs, a thin tail, bigger than every find. Posture and swimming are still argued |
| Parasaurolophus | Late Cretaceous, about 76.5-73 Ma | **1** long hollow tube crest curving up and back from the head **2** duck bill **3** heavy body, thick tail; walks on four, runs on two | `8a5fc0` plum, `f3ead8` belly, `ff6a5a` and `ffd23a` crest stripes | trot | Stegosaurus.py body, bigger head | A skin sail joining crest and neck (old art); the crest as a snorkel or a weapon |
| Pachycephalosaurus | Late Cretaceous, about 70-66 Ma | **1** thick bone dome on the head **2** ring of knobs behind the dome, short spikes on the snout **3** two-legged, short arms | `c8cc3a` yellow-lime, `5a5a22` bands, `fff3c8` belly, `e8503a` dome, `f6ecd0` knobs | stride | Raptor.py, head lowered with `tilt` | Two of them crashing head-on like rams, shown as fact: disputed (a blow to the flank is the other idea) |
| Pteranodon | Late Cretaceous, about 86-78 Ma | **1** long backswept bony crest **2** long toothless beak **3** huge narrow wings (6 m and more), tiny body, short tail | `f4efe2` cream, `3a4f7a` wing tops, `f2503a` crest, `f2c84a` beak | flap | Bat.py + `wingtip` slabs as in DriftManta.py | Not a dinosaur. Teeth (the name means toothless wing); grabbing people with its feet; a long tail |
| Mosasaurus (showpiece) | Late Cretaceous, about 83-66 Ma | **1** long cone skull with big teeth, jaws open **2** four paddle flippers on a deep chest **3** long tail ending in a two-lobed fin that bends down | `35579a` navy, `e6eef5` belly, `5f8fc8` bands, `e0527a` mouth | swim | Gulper.py (jaw, fins, tail) + AlbinoCrocodile.py teeth rows | Not a dinosaur: a sea lizard. The film's frill of scales down the back and its size (about twice the largest fossil; 12 m is the best figure); crocodile armour; a sea-snake body |
| Therizinosaurus | Late Cretaceous, about 69-66 Ma | **1** three giant straight claws on each hand (half-metre bone cores) **2** long neck, small beaked head **3** wide-bellied body on two legs, a coat of feathers (inferred from relatives) | `f2ede2` cream feathers, `3a3a48` claws with `f6eed8` tips, `e8607a` face, `5a5f78` feather tips | stride | Raptor.py; arms as in Meerkat.py, claws on `claw.L/R` | A predator slashing with its claws (a plant eater; studies call the claws poor weapons). First mistaken for a giant turtle |

### Space (invented)

Two gallery pictures use themes close to these (a ringed planet, a starry coat): keep our layouts our own.

| Animal | Features, most important first | Palette | Move | Start from | Watch |
|---|---|---|---|---|---|
| Saturn Snail | **1** flat ring through the shell, 1.4 times the shell's width or more, tipped 15-20 degrees **2** round shell in three level bands **3** eye stalks | `5fd6a8` body, `f2c070` / `fbe9c0` / `e08a4a` bands, `e6dcff` ring | crawl | GeodeSnail.py | The ring must touch the shell (the check fails loose boxes): run it through. The stalks keep the face above the ring |
| Star Whale | **1** round whale body with a wide flat fluke **2** navy back with 6-10 star dots in two sizes and one constellation line **3** a star-shaped spout | `23286e` navy, `e6dcff` belly, `fff0a0` stars | swim | Shark.py with a horizontal fluke + star specks as in DriftManta.py | The belly tone climbs a third of the flank. Stars glow only from Rare; otherwise bright and smooth |
| Rocket Beetle | **1** two thruster nozzles at the back with stepped flames **2** domed shell with a nose cone, a fin and a round window **3** antennae, six legs | `e8423a` red, `f6f4ee` band, `2a3348` legs, `ff8a1e` / `ffe45a` flame | scuttle | ByteBeetle.py | A flame is a stepped shape (wide base, narrow tip), never a lone glowing cube |
| Moon Mouse | **1** round helmet: a white collar ring and a thin frame, the face left open **2** big round ears **3** a wedge of cheese with crater holes, held to one side | `b8b4d0` grey-lilac, `ffb3c4` ears, `f6f4ee` helmet, `ffd84a` / `e0a82e` cheese | hop | GoldenHamster.py (upright, holds a seed) | The kit has no see-through glass: do not box the face in (rule 6). Fits Cheddar Moon |
| Saucer Crab | **1** saucer disc wider than the legs' spread, a dome on top **2** 6-8 lights round the rim in two sizes **3** pincers and eye stalks showing under the rim | `aab8d0` saucer, `7fe0d0` dome, `ff7a5a` crab, `ffd84a` lights | scuttle | CookieCrab.py | The lights sit recessed in the rim. Glow only from Rare |
| Void Pup | **1** a ring of 8-10 star blocks round the body, tipped 20 degrees **2** near-black indigo puppy, a few big star specks **3** bright eyes, a star on the forehead | `2a2452` indigo, `4a3f8a` paws and belly, `fff0a0` stars, `8fd6ff` ring | trot | Shiba.py | A loose turning ring cannot be modelled (rule 24): best added in code like the Rainbow mutation's cubes. Dark body: `style='white'` eyes, pale muzzle and paws |
| Sprout Alien | **1** three eyes in a row, the middle one biggest **2** one antenna with a leaf-sprout tip **3** pear-shaped body, tiny arms and feet | `7fd45a` green, `d9f5a8` belly, `3fae4a` sprout, `8a5cf0` iris | waddle | Penguin.py (upright, big head) | The three eyes fill 60-70% of the face width. Needs no glow |

### Water

| Animal | Features, most important first | Palette | Move | Start from | Watch |
|---|---|---|---|---|---|
| Narwhal | **1** one spiral tusk straight ahead, 40-50% of the body length **2** pale body with dark blotches, darker back **3** no back fin, blunt head, small upturned flippers, flat fluke | `7fa3d8` back, `f4f8ff` belly, `5f7a9a` blotches, `fff3d6` / `e8d2a0` tusk | swim | Shark.py: no dorsal fin, horizontal fluke | The tusk grows from the left of the upper lip: a free asymmetry (rule 23). Steps along it suggest the spiral |
| Sea Turtle | **1** long front flippers swept back like wings **2** low streamlined shell with big plates and pale seams **3** head and flippers always out | `4fa87a` shell, `2f7a55` plates, `e8d39a` skin, `f6efc8` underside | swim | GemTortoise.py shell and head; flippers as in DriftManta.py | It cannot pull its head in. Must differ from the Gem Tortoise: flat shell, flippers, off the ground |
| Anglerfish | **1** a lure on a stalk arcing forward over the face **2** huge underbite mouth with long needle teeth **3** round dark body that is mostly head | `5a3a6a` plum, `7a5a8a` belly, `fffaf0` teeth, `ffe45a` lure, `d9f5ff` eye | swim | Gulper.py idea (the mouth is the body) at normal size | The lure is the brightest thing and needs Rare for Neon. Stalk 0.4 thick on `antenna.L`. A dark body needs pale teeth and eyes |
| Pufferfish | **1** ball body as wide as long **2** 12-16 short spikes in two sizes, one box each **3** colour above and pale below along one level line, pout lips, tiny fins | `f2c84a` top, `fff6e0` belly, `d98a3a` spikes, `ff8fa8` lips | swim | Slime.py (stepped ball) + fins as in PetalKoi.py | `A.spike` costs 3 boxes: use single boxes. It is all face: big front eyes |
| Seahorse | **1** upright S-posture, tail curled forward **2** horse head at a right angle with a tube snout and a crown bump **3** belly of stacked ridges, small back fin | `ffb23a` gold, `ff7a3a` ridges, `fff0c8` belly | float | Meerkat.py (upright stack) + a curled tail chain as in Shiba.py | Eyes on the head's corners (rule 4). Tail curl on `tail1..3` |
| Orca | **1** tall back fin **2** black with sharp white: an oval patch behind and above each eye, white lower jaw and belly, a grey saddle behind the fin **3** round paddle flippers, flat fluke | `22242e` black, `f6f8ff` white, `8a93a8` saddle, `ff8fa8` tongue | swim | Shark.py with a horizontal fluke | The eye sits below and in front of the white patch, not inside it. Fin 0.6 thick, leaning back (rule 10) |
| Electric Eel | **1** long body of 5-6 links **2** dark back over an orange-yellow throat and belly **3** a long fin under the whole body, none on the back; zigzag bolts along the flanks | `3f5a4a` back, `ff9a2e` throat, `ffe45a` bolts | swim | Shark.py head and jaw + a `tail1..5` chain as in AlbinoCrocodile.py | Not a true eel (a knifefish): no back fin, no moray teeth. Bolts are solid yellow boxes; only their tips may glow |

### Land

| Animal | Features, most important first | Palette | Move | Start from | Watch |
|---|---|---|---|---|---|
| Elephant | **1** trunk hanging to the ground with a curled tip **2** two big flat ears wider than the head, angled out 20 degrees **3** tusks, pillar legs with pale toenails | `9aa0b0` grey, `f2b8c8` inner ear, `fff6e0` tusks | trot | JamHippo.py (chubby quadruped, `ear` bones) | Ears 0.5 thick (rule 10). The trunk needs its own chain (rig notes) |
| Giraffe | **1** a neck as long as the body is tall **2** 8-12 big brown patches with pale seams **3** two knobbed horns, long legs, tuft tail | `f2d08a` coat, `b8703a` patches, `fff3d6` belly, `5a3a22` hooves | trot | CrystalDeer.py (long neck and legs) | Patches are raised panels 0.6 wide or more in two sizes. Must differ from the Brachiosaurus |
| Tiger | **1** 5-7 wide black stripes wrapping back and flanks **2** white cheek ruff, muzzle and belly, round ears **3** long striped tail held in an S | `f28a2e` orange, `fff3e0` white, `2b2430` stripes, `ff8fa8` nose | trot | Fox.py (ruff, tail chain) | Stripes are band boxes 0.45 wide or more, unevenly spaced (rule 16). Not the Fox: round ears, thin tail |
| Kangaroo with a joey | **1** the joey's head, with its own eyes and ears, looking out of a belly pouch **2** huge hind feet and a thick tail as a third leg **3** upright leaning body, small arms, tall ears | `c98a5a` coat, `f3dcc0` belly, `e0a878` joey, `a86a42` pouch rim | hop | Bunny.py (haunch, long foot) + arms as in Meerkat.py | Both faces show in the front view. The joey's head is a third of its mother's or more. Fits Upside Outback |
| Wolf | **1** pointed ears and a long muzzle, head raised in a howl (`tilt` about -25) **2** thick neck ruff, bushy tail hanging low **3** grey coat, pale mask and belly, dark saddle | `8a93a8` grey, `5a6278` saddle, `f2f4f8` mask, `ffd23a` eyes | trot | Fox.py | Not the Fox or the Shiba: longer legs, low straight tail, the howl |
| Sloth | **1** long arms with three long curved claws each **2** pale face with dark stripes slanting down from the eyes, a sleepy smile **3** hugging a branch | `a89074` fur, `f2e6d0` face, `5a4636` stripes, `f4eedc` claws, `8fb86a` moss | crawl | Panda.py (sits, arms, holds a stalk) | The branch is a held prop below the face (rule 6). Green moss on the back is the second tone |
| Mammoth (showpiece) | **1** two huge tusks sweeping out and curling in until the tips nearly cross **2** high domed head, shoulder hump, back sloping down to the hips **3** long shaggy coat as a stepped skirt, small ears, short tail | `9a6238` coat, `5a3a26` skirt, `fff3d6` tusks, `e6f5ff` snow | trot | DiamondRhino.py | Lived about 400,000 to 4,000 years ago: an ice-age animal, not a dinosaur-age one. No elephant ears; about an African elephant's size, not bigger |

### Sky

| Animal | Features, most important first | Palette | Move | Start from | Watch |
|---|---|---|---|---|---|
| Eagle | **1** broad wings ending in 4-5 separate finger feathers **2** white head and tail on a dark body, yellow hooked beak **3** yellow feet with dark talons, a fierce brow | `5a3a26` brown, `fbf7ee` white, `ffc23a` beak, `2b2430` talons | flap | Griffin.py head + Phoenix.py wings, cut to two feather rows | No glowing eyes below Rare: `style='white'` with `brow=` |
| Parrot | **1** big hooked beak on a pale bare face patch **2** three colour blocks: red body, yellow shoulder band, blue wing tips and tail **3** long tail feathers | `e8342e` red, `ffd23a` yellow, `2f7fe0` blue, `fbf4e6` face, `2b2430` beak | flap | Bat.py rig + Penguin.py body and beak | Three families, each in one block (an allowed exception to rule 14) |
| Toucan | **1** a bill as long as the body, in bands: orange, yellow, dark tip **2** black body with a pale yellow bib **3** blue eye ring, small feet | `22242e` black, `fff3c8` bib, `ff9a2e` / `ffd23a` bill, `5fa8e0` eye ring | waddle | Penguin.py | Bill 0.8 thick; from the front it must not hide the eyes: eyes on the head's corners (rule 4) |
| Flamingo | **1** S-curved neck with a bent, black-tipped bill **2** standing on one long leg, the other folded **3** pink body, darker wing edge, black wing tips | `ff8fb4` pink, `ff5a8a` deep pink, `fff0f4` pale, `2b2430` bill tip | waddle | Raptor.py (biped, `neck1`) with thin legs as in CrystalDeer.py | Legs 0.5 thick (rule 24). The one-leg stance is the bind pose (rule 23) |
| Hummingbird | **1** a needle bill 1.5-2 times the head's length **2** a ruby throat patch on an emerald body **3** wings swept up and back, fan tail | `2fb86a` emerald, `e83a8a` throat, `f2f6ee` belly, `2b2430` bill | flap | PrismDragonfly.py (it hovers) | Build at `scale=1.25` (rule 19). Bill 0.3 thick |
| Bee | **1** three wide yellow and black bands on a round fuzzy body **2** two pale wings, raised **3** big eyes, bent antennae, small stinger | `ffc83a` yellow, `2b2430` black, `e6f5ff` wings | flap | StarMoth.py (fluffy body, antennae, wings) | Bands are full-width band boxes (rule 16). `scale=1.25` |
| Thunderbird (showpiece) | **1** huge spread wings whose long feathers are zigzag bolts with bright tips **2** storm-dark body, pale gold head, glowing eyes **3** forked lightning tail, talons | `36478a` indigo, `5a6fb0` wing tops, `ffcf3a` gold, `fff27a` bolts | flap | Phoenix.py | One glow hue. Bolts are solid yellow, only the tips glow (rule 21). Not the Phoenix (cool and dark against warm) and not the Eagle |

## 4. Sources

**Vault notes (by title).** Voxel Style folder: *Voxel Style - Rules*, *Voxel Style - Box Rig Critters*, *Voxel
Style - Brick Bosses*, *Voxel Style - Original SKILL.md.txt*, and its preview sheets of the pack's fox, duck and
rex. Project: *Dig for Animals - Stud Animals (box rig)*. Memory: *LihFolk library lessons*, sections "Stud animals
with the stud-voxel pack's box rig" and "Sizes and mutations on part-built animals". LihFolk Vault V2: *Voxel
Characters - Proportions Joints and Rigging*; *Voxel Chibi Heroes - Class Roster and Rarity Ladder*; *Shape Language
and Silhouette Testing*; *Proportion Exaggeration and Gameplay Distance*; *Voxel and Blocky Modeling*; *Voxel Art -
Studs Outlines and Style Kits*; *Voxel Palettes - Ramps Hue Shifting and Limits*; *Chibi Character Rules in
Practice*. Galleries: 7 of the 16 pictures in `Animal/Pet Reference Images`, 18 of the 100 numbered and 15 of the 63
"SAE" pictures in `Animal References`. Principles only.

**Our files.** `README.md`, `kit.py`, `clips.py`, `build.py`, `zoom.py`. In `animals/`: the twelve named at the
top, and Stegosaurus, AlbinoCrocodile, DiamondRhino, Gulper, Bat, Penguin, CrystalDeer, DriftManta, GeodeSnail,
CookieCrab, ByteBeetle, Meerkat, LampOwl, StarMoth, PetalKoi, GemTortoise, Unicorn, Panda, HuetideJelly,
BurrowWyrm, SeaSerpent, Jackalope, Ankylosaurus; header, palette and rig lines only of Brachiosaurus, Spinosaurus,
Coelophysis, Lystrosaurus, Allosaurus and Dilophosaurus. Their `out/<Name>/sheet.png`, the lineups
`out/_lineup/all60_front.png` and `all60_q34.png`, and the review rounds of AbyssElder, Silverback and WingedLion.
Measured: boxes and box volume per joint and per colour family in the 62 files present when the study began;
outline areas in the 66 mask sets present.

**Web pages (read 2026-12-02).**
- Wikipedia: Coelophysis, Plateosaurus, Postosuchus, Lystrosaurus, Eudimorphodon, Brachiosaurus, Allosaurus,
  Dilophosaurus, Archaeopteryx, Plesiosaurus, Plesiosaur, Pterodactylus, Pterodactyloidea, Ankylosaurus,
  Spinosaurus, Parasaurolophus, Pachycephalosaurus, Pteranodon, Mosasaurus, Therizinosaurus, Woolly mammoth,
  Narwhal, Orca, Sea turtle, Electric eel, Anglerfish, Cuteness.
- tips.clip-studio.com, "General guide to drawing chibis" (2 to 3 heads tall, eyes at or below the middle, nose and
  neck left out).
- slynyrd.com, "Pixelblog 1: Color Palettes" (ramps, hue shift of 20 degrees a step at most, saturation highest in
  the middle of a ramp).
- freegamesprites.com, sprite silhouette test (black fill, lineup test, what to change when it fails).
- gamedeveloper.com: "Low-poly style: what makes game characters unique?" (distinct forms, one colour of its own
  per character, a prop on the head); "Voxel art styles in video games" (right-angle steps read at any scale);
  "Art Design Deep Dive: the voxel creatures of Fugl" (one or two dominant colours on large areas; check from
  several angles).
- Film errors: only search-result summaries were read, not the articles: Scientific American and National
  Geographic (the film Mosasaurus' size and back frill), NBC News quoting Thomas Holtz (Pteranodon's teeth), Live
  Science (Therizinosaurus' claws too weak to fight), entertainment sites (Spinosaurus' legs and tail).

**Not found, not verified.**
- No page gave a head-to-body ratio for voxel animals. Rule 1's numbers are our own measurements plus the chibi
  convention. The ratios in rules 8, 11 and 18 come from our own animals only.
- The creativebloq.com article on silhouettes and the Walt Disney Family Museum's silhouette sheet would not load.
- Eudimorphodon's diamond tail tip: its Wikipedia page mentions no tail vane, and a search found one only for the
  later Rhamphorhynchus. The Postosuchus page gives no age in millions of years and leaves two legs or four open.
  Spinosaurus' posture and swimming and Brachiosaurus' nostril position are disputed among researchers.
- The living animals' features are common knowledge and were not looked up, except narwhal, orca, sea turtle,
  electric eel, anglerfish and woolly mammoth. The invented Space names were not checked against existing games.
- The rig notes in section 3 (flippers on `wing`, trunk on `tent`) are untested suggestions.
- Colours were judged on our Blender sheets, not in Roblox. No animal has been judged from the game's own camera
  or on a phone. The seven prehistoric files already on disk were read (six of them only in part), not reviewed
  against this guide; only the Ankylosaurus sheet was looked at.
