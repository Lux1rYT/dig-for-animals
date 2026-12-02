"""Computed numbers for the pit world (WORLD_BRIEF CP1). Everything here is arithmetic from WorldConfig values,
not a measurement. Run:  python -I world_numbers.py     Status: run 2026-11-27."""
import math

CELL, SIDES, SURFACE, TRANSITION, GALLERY, BIOMES = 4, 24, 16, 8, 96, 10
WALK, GRAVITY, EYE = 16.0, 196.2, 6.5
RIM, STATION_BAND, RING_PATH, PLOT_GAP, PLOT_DEPTH, EXPANSION, BOUNDARY_GAP = 16, 28, 24, 4, 48, 48, 28
T = math.tan(math.pi / SIDES)

print("== Pit radius ==")
print("R   cells/layer  side(studs) squares/side  floor-edge dip  cross pit  far backdrop from centre / from the near wall  4-stud square at pit edge / at far backdrop (deg, px on a 375-px-tall phone)")
for R in (48, 64, 80):
    cells = math.pi * R * R / CELL ** 2
    side = 2 * R * T
    dip = math.degrees(math.atan(EYE / R))
    far_c, far_w = R + GALLERY, 2 * R + GALLERY
    def ang(size, dist):
        return math.degrees(2 * math.atan(size / 2 / dist))
    px = 375 / 70.0
    print(f"{R:<3} {cells:>9.0f}   {side:>8.2f}   {side / (2 * 16 * T):>8.2f}      {dip:>5.1f} deg     {2 * R / WALK:>4.1f} s    {far_c:>4} / {far_w:<4}                              {ang(4, R):.2f} deg = {ang(4, R) * px:.0f} px  /  {ang(4, far_w):.2f} deg = {ang(4, far_w) * px:.0f} px")
    outer = R + RIM + STATION_BAND + RING_PATH + PLOT_GAP + PLOT_DEPTH + EXPANSION + BOUNDARY_GAP
    print(f"     hub: rim {R}-{R + RIM}, stalls {R + RIM}-{R + RIM + STATION_BAND}, ring path {R + RIM + STATION_BAND}-{R + RIM + STATION_BAND + RING_PATH}, plots from {R + RIM + STATION_BAND + RING_PATH + PLOT_GAP}, boundary {outer}; hub diameter {2 * outer}")

print()
print("== Biome height (10 biomes) ==")
print("H    world depth  dig layers/biome  free fall rim->bottom  speed at the bottom  lift at 30 studs/s  lift at 100 studs/s")
for H in (128, 160, 192, 256):
    depth = SURFACE + BIOMES * H
    t = math.sqrt(2 * depth / GRAVITY)
    print(f"{H:<4} {depth:>8}       {H // CELL:>6}            {t:>5.1f} s              {GRAVITY * t:>5.0f} studs/s        {depth / 30:>5.0f} s             {depth / 100:>5.1f} s")

print()
print("== Dig blocks (cells of 4 studs) ==")
print("R   H    cells per biome  cells in the world   minutes per biome for 6 players at 1 / 2 / 4 cells per second each, if the whole floor is cleared")
for R in (48, 64, 80):
    for H in (128, 192, 256):
        per = math.pi * R * R / CELL ** 2 * (H / CELL)
        mins = [per / (6 * r) / 60 for r in (1, 2, 4)]
        print(f"{R:<3} {H:<4} {per:>10,.0f}      {per * BIOMES:>12,.0f}        {mins[0]:>6.0f} / {mins[1]:.0f} / {mins[2]:.0f}")

print()
print("== Tile fit on the 24-sided ring ==")
tile = 2 * 16 * T
print(f"square width that fits the ring: {tile:.4f} studs (4 per side at apothem 64); image of 2 squares = {tile * 2:.4f} studs")
for a in (48, 64, 80, 96, 112, 128, 144, 160):
    n = 2 * a * T / tile
    print(f"  apothem {a:>3}: side {2 * a * T:>6.2f} studs = {n:.0f} squares ({'even: checker closes on its own' if round(n) % 2 == 0 else 'odd: every other side must be shifted by one square'})")

print()
print("== Streaming reach needed (pit radius 64) ==")
for H in (128, 192, 256):
    print(f"H {H}: near wall to far backdrop 224 studs flat; to its top corner {math.hypot(224, H):.0f}; centre of the next biome below: {H} studs down")
