# Dig for Animals: AI launch art, round 4 (genre study of 2026-12-12)

Max (2026-12-12): "create similar thumbnails like the big games, don't use the 3d modelling and use your image creation
skill instead. Research the different thumbnails and icons on the big games in my genre, then recreate some for Dig
for Animals, and loop until I accept."

Tool: the Higgsfield connector, `generate_image` with model `auto` (GPT Image 2.6: good text, accepts reference images).
A 2k 16:9 high-quality image costs about 2 credits (quote of 2026-12-12). Generated files go to `art/ui/launch/ai_out/`.

## The genre study (Roblox charts, 2026-12-12)

Ten games, their icons and up to three store thumbnails each, looked at on roblox.com (nothing downloaded or copied):
Snipe For Animals (229K playing), Throw An Egg Into Space (73K), Steal a Brainrot (89K), Shoot Arrows For Animals (6K),
Chop a Tree and Grow an Egg (42K), Grow Wings! (37K), Drill to Earth's Core (18K), Dig the Desert! (6K), Dig For Eggs
(1K), Grow a Garden (24K).

What the winners share:
1. **Glossy AI-painted 3D cartoon**, not in-game captures. Saturated sky blue, grass green, gold, rainbow; soft studio
   light; everything outlined by contrast, not by ink lines.
2. **The player is a Roblox avatar** with a big expressive face, usually the brown-haired boy in a black suit or a red
   hoodie, mid-action (aiming, throwing, digging) on the LEFT third.
3. **One giant hero creature** on the right, the rarest one, glowing or rainbow, blocky but detailed (a cloud dragon, a
   blue-fire phoenix, a rainbow tiger, an armoured dragon). It is two to four times the avatar's height.
4. **The action line**: a thick yellow or rainbow arc from the avatar's hand to the creature (throw, arrow, shot).
5. **Text top right, two lines**: the creature's NAME in white or gradient caps with a dark outline, and under it the
   payoff in yellow: money per second ("$340M/S") or odds ("1 IN 999B"). Nothing else written.
6. **Progression shown as coloured block steps**: a row of biome blocks (grass, sand, ice, lava, purple) rising to the
   right, the rarest creature on the last step. Fits our ten biomes exactly.
7. **Mystery tease**: a black silhouette with a white "?" and red "!!", for the curious click.
8. **Dig games**: the avatar digging with dirt flying, a cutaway pocket in the ground with the glowing prize.
9. **Icons**: a close-up of the avatar's face and the prize, filling the square; some carry 1-2 words or a number.

What not to do: copy any of these games' names, characters, creatures, logos or layouts one for one. We take the
genre's conventions and draw our own game's things.

## Rules for our prompts

- Real game things only: our blocky stud animals (attach their renders as references so the AI keeps their look),
  the long spear shovel, the layered biome ground, our currency (coins, "+N/S").
- Real numbers from `GameConfig.Economy` (base animal): Bunny +3/S, Phoenix +5M/S, Star Whale +322M/S, Abyss Elder
  +19.8B/S (biome 10's row is a draft). Odds from `roster_odds.csv`: Abyss Elder 1 in 4M, Star Whale 1 in 600K,
  Phoenix 1 in 65K.
- At most 3 words plus a number. Nothing important in the bottom 15 % (Roblox puts its own labels there).
- No Roblox logo, no other game's characters, no watermark.

## Style line (end of every prompt)

> Roblox game thumbnail, glossy 3D cartoon render, very bright saturated colours, soft studio lighting, crisp at
> small size, kid-friendly. The Roblox avatar is a blocky character with a big expressive cartoon face. The animals
> are blocky "stud" creatures built from small square bricks, matching the attached reference renders exactly.

## Round 1 prompts

**T1 Throw to the Abyss Elder** (16:9; refs: Abyss Elder render, avatar, spear shovel)
> A Roblox avatar boy with brown hair, black suit and blue tie, excited open-mouth grin, stands on the left on a green
> grass block and throws a long glowing spear-shaped shovel. A thick bright yellow arc runs from his hand to the right,
> where the ground is a row of coloured biome block steps rising to the right (green grass, pink blossom, teal crystal,
> orange ember, deep purple void with stars). On the highest purple step a GIANT blocky Abyss Elder (dark teal brick
> kaiju with glowing cyan squares, bone-white tentacle beard, yellow eyes, from the reference) bursts up out of a
> glowing hole in a spray of dirt cubes, a white-cyan glow behind it. Top right, big bold text "ABYSS ELDER" in white
> with a dark outline, under it "+19.8B/S" in huge yellow letters with a dark outline. Bright blue sky, white clouds.

**T2 Phoenix out of the dirt** (16:9; refs: Phoenix render, avatar)
> Close dramatic scene: a Roblox avatar boy in a red hoodie, shocked face, hands up, on the left. Right, a GIANT blocky
> Phoenix (red, orange and yellow stud bricks, flaming wings spread, from the reference) erupts out of a glowing hole
> in brown dirt, fire sparks and dirt cubes flying. Purple and black space swirl behind with a bright golden burst.
> Top right, "PHOENIX" in white with a dark outline and "1 IN 65K" in huge yellow letters.

**T3 Dig deeper** (16:9; refs: Abyss Elder render, Bunny render, avatar, biome layer strip)
> Cutaway side view of the ground under green grass: thick stacked biome layers going down (pink blossom soil, teal
> crystal cave, caramel wafer, orange ember, deep purple void with stars). A Roblox avatar boy digs on the grass at the
> top left with a long spear shovel, dirt flying. A glowing tunnel goes straight down through every layer to a big
> glowing pocket at the bottom right where a giant blocky Abyss Elder glows cyan. A tiny cute bunny sits in the top
> layer. Big text at the top right: "DIG DEEPER!" in yellow with a dark outline.

**T4 Mystery** (16:9; refs: avatar, spear shovel)
> A Roblox avatar boy on the left throws a long spear shovel along a thick rainbow arc into the ground on the right,
> where a GIANT black silhouette of a blocky creature with huge wings rises out of a dirt hole, a white "?" in its
> middle and two red "!!" beside its head. Coloured biome block steps, bright blue sky.

**I1 Phoenix icon** (1:1; refs: Phoenix render, avatar)
> Square game icon. A Roblox avatar boy's face, shocked, open mouth, in the lower left, holding a spear shovel; behind
> him a GIANT blocky Phoenix bursts out of the dirt with flaming wings filling the frame; golden radial burst
> background. No text. Nothing important in the corners.

**I2 Dig icon** (1:1; refs: avatar, Star Whale render)
> Square game icon. A Roblox avatar boy digs hard with a spear shovel, dirt flying, and uncovers a glowing golden pocket
> in the dirt beside him with a cute blocky Star Whale (navy body, pink stripe, gold star) shining inside. Warm brown dirt
> and bright gold glow. No text.

**I3 Number icon** (1:1; refs: Abyss Elder render, avatar)
> Square game icon. A giant blocky Abyss Elder glowing cyan behind a small cheering Roblox avatar boy, bright purple
> burst background, and at the top the text "+19.8B/S" in huge yellow letters with a dark outline.
