"""Runs a Blender script without writing __pycache__ anywhere (the pipelines' folders are read-only for the lab):
  blender -b --factory-startup --python-exit-code 1 --python nobc.py -- <script.py> <the script's own arguments>
The script sees its arguments after "--" as if it had been started directly."""
import runpy
import sys

sys.dont_write_bytecode = True
i = sys.argv.index("--")
target = sys.argv.pop(i + 1)
runpy.run_path(target, run_name="__main__")
