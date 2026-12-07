# Hub sky proposal v001 (step 1): skies, the swap, the 11 events, textures

Written 2026-12-05 by a side session of the world chat. A proposal only: nothing was downloaded, nothing was uploaded,
no Roblox place was opened or changed. Max picks; step 2 (a hub sample) waits for his pick.

Brief: `art/world/PHASE3_5TO10_PLAN.md`, "Queued after the biome 5 sample" (Max, 2026-12-02: "Make the sky change from
day to night and also add different sky events that boosts the different mutations", skies from freestylized.com
first).

## 0. Read this first: Max said "day only" on 2026-12-05

After the brief was written, Max answered the lighting session's dusk, dawn and night previews with: "Make it to day
only and when the weather events happen the lighting changes based on what event it is." The game code now has
`SkyLight.dayOnly = true` (`src/Shared/SkyLight.luau`): the hub stays in the Surface preset's daytime light, the sky clock
still schedules two events a day, and each event lays its own look over the day for 3 minutes (5-second fades). The 11
looks are coded and were run in play solo in the dev place; Max has not judged them yet.

So this proposal covers two modes, and Max's first choice (section 8) is which one:

- **Mode A, day only (his latest word):** one day sky all the time. The golden-hour sky and the night sky appear only
  during the events that need them; a fourth "weather" sky is optional. Three or four skies.
- **Mode B, the full cycle (the 2026-12-02 brief):** day, golden hour, dusk and night skies on the 20-minute clock, with
  the events on top. Four or five skies.

Either way the skies are needed: once a custom day sky is in, the night events (Lava Moon, Aurora, Starlight, Meteor
Shower, which run ClockTime 23 to 24) would show that bright day sky over a night-lit hub, because a custom skybox is
drawn the same at any ClockTime (Roblox's default sky does change with the time; to confirm in step 2). Today the hub
uses Roblox's built-in sky, which is why the night events already look right.

## 1. The shortlist (freestylized.com, every page opened on 2026-12-05)

Every sky below is a cube-map sky, PNG, free at 2K (4K and 8K are Patreon-only and not CC0). The zip size is from the
download link's header only; nothing was downloaded. Picture sheet of all 14 (the site's own previews, A/B/C as below):
the shared notes folder of this session group, `sky_shortlist_sheet_v001.jpg`.

The look we need: the bright candy stud look (lighting note: "clean saturated blue sky, no fog, bright soft light"),
readable on a phone, and calm enough that animals, shovels and the GUI stay the brightest things on screen.

### Day (Mode A: the sky players see almost all the time)

| | Sky | Page | 2K zip | Why |
|---|---|---|---|---|
| **A (recommended)** | Skybox 101 | https://freestylized.com/skybox/sky_101/ | 2.1 MB | Saturated blue, big white puffy clouds, no painted sun. The closest to the candy stud look; the round clouds echo the studs' chunky shapes. |
| B | Skybox 74 | https://freestylized.com/skybox/sky_74/ | 1.9 MB | Deeper blue with many small round clouds in rows. Busier but very "toy"; reads as a sunny day even in a small phone strip. |
| C | Skybox 5 | https://freestylized.com/skybox/sky_05/ | 2.3 MB | Lighter blue, cream clouds, calmest of the three. Safest behind bright GUI, but less saturated than the hub's palette. |

Seen and dropped: 119, 09, 21 (warm cloud tints read as late afternoon), 08 (a painted sun on the horizon, really a
golden hour), 102 and 44 (thin or uneven cloud), 19 and 36 (too much cloud for a clear day).

### Golden hour (Mode A: the Golden Hour event; Mode B: dawn and the first half of dusk)

| | Sky | Page | 2K zip | Why |
|---|---|---|---|---|
| **A (recommended)** | Skybox 2 | https://freestylized.com/skybox/sky_02/ | 2.3 MB | Deep blue top, orange-lit clouds, a gold band on the horizon. Strong warm/cool contrast that stays readable; no hard sun disc to clash with Roblox's sun. |
| B | Skybox 1 | https://freestylized.com/skybox/sky_01/ | 2.4 MB | Same palette with simple, chunky cartoon cloud blobs. The most "toy" sky on the site; flatter than A. |
| C | Skybox 116 | https://freestylized.com/skybox/sky_116/ | 2.3 MB | Blue sky with long orange-red streaks and a sun glow on one side. More painterly; the glow must be turned to face Roblox's sun (section 3). |

