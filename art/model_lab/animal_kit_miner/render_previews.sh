#!/bin/sh
# Renders the Miner kit previews, one Blender at a time: the pipeline's own four views (studlib_dfa.py render_all)
# and the plot-distance shots (extra_shots.py), for each animal with and without the kit. Writes only into ./out
# (Python bytecode is switched off before any script runs, so no __pycache__ is written anywhere).
#   sh render_previews.sh [Fox_miner Fox_plain ...]
BL="C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"
ART="D:/roblox obs/dig-for-animals/art"
LAB="$ART/model_lab/animal_kit_miner"
[ $# -eq 0 ] && set -- Fox_miner Fox_plain Mole_miner Mole_plain TRex_miner TRex_plain Bunny_miner Bunny_plain
for s in "$@"; do
  "$BL" -b --factory-startup --python-exit-code 1 --python-expr "import sys; sys.dont_write_bytecode = True" --python "$ART/model_lab/run_kit.py" --python "$LAB/extra_shots.py" -- \
    "$ART/animals_stud/studlib_dfa.py" "$LAB" -- "$LAB/previews/$s.py" render "$LAB/out/$s" > "$LAB/out/$s.log" 2>&1
  echo "$s exit $? | $(grep -E 'STUD_RESULT|MINER_SHOTS' "$LAB/out/$s.log" | tr '\n' ' ')"
  grep -E "Traceback|Error|WARNING" "$LAB/out/$s.log" | head -5
done
