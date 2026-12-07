"""BathStool (biome 5, Sudsy Springs): the giant's pale bath stool. The same model as BathStoolViolet (it calls that
module's shape(), so the two can never drift apart), in pale tones. See BathStoolViolet.py for the form (a true-circle
seat on four straight 1.5 x 1.5 legs, a dark band under the seat, an open cross below z 1.5 and a dark field set back
above it), the cut rule and the axes (+Y = the pit side). Fix round 2, 2026-12-05: the fix-round-1 version is in
props_b05_v3/, the original in props_b05_v2/.

Colours: three tones (rule 8). paleLilac is a pale key, so it is the lit step and the shades only go down (rule 9):
  paleLilac  (229, 214, 249)  Oklab L 0.899: the seat (lit)
  lilacShade (160, 146, 200)  L 0.692: the four legs (mid). Was lilacMid (212, 204, 240), which melted into the seat.
                              Shared with props_b05/TowelStack.py (same key, same value: one palette per kit).
  pop        (143, 69, 216)   base palette key: the band under the seat, the dark field between the legs and the legs'
                              ground row (shade). Was lilacShade (fix round 1).
Under the game's flat light the old tones left the twin within a hair of the deck (L 0.911) and the legs within a hair
of the seat. The fix-round-2 final (three blind judges, out/b05r2/final_stool) shipped it 3/3 with popShade
(101, 56, 184) as the shade, but all three found that band a hard two-tone jump; pop is one step lighter, still a clear
step under the legs, and reads at both 1:1 far insets (out/b05r2/final_stool/pale_shade_test.jpg). The pop shade was
the coordinator's pick after the panel and is flagged for Max. The pale twin now reads as a pale stool with the violet
stool's colour as its accent, so the pair reads as one set. 3 tone meshes (cap 4).
"""
import os
import importlib.util

_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'BathStoolViolet.py')
_spec = importlib.util.spec_from_file_location('b05prop_BathStoolViolet_shape', _path)
_violet = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_violet)

NAME = 'BathStool'
BOUNDS = _violet.BOUNDS
SETUP = dict(_violet.SETUP)
COLOURS = {
    'lilacShade': (160, 146, 200, 'plastic'),  # paleLilac's shadow step: L -0.207, hue -9; shared with TowelStack
}
TONES = dict(lit='paleLilac', mid='lilacShade', shade='pop')


def build(g):
    _violet.shape(g, **TONES)
