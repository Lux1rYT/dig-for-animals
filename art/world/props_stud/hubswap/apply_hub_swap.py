"""Applies the hub prop swap's edits to a generators folder (art/world/gen, or a working copy of it).

  py apply_hub_swap.py <gen dir> [--check]

Exact-string edits only, each leaving its file whole; a file's own line endings are kept; an edit that is already in
is skipped, and an edit whose anchor text is not found stops the run before anything is written to that file.
--check only says what would be done. PropSwap.luau itself is copied beside the others.
  HubBuild.luau     propSwap() (the lazy require), plotTemplate (fence, gate, owner sign, trough, hay, bunting),
                    Hub.kit, Hub.withProps
  WorldConfig.luau  Config.Hub.props, after Config.Hub.stands (use = false)
"""
import os
import sys
import shutil

HERE = os.path.dirname(os.path.abspath(__file__))
gen = sys.argv[1]
check = '--check' in sys.argv

# ------------------------------------------------------------------------------------------------ HubBuild.luau
HUB = []

HUB.append(('the lazy require', """local Hub = {}
""", """local Hub = {}

-- The Blender prop kit's swap (Config.Hub.props, gen/PropSwap.luau), or nil while it is off. Required here and not at
-- the top of the file: the module is only needed, and only has to be loaded, while the swap is on.
local function propSwap(cfg: any): any
	local Pr = cfg.Hub.props
	if not (Pr and Pr.use) then
		return nil
	end
	local module = (script.Parent :: Instance):FindFirstChild("PropSwap")
	assert(module and module:IsA("ModuleScript"), "Config.Hub.props.use is on, but there is no PropSwap module beside HubBuild: load art/world/gen/PropSwap.luau (Dev.MODULES)")
	return (require :: any)(module)
end
"""))

OLD_FENCE = """	-- the chunky fence: posts every few studs, two rails
	local post, rail = P.fencePost, P.fenceRail
	local wood = { color = C.wood, collide = true, shadow = true }
	local dark = { color = C.woodDark, collide = true }
	local function posts(x0: number, z0: number, x1: number, z1: number, skipFirst: boolean?, skipLast: boolean?)
		local len = math.sqrt((x1 - x0) ^ 2 + (z1 - z0) ^ 2)
		local count = math.round(len / P.fencePostEvery)
		for k = (if skipFirst then 1 else 0), (if skipLast then count - 1 else count) do
			local f = k / count
			box("FencePost", post, x0 + (x1 - x0) * f, 0, z0 + (z1 - z0) * f, wood)
		end
	end
	local function rails(name: string, x0: number, z0: number, x1: number, z1: number)
		local alongX = math.abs(x1 - x0) > math.abs(z1 - z0)
		local len = if alongX then math.abs(x1 - x0) else math.abs(z1 - z0)
		for _, y in P.fenceRailHeights do
			box(name, if alongX then Vector3.new(len, rail, rail) else Vector3.new(rail, rail, len), (x0 + x1) / 2, y, (z0 + z1) / 2, dark)
		end
	end
	local gateEdge = S.gateWidth / 2 + P.gatePost.X / 2
	posts(-w / 2, d, w / 2, d)
	posts(-w / 2, 0, -w / 2, d, false, true)
	posts(w / 2, 0, w / 2, d, false, true)
	posts(-w / 2, 0, -gateEdge - (w / 2 - gateEdge) % P.fencePostEvery, 0, true, false)
	posts(w / 2, 0, gateEdge + (w / 2 - gateEdge) % P.fencePostEvery, 0, true, false)
	rails("FenceBack", -w / 2, d, w / 2, d)
	rails("FenceLeft", -w / 2, 0, -w / 2, d)
	rails("FenceRight", w / 2, 0, w / 2, d)
	rails("FenceFrontLeft", -w / 2, 0, -gateEdge, 0)
	rails("FenceFrontRight", gateEdge, 0, w / 2, 0)
	-- the gate arch in the plot's colour
	for _, sgn in { -1, 1 } do
		mark(box(if sgn < 0 then "GateTrimLeft" else "GateTrimRight", P.gatePost, sgn * S.gateWidth / 2, 0, 0, { color = accent, collide = true, shadow = true }), "plain")
	end
	mark(box("GateArch", Vector3.new(S.gateWidth + P.gatePost.X, P.gateBar, P.gateBar), 0, P.gatePost.Y, 0, { color = accent, shadow = true }), "plain")
"""
lines = OLD_FENCE.split('\n')
head, body = lines[:2], lines[2:-1]
NEW_FENCE = '\n'.join([
    "	-- the chunky fence: posts every few studs, two rails; then the gate arch in the plot's colour. With Config.Hub.props",
    "	-- on, the Blender kit's fence and gate instead (PropSwap.fence), and the kit's own measures for what hangs on them",
    head[1],
    "	local swap = propSwap(cfg)",
    "	local postTop, gateShoulder = post.Y, Vector3.new(S.gateWidth / 2, P.gatePost.Y, 0) -- the bunting's two ends, on one side",
    "	local signOut, signPostOut = HP.ownerSignOut, HP.ownerSignPostOut",
    "	if swap then",
    "		local Pr = H.props",
    "		swap.fence(cfg, m)",
    "		rail, postTop, gateShoulder = Pr.fence.rail, Pr.fence.post.Y, Pr.fence.gateShoulder",
    "		signOut, signPostOut = Pr.ownerSignOut, Pr.ownerSignPostOut",
    "	else",
] + [('\t' + l if l else l) for l in body] + ["	end", ""])
HUB.append(('the fence and the gate', OLD_FENCE, NEW_FENCE))

