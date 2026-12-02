"""Dig for Animals: all 24 long shovels in ladder order (batch 1 approved by Max on 2026-12-02, batch 2 the rest)."""
import designs_1
import designs_2

DESIGNS = sorted(designs_1.DESIGNS + designs_2.DESIGNS, key=lambda fn: fn.__name__)  # t01 ... t24
assert [fn.__name__ for fn in DESIGNS] == [f"t{i:02d}" for i in range(1, 25)], "a tier is missing or doubled"
