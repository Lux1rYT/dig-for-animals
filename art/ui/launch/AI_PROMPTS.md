# Dig for Animals: AI image prompts for the icon and thumbnails (round 3 of the loop)

Max (2026-12-09): make the thumbnails and icons with AI image software, like the genre's games do. This Claude Code
session has no image generator, so: paste a prompt below into your image AI (ChatGPT image, Gemini, Midjourney...),
attach the reference images it lists (all in `art/ui/launch/ai_refs/`, our own art: the stud animal renders, the
default Roblox avatar, the spear shovel, the biome layers), make 2-4 tries per prompt, and **save the ones you like
into `art/ui/launch/ai_in/`** (any file names; png or jpg). The GUI chat's loop sees new files there and runs the
player test (6 player personas + the research check) on them against the round 1 winner, then sharpens the prompts.

## What the tests said (rounds 1-2, so the prompts follow it)

- Winner so far: ONE big creature + its NAME + a huge income number, bright saturated sky with radial speed lines,
  the Roblox avatar beside it (`ref_layout_round1_winner.jpg`). Older players: "huge number and the Roblox guy, instantly
  'grind this'". Young players: the cutest animal or the biggest monster. Collectors: the rarity word.
- The genre tiles that beat ours glow: a phoenix over a black hole, rainbow creatures, a toothy megalodon with a
  giant number. Ours lost on dim or busy backgrounds and small creatures.
- Rules we keep: real game things only (our stud animals as they look, the spear shovel, the layered biomes), real
  numbers (the income per second below), at most 3 words plus the number, nothing important in the bottom 15 %.

## Style line (add to every prompt)

> Roblox game thumbnail style, glossy 3D cartoon render, bright saturated colours, high contrast, thick dark
> outlines, clean simple background with radial speed lines, sparkles, kid-friendly, crisp at small size. The
> animals are blocky voxel "stud" creatures made of small square bricks, exactly like the attached reference. No
> Roblox logo, no other game's characters, no watermark.

## Thumbnails (16:9, 1920 x 1080)

**T-A "Star Whale catch"** (attach: ref_animal_StarWhale.png, ref_avatar_classic.png, ref_shovel_spear.png,
ref_layout_round1_winner.jpg)
> A classic blocky Roblox avatar (yellow head and arms, blue shirt, green legs) with a huge excited open-mouth grin
> stands on the left on chunky colourful voxel ground blocks, just having thrown a long cartoon spear-shaped shovel
> that flies down in a glowing golden arc into a dark round hole in the ground. On the right, bursting up out of the
> ground in a spray of brown dirt cubes, a GIANT voxel Star Whale (navy blue body, pink stripe down the back, white
> star marks, a golden starfish on its head, cute blue eyes, from the reference) with a bright golden sunburst glow
> behind it. Top right, big bold text "STAR WHALE" in white with a thick black outline, and under it a gold coin and
> "+322M/S" in huge yellow letters with a black outline. Blue sky, puffy clouds, radial white speed lines.

**T-B "Kraken"** (attach: ref_animal_Kraken.png, ref_avatar_classic.png, ref_shovel_spear.png)
> Same scene, but the creature bursting out of the ground is a GIANT voxel Kraken (teal brick body, white-tipped
> tentacles raised, glowing yellow eye) with an orange and gold burst glow; the avatar looks shocked, hands on cheeks.
> Text "KRAKEN" and a gold coin with "+324K/S". Bright sky, speed lines.

**T-C "Dig deeper"** (attach: ref_biome_layers_top_to_bottom.png, ref_animal_StarWhale.png, ref_animal_Kitsune.png,
ref_shovel_spear.png, ref_avatar_classic.png)
> A cutaway side view of the ground: under green grass, eight thick stacked layers, each its own colourful biome (pink
> blossom soil, teal crystal cave, caramel wafer, neon-blue circuit, mint soap foam, glowing ember orange, sandstone,
> starry purple space), like the attached strip. A glowing shaft runs straight down through all of them with a spear
> shovel diving to the bottom. In the top layer a small cute voxel fox; at the very bottom, glowing, a giant voxel Star
> Whale. The avatar on the grass at the top, pointing down, amazed. Big text at the top: "DIG DEEPER!"

**T-D "Biome 1 vs Biome 8"** (attach: ref_animal_Bunny.png, ref_animal_StarWhale.png, ref_avatar_classic.png)
> Split image with a big red arrow from left to right. Left, on pink blossom ground: a small cute voxel bunny, label
> "+3/S". Right, on starry purple ground, glowing gold: a GIANT voxel Star Whale, label "+322M/S" with a gold coin. The
> avatar in the middle, jaw dropped. Bright, saturated, clean.

**T-E "Secret catch"** (attach: ref_animal_CoreDragon.png, ref_avatar_classic.png, ref_shovel_spear.png)
> A giant voxel Core Dragon (from the reference) erupts out of a glowing lava-orange hole in the ground; the avatar
> stands in front holding up a spear shovel in triumph. Text "CORE DRAGON" and a gold coin with "+5M/S". Dark orange
> sky fading to purple, ember sparks, radial lines.

## Icons (square, 1024 x 1024; shown at 150 px, no words)

**I-A** (attach: ref_avatar_classic.png, ref_animal_Kraken.png, ref_shovel_spear.png)
> Close-up: the classic blocky Roblox avatar with a shocked open-mouth face, holding a spear shovel, while a giant voxel
> Kraken bursts out of the ground right behind it. Orange and gold radial burst background, sparkles. Fills the frame,
> readable at small size, nothing important near the corners.

**I-B** (attach: ref_animal_StarWhale.png, ref_shovel_spear.png)
> A giant cute voxel Star Whale bursting up out of a dirt hole with dirt cubes flying, a spear shovel stuck in the
> ground beside it, bright purple radial burst background with sparkles. One bold subject, readable at small size.

**I-C Christmas** (for the 24 December update; attach: ref_avatar_classic.png, ref_animal_Kitsune.png)
> The classic blocky Roblox avatar in a Santa hat cheering, a cute voxel Kitsune (white fox, many tails) in a Santa hat
> beside him, snowflakes, red and gold burst background. No words.

## The real numbers (GameConfig.Economy, base animal; do not change them)

Bunny +3/S, Kitsune +75/S, Unicorn +5.3K/S, Albino Crocodile +81K/S, Kraken +324K/S, Core Dragon +5M/S, Star Whale
+322M/S. (A mutation and a size can multiply income up to x100, so bigger numbers are real for rare catches; ask the
GUI chat before showing one.)
