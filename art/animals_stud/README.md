# Stud animals (box rig)

The animals of Dig for Animals in the stud/voxel look: every animal is a small set of boxes with square studs on
the big faces, built in headless Blender from a short Python file and exported as Luau data that Roblox turns into
Parts and Motor6D joints. No mesh import is needed.

Owner note (decisions, review, what is open): `D:\roblox obs\roblox\Projects\Dig for Animals\Dig for Animals - Stud Animals (box rig).md`

## What is here

| Path | What |
|---|---|
| `MODELLING_GUIDE.md` | Read before modelling a new animal: 25 checkable rules that make a box animal read, the mistakes we already made, and a cheat sheet (period checked, signature features, palette, move family, file to start from) for the next 46 animals |
| `kit.py` | The shared kit: `Animal` (palette tones, bones, boxes, eyes, legs, ears), the triangle budget and the checks |
| `clips.py` | Placeholder clips: one `Idle` for everything and one `Move` per way of moving, written against the shared bone names |
| `studlib_dfa.py` | Our copy of the LihFolk stud-voxel pack's `studlib.py` (changes marked `DFA`: colour-true previews, neutral light, extra fields in the Luau data) |
| `animals/<Name>.py` | One file per animal. `<Name>` is the game id (`GameConfig.Animals`) for the 29 game animals |
| `build.py` | Checks, builds, renders and exports animals; `lineup.py`, `zoom.py`, `sizechart.py` make the review sheets |
| `pack_roblox.py` | Copies the built Luau data of the animals on `roster.txt` into `roblox/StudAnimals`, adds each one's real-life size from `real_sizes.csv`, and writes `Catalog.luau` |
| `real_sizes.csv`, `roster.txt` | Every animal's real size in metres with its source; the list of accepted animals |
| `serve_once.py` | Serves a folder on 127.0.0.1 for a few minutes, then stops: for pulling changed modules into the open preview place |
| `roblox/StudAnimals/` | What goes into `ReplicatedStorage`: `ModelBuild`, `Variants` + `Addons` + `VariantConfig` (sizes and mutations), `ModelAnimator`, `Catalog`, `Data/<Name>`, `Clips/<Name>` |
| `preview.project.json`, `studio/StudAnimals_Preview.rbxl` | A place of its own with every animal standing in a lineup under the game's lighting |
| `studio/tools/*.luau` | Copies of four helper ModuleScripts that live in the preview place's ServerStorage (a Rojo rebuild of the place does not bring them back): `SyncAnimals` (pulls the packed modules from `serve_once.py`), `CheckAnimals` (every animal in 9 looks and 6 more sizes, parts under the ground, both clips stepped), `BuildParade` (every animal at true size, sorted by size, with a player figure), `BuildPhotoSet` (the scenes of the note's pictures). Run one from the command bar or `execute_luau` with `require(game.ServerStorage.<Name>:Clone())()`; `SyncAnimals` takes the port |
| `out/` | Build output (renders, `.blend`, Luau, `meta.json`, lineups). Not committed; regenerate with `build.py` |

## Commands

```
py build.py all                 # check + build + render + export every animal (about 6 s each, 6 at a time)
py build.py Fox Bunny           # only these
py build.py --mode qa all       # checks only, no Blender (instant)
py lineup.py out/_lineup/all.png            # one 3/4 view per animal with name, triangles, way of moving
py sizechart.py out/_lineup/size_chart.png  # every animal side-on at one scale beside a player block
py zoom.py Fox q34 front        # one animal cropped and enlarged
py pack_roblox.py               # refresh roblox/StudAnimals from out/
../../.tools/rojo/rojo.exe build preview.project.json -o studio/StudAnimals_Preview.rbxl
```

Needs Blender (the newest under `C:\Program Files\Blender Foundation`, or `BLENDER_EXE`), Python with Pillow, and the
`lihfolk-stud-voxel` skill in `~/.claude/skills` (the stud texture and `post.py` come from it). The pack's `run.ps1`
is not used: this PC blocks PowerShell scripts, and `build.py` calls Blender directly.

## Rules of the set

