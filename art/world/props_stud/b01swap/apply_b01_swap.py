"""Applies Blossom Valley's prop swap (biome 1, kit v2) to a generators folder (art/world/gen, or a copy of it).

  py apply_b01_swap.py <gen dir> [--check]

Exact-text edits only. A file's own line endings are kept; an edit that is already in is skipped; an anchor that is
not found (or stands there twice) stops the run before ANY file is written. --check only says what would be done.
  ConfigB01.luau    props (use = false), after `kit`
  Biome01.luau      swapOf() (the lazy require); lead and build take the kit's props while the switch is on
  WorldChecks.luau  propOverlaps compares a kit's props block by block; run() gets a line for them
  Dev.luau          BiomeProps and BiomePropsCells in MODULES; the actions biomeKit and biomeProps
  _load.luau        the same two modules in its list
and copies BiomeProps.luau and BiomePropsCells.luau beside them.
"""
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
MODULES = ['BiomeProps.luau', 'BiomePropsCells.luau']
EDITS = {}

EDITS['ConfigB01.luau'] = [('the switch', '''	lead = {
		angle = 190, out = 86, terrace = 1,
''', '''	-- The Blender prop kit v2 in place of the block-built `kit` and `lead` (art/world/props_stud/b01swap; the sets Max
	-- chose by 2026-12-09). Off: the biome builds part for part as before, and gen/BiomeProps.luau is not even loaded.
	-- On: every model named in `kit` is a clone of the template of that name in `store` (PropKitSetup.fromAssets, ids in
	-- props_stud/studio/asset_ids.json, v2), and the lead is the template `lead.template` at lead.angle and lead.out.
	props = {
		use = false,
		store = { "ServerStorage", "PropKit", "BlossomValleyV2" }, -- a service, then folders: where the set-up props are kept
		kit = { "BlossomTreeS", "BlossomTreeM", "BlossomTreeL", "BlossomTreeXL", "BlossomLanternTree", "CliffShrine", "BambooClump", "Planter", "StoneLantern", "GiantLantern", "Footbridge", "Pond", "BambooFence", "TeaTable", "BannerPole", "BoulderStack", "SteppingStones", "FlowerPatch", "Cloud", "MoonLantern" },
		scaleOne = { "BambooFence", "BoulderStack", "FlowerPatch", "SteppingStones" }, -- placed at their modelled size: the groups' 0.7 to 0.9 were for the block-built ones, and a scaled model is off the stud grid
		parts = { GiantLantern = { Light = "GiantLantern_glowNeon" } }, -- the names the generator looks for, and the template's parts they are
		hanging = { "MoonLantern" }, -- every part of these counts as "hanging" for the sight tests
		meets = { { "Footbridge", "Pond" } }, -- these two stand in each other on purpose
		moves = { LipGarden = { SteppingStones = { -6.5, 2 } } }, -- group, prop (it must stand once in the group), its new { along, outward }; was -7, 2. At scale 1 the stones sank 0.35 into the Bridge group's lantern at 166 (since LipGarden stands at 181) and 0.25 into the Garden group's tree at 42. The only place near by that is clear at all four LipGardens: at -6 they meet the Garden group's lantern
		tolerance = 0.2, -- studs two of the kit's props may sink into each other before BiomeProps.check names them
		lead = {
			template = "GreatBlossomTree",
			elements = { trunkA = "leadTrunk", trunkB = "leadTrunk", leadUnder = "lead", leadBody = "lead", leadLight = "lead", toriiGold = "leadTrunk", gold = "leadTrunk", paper = "hanging", roof = "hanging", glowNeon = "hanging" }, -- colour key -> Element for the sight tests
			compass = { "leadBody", "leadLight" }, direction = "S", -- the crown is the S compass piece; it is part of these two meshes, so they carry the Direction and stay "lead"
		},
		lights = { "LeadLight", "GiantLanternLight" }, -- these shine in the open: BiomeProps.check stops on one inside a prop
		test = { probe = "StoneLantern", inTrunk = Vector3.new(0, 20, 0), inAir = Vector3.new(20, 20, 0), thin = "SteppingStones" }, -- BiomeProps.selfTest: a probe in the lead's trunk, and one in the air inside its meshes' boxes; a prop thinner than the world checks look at
	},
	lead = {
		angle = 190, out = 86, terrace = 1,
''')]

