# Brief: the other 21 spear-look shovels in 3D (2026-12-07)

Max approved all 24 concept drawings (2026-12-05) and the 3D sample of three built from them (#3 Carrot Digger,
#16 Unicorn Horn, #22 Thunderbird in `designs_spear.py`; 2026-12-07: "build the other 21 the same way").
This brief is for the builders of the other 21. Each group writes ONE file of its own; `designs_spear_all.py` puts
the 24 together for the pack.

| Group | File | Tiers | Drawings in |
|---|---|---|---|
| A | `designs_spear_a.py` | 1, 2, 4, 5, 6, 7, 8 | `concepts/designs_c2_a.py` (t06: `concepts/designs_c1.py`) |
| B | `designs_spear_b.py` | 9, 10, 11, 12, 13, 14, 15 | `concepts/designs_c2_b.py` (t10: `concepts/designs_c1.py`) |
| C | `designs_spear_c.py` | 17, 18, 19, 20, 21, 23, 24 | `concepts/designs_c2_c.py` (t18, t24: `concepts/designs_c1.py`) |

All paths below are in `D:\roblox obs\dig-for-animals\art\shovels_long\` unless they say otherwise.

## Read first, in this order

1. `designs_spear.py`, whole: its helpers (`new`, `ring`, `lathe`, `leaf`, `sprig`, `resample`, `strap`, `wrap`,
   `zigzag`, `clip_convex`, `star`, `loop`, `ribbon`, `bolt`) and the three approved designs. Copy its methods.
2. `out/spear_sample/spear_sample_compare.png`: the drawing next to the 3D front, back and shape, for the three
   Max approved. This is the bar.
3. Your drawings: the `tNN()` functions named above, and the sheets `concepts/out/ladder_01-08.png`,
   `ladder_09-16.png`, `ladder_17-24.png` (cell (tier - 1) % 8 of sheet (tier - 1) // 8). Drawing coordinates are
   studs: x across, the drawing's y is z in 3D, blade tip at 0. Use the drawing's own points and colours.
   `concepts/conceptlib.py` only if a drawing helper is unclear.
4. `long_parts.py` (docstrings of `LongShovel.blade`, `plate`, `decal`, `stud`, `rib`, `seat`; `details`, `shaft`,
   `clip_band`, `dished`, `domed`, `outline_of`, `taper`) and `D:\roblox obs\dig-for-animals\tools\blender\shovel_kit.py`
   (`tube`, `ball`, `plate`, `curve2`, `smooth`, `move`, `rot`, `scaled`, `safe_inset`) only as needed.

## Your file

```python
"""Dig for Animals: spear-look shovels, group X (tiers ...), built from the approved drawings. See BRIEF_spear_3d.md."""
import math

import long_parts as P
import shovel_kit as K
from designs_spear import PR, new, ring, lathe, leaf, sprig, resample, strap, wrap, zigzag, clip_convex, poly_area, star, loop, ribbon, bolt
from mathutils import Vector
from shovel_kit import curve2, move, rot, scaled


def t01():
    s = new(1, "RustySpade", "Rusty Spade", "Common", "#2B1A10", 1, 0)
    ...
    return s

DESIGNS = [t01, ...]
```

`new(tier, key, name, rarity, outline, luck, price)`: copy key, name, rarity, outline colour, luck and price from the
same tier's `P.new(...)` line in `designs_1.py` or `designs_2.py` (tier 5's key is `DuckBill`, its name Duck Foot).
New helpers go in your own file. Never edit `designs_spear.py`, `long_parts.py`, `build.py`, `shovel_kit.py`, another
group's file or anything outside `art\shovels_long\`.

## Rules (the build checks most of them)

- **Follow the drawing**: its blade outline, collar, pole colours and bands, grip wrap, end ornament and floaters.
  Max approved the drawings as they are, including the points the reviewers left open: build what is drawn. Where a
  rule below forces a change, make the smallest one and name it in your report.
- **Locked skeleton**: pole `P.shaft(s, z0, z1, col, r=PR)` (PR = 0.20); the grip wrap `wrap(...)` from 3.15 to 4.35
  inside `with P.details(s):`; nothing further than 0.3 from the pole's axis between z 3.3 and 4.2 (the build's
  `hand` number); bands with `ring()`, at least 0.15 tall; blade tip at z = 0; height at most 7.5.
- **Every blade reads as a shovel**: a flat plate with straight shoulders, one clear point, and the metal socket
  `strap()` on front and back (as in the sample).
- **Blades that carry big flat panels stay flat** (no dish or dome): a decal on a dished face is cut from its outline
  points only and its flat middle hides what lies on it (the Thunderbird's bolt showed in pieces). A dome in front and
  a dish behind both thin the edge.
- **Glow** (`cls="Glow"`) only from Rare up (tier 9 and up), only on eyes, cores, gems and tips.
- **Floating pieces** only from Legendary up (tiers 17 to 24), as the drawings show them: class names starting with
  `Float` (e.g. `cls="FloatCoin"`), 2 to 5 pieces, near the head, never near the grip. In the game they circle the
  pole's axis, so at every angle they must miss every other part: keep them further out than anything else at their
  height (the Thunderbird's bolts sit at 1.05 to 1.28 from the axis, beside a blade 0.85 wide and under the wings).
- **No effects**: the drawings' small sparkle stars are left for VFX.
- **Budgets** (the build's `tris`, outline shell included): Common 2,000, Uncommon 2,200, Rare 2,400, Epic 2,600,
  Legendary 2,800, **Mythic 3,500** (the playbook's; the code still allows 5,000, do not use it), Secret 3,200.
- **Sizes**: bands, marks and eyes at least 0.15 across (smaller never shows at hand distance); thin plates like the
  sample's leaves and feathers (0.07 to 0.16 thick) are fine.
- **Colours**: the drawing's hex colours; at most about 10 different ones per shovel (the 24 share one palette of
  256), reuse a hex where two are within a shade.
- A held shovel is seen from behind: the back of the blade and the end ornament carry the theme (look at your back
  renders).

## Build, check, look (Git Bash, from `D:\roblox obs\dig-for-animals`)

```bash
G=a   # your group letter
OUT="D:/roblox obs/dig-for-animals/art/shovels_long/out/spear_$G"
mkdir -p "$OUT"
"/c/Program Files/Blender Foundation/Blender 5.2/blender.exe" -b --factory-startup --python-exit-code 1 \
  --python art/shovels_long/build.py -- "$OUT" LongShovels_Spear$(echo $G | tr a-z A-Z) designs_spear_$G > "$OUT/build.log" 2>&1
grep "\[long\]\|FAIL\|Error\|Traceback" "$OUT/build.log"           # wanted: "[long] problems: 0"
py -B art/shovels_long/check_glb.py "$OUT"                          # wanted: no FAIL
"/c/Program Files/Blender Foundation/Blender 5.2/blender.exe" -b --factory-startup --python-exit-code 1 \
  --python "C:/Users/Bruh/.claude/skills/oneshot-model/scripts/glb_checks.py" -- "$OUT/LongShovels_Spear$(echo $G | tr a-z A-Z).glb" --uv01   # wanted: 0 FAIL
py -B art/shovels_long/compare.py "$OUT" compare_$G                 # drawing | 3D front | 3D back | shape
```

A build of 7 takes well under a minute. Run one Blender at a time. Add tier numbers after the module name to build
only those while fixing (no GLB is written then); the last build is always the whole group without tier numbers.
Look at `compare_<id>.png` for each shovel and at `review/Review_<id>_silhouette.png`; fix what does not match the
drawing. At most three build-and-look rounds per shovel, then report what is left.

## Report (short)

Per shovel: tris against budget, height, hand number, and anything that differs from the drawing and why. Then the
`[long] problems` line, the `check_glb.py` and `glb_checks.py` results, the path of `compare_<G>.png`, and any open
doubts. Do not commit, do not open Roblox Studio, do not upload anything.