- **Units are studs.** Front is -Y in the files (front = the Root part's LookVector in Roblox), left is +X, Z is up.
  One stud of the model is one Roblox stud, so the native studs line up; scaling a model changes how many studs it shows.
- **Budget:** 1,200 triangles for a normal animal, 3,600 for a showpiece (12 per box). `build.py` prints an error above it.
- **Tones with fixed jobs:** `A.tones('F', hex)` gives `F1` main, `F2` light tops, `F3` side steps, `F4` underside.
- **Small details are never studded** (eyes, nose, mouth, blush, claws, teeth; keys in `kit.DETAIL`, plus `A.smooth(...)`).
- **Glow (Neon) only from Rare upwards**, and only eyes, cores, tips and small accents (`A.glows(...)`).
- **Shared bone names**, so one clip fits every animal that moves the same way: `root`, `body`, `head`, `jaw`,
  `ear.L/R`, `leg.L/R` (front legs, or a biped's legs), `hind.L/R`, `arm.L/R`, `tail1..n`, `neck1..n`, `wing.L/R`,
  `wingtip.L/R`, `fin.L/R`, `claw.L/R`, `antenna.L/R`, `gill.L/R`, `tent1..n`, `leg1..3.L/R` (six-legged).
- **Ways of moving** (`move=`): `trot`, `hop`, `waddle`, `stride`, `crawl`, `slither`, `swim`, `float`, `flap`, `scuttle`.
- **Bind-pose helpers:** `Animal(..., scale=1.25)` builds the whole model bigger; `A.head_scale(1.22, neck)` makes the head
  bigger on the same neck; `A.tilt(pivot, degrees)` ... `A.untilt()` turns the boxes made in between about the X axis
  (an open jaw, a raised head). Use `A.tp(point)` for a bone that sits inside a tilted group.
- **The checks** (`Animal.qa`): triangle budget; two different-coloured boxes sharing a face plane (flickers in Roblox);
  a box that touches nothing; a bone with nothing on it; a model below or above the ground.

## Adding an animal

Copy the closest file in `animals/`, change the name, palette and boxes, then `py build.py --mode qa <Name>` until it
is clean, `py build.py <Name>`, and look at `out/<Name>/sheet.png`. Attach things by sinking them 0.05 into their
parent instead of putting two faces on the same plane.

## In Roblox

```lua
local SA = ReplicatedStorage.StudAnimals
local model = require(SA.ModelBuild)(require(SA.Data.Fox), CFrame.new(0, 0, 0), "Fox")
model.Parent = workspace
local anim = require(SA.ModelAnimator).new(model, require(SA.Data.Fox), require(SA.Clips.Fox))
anim:Play("Idle", true, 0.2)           -- then anim:Step(dt) every frame on the client
```

**Real-life size (Max, 2026-12-02: "a t rex should be its true size").** The model files keep their design size
in studs (that sets how detailed an animal is, not how big it is in the game). How big it is in the game comes from
`real_sizes.csv`: one row per animal with its real size in metres, which dimension that is (`length` nose to tail,
`height`, or `wingspan`/`width`), the real animal it is based on and a source. `pack_roblox.py` writes it into the
animal's Data module (`Real`, `Size`) and the Catalog, and `Variants.build` builds the animal so that this dimension
is that many metres at the Normal tier (`VariantConfig.TrueSize`: 1 stud = 0.28 m, Roblox's own figure).

- No animal's longest side is shown smaller than `minStuds` (3 studs), so the small animals can be seen. An animal
  far bigger than that is exactly true to life (a T-Rex is 12 m, 43 studs; a 2 m animal is 2% over); one near it is
  eased up to it (a fox is 13% bigger than life; a hamster, a beetle and a bee are all 3 studs). `minStuds = 0`
  makes everything literally true size.
- One dimension is matched. The models are stubbier than real animals (big heads, short bodies), so an animal built
  to its true length stands taller than life (the T-Rex stands 6 m tall to its crown, where a real one was about 4 m at the hips). Where a
  real height is a shoulder height, the CSV holds the height to the top of the model instead (Woolly Mammoth: 3.0 m
  at the shoulder, 3.35 m to the top of the head), and its note says so.
- Invented creatures have a story size in the same file (`kind = invented`, source "design choice"): the size of
  the real animal they are closest to, and for the giants a size that keeps them the biggest things in the game but
  no longer than a plot is wide (64 studs, 18 m: the Core Dragon). The note of each such row gives the bigger
  figure the researcher proposed.
- The size tiers multiply on top (Tiny x0.6, Big x1.4, Huge x2): a Huge T-Rex is 90 studs long (Huge also
  lengthens tails), longer than a 64-stud plot, and a Huge Core Dragon 134. Max accepted that on 2026-12-02 ("its okay if they dont fit the plot").
  `TrueSize.maxStuds` (off, `nil`) brings back a soft limit; it never makes an animal smaller than its true size.
- `Variants.trueSize(data)` returns the scale, the studs, the real metres and whether it is exactly true to life;
  `Variants.realSizeText(data)` gives a label ("12 m long", "37 cm long in real life (shown bigger)").
- **`Variants.build` builds at the real-life size by default since 2026-12-02.** `ModelBuild` on its own still
  builds the design size (the GUI drafts' plot preview calls it that way, so it is unchanged); `Variants.build`
  keeps the design size with `{ trueSize = false }` (icons). A place with a fixed
  footprint (a card in the index, an icon; not the plots, see above) passes `{ fit = studs }`: the animal is made smaller, if need
  be, so that its longest side fits, and the model then carries `Fitted = true` (it is not life size).
- `py sizechart.py out/_lineup/true_size_chart.png` draws every accepted animal side-on at its real size.
- Roblox's own studs are always one stud, so a small animal shows a few big studs and a giant many small ones.
- `roster.txt` lists the accepted animals; `pack_roblox.py` packs those and no others.

**Sizes and mutations are not modelled per animal.** One model per animal;
`Variants.build(data, cframe, name, { size = "Huge", mutation = "Golden" })` builds it. Ids match `GameConfig.Sizes`
and `GameConfig.Mutations`; all numbers are in `VariantConfig`.

- **A size tier** is a scale, a change of proportions, its own pieces and, for the rarest tiers, an aura.
  Proportions: `ModelBuild` takes bone-group factors (`{ head = 1.2, tail = 1.12 }`), so a Tiny animal gets a baby's
  big head and a Huge one a bigger tail, ears, wings or claws, chosen by its move family (`VariantConfig.Features`).
  Pieces (`Addons.tier`): fur tufts along the back (Big, Huge) and a mane round the head in the animal's lightest
  colour (Huge); they carry the attribute `Tier`, are named after the part they sit on, and are built before the
  mutation so it recolours them too. The aura is rings of glowing segments on the ground, welded to the root.
- **A mutation** recolours the body parts by their palette role (the face marks in the Data module's `Detail` table
  are kept) and adds its own stud parts from `Addons.luau`: mud clumps, boots and drips, snow and ice crystals, a
  crown, neon bands and a halo, crystal shards on the head and shoulders, a rainbow mane and orbiting cubes.
  `ModelAnimator` moves and scales these parts with the body part they sit on when a clip scales it. The parts are placed from the animal's own shape (its
  head box, its back, its footprint), sized to the part they sit on, and welded to it, so they follow the animation.
- A recipe that would hardly change an animal (ice on the white Yeti) switches to its stronger alternate
  (`minChange`, `alts`).
- **What an animal stands on** (the Thunderbird's cloud, the Sea Serpent's water, the Dawn Dragon's clouds, the
  Burrow Wyrm's mounds) is declared in `pack_roblox.py` (`GROUND`, by colour key) and written into the Data module as
  `Ground`. Those parts get the role "ground": no mutation recolours them and no kit (mud boots, neon bands, a crown,
  a tier's tufts) builds on them. A shape rule could not tell a cloud's puffs from a snail's own foot.
- Kit placement shared by every mutation and tier (`VariantConfig.Kit`): a hanging piece ends above the ground or is
  left out, and a leaning one is lifted clear of it (every step of it is checked); a glint grows with the animal only
  up to `glintMax` studs and sits on the biggest faces that point up; a neon band stays on the back's own segment.
- `Variants.apply(model, data, "Frozen")` changes the mutation of a built model; `Variants.update(model, seconds)`
  moves what moves (rainbow colours, orbiting cubes, aura rings) for models whose `Animated` attribute is true;
  `Variants.describe(model)` gives "Huge Golden Fox" for a nameplate.
- `VariantConfig.Proposed` holds looks the game does not roll (sizes Massive, Colossal, Titan; mutations Silver,
  Ruby). Adding one to the game means adding it to `GameConfig` first.
- **Five new mutations** (2026-12-02, Max: "Also add more mutations like lava, toxic and etc." and "Yes, add all
  three"): Lava, Toxic, Electric, Shadow and Cosmic are in `VariantConfig.Mutations` as looks. `GameConfig` has their
  placeholder chances and incomes since the game-code chat's D2 (tag `d2-sky-events`); the game only tints them until
  it builds animals with `Variants.build`. Kit pieces added for them: `cracks`, `pool`,
  `bubbles`, `bolts`, `eclipse`, `comet`, and `feet` on a recolour. Max approved all five on 2026-12-02 ("Yes, with
  that fix": Cosmic made brighter).
- **Nothing a mutation adds may hide an eye.** A drip on a head keeps behind the eyes, a crack or a drip that would
  touch a face mark is left out, and `Variants.apply` then leaves out any added piece that still covers more than a
  quarter of an eye part (EY, IR, WH, SH, PU), in every mutation.
- `studio/tools/CheckNewMutations.luau` checks every animal in the five new mutations at all 7 sizes (failures, parts
  under the ground, eyes covered), in two halves of about 15 s each.
- `studio/tools/BuildMutationSamples.luau` builds the sample scenes of the mutation sheets: `build(looks)` puts a Fox,
  a Tiger and the T-Rex in four looks (close and from a plot's distance), `swap(look)` changes the T-Rex's mutation
  between captures, and `grid()` puts every mutation on one tiger.
- Only Plastic shows Roblox's studs, so a mutation never changes the body's material; shine belongs to added parts.

Checked in the preview place on 2026-12-02: every accepted animal builds at its true size in all 9 mutations and
all 7 sizes, no build fails, and no body part or added part ends up under the ground (run again for all of them
whenever animals are added; the count is in the owner note); in a play test `ModelAnimator` ran the Move clip at
every size (the root motion scales with the animal) and the added parts stayed on their host parts. Nothing here is
wired into the game yet.
