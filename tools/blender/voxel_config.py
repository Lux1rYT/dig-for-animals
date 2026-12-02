"""Dig for Animals: per-animal settings for voxelize.py.

One grain for the whole set: a voxel is about 0.2 studs at in-game size, so a normal animal is 26 to 30 cells long
and a showpiece 56 to 72 (vault: Voxel Art - Studs Outlines and Style Kits, "one grain per model").
"""

DEFAULT = {
    "cells": 26,        # voxels along the animal's longest side
    "threshold": 0.4,   # share of a cell that must be inside the soft model for the voxel to exist
    "colours": 9,       # palette size after quantising
    "jitter": 0.05,     # +-5 % brightness on a third of the voxels each way: the hand-placed-cube look
    "rect_cap": 16,     # largest merged rectangle, in cells (limits T-junction sparkle and atlas island size)
    "eyes": True,
}

# Cells by rarity (see GameConfig ANIMAL_ROWS); showpiece animals get their own entries below.
BY_RARITY = {"Common": 26, "Uncommon": 26, "Rare": 28, "Epic": 30, "Legendary": 56, "Mythic": 64, "Secret": 72}

RARITY = {
    "Bunny": "Common", "Mole": "Uncommon", "Hedgehog": "Rare", "GoldenHamster": "Epic",
    "Meerkat": "Common", "Fox": "Uncommon", "Armadillo": "Rare", "HoneyBadger": "Epic",
    "Bat": "Common", "Raccoon": "Uncommon", "Pangolin": "Rare", "CaveBear": "Epic",
    "CaveFrog": "Common", "Axolotl": "Uncommon", "Platypus": "Rare", "AlbinoCrocodile": "Legendary",
    "QuartzLizard": "Common", "GemTortoise": "Uncommon", "CrystalDeer": "Rare", "DiamondRhino": "Legendary",
    "Raptor": "Common", "Stegosaurus": "Uncommon", "Triceratops": "Rare", "TRex": "Legendary",
    "LavaSalamander": "Common", "EmberFox": "Uncommon", "MagmaBear": "Rare", "Phoenix": "Mythic", "CoreDragon": "Secret",
}

# The five showpieces are authored in showpieces.py at in-game size; "cell" is their voxel size in studs.
# 0.18 studs keeps the cubes readable at the size these stand in the burrow and holds each one under about 10,000 triangles.
OVERRIDES = {name: {"cell": 0.18, "rect_cap": 24} for name in ("AlbinoCrocodile", "DiamondRhino", "TRex", "Phoenix", "CoreDragon")}
OVERRIDES["HoneyBadger"] = {"eye_colour": "#F4C542"}  # dark eyes vanish on its black face


def config(name):
    cfg = dict(DEFAULT)
    cfg["cells"] = BY_RARITY[RARITY[name]]
    cfg.update(OVERRIDES.get(name, {}))
    return cfg