HUB.append(('the owner sign', """	local sign = box("OwnerSign", HP.ownerSign, S.signSide, HP.ownerSignHeight - HP.ownerSign.Y / 2, -HP.ownerSignOut, { color = C.cream })
""", """	local sign = box("OwnerSign", HP.ownerSign, S.signSide, HP.ownerSignHeight - HP.ownerSign.Y / 2, -signOut, { color = C.cream })
"""))
HUB.append(('the owner sign frame', """S.signSide, HP.ownerSignHeight - HP.ownerSign.Y / 2 - of, -HP.ownerSignOut + HP.ownerSign.Z / 2, { color = accent }), "plain")
	box("OwnerSignPost", HP.ownerSignPost, S.signSide, 0, -HP.ownerSignPostOut, { color = C.woodDark })
""", """S.signSide, HP.ownerSignHeight - HP.ownerSign.Y / 2 - of, -signOut + HP.ownerSign.Z / 2, { color = accent }), "plain")
	box("OwnerSignPost", HP.ownerSignPost, S.signSide, 0, -signPostOut, { color = C.woodDark })
"""))
HUB.append(('the trough and the hay', """	for _, name in { "trough", "hay", "pond" } do
		local item = P[name]
		for _, part in Art.blocks(cfg, m, CFrame.new(item.at + Vector3.new(0, g, 0)), item.rows, C) do
			part.Name = string.upper(string.sub(name, 1, 1)) .. string.sub(name, 2) .. part.Name
		end
	end
""", """	for _, name in { "trough", "hay", "pond" } do
		local item = P[name]
		local model = if swap then H.props.plot[name] else nil -- the kit's template for it, with the swap on
		if model then
			swap.set(cfg, m, model, CFrame.new(item.at + Vector3.new(0, g, 0)))
		else
			for _, part in Art.blocks(cfg, m, CFrame.new(item.at + Vector3.new(0, g, 0)), item.rows, C) do
				part.Name = string.upper(string.sub(name, 1, 1)) .. string.sub(name, 2) .. part.Name
			end
		end
	end
"""))
HUB.append(('the bunting', """		local a = Vector3.new(sgn * w / 2, post.Y, 0)
		local b = Vector3.new(sgn * S.gateWidth / 2, P.gatePost.Y, 0)
""", """		local a = Vector3.new(sgn * w / 2, postTop, 0)
		local b = Vector3.new(sgn * gateShoulder.X, gateShoulder.Y, 0)
"""))
HUB.append(('Hub.kit', """	local kit = Art.buildKit(cfg, "Surface", cfg.Hub.kit, cfg.Hub.colors)
	plotTemplate(cfg, kit)
	return kit
end
""", """	local kit = Art.buildKit(cfg, "Surface", cfg.Hub.kit, cfg.Hub.colors)
	local swap = propSwap(cfg)
	if swap then
		swap.kit(cfg, kit) -- the Blender kit's models in place of the block-built ones (Config.Hub.props.kit)
	end
	plotTemplate(cfg, kit)
	return kit
end
"""))
HUB.append(('Hub.build', """function Hub.build(cfg: any, kit: Instance): Folder
	local L = Layout.surface(cfg)
""", """function Hub.build(cfg: any, kit: Instance): Folder
	local swap = propSwap(cfg)
	if swap then
		cfg = swap.config(cfg) -- from here on the hub is built from the swap's own placement numbers (Config.Hub.props.hub)
	end
	local L = Layout.surface(cfg)
"""))
HUB.append(('Hub.withProps', """	copy.Hub.stands.use = use
	return copy
end
""", """	copy.Hub.stands.use = use
	return copy
end

-- The same for the Blender prop kit (Config.Hub.props): a copy of `cfg` with the swap on or off.
function Hub.withProps(cfg: any, use: boolean): any
	local copy = table.clone(cfg)
	copy.Hub = table.clone(cfg.Hub)
	copy.Hub.props = table.clone(cfg.Hub.props)
	copy.Hub.props.use = use
	return copy
end
"""))

