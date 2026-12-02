"""Composes one contact sheet (three-quarter view of every built animal, in layer order).
    blender -b --factory-startup --python contact_sheet.py -- <out_root> <sheet.png>"""
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, r"C:\Users\Bruh\.claude\plugins\cache\lihfolk\lihfolk\2.5.0\skills\roblox-blender-modeling\scripts"]
import lihfolk_creature as lcr
import critter_specs
argv = sys.argv[sys.argv.index("--") + 1:]
out, sheet = os.path.abspath(argv[0]), os.path.abspath(argv[1])
paths = [os.path.join(out, n, f"{n}_lit_three_quarter.png") for n in critter_specs.ANIMALS]
paths = [p for p in paths if os.path.exists(p)]
lcr.compose(paths, 6, sheet)
print("SHEET", len(paths), sheet)
