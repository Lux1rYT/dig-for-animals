"""Dig for Animals: puts each built spear-look shovel beside its approved concept drawing, for review.

  py -B art/shovels_long/compare.py <out dir> <sheet name> [tier ...]

Per shovel one row: the approved drawing (concepts/out/ladder_*.png), the 3D front, the 3D back as held (both cut
from the build's line-ups) and the shape without paint or outline (review/Review_<id>_three_quarter.png).
Writes <out dir>/compare_<id>.png for each shovel and <out dir>/<sheet name>.png with all the rows.
The build must have run first (it writes shovels.json, the line-ups and the review renders).
"""
import json
import os
import sys

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
CONCEPTS = os.path.join(HERE, "concepts", "out")
CELL, LINEUP_PER, H = 300, 9, 690  # the build's line-up cell width, cells per row, the part of a cell kept

out, name = sys.argv[1], sys.argv[2]
only = {int(a) for a in sys.argv[3:]}
data = json.load(open(os.path.join(out, "shovels.json"), encoding="utf-8"))
order = data["order"]  # the first set's shovel first (for scale), then the new ones in build order
info = {s["id"]: s for s in data["shovels"]}
font = ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf", 26)
small = ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 20)
lineups = {}


def lineup(view, row):
    key = (view, row)
    if key not in lineups:
        lineups[key] = Image.open(os.path.join(out, f"lineup_{view}_{row + 1}.png")).convert("RGB")
    return lineups[key]


rows = []
for idx, sid in enumerate(order):
    s = info.get(sid)
    if s is None or (only and s["tier"] not in only):
        continue
    t = s["tier"]
    lo = (t - 1) // 8 * 8 + 1
    sheet = os.path.join(CONCEPTS, f"ladder_{lo:02d}-{lo + 7:02d}.png")
    ci = (t - 1) % 8
    con = Image.open(sheet).convert("RGB").crop((ci * CELL, 110, ci * CELL + CELL, 670))
    r, c = divmod(idx, LINEUP_PER)
    front = lineup("front", r).crop((c * CELL, 0, c * CELL + CELL, H))
    back = lineup("back", r).crop((c * CELL, 0, c * CELL + CELL, H))
    bg = front.getpixel((5, 5))
    tq = Image.open(os.path.join(out, "review", f"Review_{sid}_three_quarter.png")).convert("RGB").resize((420, 420))
    row = Image.new("RGB", (CELL * 3 + 440, H + 50), bg)
    d = ImageDraw.Draw(row)
    d.text((14, 8), f"#{t} {s['name']} ({s['rarity']})   {s['tris']} tris, {s['height']:.2f} studs", font=font, fill="white")
    row.paste(con, (0, 60))
    row.paste(front, (CELL, 50))
    row.paste(back, (CELL * 2, 50))
    row.paste(tq, (910, 180))
    for x, lab in ((10, "approved drawing"), (310, "3D front"), (610, "3D back (as held)"), (920, "3D shape, three-quarter")):
        d.text((x, H + 18), lab, font=small, fill="#C8CCE0")
    row.save(os.path.join(out, f"compare_{sid}.png"))
    rows.append(row)

if not rows:
    sys.exit("no shovel matched")
full = Image.new("RGB", (rows[0].width, sum(r.height for r in rows)), rows[0].getpixel((5, 5)))
y = 0
for r in rows:
    full.paste(r, (0, y))
    y += r.height
full.save(os.path.join(out, name + ".png"))
print(f"{len(rows)} rows -> {os.path.join(out, name + '.png')} {full.size}")
