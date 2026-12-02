"""Turns the judging panel's result into the bible's backlog rows (bible_data_v002.json "backlog").

Input: the panel workflow's result JSON (ranking, groups, picks) and panel_args_v001.json (the 40 ideas and the
4 candidates). The launch ten are left out; everything else is ranked by the panel's median total (six
criteria of 0 to 10, so out of 60). Also writes panel_result_v001.json for the record.

Run:  python -I backlog_build.py <panel_result.json>        Status: run 2026-11-27.
"""

import io
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
WORLD = os.path.abspath(os.path.join(HERE, "..", ".."))
LAUNCH = {"blossom valley", "crystal falls", "wafer cliffs", "sugar stacks", "glow circuit", "giant's garden", "ember core", "jelly sea", "star side", "nebula nest", "void isles"}


def main():
    result = json.load(io.open(sys.argv[1], encoding="utf-8"))
    args = json.load(io.open(os.path.join(HERE, "panel_args_v001.json"), encoding="utf-8"))
    pool = {i["name"].strip().lower(): i for i in args["ideas"] + args["candidates"]}
    merged = {}
    for g in (result.get("groups") or {}).get("groups", []):
        merged[g["keep"].strip().lower()] = g.get("merged", [])
    rows = []
    for r in result["ranking"]:
        key = r["name"].strip().lower()
        idea = pool.get(key)
        if idea is None or key in LAUNCH:
            continue
        note = r["notes"][0] if r["notes"] else ""
        absorbed = merged.get(key, [])
        rows.append({
            "name": idea["name"],
            "score": r["total"],
            "look": idea["look"],
            "colours": idea["colours"][:2],
            "landmarks": [l.split(":")[0].strip() for l in idea["landmarks"][:3]],
            "note": (note + (f" (also covers: {', '.join(absorbed)})" if absorbed else "")).strip(),
            "slots": r.get("slots", []),
        })
    data_path = os.path.join(WORLD, "bible_data_v002.json")
    data = json.load(io.open(data_path, encoding="utf-8"))
    data["backlog"] = rows
    json.dump(data, io.open(data_path, "w", encoding="utf-8", newline="\n"), indent=1, ensure_ascii=False)
    json.dump(result, io.open(os.path.join(HERE, "panel_result_v001.json"), "w", encoding="utf-8", newline="\n"), indent=1, ensure_ascii=False)
    print(f"{len(rows)} backlog rows written; launch candidates in the ranking:")
    for r in result["ranking"]:
        if r["name"].strip().lower() in LAUNCH or r["name"].strip().lower() in ("pillow clouds",):
            print(f"  {r['name']}: {r['total']} of 60, slots {r.get('slots')}")


if __name__ == "__main__":
    sys.exit(main())
