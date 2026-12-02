"""Dig for Animals: moves the colours the props files declare (their COLOURS dicts) into kit_config.PALETTE, so
every colour of the kit lives in the one config file.

  python merge_colours.py            # lists what would be added
  python merge_colours.py --write    # adds them to kit_config.py

A colour that the palette already has under the same name with another value is reported and left alone.
"""
import ast
import glob
import io
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import kit_config as C  # noqa: E402


def declared(path):
    tree = ast.parse(io.open(path, encoding="utf-8").read())
    for node in tree.body:
        if isinstance(node, ast.Assign) and any(isinstance(t, ast.Name) and t.id == "COLOURS" for t in node.targets):
            return ast.literal_eval(node.value)
    return {}


def main():
    new, clash = {}, []
    for path in sorted(glob.glob(os.path.join(HERE, "props_*.py"))):
        for name, value in declared(path).items():
            value = value.upper()
            if name in C.PALETTE:
                if C.PALETTE[name].upper() != value:
                    clash.append(f"{os.path.basename(path)}: {name} = {value}, the palette has {C.PALETTE[name]}")
            elif name in new and new[name][0] != value:
                clash.append(f"{os.path.basename(path)}: {name} = {value}, {new[name][1]} has {new[name][0]}")
            else:
                new[name] = (value, os.path.basename(path))
    for name, (value, src) in new.items():
        print(f"new   {name:18s} {value}   ({src})")
    for line in clash:
        print("CLASH " + line)
    if "--write" in sys.argv and new:
        p = os.path.join(HERE, "kit_config.py")
        s = io.open(p, encoding="utf-8").read()
        anchor = '    # glow (these become Neon parts in Roblox: one colour per mesh)'
        assert s.count(anchor) == 1
        block = "    # colours the props files brought (merged by merge_colours.py)\n" + "".join(f'    "{n}": "{v}",  # {src}\n' for n, (v, src) in new.items())
        s = s.replace(anchor, block + anchor)
        io.open(p, "w", encoding="utf-8", newline="\n").write(s)
        print(f"added {len(new)} colours to kit_config.PALETTE")
    print(f"{len(new)} new, {len(clash)} clashes")


main()
