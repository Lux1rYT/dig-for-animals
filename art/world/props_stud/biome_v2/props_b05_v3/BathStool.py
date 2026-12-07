"""BathStool (biome 5, Sudsy Springs): the giant's pale bath stool. The same model as BathStoolViolet (it calls that
module's shape(), so the two can never drift apart), in paleLilac tones. See BathStoolViolet.py for the form (a round
half-stud d8 seat with a bullnose edge, a smooth round d6 waist with four shallow leg channels, four foot pads with a
2-wide leg gap under the waist), the cut rule and the axes (+Y = the pit side). Fix round 2026-12-05: the previous
version is in props_b05_v2/.

Colours: one material, paleLilac, in three tones (rule 8). paleLilac is a pale key, so it is the lit step and the
shades only go down (rule 9):
  paleLilac  (229, 214, 249)  L 0.899, base key: the seat (top row and bullnose: the lit seat)
  lilacMid   (212, 204, 240)  L 0.863, hue -9 (toward violet), 0.108 Oklab from #C9A6FF: the waist and its
                              channels, the foot pads. A small step: any lilac between L 0.73 and 0.845 sits
                              within 0.10 of #C9A6FF (rule 8), so the mid step stays high and the dark step drops 0.2.
  lilacShade (160, 146, 200)  L 0.692, hue -9, 0.109 from #C9A6FF: the neck under the seat, the pads' ground
                              row. Shared with props_b05/TowelStack.py (same key, same value: the kit has one
                              palette); if it changes there, change it here too.
foamShade (210, 204, 232) would have done for the mid step, but keys with "foam" in the name are drawn smooth.
lilacShade is 0.22 Oklab L under the deck, so it is the anchor along the bottom and under the seat (rule 11; the
paleLilac main mass is exempt). 3 tone meshes (cap 4).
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
    'lilacMid': (212, 204, 240, 'plastic'),    # paleLilac's mid step: L -0.036, hue -9 (toward violet)
    'lilacShade': (160, 146, 200, 'plastic'),  # paleLilac's shadow step: L -0.207, hue -9; shared with TowelStack
}
TONES = dict(lit='paleLilac', mid='lilacMid', shade='lilacShade')


def build(g):
    _violet.shape(g, **TONES)
