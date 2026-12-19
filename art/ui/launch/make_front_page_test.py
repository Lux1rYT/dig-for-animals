"""Dig for Animals: the "front page test" (oddblockstudios TikTok 7720075349018545421; thumbnails chat, 2026-12-18).

The video's method: copy Roblox's Home page "Recommended For You" grid, put our thumbnail among the top games' tiles,
then have five Sonnet sub-agents independently pick the tile they would click and say why. Change the thumbnail,
shuffle, repeat. Max asked for it on 2026-12-18 (it reverses his earlier skip of the same day).

This script only draws the grids. Every slot is a local file:
- ours: art/ui/launch/final/0*_thumb_*.jpg (and the Christmas 05);
- competitors: art/ui/launch/out/frontpage/competitors/<name>.jpg plus competitors.json
  ({"file": "...", "title": "..."}); empty until Max OKs saving the top games' public thumbnails.
  Without them the free slots show a grey "competitor slot" card.

    py art/ui/launch/make_front_page_test.py [ours_file ...] [--shuffles 3] [--seed 1]
      -> art/ui/launch/out/frontpage/grid_phone_sNN.png, grid_desktop_sNN.png, key_sNN.json (which letter is whose)

Thumbnail loop (loop/THUMB_LOOP_PLAN.md) adds three optional flags; without them nothing changes:
    --comp ID,ID,...  only these competitors (universe ids from competitors.json), in a seeded shuffle
    --pos LETTER      our tile (exactly one ours_file) goes at this letter (A-F)
    --name STEM       one grid only, saved as grid_phone_STEM.png, grid_desktop_STEM.png, key_STEM.json

Ratings and player counts are left off every tile on purpose, so the vote is about the picture alone.
"""

import glob
import json
import os
import random
import sys

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
FINAL = os.path.join(HERE, "final")
OUT = os.path.join(HERE, "out", "frontpage")
COMP = os.path.join(OUT, "competitors")

BG = (17, 18, 22)
CARD = (38, 40, 46)
WHITE = (247, 247, 248)
GREY = (160, 163, 170)


def font(name: str, size: int) -> ImageFont.FreeTypeFont:
    for path in glob.glob(os.path.join(os.environ.get("LOCALAPPDATA", ""), "Roblox", "Versions", "*", "content", "fonts", name)):
        return ImageFont.truetype(path, size)
    raise SystemExit("font not found (Roblox Studio's content/fonts): " + name)


