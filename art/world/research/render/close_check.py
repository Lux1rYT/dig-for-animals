"""Final close-view check: the latest close capture of each biome with its final colours. Prints checker step,
floor-to-wall and ore-to-floor distances, the glow's hue gap from its intended hue (Oklch), and glows within two
places that are alike. Writes close_final_check.txt.

Run:  python -I close_check.py <world folder>        Status: run 2026-11-27 (CP1 v3).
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
SRC = {1: "near_darker_1.csv", 2: "near_after_2.csv", 3: "near_darker_3.csv", 4: "near_after_4.csv", 5: "near_after_5.csv",
       6: "near_after_6.csv", 7: "near_darker_7.csv", 8: "near_star_glow058_8.csv", 9: "near_darker_9.csv", 10: "near_after_10.csv"}


def med(rows):
    return "#%02X%02X%02X" % tuple(int(statistics.median(int(r[k]) for r in rows)) for k in ("r", "g", "b"))


def main():
    pal = json.load(io.open(WORLD + "/biome_palettes.json", encoding="utf-8"))
    lines = ["Close views, final colours (latest capture of each biome; source file in brackets)",
             f"{'biome':<15} {'step':>6} {'floor-wall':>10} {'ore-floor':>9} {'glow hue gap':>12}  source"]
    worst = {"step": 9, "floor": 9, "ore": 9, "hue": 0}
    glows = []
    for i in range(1, 11):
        d = {}
        for r in csv.DictReader(io.open(f"{R}/{SRC[i]}", encoding="ascii")):
            d.setdefault(r["kind"], []).append(r)
        p = pal[i - 1]
        step = abs(pc.lch(med(d["w0"]))[0] - pc.lch(med(d["w1"]))[0])
        wall, floor, ore, glow = med(d["w0"] + d["w1"]), med(d["b"] + d["a"]), med(d["o"]), med(d["g"])
        fw, of = pc.dist(floor, wall), pc.dist(ore, floor)
        hg = pc.hue_gap(pc.lch(glow)[2], pc.lch(p["glow"])[2])
        glows.append((p["name"], glow))
        worst = {"step": min(worst["step"], step), "floor": min(worst["floor"], fw), "ore": min(worst["ore"], of), "hue": max(worst["hue"], hg)}
        lines.append(f"{p['name']:<15} {step:6.3f} {fw:10.2f} {of:9.2f} {hg:12.0f}  [{SRC[i]}]")
    fails = []
    for a in range(len(glows)):
        for b in range(a + 1, min(len(glows), a + 3)):
            ga, gb = glows[a][1], glows[b][1]
            if pc.hue_gap(pc.lch(ga)[2], pc.lch(gb)[2]) < 30 and pc.dist(ga, gb) < 0.15:
                fails.append(f"{glows[a][0]} / {glows[b][0]}")
    lines.append(f"worst: step {worst['step']:.3f} (rule 0.06), floor {worst['floor']:.2f} (rule 0.10), ore {worst['ore']:.2f} (rule 0.20), glow hue gap {worst['hue']:.0f} deg (limit 15, Oklch hue)")
    lines.append("glows within two places alike: " + (", ".join(fails) if fails else "none"))
    lines.append("Caps were not sampled in the close views (out of frame); see the wide-view check.")
    io.open(f"{R}/close_final_check.txt", "w", encoding="utf-8").write("\n".join(lines) + "\n")
    print("\n".join(lines))
    return 0


if __name__ == "__main__":
    sys.exit(main())