# ------------------------------------------------------------------------------------------------ WorldConfig.luau
CONFIG = [('Config.Hub.props', """		uniqueMeshException = true,
	},
""", """		uniqueMeshException = true,
	},
	-- The Blender prop kit in place of the block-built hub props (art/world/props_stud; Max 2026-12-02: "Yes, hub
	-- swap"). Off: the hub builds part for part as before. On (gen/PropSwap.luau): every kit model named in `kit` is a
	-- clone of the template of that name in `store` (set up by props_stud/studio/PropKitSetup, from the import or from
	-- studio/asset_ids.json), and each plot's fence, gate, trough and hay come from the templates too. The numbers
	-- below are the kit's own measures (props_stud/props.py) and apply only while `use` is on.
	props = {
		use = true, -- on since 2026-12-02 (Max: "Yes, rebuild it"); a hub build needs ServerStorage.PropKit.Templates
		store = { "ServerStorage", "PropKit", "Templates" }, -- a service, then folders: where the set-up props are kept
		kit = { "TreeS", "TreeM", "TreeL", "Bush", "BushWide", "FlowersA", "FlowersB", "Rock", "Lamp", "Bench", "Signpost", "Crates", "Barrel", "CloudA", "CloudB", "CloudC" },
		fence = {
			postModel = "FencePost", railsModel = "FenceRails", gateModel = "FenceGate",
			post = Vector3.new(2, 6, 2), -- a fence post with its cap: the bunting starts on its top
			bay = 6, -- a rail bay's length: posts 2 wide every 8 studs (plot.fencePostEvery) leave 6 between them
			rail = 1, -- a rail's thickness: the flag pole's base stands just inside it
			gatePost = Vector3.new(2, 8, 2), -- one of the gate's two posts: the unseen box players bump into
			gatePostAt = 7, -- its middle, studs either side of the gate's middle (12 clear between the posts: Surface.gateWidth)
			gateStub = Vector3.new(1, 3, 1), -- the gate's two rail stubs beyond a post, as one unseen box (the rails' own slab: 1 to 4 studs up)
			gateStubAt = Vector3.new(8.5, 2.5, 0), -- its middle, either side of the gate's middle: between the post and the first rail bay
			gateReach = 9, -- the gate with its rail stubs reaches this far either side of its middle
			gateShoulder = Vector3.new(8, 8, 0), -- where the bunting ends: a gate post's outer top corner
			-- These are the models' measures, written here because the plot is laid out by them. PropSwap.measure compares
			-- them with the templates before a plot is built and stops the build when a model has changed; this is
			-- how far (studs) a template may measure from them.
			tolerance = 0.01,
		},
		plot = { trough = "Trough", hay = "Hay" }, -- plot dressing swapped for templates (the pond stays block-built)
		ownerSignOut = 1.5, -- the owner sign's distance in front of the gate line (HubParts.ownerSignOut is 1): the gate's posts reach 1 stud in front of it
		ownerSignPostOut = 1.4, -- and its post's (HubParts.ownerSignPostOut is 0.9)
		-- What the swap changes in the hub's own placement while it is on (PropSwap.config), because some of the kit's
		-- props stand wider than the block-built ones. Only what differs is written here; everything else stays
		-- Config.Hub's, so a later change to the hub's lists carries into the swapped hub too.
		-- `hub`: values laid over Config.Hub (a table of named values is merged, anything else replaced): the lamps
		-- (base 3 x 3, was 1.8) half-way across the 4-stud strip between the ring path and the fence, whose posts are
		-- now 2 deep (lampRing is 134.6); the park ring's small props nearer their trees, clear of the plots'
		-- expansions (parkExtra.inward is 5 to 9; the rock is 9 x 5, was 5 x 4).
		hub = {
			lampRing = 133.5,
			parkExtra = { inward = { 0, 3 } },
		},
		-- `moves`: single props of Config.Hub.clusters moved clear of their neighbours: the group, the prop's name (it
		-- must stand once in the group), its new x and z.
		moves = {
			LawnFront = { Bush = { 9.5, -0.5 } }, -- was 8, -2: clear of the flower bed beside it
			LawnBack = { Rock = { 19, -4 } }, -- was 16, -5: clear of the bush beside it
		},
	},
""")]


def patch(name, edits):
    path = os.path.join(gen, name)
    raw = open(path, 'rb').read()
    eol = '\r\n' if b'\r\n' in raw else '\n'
    text = raw.decode('utf8')
    done, todo = [], []
    for label, old, new in edits:
        o, n = old.replace('\n', eol), new.replace('\n', eol)
        if n in text:
            done.append(label)
        elif text.count(o) == 1:
            todo.append((label, o, n))
        else:
            sys.exit(f'{name}: the anchor for "{label}" is found {text.count(o)} times, not once: nothing written to {name}')
    for label, o, n in todo:
        text = text.replace(o, n)
    if todo and not check:
        open(path, 'wb').write(text.encode('utf8'))
    print(f'{name}: {"would apply" if check else "applied"} {[t[0] for t in todo]}; already in {done}; line ends {"CRLF" if eol != chr(10) else "LF"}')


patch('HubBuild.luau', HUB)
patch('WorldConfig.luau', CONFIG)
src = os.path.join(HERE, 'gen', 'PropSwap.luau')
dst = os.path.join(gen, 'PropSwap.luau')
if os.path.abspath(src) != os.path.abspath(dst):
    same = os.path.exists(dst) and open(src, 'rb').read() == open(dst, 'rb').read()
    if not same and not check:
        shutil.copyfile(src, dst)
    print('PropSwap.luau:', 'already the same' if same else ('would copy' if check else 'copied'))