Seen and dropped: 03 (a painted sun disc), 131, 133 and 61 (pale pink, washed out on a phone), 117 (all red haze, kept
in mind for Lava Moon, section 4).

### Dusk (Mode B only: minutes 15 to 16)

| | Sky | Page | 2K zip | Why |
|---|---|---|---|---|
| **A (recommended)** | Skybox 41 | https://freestylized.com/skybox/sky_41/ | 2.0 MB | Deep blue top, pink and peach clouds, a warm glow low in the middle. A clear "evening" read that still looks friendly. |
| B | Skybox 6 | https://freestylized.com/skybox/sky_06/ | 2.5 MB | Purple sky with hot pink and red clouds round the setting sun. The most candy-coloured sky on the site; loud. |
| C | Skybox 81 | https://freestylized.com/skybox/sky_81/ | 2.1 MB | Dark blue with dark clouds and the last orange line. The best step into night, but the darkest; it hides plots more. |

Seen and dropped: 20 (lilac clouds, flat), 12 and 11 (strong but close to B), clouds_12 (a view from above the clouds).

### Night (Mode A: Lava Moon, Aurora, Starlight, Meteor Shower; Mode B: minutes 16 to 20)

| | Sky | Page | 2K zip | Why |
|---|---|---|---|---|
| **A (recommended for Mode B)** | Skybox 86 | https://freestylized.com/skybox/sky_86/ | 2.3 MB | Navy sky, a soft milky way, small pink-lit clouds and one painted sparkle star. A bright, kind night that keeps the hub readable. |
| **B (recommended for the night events)** | Skybox 17 | https://freestylized.com/skybox/sky_17/ | 2.4 MB | A clean violet milky-way sky with no clouds. Plain enough that aurora ribbons, meteors, the red moon and extra stars stand out on it. |
| C | Skybox 83 | https://freestylized.com/skybox/sky_83/ | 2.3 MB | Big pink-lit clouds over navy; very bright. Its horizon band is day-blue, so it reads less like night. |

Seen and dropped: 77 (its milky way bends into odd vertical bands in the panorama, likely seams), 27 (photographic, with a
reflection), 89 (close to A with a white horizon), 90 to 98 (similar navy skies).

### Extra: a weather sky (optional, both modes)

The site has no storm or rain sky (no "storm", "rain" or "overcast" tag in any of its 7 sky categories). Two calm grey
cloud skies can stand in, tinted per event by Atmosphere and grade:

| | Sky | Page | 2K zip | Why |
|---|---|---|---|---|
| **A (recommended)** | Skybox 79 | https://freestylized.com/skybox/sky_79/ | 2.0 MB | A full blanket of soft grey-mauve cloud. Takes a brown (Mud Rain), white (Blizzard), green (Toxic Fog) or purple (Thunderstorm) tint well. |
| B | Skybox 37 | https://freestylized.com/skybox/sky_37/ | 1.5 MB | Grey overcast with one bright break. Brighter; less moody. |

Why it helps: the event looks today get their mood from heavy haze (Atmosphere Haze 1.8 to 2.8), and the capture sheet
showed Blizzard and Toxic Fog hiding the far hub. With a grey sky carrying the mood, the haze can come down and the hub
stays readable. Without it, Clouds (section 4) can do part of the job.

