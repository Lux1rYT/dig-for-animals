# Shovel concepts, batch 2: briefs for the other 17 (2026-12-05)

Max approved the style of batch 1 (`out/batch1.png`, `designs_c1.py`) and asked for the other 17 ("Yes, draw 17").
These are drawings only. Each shovel keeps its tier, name and animal; take its colours from its palette line in
`..\designs_1.py` or `..\designs_2.py` (the `P.new(<tier>, ...)` function), adjusted if the drawing needs it.

## Rules every drawing keeps (from batch 1's blind review)

- It must read as a SHOVEL, not a spear, shield, mace, broom or sceptre: a flat plate with **straight shoulders**
  (a straight top edge with corners), a **socket strap** (`strap()` in `conceptlib.py`) from the collar onto the
  plate, and **one clear point** at the bottom centre (the blade tip at x = 0, y = 0).
- Each shovel has **its own blade outline**; no two in the ladder share one. Already used in batch 1: carrot taper
  (3), V-paw with 3 claws (6), striped spade with stinger tip (10), triangle into spiral horn (16), concave fang
  with wide top (18), chevron shoulders with a bolt hole (22), double plate with crown-spike shoulders (24).
- Blade top at y 2.1 to 2.35, blade half-width up to about 0.95 studs. Pole radius 0.19 from y about 2.1 to 6.6-6.75.
  End ornament top at most y 7.35.
- **Grip zone**: the striped wrap from y 3.15 to 4.35 at exactly the pole radius (`wrap()`), nothing wider there.
  Nothing within |x| < 0.45 between y 3.1 and 4.4 except the pole and wrap.
- Glow (`glow=` / `s.glow`) only from Rare up, and only on eyes, cores, gems or tips. No particle effects; small
  floating solid pieces are fine from Epic up.
- Rarer = more: Commons plain wood, rope, iron or plastic; Uncommons a themed head; Rares a themed pole and collar;
  Epics layered heads and a few floating pieces; Legendary and Mythic full-length wraps, layered heads, more floating
  pieces. A tier must not look plainer than the tier below it.
- Width: everything inside |x| <= 1.45 studs (the sheet column).

## Briefs

### 1 Rusty Spade (Common)
The plainest of all. A classic garden spade: straight shoulders, gently rounded sides, a soft point. Rusty iron plate
(rust orange-brown) with 2-3 darker rust blotches and a lighter worn strip along the lower edge; an iron socket strap
with two rivets. Plain wood pole with two iron bands, a leather spiral grip, a blue rag tied under the collar with one
hanging end (asymmetric). End: a plain iron cap.

### 2 Sandbox Scoop (Common)
A kid's toy grown up. A red plastic scoop: wide straight shoulders, almost straight sides, then a short, blunter point
(the squarest outline of the set); a raised rim drawn as a lighter red inset border. Yellow pole, blue-and-white grip
wrap. Collar: a small orange crab hugging the pole (round body, two claws up, two eye stalks). End: a yellow star.

### 4 Bone Digger (Common)
A dog. The plate is the dog's face: tan, straight shoulders, sides narrowing into the muzzle, with the dark nose just
above the point, two eyes, a pink tongue hanging out. Two floppy brown ears hang from the shoulder corners down the
sides (they widen the outline). Collar: a red dog collar band with a small gold tag. Brown wood pole, rope grip.
End: a white bone lying across the top of the pole.

### 5 Duck Foot (Uncommon)
A duck's webbed foot. The plate is the foot: three toes, the centre toe longest to the point, the side toes shorter,
with concave webbing scallops between the toe tips, darker orange toe lines and tiny dark claws at the toe tips.
Collar: yellow duckling fluff (round puffs). Light wood pole, yellow-and-orange grip wrap. End: a small yellow
rubber-duck head with an orange beak.

### 7 Turtle Shell (Uncommon)
The plate is a turtle shell: straight shoulders, a hexagon scute pattern (green plates with lighter centres) inside
a tan rim, the bottom scute pointed. The turtle's green head pokes up at the collar with two eyes; four small green
flippers peek out from the plate's sides (two each side). Wood pole with green bands, green-and-tan grip. End: a
small round green shell knob.

### 8 Beaver Paddle (Uncommon)
The plate is a beaver tail: dark brown, a rounded paddle with straight shoulders and a rounded point, a diamond
crosshatch scale pattern. Collar: an orange-brown fur ruff with two big cream buck teeth hanging over the top of the
plate. The pole is a log (bark colour, two knots, one twig with a leaf, asymmetric). Twine grip. End: a chewed log
end (a pencil-tip cone with bite notches).

### 9 Field Spade (Rare)
An explorer's trench spade. A steel plate with straight shoulders and a sharp point, a fold ridge down the middle
(light left half, darker right half), brass trim on the edge. Collar: a brass compass dial with a needle (the needle
tip glows cyan). Dark leather pole with brass bands, leather strap grip. A small safari helmet hangs from a cord on
one side of the pole, below the grip (asymmetric). End: a brass spyglass cap.

