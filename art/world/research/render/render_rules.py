"""Runs palette_check.py's relational rules on RENDERED colours (borders, accents, pink, near-duplicate walls, glows,
temperatures), taken from the final close-view captures (walls, floors, ores, accents, glows) and the final wide views
(caps). The step, floor, ore and cap rules are measured directly by pixel_check.py and are not repeated here.

Run:  python -I render_rules.py <world folder>        Status: run 2026-11-27 (CP1 v3).
"""

import csv
import io
import json
import statistics
import sys

WORLD = sys.argv[1]
sys.path.insert(0, WORLD)
import palette_check as pc  # noqa: E402

R = WORLD + "/research/render"
CLOSE = {1: "near_darker_1.csv", 2: "near_after_2.csv", 3: "near_darker_3.csv", 4: "near_after_4.csv", 5: "near_after_5.csv",
         6: "near_after_6.csv", 7: "near_darker_7.csv", 8: "near_star_glow058_8.csv", 9: "near_darker_9.csv", 10: "near_after_10.csv"}
WIDE = ["wide_final_L.csv", "wide_final_R.csv"]
# step, floor, ore and cap are measured directly by pixel_check.py; rule 2 (wall luminance for the tile) is a threshold on
# part colours and is not applied to rendered colours (the measured checker step stands in for it)
SKIP = ("checker step", "wall luminance", "floor only", "ore only", "cap only")


def med(rows):
    return "#%02X%02X%02X" % tuple(int(statistics.median(int(r[k]) for r in rows)) for k in ("r", "g", "b"))


def load(path, biome):
    d = {}
    for r in csv.DictReader(io.open(path, encoding="ascii")):
        if int(r["biome"]) == biome:
            d.setdefault(r["kind"], []).append(r)
    return d


def main():
    pal = json.load(io.open(WORLD + "/biome_palettes.json", encoding="utf-8"))
    caps = {}
    for f in WIDE:
        for i in range(1, 11):
            d = load(f"{R}/{f}", i)
            if d.get("c"):
                caps.setdefault(i, []).extend(d["c"])
    rendered = []
    for i in range(1, 11):
        d = load(f"{R}/{CLOSE[i]}", i)
        m0, m1 = med(d["w0"]), med(d["w1"])
        light = m0 if pc.lch(m0)[0] >= pc.lch(m1)[0] else m1
        p = pal[i - 1]
        rendered.append({"name": p["name"], "tile": p["tile"], "cliff": light, "cap": med(caps[i]), "accent": med(d["x"]),
                         "glow": med(d["g"]), "backdrop": p["backdrop"], "dig": {"base": med(d["b"] + d["a"]), "ore": med(d["o"])}})
    lines, problems = pc.check(rendered)
    kept = [q for q in problems if not q.startswith(tuple(f"{b['name']}: {s}" for b in rendered for s in SKIP))]
    print("Rendered colours used (wall = light checker square, close view; cap = wide view):")
    for b in rendered:
        print(f"  {b['name']:<15} wall {b['cliff']}  cap {b['cap']}  accent {b['accent']}  glow {b['glow']}  floor {b['dig']['base']}  ore {b['dig']['ore']}")
    print(f"\nRelational rules on rendered colours: {len(kept)} problem(s)")
    for q in kept:
        print("  - " + q)
    return 0


if __name__ == "__main__":
    sys.exit(main())
