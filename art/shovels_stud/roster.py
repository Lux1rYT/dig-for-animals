"""The ladder: order, luck and price for every shovel. PLACEHOLDER NUMBERS for Max to tune.

Luck runs x1 to x10 (Max, 2026-12-02: "from 1x luck to 10x luck or what u reckon"). Steps are about +10% each, with a
bigger last step for the Secret shovel. Prices are the 24 prices already in GameConfig.Shovels (about x2.2 a step), so
the ladder costs what it cost before. NOTE: GameConfig.Luck.cap is 8 today, so the top shovels only count in full
once that cap is raised (10 x the best snack 1.6 x a x2 boost = 32).
"""
import importlib

# (module, function name, luck, price)
LADDER = [
    ('common', 'rusty_spade', 1.0, 0),
    ('common', 'sandbox_scoop', 1.1, 60),
    ('common', 'carrot_digger', 1.2, 130),
    ('common', 'bone_digger', 1.35, 290),
    ('uncommon', 'duck_bill', 1.5, 640),
    ('uncommon', 'mole_claw', 1.65, 1400),
    ('uncommon', 'turtle_shell', 1.8, 3100),
    ('uncommon', 'beaver_paddle', 2.0, 6800),
    ('rare', 'field_spade', 2.25, 15000),
    ('rare', 'bumble_dipper', 2.5, 33000),
    ('rare', 'flamingo', 2.75, 72000),
    ('rare', 'shark_bite', 3.0, 160000),
    ('epic', 'panda_bamboo', 3.4, 350000),
    ('epic', 'stag_antler', 3.8, 770000),
    ('epic', 'lions_mane', 4.2, 1700000),
    ('epic', 'unicorn_horn', 4.6, 3700000),
    ('legendary', 'mammoth_tusk', 5.0, 8200000),
    ('legendary', 'frost_fang', 5.5, 18000000),
    ('legendary', 'treasure_chomper', 6.0, 40000000),
    ('legendary', 'griffin_wing', 6.5, 87000000),
    ('mythic', 'krakens_grasp', 7.0, 190000000),
    ('mythic', 'thunderbird', 7.75, 420000000),
    ('mythic', 'dragons_hoard', 8.5, 930000000),
    ('secret', 'wild_crown', 10.0, 2000000000),
]


def load(only=None):
    """Build every shovel that exists so far, in ladder order. Missing modules or functions are skipped (and listed)."""
    out, missing = [], []
    for tier, (mod, fn, luck, price) in enumerate(LADDER, 1):
        try:
            m = importlib.import_module('designs.' + mod)
            f = getattr(m, fn)
        except (ImportError, AttributeError):
            missing.append(fn)
            continue
        S = f()
        S.settle()
        S.tier, S.luck, S.price = tier, luck, price
        if only and S.id not in only:
            continue
        out.append(S)
    return out, missing