EDITS['Biome01.luau'] = [('the lazy require', '''local B1 = {}

''', '''local B1 = {}

-- The Blender prop kit's swap (ConfigB01.props, gen/BiomeProps.luau), or nil while it is off. Required here and not at
-- the top of the file: the module is only needed, and only has to be loaded, while the swap is on.
local function swapOf(B: any): any
	if not (B.props and B.props.use) then
		return nil
	end
	local module = (script.Parent :: Instance):FindFirstChild("BiomeProps")
	assert(module and module:IsA("ModuleScript"), "ConfigB01.props.use is on, but there is no BiomeProps module beside Biome01: load art/world/gen/BiomeProps.luau (Dev.MODULES)")
	return (require :: any)(module)
end

'''), ('the config', '''	local B = cfg.B01
	local root = Kit.folder(nil, B.folder)
''', '''	local B = cfg.B01
	local swap = swapOf(B)
	if swap then
		B = swap.config(B)
	end
	local root = Kit.folder(nil, B.folder)
'''), ('the kit', '''	local kit = Art.buildKit(cfg, B.key, B.kit, ctx.colors, B.name)
	local heroes = Kit.folder(root, "Heroes")
''', '''	local kit = if swap then swap.kit(cfg, B, ctx.colors) else Art.buildKit(cfg, B.key, B.kit, ctx.colors, B.name)
	local heroes = Kit.folder(root, "Heroes")
'''), ('the lead', '''	lead(cfg, B, ctx, heroes)
	pagoda(cfg, B, ctx, heroes)
''', '''	if swap then
		swap.lead(cfg, B, ctx, heroes)
	else
		lead(cfg, B, ctx, heroes)
	end
	pagoda(cfg, B, ctx, heroes)
''')]

EDITS['WorldChecks.luau'] = [('the block-by-block test', '''-- Every prop model of `root` against every other one, decor included. Returns the pairs that sink into each other
-- by more than the tolerance, as text.
''', '''-- A prop of a biome's Blender kit is one mesh per colour, so its parts' boxes reach far past the prop and meet where
-- nothing does. Where such a prop stands under `root` (attribute PropSolids), a pair found by its boxes is looked at
-- again block by block (BiomeProps.clash); everywhere else this returns nil and nothing changes.
local function exactTest(root: Instance): ((Instance, Instance, number) -> boolean)?
	for _, d in root:GetDescendants() do
		if d:GetAttribute("PropSolids") ~= nil then
			local module = need(script.Parent :: Instance, "BiomeProps")
			return (require :: any)(module).clash
		end
	end
	return nil
end

-- Every prop model of `root` against every other one, decor included. Returns the pairs that sink into each other
-- by more than the tolerance, as text.
'''), ('its call: before', '''	local restore = {}
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") and not d.CanQuery then
''', '''	local exact = exactTest(root)
	local restore = {}
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") and not d.CanQuery then
'''), ('its call', '''									if not seen[key] then
										seen[key] = true
										table.insert(hits, key)
									end
''', '''									if not seen[key] then
										seen[key] = true
										if exact == nil or exact(u, other :: Instance, P.overlapTolerance) then
											table.insert(hits, key)
										end
									end
'''), ('the line in run()', '''		table.insert(lines, string.format("%s %s markers: %s", fail(okMarks), name, marks))
''', '''		table.insert(lines, string.format("%s %s markers: %s", fail(okMarks), name, marks))
		-- the biome's Blender prop kit (no line while its config's props.use is off)
		local B = cfg[string.format("B%02d", b:GetAttribute("Biome") or 0)]
		if B and B.props and B.props.use then
			local nProp, propLines = (require :: any)(need(script.Parent :: Instance, "BiomeProps")).check(b, cfg, B)
			table.insert(lines, fail(nProp == 0) .. " " .. name .. " prop kit: " .. table.concat(propLines, "; "))
		end
''')]

