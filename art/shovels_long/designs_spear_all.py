"""Dig for Animals: all 24 spear-look shovels in ladder order, for the pack Max imports (2026-12-07).

The sample of three Max approved (designs_spear.py: tiers 3, 16, 22) and the other 21 built from the approved drawings
by the brief BRIEF_spear_3d.md (designs_spear_a.py, _b.py, _c.py).
Mesh names start with Spear01_ ... instead of Long01_ ...: the preview place still holds the imported Long set, and the
set-up script (make_setup.py reads the prefix from shovels.json) must take this pack's meshes, not the old ones.

  blender -b --factory-startup --python-exit-code 1 --python art/shovels_long/build.py -- <ABSOLUTE out dir> SpearShovels designs_spear_all
"""
import designs_spear
import designs_spear_a
import designs_spear_b
import designs_spear_c

PREFIX = "Spear"


def _renamed(fn):
    def make():
        s = fn()
        s.id = f"{PREFIX}{s.tier:02d}"
        return s
    make.__name__ = fn.__name__
    return make


_all = designs_spear.DESIGNS + designs_spear_a.DESIGNS + designs_spear_b.DESIGNS + designs_spear_c.DESIGNS
DESIGNS = [_renamed(fn) for fn in sorted(_all, key=lambda fn: fn.__name__)]  # t01 ... t24
assert [fn.__name__ for fn in DESIGNS] == [f"t{i:02d}" for i in range(1, 25)], "a tier is missing or doubled"