Also seen: Skybox 107 (https://freestylized.com/skybox/sky_107/, 2.1 MB), whose horizon has yellow, orange, violet and
blue bands. It is a striped sunset, not a rainbow arc, so Rainbow Sky is better made with an effect (section 4).

### About the site's skies (checked 2026-12-05)

- **Licence:** the disclaimer page (https://freestylized.com/disclaimer/) still says what the vault note recorded on
  2026-12-02: a custom CC0, free for commercial use, attribution appreciated but not required, no redistribution on
  marketplaces or other sites unless substantially changed; Patreon files are not CC0. So: private group assets under
  SlopLab, uploaded by Max, never on the Creator Store, each asset id written down beside its page URL.
- **AI note:** every sky page says "Gen AI used combined with Traditional Painting Methods in creation of all Skybox",
  followed by "For reference only." Roblox does not forbid this; Max should simply know. Recheck both pages before
  launch.
- **What is in the zip:** not known without downloading. The page says "PNG (360, Skybox, Cube Map)"; at about 2 MB the
  "2K" most likely means a 2048-wide panorama plus smaller faces. Roblox shows images at up to 1024 px, so 1024 faces
  are enough. If the zip has only a panorama or a cross, step 2 cuts the six faces locally before Max uploads.
- **Face order:** Roblox wants `SkyboxBk, Dn, Ft, Lf, Rt, Up`. Cube-map files are usually named +X/-X/+Y/-Y/+Z/-Z or
  right/left/up/down/front/back, and the up and down faces often need a 90-degree turn. Step 2 checks the seams on one
  sky before the other faces are prepared.

## 2. Local CC0 alternatives (only where the site has nothing)

Day, golden hour, dusk and night all have good site candidates, so no CC0 sky is needed for the four slots. The library
(`20 CC0 Library/HDRIs 4K/`, 997 HDRIs, 59 of them "pure sky" with no ground) was searched through the
`robloxdev-cc0-assets` skill for the gaps. These are the fallbacks, judged by name and category only (an `.hdr` cannot
be viewed without rendering it):

| Gap | CC0 fallback (Poly Haven, 4K HDR on disk) | Why only a fallback |
|---|---|---|
| A storm or rain sky | `mud_road_puresky` (overcast midday), `kloofendal_overcast_puresky` | Photographic: real grey cloud next to painted skies and stud parts. Only if Max wants a darker storm than Skybox 79 gives. |
| A snow sky | `snow_field_puresky` (overcast, low contrast) | Same: photographic. Skybox 79 tinted white is closer to the look. |
| A starry night | `kloppenheim_02_puresky` (clear night), `qwantani_night_puresky` | Photographic stars; Skybox 17 already covers this in the right style. |
| Aurora, eclipse, red moon, rainbow arc | none in the library (no aurora, eclipse or rainbow HDRIs) | Made with effects and two small drawn images instead (section 4). |

An HDRI also needs work before Roblox can use it: tone-mapped from HDR and cut into six faces (no script for that ships
with the vault). Recommendation: do not use the CC0 skies unless Max rejects every site option for a slot.

## 3. How the 20-minute clock hides the sky swap

The clock (game-code chat, D2): dawn 0-2 (ClockTime 5-7), day 2-14 (7-17), dusk 14-16 (17-19), night 16-20 (19-29). Event
slots: by day 7:00-10:00, at night 16:30-19:30 (minutes into the 20). `Sky.Changed` fires on each phase change and on
each event's start and end. The clock and the schedule stay the game-code chat's; this section only says when the
picture changes.

### The facts the plan rests on

- **Roblox cannot blend two skies.** Changing the six `Skybox*` ids is an instant cut. The cut must happen when little
  sky is visible, or behind something that covers it.
- **A custom skybox does not follow ClockTime** (to confirm in step 2), so every big change of light needs its own sky.
- **Atmosphere and Clouds are drawn over the skybox** and both can be tweened. They are the cover.
- **Preload every face at join** (`ContentProvider:PreloadAsync` on all the sky ids). Without it, a phone shows a blank
  or grey face for a moment after the cut, which looks far worse than the cut itself.
- **The swap is client-side** (the AmbienceController already owns Lighting on the client), so every player sees it at
  the same clock time, and players in the pit, whose camera is below the surface band, see nothing at all.

### The cover ("veil"), used at every swap

1. Over 1.5 s: raise Atmosphere Density by about 0.25 and Haze by about 1.5 above the current look (and Clouds Cover to
   0.9 if Clouds are used).
2. At the peak, set all six faces (and the sun or moon texture if it changes) in the same frame.
3. Over 1.5 s: fall back to the look.

Three seconds in all, placeholder numbers for step 2. It reads as a cloud passing, not a flash.

### Mode A, day only

- The day sky is on all the time.
- **Swaps happen only inside an event's own 5-second fade, never on a phase change:**
  - Golden Hour: day to golden-hour sky at the fade's middle, back at the fade-out's middle.
  - The four night events: day to night sky. Their light already runs ClockTime from 13.5 to 23-24, so the sun sets
    during the fade; the cut goes at the moment the sun passes the horizon (about ClockTime 18.5), under the veil. A
    fade of 8 s instead of 5 s would let the sunset read; that is the light owner's call.
  - Mud Rain, Blizzard, Toxic Fog, Thunderstorm: day to the weather sky (if Max takes it), the veil hidden in the
    look's own haze rising.
  - Eclipse and Rainbow Sky keep the day sky; only the sun texture changes for Eclipse (section 4).
- Two events a day means at most four cuts per 20 minutes, each inside a fade that already changes the whole scene.

### Mode B, the full cycle

| Minute | ClockTime | Sky | Cut hidden by |
|---|---|---|---|
| 0:00 | 5.0 | night (from the night before) | |
| 0:45 | 5.75 | night to golden hour | the sun still below the horizon, scene dark, plus the veil |
| 2:00 | 7.0 | golden hour to day | the phase change to Day, the veil |
| 7:00-10:00 | 10.5-13.0 | a day event's sky if it has one | the event's own fade |
| 14:00 | 17.0 | day to golden hour | the phase change to Dusk, the veil |
| 15:00 | 18.0 | golden hour to dusk | the sun touching the horizon, the veil |
| 16:00 | 19.0 | dusk to night | the phase change to Night, the darkest light of the day |
| 16:30-19:30 | 19.75-22.75 | a night event's sky if it has one | the event's own fade |

Five planned cuts per 20 minutes, plus up to four for events. Events never start inside a phase change (their slots are
in the middle of day and night), so two cuts never overlap.

Any-time weather events at night (Mode B only): the weather sky is a day picture, so at night keep the night sky and let
Clouds (dark, high Cover) do the work.

### The painted sun and Roblox's sun

Roblox draws its own sun (and casts shadows from it). A sky with a painted sun or glow (golden C, dusk A and B) must be
turned so the glow sits under Roblox's sun for that phase, using the Sky's orientation property if it is available
(`Sky.SkyboxOrientation`; to confirm in step 2), or Roblox's sun disc hidden during that sky. The recommended day skies
have no painted sun, so the day never has this problem.

### The ground below the horizon

The bottom half of every site panorama is a plain pale band (a sea of haze). From the rim, beyond the hub's edge, the
lower faces will show. Step 2 checks them from the rim and the plots at phone size, and the Atmosphere colour can be
matched to that band.

## 4. The 11 events: light, haze, clouds, sky, particles

**Light and haze** are already coded per event in `SkyLight.luau` (values in the vault note "Dig for Animals - Lighting
(new world)"). This section does not replace them; it adds the sky, Clouds and effects, and lists the few changes the
capture sheet suggests (the light owner decides).

**Clouds:** Roblox's `Clouds` (under Terrain: Cover, Density, Color) draws moving clouds in front of the skybox and can be
tweened. It is the cheapest way to make a sky feel like weather without a new image. Not used by the game today; it
needs Terrain to exist in the place (step 2 checks).

**Effects** are the VFX chat's (built with the vfxmith `/vfx` skill and the `oneshot-vfx` playbook, Max's rule). They run
on the client, only while the camera is at the hub (the same surface band the AmbienceController uses), so the throw and
the falling camera stay clean. Rain and snow come from one emitter box that follows the camera, not from the whole hub,
which keeps the particle count low on phones. Numbers below are placeholders for the VFX chat.

| Event | Mutation | When | Sky | Light and haze (coded) | Clouds | Effects |
|---|---|---|---|---|---|---|
| **Mud Rain** | Muddy | any | weather sky | grey-brown, Exposure -0.6, Haze 1.8 (could drop to about 1 with the weather sky) | Cover 0.85, Density 0.7, brown-grey | brown rain streaks, slightly slanted; small mud splashes on plot floors and the rim; rain loop sound |
| **Blizzard** | Frozen | any | weather sky | pale blue-white, Haze 2.8 (sheet: hides the far hub; about 1.5 with the weather sky) | Cover 0.9, white | big soft flakes drifting sideways, thin wind streaks, frost glints near the ground |
| **Toxic Fog** | Toxic | any | weather sky | sickly green, Haze 1.8 (sheet: hides the far hub) | Cover 0.7, green-grey | move the fog down: slow, large green mist puffs hugging the ground and plots instead of a thick global haze, plus bubbles popping from the ground |
| **Thunderstorm** | Electric | any | weather sky | dark purple, Exposure -1.2, flash every 4-9 s (coded) | Cover 1, Density 0.9, dark violet | rain; a jagged lightning beam far beyond the rim on each coded flash; thunder sound about 1 s later; small sparks on tall props |
| **Golden Hour** | Golden | day | golden-hour sky | ClockTime 17.4, warm gold, Glare 0.8 | none, or Cover 0.3 warm | sun rays (a SunRaysEffect, not touched by the controller today); slow golden glints floating round the plots |
| **Eclipse** | Shadow | day | day sky, with a custom sun texture: a black disc with a bright rim, drawn in-house | dim and cold, Exposure -1.4, Glare 1.5 | none | the sun texture made larger (SunAngularSize up from 18); a slow pale shimmer ring round it; a few dark motes drifting near the ground |
| **Rainbow Sky** | Rainbow | day | day sky | brightest look (sheet: washes the ground out; Brightness 3.2 to about 2.8, saturation 0.4 to about 0.3) | Cover 0.3, white | a large rainbow arc far past the rim, opposite the sun (a curved beam or a thin arc mesh, soft edges); a short sparkly sun-shower at the start |
| **Lava Moon** | Lava | night | night sky (B), with a custom red moon texture, drawn in-house | red night, ClockTime 24 (the darkest look on the sheet) | Cover 0.4, dark red | the red moon made larger (MoonAngularSize up from 14); glowing embers drifting down; a slow red pulse in the light |
| **Aurora** | Neon | night | night sky (B, the clean one) | green-teal night, ClockTime 23 | none | three to five wide ribbons high over the hub (beams with a soft wavy texture, green to pink, slowly scrolling and curving) |
| **Starlight** | Diamond | night | night sky (A or B) | crisp blue night, ClockTime 24, no haze | none | more stars (StarCount up from 3000); diamond-like twinkles near the plots; a little falling star dust |
| **Meteor Shower** | Cosmic | night | night sky (B) | violet night, ClockTime 23.5 | none | small glowing meteors with trails crossing the sky every 0.5-2 s, and a big one about every 20 s |

Two small images are needed beyond the skies, drawn in-house so nothing is copied: the eclipse sun and the red moon
(one 512 px PNG each, Max uploads them with the skies).

The GUI side (the event banner and countdown) is the GUI chat's approved `SkyBanner`; nothing here changes it.

## 5. The site's textures that could help the biomes

The site's textures page lists about 370 stylized textures, free at 1K, 2K and 4K. The pages checked say "Procedural /
PBR", made in Substance Designer; which maps each zip holds was not checked (nothing downloaded). They are painted, so they may not sit well beside the stud look; the vault note already asks for a sample first. Where
they could help: the surfaces that are not stud Plastic (dig floors, crusts, cliff faces, the biome walls behind props),
as a MaterialVariant on a base material the stud parts do not use, or a SurfaceAppearance on MeshParts. Studs show only
on Plastic, and a Blender mesh carrying the stud Overlay already has its one SurfaceAppearance, so a painted texture
never goes on a studded surface.

| Where | Texture (page) | Why |
|---|---|---|
| Hub dig ground, crusts, the pit floor | Ground 02 (https://freestylized.com/material/ground_02/) | Plain brown soil with little noise; the floor test said the dig floors and crusts do not read as ground, and this is the least busy fix |
| | Ground With Rocks 01 (https://freestylized.com/material/ground_with_rocks_01/) | The same soil with pebbles, for the crust band between biomes |
| | Cliff Rocks 06 (https://freestylized.com/material/cliff_rocks_06/) | Wavy brown strata: the pit wall's "you are digging down" layers |
| 2 Crystal Falls | Cliff Rocks 05 (https://freestylized.com/material/cliff_rocks_05/) | Dark blue-violet layered rock for the cavern walls behind the crystals |
| 3 Wafer Cliffs | Cake 01 (https://freestylized.com/material/cake_01/), Chocolate 01 (https://freestylized.com/material/chocolate_01/), Donut 01 (https://freestylized.com/material/donut_01/) | Wafer-like ridges, a chocolate-bar grid for the chocolate runs, pink icing over dough for the drips |
| 4 Glow Circuit | Screen 02 (https://freestylized.com/material/screen_02/), Metal Pattern 01 (https://freestylized.com/material/metal_pattern_01/) | A colour pixel screen for the lit screens; a plate pattern for the dark blocks |
| 5 Sudsy Springs | Porcelain 01 (https://freestylized.com/material/porcelain_01/) | Ceramic for the inside of tubs and bottles. No mint tile on the site; the stud checker stays |
| 6 Ember Core | **Lava Rocks 01** (https://freestylized.com/material/lava_rocks_01/) | Black rock with bright orange lava cracks: exactly the biome's "black rock, glowing stepped cracks". The strongest match on the site, and biome 6 is being built now |
| 7 Upside Outback | Desert Rocks 01 (https://freestylized.com/material/desert_rocks_01/), Desert Ground 01 (https://freestylized.com/material/desert_ground_01/), Sand 01 (https://freestylized.com/material/sand_01/) | Red cracked earth for the hanging land's underside, red-earth tracks, pale sand |
| 8 Star Side | Planet 01 (https://freestylized.com/material/planet_01/) | An earth-like globe texture for a far planet in the backdrop; Cliff Rocks 05 again for the dark blue asteroids |
| 9 Cheddar Moon | none | No cheese texture on the site; the stud colours carry it |
| 10 Void Isles | Cliff Rocks 05, Ground Stones 02 (https://freestylized.com/material/ground_stones_02/) | Dark violet rock and black stone for the island tops |

Every texture page above was fetched on 2026-12-05 and offers 1K, 2K and 4K zips.

The skies can help biomes too: the biome bible's Upside Outback has "white clouds in a bright blue sky" below the
hanging land, and Star Side and Void Isles have starry backdrops. A face of the day sky (Skybox 101) or of Skybox 17 on a
backdrop panel could be cheaper and better than built clouds or star parts. That is the world chat's call for biomes 7,
8 and 10, after Max's pick.

## 6. What Max would upload

| Choice | Images |
|---|---|
| Mode A: day, golden hour, night | 18 |
| Mode A with the weather sky | 24 |
| Mode B: day, golden hour, dusk, night | 24 |
| Mode B with the weather sky | 30 |
| The eclipse sun and the red moon | +2 |
| Textures (per texture: likely colour, normal and roughness, at 1024) | about +3 each, only after a sample is approved |

## 7. Step 2 (waits for Max's pick)

1. Download only the picked skies (2K zips), cut and turn the faces locally, and check the seams in a local place with
   Studio-only local images before anything is uploaded (method to confirm; if it does not work, Max uploads one sky
   first as the test).
2. A hub sample in the world place (the brief's step 2): the picked skies on the clock (Mode A or B), the veil, the
   preload, and three event looks as presets the game-code chat can switch (Lava Moon, Toxic Fog and one more).
3. Captures from a plot and from the rim at phone size, before and after each cut.
4. Nothing goes in the published place. The clock and schedule stay the game-code chat's; the event light values stay
   the lighting owner's.

## 8. The choices for Max

1. **Day only or the full cycle?** You said "day only" on 2026-12-05. Day only needs three skies (day, golden hour,
   night); the full cycle needs four (plus dusk). Recommended: keep day only, as you decided.
2. **The day sky:** A Skybox 101 (recommended), B Skybox 74, or C Skybox 5.
3. **The golden-hour sky:** A Skybox 2 (recommended), B Skybox 1, or C Skybox 116.
4. **The night sky:** B Skybox 17 for the night events (recommended), A Skybox 86, or C Skybox 83. In the full cycle, A
   for the plain night and B for the events.
5. **The dusk sky (full cycle only):** A Skybox 41 (recommended), B Skybox 6, or C Skybox 81.
6. **A weather sky for Mud Rain, Blizzard, Toxic Fog and Thunderstorm?** Yes with Skybox 79 (recommended: it lets the
   haze come down so the hub stays visible), yes with Skybox 37, or no (Clouds only).
7. **The eclipse sun and the red moon** as two small drawn images: yes (recommended) or no.
8. **Textures:** a sample of Lava Rocks 01 on Ember Core's walls and Ground 02 on one dig floor first (recommended), or
   no painted textures.
9. **Step 2's third event look** beside Lava Moon and Toxic Fog: Thunderstorm (recommended: it tests the weather sky,
   Clouds, rain and the coded lightning together), Aurora, or another.

## Notes used

- Vault: `Memory/Memory Index.md`; `Projects/Dig for Animals/Dig for Animals - Sky, Events and Mutations.md`;
  `Memory/Reference/freestylized.com assets.md`; `Projects/Dig for Animals/Dig for Animals - Lighting (new world).md`
  (Max's "day only" decision, the 11 coded looks, the capture-sheet findings). From the index lines only: Art direction
  is voxel brick style, Project working rules, LihFolk library lessons (studs only on Plastic, the stud Overlay
  SurfaceAppearance).
- Repo: `art/world/PHASE3_5TO10_PLAN.md` (the brief, the clock API, the event ids, the rules), `src/Shared/SkyLight.luau`
  (the coded looks), `art/world/BIOME_BIBLE.md` (biome themes).
- Skill: `robloxdev-cc0-assets` (the CC0 manifest search).
- Web, 2026-12-05: freestylized.com sky categories (Sunny 20, Golden Hour 24, Evening/Dusk 14, Night 22, Cloudy 91,
  Anime/Ghibli 77, 90s Anime 30), 35 sky pages opened (every sky URL in this file among them, each answering 200 on a
  recheck), the textures list, the 16 texture pages named in section 5, the disclaimer page.