EDITS['Dev.luau'] = [('MODULES', '''"HubBuild", "PropSwap", "BiomeReveal", "BiomeBuild", "Biome01",''', '''"HubBuild", "PropSwap", "BiomeReveal", "BiomeBuild", "BiomePropsCells", "BiomeProps", "Biome01",'''),
                     ('the actions', '''function Dev.actions.shared(): string
''', '''-- A biome's Blender prop kit (BiomeProps, config props). biomeKit(i) is the import test: run it right after the
-- templates are made, whatever props.use says. biomeProps(i, true) checks the built biome and plants faults.
function Dev.actions.biomeKit(index: number): string
	local gen = ServerStorage.WorldGen :: any
	local B = (require(gen.WorldConfig) :: any)[string.format("B%02d", index)]
	assert(B and B.props, `biome {index} has no props in its config`)
	local faults = (require(gen.BiomeProps) :: any).contracts(B)
	return if #faults == 0 then "PASS the templates fit the generator" else "FAIL " .. table.concat(faults, "\\n")
end

function Dev.actions.biomeProps(index: number, selfTest: boolean?): string
	local gen = ServerStorage.WorldGen :: any
	local Config = require(gen.WorldConfig) :: any
	local BiomeProps = require(gen.BiomeProps) :: any
	local B = Config[string.format("B%02d", index)]
	assert(B and B.props and B.props.use, `biome {index}: props.use is off`)
	local root = (world():FindFirstChild("Biomes") :: Instance):FindFirstChild(B.folder)
	assert(root, `World.Biomes has no {B.folder}`)
	local n, lines = BiomeProps.check(root, Config, B)
	table.insert(lines, 1, if n == 0 then "PASS" else "FAIL")
	if selfTest then
		for _, l in BiomeProps.selfTest(root, Config, B) do
			table.insert(lines, l)
		end
	end
	return table.concat(lines, "\\n")
end

function Dev.actions.shared(): string
''')]

EDITS['_load.luau'] = [('the list', '''"HubBuild", "PropSwap", "BiomeReveal", "BiomeBuild", "Biome01",''', '''"HubBuild", "PropSwap", "BiomeReveal", "BiomeBuild", "BiomePropsCells", "BiomeProps", "Biome01",''')]


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    check = '--check' in sys.argv
    if len(args) != 1 or not os.path.isdir(args[0]):
        sys.exit('usage: py apply_b01_swap.py <gen dir> [--check]')
    gen = args[0]
    # The patch went into art/world/gen on 2026-12-17 and the world chat has changed it there since. A second run would
    # put the older BiomeProps back and add a second props block.
    for m in MODULES:
        dst = os.path.join(gen, m)
        if os.path.exists(dst) and open(os.path.join(HERE, m), 'rb').read() != open(dst, 'rb').read():
            sys.exit(f'STOPPED, nothing written: {dst} is already there and is not the version in this folder')
    out, bad = {}, []
    for name, edits in EDITS.items():
        path = os.path.join(gen, name)
        with open(path, encoding='utf-8', newline='') as f:
            raw = f.read()
        eol = '\r\n' if '\r\n' in raw else '\n'
        text = raw.replace('\r\n', '\n')
        for label, old, new in edits:
            if new in text:
                print(f'{name}: {label}: already in')
            elif text.count(old) == 1:
                text = text.replace(old, new)
                print(f'{name}: {label}: {"would go in" if check else "in"}')
            else:
                bad.append(f'{name}: {label}: its anchor stands there {text.count(old)} times')
        if text != raw.replace('\r\n', '\n'):
            out[path] = text.replace('\n', eol)
    if bad:
        sys.exit('STOPPED, nothing written:\n  ' + '\n  '.join(bad))
    for m in MODULES:
        src, dst = os.path.join(HERE, m), os.path.join(gen, m)
        same = os.path.exists(dst) and open(src, 'rb').read() == open(dst, 'rb').read()
        print(f'{m}: {"already there" if same else "would be copied" if check else "copied"}')
        if not same and not check:
            shutil.copyfile(src, dst)
    if not check:
        for path, text in out.items():
            with open(path, 'w', encoding='utf-8', newline='') as f:
                f.write(text)
    print(f'{len(out)} files {"would change" if check else "changed"}')


if __name__ == '__main__':
    main()
