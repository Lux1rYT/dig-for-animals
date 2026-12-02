--!strict
-- The Blender prop kit in the surface hub (Config.Hub.props; art/world/props_stud). Max, 2026-12-02: "Yes, hub swap".
-- With Hub.props.use on, HubBuild calls:
--   PropSwap.kit     every hub kit model named in Hub.props.kit becomes a clone of the template of the same name in
--                    the prop store (ServerStorage.PropKit.Templates, made by props_stud/studio/PropKitSetup), so each
--                    Art.place of a tree, bush, lamp, bench ... clones the mesh model instead of the block rows
--   PropSwap.fence   the plot template's fence and gate, from the FencePost, FenceRails and FenceGate templates
--   PropSwap.set     one template's parts as loose parts of the plot template (the trough, the hay)
--   PropSwap.config  the hub's config with the swap's own placement numbers (Hub.props.hub and moves: lamps, park
--                    ring, two lawn props)
-- and a test can call:
--   PropSwap.measure the fence templates against the measures in Hub.props.fence: (faults, lines of text). The plot
--                    is not built while this finds a fault (a model changed and the config did not follow).
--   PropSwap.check   what a hub built with the swap must hold: (faults, lines of text)
-- A template's pivot is the middle of its footprint on the ground and its front is -Z, like a kit model's; it sits at
-- the identity in its store, so a part's CFrame there is its place in the prop. The gate's meshes do not collide (its
-- two posts are one mesh, and a box round them would close the opening; its four rail stubs are one mesh too): each
-- post gets an unseen box here, as the old gate's trims were boxes, and so does each pair of stubs, so the fence's
-- collision has no hole between a gate post and the first rail bay. HubBuild requires this module only while the
-- swap is on.
-- Every stud comes from Config.Hub.props (and the plot's own numbers in Config.Hub.plot and the config's top).
-- Status: run in Studio 2026-12-02 on a throwaway copy of the world place (art/world/props_stud/IMPORT.md, "The hub
-- swap"), then built into the real hub the same day (Max: "Yes, rebuild it"; Config.Hub.props.use on): every world
-- check, the 18 walks and the gate tries pass there.

local Kit = require(script.Parent.Kit)

local PropSwap = {}

-- The prop store (Hub.props.store: a service, then folder names). Stops the build when it is missing: a half-swapped
-- hub must not be built quietly.
function PropSwap.store(cfg: any): Instance
	local Pr = cfg.Hub.props
	local node: Instance? = game:GetService(Pr.store[1])
	for i = 2, #Pr.store do
		node = if node then node:FindFirstChild(Pr.store[i]) else nil
	end
	assert(node, `Hub.props.use is on but there is no prop store at {table.concat(Pr.store, ".")}: make it with art/world/props_stud/studio/PropKitSetup (run, or fromAssets with studio/asset_ids.json)`)
	return node :: Instance
end

local function template(cfg: any, name: string): Model
	local t = PropSwap.store(cfg):FindFirstChild(name)
	assert(t and t:IsA("Model"), `the prop store has no template '{name}' (Config.Hub.props)`)
	return t :: Model
end

-- `over` laid over `base`: a copy of `base` in which every key of `over` is replaced, or, where both hold a table of
-- named values, merged the same way. A key `base` does not have is a mistake in the config.
local function laidOver(base: any, over: any, path: string): any
	local copy = table.clone(base)
	for key, value in over do
		assert(base[key] ~= nil, `Hub.props.hub names '{path}{key}', which Config.Hub does not have`)
		local named = typeof(value) == "table" and typeof(base[key]) == "table" and #value == 0 and next(value) ~= nil
		copy[key] = if named then laidOver(base[key], value, `{path}{key}.`) else value
	end
	return copy
end

-- The config a hub with the swap is built from: a copy of `cfg` whose Hub has the values of Hub.props.hub laid over
-- it and the props named in Hub.props.moves moved (placement that only suits the kit's props). Only what the config
-- names changes; the shared config is not touched.
function PropSwap.config(cfg: any): any
	local Pr = cfg.Hub.props
	local copy = table.clone(cfg)
	copy.Hub = laidOver(cfg.Hub, Pr.hub, "")
	local clusters = table.clone(copy.Hub.clusters)
	for group, moved in Pr.moves do
		local list = clusters[group]
		assert(list, `Hub.props.moves names the group '{group}', which Config.Hub.clusters does not have`)
		local rows = table.clone(list)
		for name, at in moved do
			local found = 0
			for i, row in rows do
				if row[1] == name then
					found += 1
					local new = table.clone(row)
					new[2], new[3] = at[1], at[2]
					rows[i] = new
				end
			end
			assert(found == 1, `Hub.props.moves.{group} names '{name}', which stands {found} times in Config.Hub.clusters.{group} (it must stand once)`)
		end
		clusters[group] = rows
	end
	copy.Hub.clusters = clusters
	return copy
end

-- The hub kit's models named in Hub.props.kit, replaced by clones of the store's templates. Returns how many.
function PropSwap.kit(cfg: any, kit: Instance): number
	local n = 0
	for _, name in cfg.Hub.props.kit do
		local t = template(cfg, name)
		local old = kit:FindFirstChild(name)
		assert(old, `Hub.props.kit names '{name}', but the hub kit has no model of that name to replace`)
		old:Destroy()
		local m = t:Clone()
		m.Name = name
		m:SetAttribute("Kit", name)
		m.Parent = kit
		n += 1
	end
	return n
end

-- A template's parts as loose parts of `m`, the template's origin on `cf` (its front along cf's -Z).
function PropSwap.set(cfg: any, m: Instance, name: string, cf: CFrame): { BasePart }
	local made = {}
	for _, d in template(cfg, name):GetChildren() do
		if d:IsA("BasePart") then
			local p = d:Clone()
			p.CFrame = cf * d.CFrame
			p:SetAttribute("Prop", name) -- the template it came from (PropSwap.check counts a plot's pieces by it)
			p.Parent = m
			table.insert(made, p)
		end
	end
	assert(#made > 0, `the template '{name}' has no parts`)
	return made
end

-- A part's box along its model's axes: its least and greatest corner.
local function partBox(p: BasePart): (Vector3, Vector3)
	local cf, s = p.CFrame, p.Size / 2
	local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
	local e = Vector3.new(
		math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z,
		math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z,
		math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z
	)
	return cf.Position - e, cf.Position + e
end

-- The box of a template's parts (those `pick` accepts, or all of them) in the template's own frame: a template sits
-- at the identity in its store. The second result is how many parts were counted.
local function box(model: Model, pick: ((Vector3, Vector3) -> boolean)?): (Vector3, Vector3, number)
	local lo, hi, n = Vector3.one * math.huge, Vector3.one * -math.huge, 0
	for _, d in model:GetChildren() do
		if d:IsA("BasePart") then
			local a, b = partBox(d)
			if pick == nil or pick(a, b) then
				lo, hi, n = lo:Min(a), hi:Max(b), n + 1
			end
		end
	end
	return lo, hi, n
end

-- The fence templates against Hub.props.fence. The plot is laid out by those numbers (the posts' spacing, the unseen
-- gate boxes, where the bunting ends), and they are the models' own measures written a second time, so this is the
-- check that the two still agree: every one is measured on the template in the store. Returns the number of faults
-- and lines of text.
function PropSwap.measure(cfg: any): (number, { string })
	local F = cfg.Hub.props.fence
	local lines: { string } = {}
	local faults = 0
	local function same(what: string, got: number, want: number)
		if not (math.abs(got - want) <= F.tolerance) then
			faults += 1
			table.insert(lines, string.format("FAULT %s: the template measures %.3f, Hub.props.fence gives %.3f", what, got, want))
		end
	end
	-- a post: its box, standing on the ground round its origin
	local lo, hi = box(template(cfg, F.postModel))
	same("a fence post's width", hi.X - lo.X, F.post.X)
	same("a fence post's height", hi.Y - lo.Y, F.post.Y)
	same("a fence post's depth", hi.Z - lo.Z, F.post.Z)
	same("a fence post's foot", lo.Y, 0)
	same("a fence post's middle", math.abs(lo.X + hi.X) + math.abs(lo.Z + hi.Z), 0)
	-- a rail bay: its length and thickness, and the rails' slab (the gate's stub boxes take their height from it)
	local slabLow, slabHigh = F.gateStubAt.Y - F.gateStub.Y / 2, F.gateStubAt.Y + F.gateStub.Y / 2
	lo, hi = box(template(cfg, F.railsModel))
	same("a rail bay's length", hi.X - lo.X, F.bay)
	same("a rail's thickness", hi.Z - lo.Z, F.rail)
	same("the rails' lower edge", lo.Y, slabLow)
	same("the rails' upper edge", hi.Y, slabHigh)
	-- the gate: its reach, its two posts (the part that stands on the ground), its rail stubs (the parts that hang
	-- between the ground and the posts' top; the bar lies above)
	local gate = template(cfg, F.gateModel)
	lo, hi = box(gate)
	same("the gate's reach", math.max(-lo.X, hi.X), F.gateReach)
	local n
	lo, hi, n = box(gate, function(a: Vector3, _b: Vector3): boolean
		return a.Y <= F.tolerance
	end)
	same("the gate's parts that stand on the ground", n, 1)
	same("the gate posts' outer faces", math.max(-lo.X, hi.X), F.gatePostAt + F.gatePost.X / 2)
	same("a gate post's height", hi.Y, F.gatePost.Y)
	same("a gate post's depth", hi.Z - lo.Z, F.gatePost.Z)
	lo, hi, n = box(gate, function(a: Vector3, b: Vector3): boolean
		return a.Y > F.tolerance and b.Y <= F.gatePost.Y + F.tolerance
	end)
	same("the gate's rail stub parts", n, 1)
	same("the gate's rail stubs' reach", math.max(-lo.X, hi.X), F.gateStubAt.X + F.gateStub.X / 2)
	same("the gate's rail stubs' thickness", hi.Z - lo.Z, F.gateStub.Z)
	same("the gate's rail stubs' lower edge", lo.Y, slabLow)
	same("the gate's rail stubs' upper edge", hi.Y, slabHigh)
	-- the numbers among themselves
	same("the gate's clear opening against Surface.gateWidth", 2 * (F.gatePostAt - F.gatePost.X / 2), cfg.Surface.gateWidth)
	same("the bunting's end against the gate post's outer face", F.gateShoulder.X, F.gatePostAt + F.gatePost.X / 2)
	same("the bunting's end against the gate post's top", F.gateShoulder.Y, F.gatePost.Y)
	if faults == 0 then
		table.insert(lines, string.format("the fence templates measure as Hub.props.fence gives them: post %g x %g x %g, bay %g, rails %g thick from %g to %g studs up, gate %g clear and reaching %g", F.post.X, F.post.Y, F.post.Z, F.bay, F.rail, slabLow, slabHigh, 2 * (F.gatePostAt - F.gatePost.X / 2), F.gateReach))
	end
	return faults, lines
end

-- The plot's fence and gate in the plot template `m`, whose frame is the gate's middle on the ground with the paddock
-- behind it (+Z): a post every Hub.plot.fencePostEvery studs round the paddock, a rail bay between every two posts,
-- the gate on the origin (its own posts stand in for the fence posts beside it, and its rail stubs meet the first
-- bays), and an unseen box on each of the gate's posts and on each pair of its rail stubs.
function PropSwap.fence(cfg: any, m: Instance)
	local F, P = cfg.Hub.props.fence, cfg.Hub.plot
	local w, d, every = cfg.PLOT_WIDTH, cfg.PLOT_DEPTH, P.fencePostEvery
	local wrong, why = PropSwap.measure(cfg)
	assert(wrong == 0, "the fence templates do not measure as Config.Hub.props.fence gives them (a model changed? set the kit up again, or bring the config in line): " .. table.concat(why, "; "))
	local bay = every - F.post.X -- a rail bay's length: from one post's face to the next
	assert(math.abs(bay - F.bay) < 1e-6, `Hub.props.fence.bay is {F.bay}, but posts {F.post.X} wide every {every} studs leave {bay} between them`)
	assert(w % every == 0 and d % every == 0 and (w / 2) % every == 0, "the paddock's sides are not whole fence bays (PLOT_WIDTH, PLOT_DEPTH, Hub.plot.fencePostEvery)")
	local function post(x: number, z: number)
		PropSwap.set(cfg, m, F.postModel, CFrame.new(x, 0, z))
	end
	local function rails(x: number, z: number, turned: boolean)
		PropSwap.set(cfg, m, F.railsModel, CFrame.new(x, 0, z) * (if turned then CFrame.Angles(0, math.rad(90), 0) else CFrame.identity))
	end
	-- the back
	for k = 0, w / every do
		post(-w / 2 + k * every, d)
	end
	for k = 1, w / every do
		rails(-w / 2 + (k - 0.5) * every, d, false)
	end
	for _, sgn in { -1, 1 } do
		-- a side, from the front corner to the last post before the back corner
		for k = 0, d / every - 1 do
			post(sgn * w / 2, k * every)
		end
		for k = 1, d / every do
			rails(sgn * w / 2, (k - 0.5) * every, true)
		end
		-- the front, from the corner inward: posts as long as one clears the gate, then one more bay to the gate's stubs
		local x = w / 2 - every
		local last = w / 2
		while x - F.post.X / 2 >= F.gateReach - 1e-6 do
			post(sgn * x, 0)
			rails(sgn * (x + every / 2), 0, false)
			last = x
			x -= every
		end
		local gap = last - F.post.X / 2 - F.gateReach
		assert(math.abs(gap - bay) < 1e-6, `the front fence leaves {gap} studs between its last post and the gate's rail stubs, not one bay of {bay} (Hub.props.fence.gateReach)`)
		rails(sgn * (F.gateReach + bay / 2), 0, false)
		-- the unseen boxes on this gate post and on the rail stubs beyond it
		Kit.box(m, if sgn < 0 then "GatePostLeft" else "GatePostRight", F.gatePost, CFrame.new(sgn * F.gatePostAt, F.gatePost.Y / 2, 0), { color = cfg.Hub.colors.cream, transparency = 1, collide = true })
		assert(math.abs(F.gateStubAt.X + F.gateStub.X / 2 - F.gateReach) < 1e-6 and math.abs(F.gateStubAt.X - F.gateStub.X / 2 - (F.gatePostAt + F.gatePost.X / 2)) < 1e-6, "the gate's stub box does not fill the space between the gate post and the first rail bay (Hub.props.fence.gateStub, gateStubAt, gatePostAt, gateReach)")
		Kit.box(m, if sgn < 0 then "GateStubLeft" else "GateStubRight", F.gateStub, CFrame.new(sgn * F.gateStubAt.X, F.gateStubAt.Y, F.gateStubAt.Z), { color = cfg.Hub.colors.cream, transparency = 1, collide = true })
	end
	PropSwap.set(cfg, m, F.gateModel, CFrame.identity)
end

-- What a hub built with the swap must hold. Returns the number of faults and lines of text.
--   kit models   every placed model whose Kit attribute is in Hub.props.kit is made of MeshParts only
--   measures     PropSwap.measure finds no fault
--   plots        every plot has the fence's posts, bays and gate in the counts the paddock's size gives (counted by
--                the Prop attribute PropSwap.set stamps: a template's parts in the plot over the parts it has), a
--                trough and a hay stack, four unseen boxes that collide (the gate's two posts and its two pairs of
--                rail stubs), the gate's accent parts in the plot's colour, and none of the old fence's block parts
--   parts        every MeshPart of the swap is anchored, has no TextureID (it would draw the stud image's clear
--                pixels black) and comes from the store (a mesh id one of its templates has)
function PropSwap.check(root: Instance, cfg: any): (number, { string })
	local Pr = cfg.Hub.props
	local lines = {}
	local faults = 0
	local function fault(text: string)
		faults += 1
		table.insert(lines, "FAULT " .. text)
	end
	if not (Pr and Pr.use) then
		return 0, { "props off (Config.Hub.props.use)" }
	end
	local wrong, why = PropSwap.measure(cfg)
	faults += wrong
	for _, line in why do
		table.insert(lines, line)
	end
	local store = PropSwap.store(cfg)
	local known: { [string]: boolean } = {}
	for _, d in store:GetDescendants() do
		if d:IsA("MeshPart") then
			known[d.MeshId] = true
		end
	end
	local wanted: { [string]: boolean } = {}
	for _, name in Pr.kit do
		wanted[name] = true
	end
	local placed: { [string]: number } = {}
	local meshParts, loose = 0, 0
	for _, d in root:GetDescendants() do
		if d:IsA("Model") and wanted[d:GetAttribute("Kit") :: any] then
			local name = d:GetAttribute("Kit") :: string
			placed[name] = (placed[name] or 0) + 1
			for _, p in d:GetDescendants() do
				if p:IsA("BasePart") and not p:IsA("MeshPart") then
					fault(`{d:GetFullName()} still has the block part {p.Name}`)
					break
				end
			end
		elseif d:IsA("MeshPart") and known[d.MeshId] then
			meshParts += 1
			if not d.Anchored then
				loose += 1
			end
			if d.TextureID ~= "" then
				fault(`{d:GetFullName()} has a TextureID`)
			end
		end
	end
	if loose > 0 then
		fault(`{loose} of the swap's MeshParts are not anchored`)
	end
	local names = {}
	for _, name in Pr.kit do
		table.insert(names, `{name} {placed[name] or 0}`)
	end
	table.insert(lines, `kit models placed as meshes: {table.concat(names, ", ")}; {meshParts} MeshParts from the store`)
	-- the plots
	local F, P = Pr.fence, cfg.Hub.plot
	local w, d, every = cfg.PLOT_WIDTH, cfg.PLOT_DEPTH, P.fencePostEvery
	local front = 0 -- posts on one side of the gate, the corner not counted
	local x = w / 2 - every
	while x - F.post.X / 2 >= F.gateReach - 1e-6 do
		front += 1
		x -= every
	end
	local wantPosts = (w / every + 1) + 2 * (d / every) + 2 * front
	local wantBays = w / every + 2 * (d / every) + 2 * (front + 1)
	-- a plot's pieces of a template: the parts it holds that PropSwap.set stamped with the template's name, over the
	-- parts the template has (a whole number when every piece is whole)
	local function partsOf(model: string): number
		local n = 0
		for _, c in template(cfg, model):GetChildren() do
			if c:IsA("BasePart") then
				n += 1
			end
		end
		return n
	end
	local dressing = { Pr.plot.trough, Pr.plot.hay }
	local plots = root:FindFirstChild("Plots")
	local plotCount = 0
	for _, plot in if plots then plots:GetChildren() else {} do
		plotCount += 1
		local boxes, old = 0, 0
		local from: { [string]: number } = {}
		local accent = plot:GetAttribute("Accent")
		for _, p in plot:GetDescendants() do
			if p:IsA("BasePart") then
				local prop = p:GetAttribute("Prop")
				if typeof(prop) == "string" then
					from[prop] = (from[prop] or 0) + 1
				elseif p.Name == "GatePostLeft" or p.Name == "GatePostRight" or p.Name == "GateStubLeft" or p.Name == "GateStubRight" then
					if p.CanCollide and p.Transparency == 1 then
						boxes += 1
					end
				elseif p.Name == "FencePost" or p.Name == "GateArch" or p.Name == "GateTrimLeft" or p.Name == "GateTrimRight" or string.match(p.Name, "^Fence[BLRF]") ~= nil and not p:IsA("MeshPart") then
					old += 1
				end
				if p:IsA("MeshPart") and p:GetAttribute("Accent") == "plain" and typeof(accent) == "Color3" and p.Color ~= accent then
					fault(`{plot.Name}: {p.Name} is not in the plot's colour`)
				end
			end
		end
		local posts, bays, gates = (from[F.postModel] or 0) / partsOf(F.postModel), (from[F.railsModel] or 0) / partsOf(F.railsModel), (from[F.gateModel] or 0) / partsOf(F.gateModel)
		if posts ~= wantPosts or bays ~= wantBays or gates ~= 1 or boxes ~= 4 or old ~= 0 then
			fault(`{plot.Name}: {posts} posts of {wantPosts}, {bays} rail bays of {wantBays}, {gates} gate of 1, {boxes} unseen gate boxes of 4, {old} old fence parts`)
		end
		for _, name in dressing do
			local pieces = (from[name] or 0) / partsOf(name)
			if pieces ~= 1 then
				fault(`{plot.Name}: {pieces} of the template '{name}', not 1`)
			end
		end
	end
	table.insert(lines, `{plotCount} plots, each with {wantPosts} fence posts, {wantBays} rail bays, a gate, four unseen gate boxes, a trough and a hay stack`)
	return faults, lines
end

return PropSwap
