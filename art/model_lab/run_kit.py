"""Model lab: runs another pipeline's build script on a design module that lives in art/model_lab, so a new kind of
model can use a pipeline's kit without adding or changing a file in that pipeline's folder.

  blender -b --factory-startup --python-exit-code 1 --python art/model_lab/run_kit.py -- <build script> <lab dir> [--prop-kit <module>] -- <the build script's own arguments>

<lab dir> (absolute) is put on the module path, so the build script finds the design module there by name:
  shovel kit   ... run_kit.py -- <repo>/art/shovels_long/build.py <lab dir> -- <ABS out dir> <Pack>_Fix <designs module>
  brick kit    ... run_kit.py -- <repo>/art/world/kit/build_landmark.py <lab dir> -- <ABS out dir> <landmark module>
  stud props   ... run_kit.py -- <repo>/art/world/props_stud/build.py <lab dir> --prop-kit <module> -- <ABS out dir> --kit=lab
--prop-kit: the stud prop build takes its props from kits.get(<kit name>). The named lab module gives
PROPS {name: (build, grid bounds, setup)}, PALETTE {key: (r, g, b, kind[, t])}, KEY (the GLB's name) and NAME, as
props.py does, and is served as the kit "lab".
"""
import os
import runpy
import sys

argv = sys.argv[sys.argv.index("--") + 1:]
script, lab = os.path.abspath(argv[0]), os.path.abspath(argv[1])
rest = argv[2:]
cut = rest.index("--")
own, theirs = rest[:cut], rest[cut + 1:]
assert os.path.isfile(script), script
assert os.path.isdir(lab), lab
home = os.path.dirname(script)
for p in (lab, home):
    if p not in sys.path:
        sys.path.insert(0, p)  # the pipeline's own folder ends up first, as its script expects
if "--prop-kit" in own:
    import importlib

    import kits  # the prop pipeline's registry

    mod = importlib.import_module(own[own.index("--prop-kit") + 1])
    original = kits.get

    def get(name="hub"):
        if name == "lab":
            return mod.PROPS, mod.PALETTE, dict(key=mod.KEY, name=mod.NAME, glb=mod.KEY + ".glb")
        return original(name)

    kits.get = get
sys.argv = sys.argv[:sys.argv.index("--") + 1] + theirs
runpy.run_path(script, run_name="__main__")