def tile(path: str | None, w: int) -> Image.Image:
    """A 16:9 tile with Roblox's rounded corners; a grey card when there is no file."""
    h = round(w * 9 / 16)
    if path and os.path.exists(path):
        im = Image.open(path).convert("RGB").resize((w, h), Image.LANCZOS)
    else:
        im = Image.new("RGB", (w, h), CARD)
        d = ImageDraw.Draw(im)
        f = font("BuilderSans-Medium.otf", max(14, w // 16))
        d.text((w // 2, h // 2), "competitor slot", fill=GREY, font=f, anchor="mm")
    mask = Image.new("L", (w, h), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, w - 1, h - 1), radius=max(8, w // 22), fill=255)
    out = Image.new("RGBA", (w, h), BG + (255,))
    out.paste(im, (0, 0), mask)
    return out


def grid(slots, cols: int, width: int, pad: int, letters: bool) -> Image.Image:
    """Roblox Home: 'Home', 'Recommended For You', then the tiles with the game title under each."""
    tw = (width - pad * (cols + 1)) // cols
    th = round(tw * 9 / 16)
    title_f = font("BuilderSans-Bold.otf", max(16, tw // 13))
    rows = (len(slots) + cols - 1) // cols
    head = round(width * 0.17) if cols == 2 else round(width * 0.09)
    row_h = th + round(tw * 0.16)
    img = Image.new("RGB", (width, head + rows * row_h + pad), BG)
    d = ImageDraw.Draw(img)
    d.text((pad, round(head * 0.18)), "Home", fill=WHITE, font=font("BuilderSans-Bold.otf", round(head * 0.34)))
    d.text((pad, round(head * 0.62)), "Recommended For You", fill=WHITE, font=font("BuilderSans-Bold.otf", round(head * 0.2)))
    lf = font("BuilderSans-Bold.otf", max(12, tw // 18))
    for i, s in enumerate(slots):
        x = pad + (i % cols) * (tw + pad)
        y = head + (i // cols) * row_h
        img.paste(tile(s["file"], tw), (x, y))
        d.text((x + 2, y + th + round(tw * 0.03)), s["title"], fill=WHITE, font=title_f)
        if letters:  # small tag above the tile's corner, outside the picture
            d.text((x + tw - 4, y + th + round(tw * 0.03)), s["letter"], fill=GREY, font=lf, anchor="ra")
    return img


def load_slots(ours_files):
    ours = [{"file": p, "title": "Dig For Animals", "ours": True} for p in ours_files]
    comp = []
    meta = os.path.join(COMP, "competitors.json")
    if os.path.exists(meta):
        for c in json.load(open(meta, encoding="utf-8")):
            comp.append({"file": os.path.join(COMP, c["file"]), "title": c["title"], "ours": False, "id": c.get("universeId")})
    return ours, comp


def main():
    args = sys.argv[1:]
    shuffles, seed = 3, 1
    if "--shuffles" in args:
        i = args.index("--shuffles"); shuffles = int(args[i + 1]); del args[i:i + 2]
    if "--seed" in args:
        i = args.index("--seed"); seed = int(args[i + 1]); del args[i:i + 2]
    comp_ids = pos = name = None
    if "--comp" in args:
        i = args.index("--comp"); comp_ids = [int(v) for v in args[i + 1].split(",")]; del args[i:i + 2]
    if "--pos" in args:
        i = args.index("--pos"); pos = args[i + 1].upper(); del args[i:i + 2]
        if pos not in "ABCDEF" or len(pos) != 1:
            raise SystemExit("--pos must be one letter A-F")
    if "--name" in args:
        i = args.index("--name"); name = args[i + 1]; del args[i:i + 2]
        shuffles = 1
    ours_files = [os.path.abspath(a) for a in args] or [os.path.join(FINAL, "01_thumb_phoenix.jpg")]
    ours, comp = load_slots(ours_files)
    if comp_ids is not None:
        by_id = {c["id"]: c for c in comp}
        missing = [v for v in comp_ids if v not in by_id]
        if missing:
            raise SystemExit(f"--comp ids not in competitors.json: {missing}")
        comp = [by_id[v] for v in comp_ids]
    if pos is not None and len(ours) != 1:
        raise SystemExit("--pos needs exactly one ours_file")
    os.makedirs(OUT, exist_ok=True)
    rnd = random.Random(seed)
    for n in range(1, shuffles + 1):
        pool = comp[:]
        rnd.shuffle(pool)
        slots = ours + pool[: max(0, 6 - len(ours))]
        while len(slots) < 6:
            slots.append({"file": None, "title": "Game", "ours": False})
        rnd.shuffle(slots)
        if pos is not None:
            mine = next(s for s in slots if s["ours"])
            slots.remove(mine)
            slots.insert("ABCDEF".index(pos), mine)
        for i, s in enumerate(slots):
            s["letter"] = "ABCDEF"[i]
        phone = grid(slots, 2, 780, 24, True)          # iPhone width at 2x
        desk = grid(slots, 3, 1500, 28, True)           # the video's 3 x 2 desktop layout
        stem = name if name else f"s{n:02d}"
        phone.save(os.path.join(OUT, f"grid_phone_{stem}.png"))
        desk.save(os.path.join(OUT, f"grid_desktop_{stem}.png"))
        key = {s["letter"]: {"title": s["title"], "ours": s["ours"],
                             "file": os.path.basename(s["file"]) if s["file"] else None} for s in slots}
        json.dump(key, open(os.path.join(OUT, f"key_{stem}.json"), "w", encoding="utf-8"), indent=1)
        print(f"shuffle {n}: ours at", [s["letter"] for s in slots if s["ours"]])


if __name__ == "__main__":
    main()