### 11 Flamingo (Rare)
The plate is layered pink feathers: straight shoulders, sides made of three rows of rounded feather tips, the point
a black feather tip. Collar: the flamingo's long neck rises in an S to one side and its head with a hooked white and
black beak looks down beside the pole (keep the head below y 3.1 and outside |x| 0.45). Pink-and-white candy-stripe
pole, pink grip wrap. End: a small hibiscus flower. Glow: the eye only.

### 12 Shark Bite (Rare)
A shark head on: a blue plate with a white belly on the lower half, straight shoulders; across the lower plate a
curved mouth line with a row of white triangular teeth pointing down, the centre tooth being the tip. Two eyes on the
sides (small cyan glint glow). Collar: a dorsal fin rising behind the pole on one side (asymmetric) and a rope ring.
Navy pole with a white rope wrap (nautical), rope grip. End: a small anchor.

### 13 Panda Bamboo (Epic)
The plate is a panda face: white, straight shoulders, a point; black eye patches with eyes, a black nose low in the
centre, pink blush. Round black ears sit on the two shoulder corners (bumps in the outline). Collar: a fan of 4-5
bamboo leaves and a green ring. Bamboo pole with joints, black-and-white grip. End: a bamboo shoot with two leaves.
Floating: two small bamboo leaves. Glow: small green eye glints.

### 14 Stag Antler (Epic)
A forest spade: a bronze leaf-shaped plate with straight shoulders, sides curving to a long point, engraved leaf
veins. Collar: a pair of large bone-coloured antlers branching up and out (the biggest antlers in the set) with small
amber glowing tips, and a green moss ring. Dark wood pole with bronze bands and a green vine spiral, leather-and-green
grip. End: an acorn (bronze cap). Floating: three small leaves.

### 15 Lion's Mane (Epic)
The plate is a golden lion face: straight shoulders, sides narrowing to the chin as the point, glowing amber eyes, a
brown nose and a light muzzle, a ruby on the brow at the end of the strap (glow red). The mane is a ring of
flame-shaped orange tufts radiating round the plate's top and sides (a sunburst outline). Gold pole with a red
spiral wrap, red-and-gold grip. End: a small golden sun disc. Floating: two small flame tufts.

### 17 Mammoth Tusk (Legendary)
A broad, square slate-blue plate with straight shoulders and a short centre point; the trunk hangs down the middle
in relief (lighter slate) and curls near the point; glowing amber eyes; two big ivory tusks curve out from the plate's
sides, down and up (big C shapes in the outline). Collar: shaggy brown fur strands hanging over the shoulders. Slate
pole with brown fur bands and a full-length ivory spiral, brown-and-ivory grip. End: an ivory curl. Floating: three
amber stones.

### 19 Treasure Chomper (Legendary)
A treasure-chest mimic. The plate is a wooden chest front with gold corner trims (the straight top edge is the lid),
a row of white teeth across the middle as a grinning jaw, a dark mouth with glowing yellow eyes above the teeth, and
a gold point at the bottom. Collar: a pile of gold coins. Dark wood pole with gold bands and a gold chain wrapped
round it, red-and-gold grip. End: a big gold coin seen side-on with a star stamp. Floating: four gold coins and one
ruby.

### 20 Griffin Wing (Legendary)
The plate is made of layered golden feathers: straight shoulders, sides of overlapping feathers down to a point, a
lion-paw emblem in the middle (glow). Collar: big white-and-gold wings swept UP almost vertically beside the pole
(unlike the Thunderbird's sideways wings; keep them outside |x| 0.45 at the grip height or below y 3.1), and an
eagle-feather ring. White pole with a full-length gold spiral, gold-and-brown grip. End: a small eagle-feather tuft.
Floating: three white feathers.

### 21 Kraken's Grasp (Mythic)
A deep sea-blue plate whose lower edge splits into three or four curling tentacle tips (the centre one longest, as
the point), with pink suckers; a big glowing yellow eye in the centre of the plate. Purple tentacles spiral up the
whole pole as its wrap (pink sucker dots), cyan-and-purple grip. Collar: a ring of coral and sand. End: a pearl in an
open shell. Floating: glowing cyan bubbles and two pearls.

### 23 Dragon's Hoard (Mythic)
An emerald dragon-scale plate (overlapping rows of scales), straight shoulders with two curved dragon horns rising
from the shoulder corners and sweeping back, a sharp point, a gold rim, and a big glowing emerald in the centre.
Collar: small green bat wings and a pile of gold coins. Green pole with a full-length gold scale wrap, gold-and-black
grip. End: a gold dragon claw (three talons) holding a glowing orb. Floating: gold coins and gems.
