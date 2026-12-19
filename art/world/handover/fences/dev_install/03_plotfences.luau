-- Fence levels, dev place: write ServerStorage.WorldGen.PlotFences (30284 characters, checksum 1405185123).
local NAME, LEN, SUM = "PlotFences", 30284, 1405185123
local SOURCE = [==[
--!strict
-- PlotFences: the plot fence levels (Max, 2026-12-18, through the master chat: fence levels ship at the launch on
-- Dec 20; a plot holds 10 animals at level 1 and 2 more per level, up to 20 at level 6). World chat, 2026-12-18.
--
-- Edit time only. Game code puts a level up (src/Server/Game/Services/PlotService.luau, GameConfig.Plot.fences): level
-- 1 is the plot template's own fence; for level n >= 2 it hides the template's parts tagged PlotFence and clones
-- ServerStorage.PlotFences.Level<n> to the plot's frame (WorldMap: on the paddock's ground at its centre, -Z towards
-- the pit). The gate is never touched.
--
--   PlotFences.build(opts)        builds ServerStorage.PlotFences.Level1 to Level6 along today's fence line, read from
--                                 the plots themselves (every post and rail bay that PropSwap.fence laid), so a level
--                                 stands exactly where today's fence stands. Level 1 is today's templates (FencePost,
--                                 FenceRails) as they stand. Level n >= 2 takes the props chat's round 2 pieces (Max:
--                                 "Round 2 as built", 2026-12-18; PropKitSetup kit "FenceLevelsKit",
--                                 art/world/props_stud/fences_v2/KIT.md): Fence<n>Corner at the four corner posts, all
--                                 facing the pit (-Z) like the gate; Fence<n>Post at the other 21 posts and
--                                 Fence<n>BayA / Fence<n>BayB in turn at the 26 bays, each piece's front (-Z) facing out
--                                 of the plot. The pieces keep the collision PropKitSetup gave them, and each post and
--                                 bay also gets an unseen box where today's colliding parts are, so every level stops
--                                 players at least where today's fence does.
--                                 Before the kit is imported: opts.blocks = <PropKitData_FenceLevelsKit> builds the
--                                 pieces as plain blocks from the kit's data (each part's box, colour and collision:
--                                 the real sizes, and with CollisionFidelity Box the real collision); opts.standIn
--                                 uses today's pieces, tinted. Both mark the levels StandIn, which check fails.
--   PlotFences.tagTemplate(root)  tags today's fence in every plot PlotFence: the posts and rail bays, and the bunting
--                                 that hangs along the front fence (the taller levels would cut through it). Never a
--                                 Gate part. Idempotent; HubBuild calls it on a rebuild.
--   PlotFences.dropExpansions(root, keep)  removes every plot's expansion markers above `keep` (Expansion2: plot space
--                                 tops out at 20 since the fence levels, so it never opens).
--   PlotFences.preview(level)     shows a level on every plot in Edit as PlotService does in game (nil: back to the
--                                 template's fence), for views and walks in the world place.
--   PlotFences.check(opts)        "PLOT FENCES OK ..." or the faults.
-- Status: run in the world place on 2026-12-18 with stand-ins (levels 2 to 6 tinted copies of today's fence): PLOT
-- FENCES OK, Level1 at each plot's frame lands on today's fence part for part, hub contract OK, WorldChecks ALL CHECKS
-- PASS, the 18 walks PASS with Level6 on every plot, balls rolled at all four sides of a Level6 paddock bounce back.
-- Round 2 (2026-12-18, later): run in the world place with opts.blocks (the FenceLevelsKit data as blocks): PLOT FENCES
-- OK, parts a level as KIT.md counts them (239, 116, 211, 255, 161, plus 51 boxes), every piece's origin on the fence
-- line and its front facing out (the corners the pit), the 18 walks PASS with Level4 (the widest) on every plot.
-- Not yet run with the imported meshes (Max's import of FenceLevelsKit.glb).

local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")

local PlotFences = {}

PlotFences.FOLDER = "PlotFences" -- GameConfig.Plot.fences.folder
PlotFences.TAG = "PlotFence" -- GameConfig.Plot.fences.tag
PlotFences.LEVELS = 6
PlotFences.KEEP_EXPANSIONS = 1
PlotFences.TEMPLATES = { "ServerStorage", "PropKit", "Templates" } -- today's hub kit (level 1)
PlotFences.KIT = { "ServerStorage", "PropKit", "FenceLevelsKit" } -- the props chat's fence levels (levels 2 to 6)
PlotFences.POST, PlotFences.BAY = "FencePost", "FenceRails" -- today's pieces (Config.Hub.props.fence)
-- What a level's pieces may measure, in a piece's own frame (fences_v2/KIT.md: a post's feet and cap up to 5 x 5 and
-- 10.5 high, a corner up to 8 x 8 and 13.5 high, a bay 6 long between the posts' faces and up to 3 deep, 6.5 high).
PlotFences.BOUNDS = {
	Post = { Vector3.new(-2.5, 0, -2.5), Vector3.new(2.5, 11, 2.5) },
	Corner = { Vector3.new(-4, 0, -4), Vector3.new(4, 14, 4) },
	BayA = { Vector3.new(-3, 0, -2), Vector3.new(3, 7, 2) },
	BayB = { Vector3.new(-3, 0, -2), Vector3.new(3, 7, 2) },
}
PlotFences.KINDS = { post = "Post", corner = "Corner", bayA = "BayA", bayB = "BayB" }
PlotFences.TOLERANCE = 0.02
-- Stand-in tints for levels 2 to 6 (pipeline tests only).
PlotFences.STAND_IN = {
	Color3.fromRGB(248, 244, 234), Color3.fromRGB(112, 76, 50), Color3.fromRGB(255, 150, 196),
	Color3.fromRGB(96, 220, 255), Color3.fromRGB(255, 198, 62),
}

local V = Vector3.new

local function node(path: { string }): Instance?
	local n: Instance? = game:GetService(path[1])
	for i = 2, #path do
		n = if n then n:FindFirstChild(path[i]) else nil
	end
	return n
end

local function plotsOf(root: Instance): { Model }
	local folder = root:FindFirstChild("Plots")
	assert(folder, "PlotFences: no Plots under " .. root:GetFullName())
	local list = {}
	for _, m in folder:GetChildren() do
		if m:IsA("Model") and typeof(m:GetAttribute("Plot")) == "number" then
			table.insert(list, m)
		end
	end
	table.sort(list, function(a, b)
		return (a:GetAttribute("Plot") :: number) < (b:GetAttribute("Plot") :: number)
	end)
	return list
end

-- The plot's frame as WorldMap makes it: on top of its Grass part, -Z towards the pit's middle (the surface's
-- DigVolume marker).
function PlotFences.frame(plot: Model): CFrame
	local g = plot:FindFirstChild("Grass")
	assert(g and g:IsA("BasePart"), `PlotFences: {plot.Name} has no Grass part`)
	local marker = workspace:FindFirstChild("World") and (workspace :: any).World:FindFirstChild("_Markers")
	local dv = marker and marker:FindFirstChild("Surface") and marker.Surface:FindFirstChild("DigVolume")
	assert(dv and dv:IsA("BasePart"), "PlotFences: no World._Markers.Surface.DigVolume (the pit's middle)")
	local top = g.Position + V(0, g.Size.Y / 2, 0)
	return CFrame.lookAt(top, V(dv.Position.X, top.Y, dv.Position.Z))
end

-- A template's parts: the first part (by name) marks each placed piece; a placed piece's CFrame is that part's CFrame
-- less the part's place in the template.
local function marker(template: Model): BasePart
	local best: BasePart? = nil
	for _, c in template:GetChildren() do
		if c:IsA("BasePart") and (best == nil or c.Name < (best :: BasePart).Name) then
			best = c
		end
	end
	assert(best, `PlotFences: the template {template.Name} has no parts`)
	return best :: BasePart
end

-- The box of a template's colliding parts, in its own frame: (size, centre).
local function collider(template: Model): (Vector3, Vector3)
	local lo, hi = V(math.huge, math.huge, math.huge), V(-math.huge, -math.huge, -math.huge)
	for _, c in template:GetChildren() do
		if c:IsA("BasePart") and c.CanCollide then
			local h = c.Size / 2
			lo, hi = lo:Min(c.Position - h), hi:Max(c.Position + h)
		end
	end
	assert(lo.X < math.huge, `PlotFences: the template {template.Name} has no colliding part`)
	return hi - lo, (hi + lo) / 2
end

type Piece = { kind: string, cf: CFrame, out: Vector3 }

-- Today's posts and bays of one plot, in its frame, in a fixed order (along the fence: by angle round the paddock).
local function piecesOf(plot: Model, post: Model, bay: Model): { Piece }
	local frame = PlotFences.frame(plot)
	local list: { Piece } = {}
	for _, t in { { "post", post }, { "bay", bay } } do
		local kind, template = t[1] :: string, t[2] :: Model -- "post" splits into post and corner, "bay" into bayA and bayB
		local mk = marker(template)
		for _, d in plot:GetDescendants() do
			if d:IsA("BasePart") and d:GetAttribute("Prop") == template.Name and d.Name == mk.Name then
				local cf = frame:ToObjectSpace(d.CFrame * mk.CFrame:Inverse())
				local p = cf.Position
				local k, out = kind, nil
				if kind == "post" and math.abs(math.abs(p.X) - 32) < 1 and math.abs(math.abs(p.Z) - 24) < 1 then
					k, out = "corner", V(0, 0, -1) -- the four corners face the pit, like the gate (KIT.md)
				elseif math.abs(p.X) > math.abs(p.Z) * 32 / 24 - 1e-3 then
					out = V(math.sign(p.X), 0, 0)
				else
					out = V(0, 0, math.sign(p.Z))
				end
				if kind == "bay" then
					-- A and B in turn (props_stud/fence_plot.py, KIT.md): along the back from X = -28 and along each side
					-- from Z = -20, A first; at the front A at X = +-28 and +-12, B at +-20
					local row
					if math.abs(p.Z + 24) < 1 then
						row = if math.abs(math.abs(p.X) - 20) < 1 then 2 else 1
					elseif math.abs(p.Z - 24) < 1 then
						row = math.round((p.X + 32) / 8 + 0.5)
					else
						row = math.round((p.Z + 24) / 8 + 0.5)
					end
					k = if row % 2 == 1 then "bayA" else "bayB"
				end
				table.insert(list, { kind = k, cf = cf, out = out })
			end
		end
	end
	-- by angle from the front middle, on positions rounded to 1/1000 stud (+ 0 turns -0 into 0), so float noise cannot
	-- move the back middle piece from +pi to -pi
	local function angle(p: Vector3): number
		return math.atan2(math.round(p.X * 1000) / 1000 + 0, -(math.round(p.Z * 1000) / 1000) + 0)
	end
	table.sort(list, function(a, b)
		local aa, ab = angle(a.cf.Position), angle(b.cf.Position)
		if math.abs(aa - ab) > 1e-4 then
			return aa < ab
		end
		return a.kind < b.kind
	end)
	return list
end

local function place(level: Model, template: Model, cf: CFrame, settings: ((BasePart) -> ())?)
	for _, c in template:GetChildren() do
		if c:IsA("BasePart") then
			local p = c:Clone()
			p.CFrame = cf * c.CFrame
			p.Anchored = true
			p:SetAttribute("Prop", template.Name)
			if settings then
				settings(p)
			end
			p.Parent = level
		end
	end
end

local function box(level: Model, name: string, size: Vector3, cf: CFrame)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Anchored = true
	p.Transparency = 1
	p.CanCollide = true
	p.CanQuery = false -- as today's colliding fence parts
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = level
end

-- The kit's pieces as plain blocks from its data (PropKitData_FenceLevelsKit): each part a box at its centre, with its
-- size, colour and collision, the way PropKitSetup places the meshes (pivot at the identity, front -Z). With
-- CollisionFidelity Box a mesh collides as its box, so the blocks collide as the kit will. Not parented.
function PlotFences.blockKit(data: any): Folder
	local kit = Instance.new("Folder")
	kit.Name = "FenceLevelsKitBlocks"
	for name, prop in data.props do
		local m = Instance.new("Model")
		m.Name = name
		local collide: { [string]: boolean } = {}
		for _, key in (prop.setup and prop.setup.collide) or {} do
			collide[key] = true
		end
		for _, part in prop.parts do
			local p = Instance.new("Part")
			p.Name = part.name
			p.Size = V(part.size[1], part.size[2], part.size[3])
			p.CFrame = CFrame.new(part.centre[1], part.centre[2], part.centre[3])
			p.Color = Color3.fromRGB(part.color[1], part.color[2], part.color[3])
			p.Material = if part.kind == "neon" then Enum.Material.Neon else Enum.Material.SmoothPlastic
			p.Transparency = part.transparency or 0
			p.Anchored = true
			p.CanCollide = collide[part.key] == true
			p.CanQuery, p.CanTouch, p.CastShadow = false, false, false
			p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
			p.Parent = m
		end
		m.WorldPivot = CFrame.identity
		m.Parent = kit
	end
	return kit
end

-- Level n's pieces in a kit that are missing or measure outside KIT.md's bounds (PlotFences.BOUNDS).
local function boundsFaults(kit: Instance, n: number): { string }
	local faults = {}
	for suffix, b in PlotFences.BOUNDS do
		local tm = kit:FindFirstChild(`Fence{n}{suffix}`)
		if not tm then
			table.insert(faults, `no {kit.Name}.Fence{n}{suffix}`)
			continue
		end
		for _, c in tm:GetChildren() do
			if c:IsA("BasePart") then
				local h = c.Size / 2
				local a, z = c.Position - h, c.Position + h
				local e = PlotFences.TOLERANCE
				if a.X < b[1].X - e or a.Y < b[1].Y - e or a.Z < b[1].Z - e or z.X > b[2].X + e or z.Y > b[2].Y + e or z.Z > b[2].Z + e then
					table.insert(faults, `Fence{n}{suffix}.{c.Name} is outside the piece's bounds`)
				end
			end
		end
	end
	return faults
end

type BuildOpts = { root: Instance?, kit: Instance?, standIn: boolean?, blocks: any?, levels: { number }?, parent: Instance? }

-- Builds ServerStorage.PlotFences.Level<n> (each level asked for, default 1 to 6), replacing earlier builds of those
-- levels. Returns a report.
function PlotFences.build(opts: BuildOpts?): string
	local o: BuildOpts = opts or {}
	local root = o.root or (workspace :: any).World.Surface
	local templates = node(PlotFences.TEMPLATES)
	assert(templates, "PlotFences: no " .. table.concat(PlotFences.TEMPLATES, "."))
	-- lihfolk-ignore: findfirstchild-chain (a cast, asserted on the next line)
	local post0 = templates:FindFirstChild(PlotFences.POST) :: Model
	-- lihfolk-ignore: findfirstchild-chain (a cast, asserted on the next line)
	local bay0 = templates:FindFirstChild(PlotFences.BAY) :: Model
	assert(post0 and bay0, "PlotFences: today's fence templates are missing")
	local kit = o.kit or (if o.blocks then PlotFences.blockKit(o.blocks) else node(PlotFences.KIT))
	assert(o.standIn or kit, "PlotFences: no " .. table.concat(PlotFences.KIT, ".") .. " (the props chat's kit: Max's import, then PropKitSetup kit 'FenceLevelsKit'); blocks = <its data> or standIn = true builds stand-ins")

	-- the fence line, the same in every plot's frame
	local plots = plotsOf(root)
	assert(#plots > 0, "PlotFences: no plots")
	local pieces = piecesOf(plots[1], post0, bay0)
	for i = 2, #plots do
		local other = piecesOf(plots[i], post0, bay0)
		assert(#other == #pieces, `PlotFences: {plots[i].Name} has {#other} fence pieces, {plots[1].Name} {#pieces}`)
		-- the same pieces as a set (each of plot 1's pieces has its twin within 0.01 stud, same kind and facing)
		local used = {}
		for _, pc in other do
			local found = false
			for k, ref in pieces do
				if not used[k] and ref.kind == pc.kind and (pc.cf.Position - ref.cf.Position).Magnitude < 0.01 and ref.out == pc.out then
					used[k] = true
					found = true
					break
				end
			end
			assert(found, string.format("PlotFences: %s's fence has a %s at (%.2f, %.2f) that %s's has not", plots[i].Name, pc.kind, pc.cf.Position.X, pc.cf.Position.Z, plots[1].Name))
		end
	end
	local count: { [string]: number } = { post = 0, corner = 0, bayA = 0, bayB = 0 }
	for _, pc in pieces do
		count[pc.kind] += 1
	end
	local posts, bays = count.post + count.corner, count.bayA + count.bayB
	local postBox, postAt = collider(post0)
	local bayBox, bayAt = collider(bay0)

	local parent = o.parent or ServerStorage
	local folder = parent:FindFirstChild(PlotFences.FOLDER)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = PlotFences.FOLDER
		folder:SetAttribute("Note", "The plot fence levels (art/world/gen/PlotFences.luau). Game code clones Level<n> into a plot (PlotService).")
		folder.Parent = parent
	end
	local lines = {}
	for _, n in o.levels or { 1, 2, 3, 4, 5, 6 } do
		local level = Instance.new("Model")
		level.Name = `Level{n}`
		level:SetAttribute("Level", n)
		local templates: { [string]: Model } = { post = post0, corner = post0, bayA = bay0, bayB = bay0 }
		local standIn: string? = nil
		if n >= 2 then
			if o.standIn then
				standIn = "tinted"
			else
				standIn = if o.blocks then "blocks" else nil
				for kind, suffix in PlotFences.KINDS do
					-- lihfolk-ignore: findfirstchild-chain (a cast, asserted below)
					local t = (kit :: Instance):FindFirstChild(`Fence{n}{suffix}`) :: Model
					assert(t, `PlotFences: the kit has no Fence{n}{suffix}`)
					templates[kind] = t
				end
			end
		end
		if n >= 2 and standIn ~= "tinted" then
			level:SetAttribute("BoundsFaults", table.concat(boundsFaults(kit :: Instance, n), "; "))
		end
		local tint = if standIn == "tinted" then PlotFences.STAND_IN[n - 1] else nil
		local function settings(p: BasePart)
			p.CanTouch = false
			if tint then
				p.CanCollide = false -- today's pieces, tinted: only the boxes collide
				p.Color = tint
			end
		end
		for _, pc in pieces do
			local template = templates[pc.kind]
			if n == 1 then
				place(level, template, pc.cf) -- today's fence exactly, with its own collision
			else
				local at = pc.cf.Position
				local facing = CFrame.lookAt(at, at + pc.out) -- the piece's front (-Z) out of the plot (a corner: the pit)
				place(level, template, facing, settings)
				local isPost = pc.kind == "post" or pc.kind == "corner"
				local size, centre = if isPost then postBox else bayBox, if isPost then postAt else bayAt
				box(level, if isPost then "PostCollider" else "BayCollider", size, pc.cf * CFrame.new(centre))
			end
		end
		level.WorldPivot = CFrame.identity -- the plot's frame: PlotService pivots the clone to it
		level:SetAttribute("Posts", posts) -- every post place, the corners included
		level:SetAttribute("Bays", bays)
		level:SetAttribute("Corners", count.corner)
		level:SetAttribute("BaysA", count.bayA)
		level:SetAttribute("BaysB", count.bayB)
		if standIn then
			level:SetAttribute("StandIn", standIn)
		end
		level:SetAttribute("Source", if n == 1 then table.concat(PlotFences.TEMPLATES, ".") elseif standIn == "tinted" then "stand-in: today's pieces, tinted" elseif standIn == "blocks" then "stand-in: blocks from PropKitData_FenceLevelsKit" else (kit :: Instance):GetFullName())
		local old = folder:FindFirstChild(level.Name)
		if old then
			old:Destroy()
		end
		level.Parent = folder
		local parts = 0
		for _, d in level:GetDescendants() do
			if d:IsA("BasePart") then parts += 1 end
		end
		table.insert(lines, string.format("Level%d: %d posts (%d corners), %d bays (%d A, %d B), %d parts%s", n, posts, count.corner, bays, count.bayA, count.bayB, parts, if standIn then ` (STAND-IN: {standIn})` else ""))
	end
	return "built ServerStorage." .. PlotFences.FOLDER .. ": " .. table.concat(lines, "; ")
end

local function isTemplateFence(p: BasePart): boolean
	local prop = p:GetAttribute("Prop")
	if prop == PlotFences.POST or prop == PlotFences.BAY then
		return true
	end
	if typeof(prop) == "string" or string.match(p.Name, "^Gate") then
		return false
	end
	-- the block-built fence (props swap off) and the bunting
	return p.Name == "FencePost" or string.match(p.Name, "^Fence[BLRF]") ~= nil or p.Name == "BuntingLine" or p.Name == "Pennant"
end

-- Tags today's fence in every plot (idempotent). Returns how many parts carry the tag.
function PlotFences.tagTemplate(root: Instance): number
	local n = 0
	for _, plot in plotsOf(root) do
		for _, d in plot:GetDescendants() do
			if d:IsA("BasePart") and isTemplateFence(d) then
				CollectionService:AddTag(d, PlotFences.TAG)
				n += 1
			end
		end
	end
	return n
end

-- Removes the expansion markers above `keep` in every plot. Returns how many instances went.
function PlotFences.dropExpansions(root: Instance, keep: number?): number
	local k = keep or PlotFences.KEEP_EXPANSIONS
	local gone = 0
	for _, plot in plotsOf(root) do
		for _, d in plot:GetDescendants() do
			local e = tonumber(string.match(d.Name, "^Expansion(%d+)"))
			if e and e > k and d.Parent then
				gone += 1 + #d:GetDescendants()
				d:Destroy()
			end
		end
	end
	return gone
end

-- Edit-time view of a level on every plot (nil or 1: the template's fence back), as PlotService shows it in game.
function PlotFences.preview(level: number?, root: Instance?): string
	local r = root or (workspace :: any).World.Surface
	local folder = ServerStorage:FindFirstChild(PlotFences.FOLDER)
	local source = if level and level >= 2 and folder then folder:FindFirstChild(`Level{level}`) else nil
	assert(level == nil or level <= 1 or source, `PlotFences.preview: no Level{level}`)
	for _, plot in plotsOf(r) do
		local old = plot:FindFirstChild("FenceLevel")
		if old then
			old:Destroy()
		end
		for _, d in plot:GetDescendants() do
			if d:IsA("BasePart") and CollectionService:HasTag(d, PlotFences.TAG) then
				local was = d:GetAttribute("FencePreview")
				if source then
					if typeof(was) ~= "string" then
						d:SetAttribute("FencePreview", string.format("%g,%s,%s", d.Transparency, tostring(d.CanCollide), tostring(d.CanQuery)))
					end
					d.Transparency, d.CanCollide, d.CanQuery = 1, false, false
				elseif typeof(was) == "string" then
					local t, c, q = string.match(was, "^([^,]+),(%a+),(%a+)$")
					d.Transparency, d.CanCollide, d.CanQuery = tonumber(t) :: number, c == "true", q == "true"
					d:SetAttribute("FencePreview", nil)
				end
			end
		end
		if source then
			local fence = (source :: Model):Clone()
			fence.Name = "FenceLevel"
			fence:PivotTo(PlotFences.frame(plot))
			fence.Parent = plot
		end
	end
	return if source then `previewing Level{level} on every plot` else "every plot shows its template fence"
end

type CheckOpts = { root: Instance?, allowStandIn: boolean? }

-- A part's box in its parent frame (rotation included): (min, max).
local function bounds(p: BasePart): (Vector3, Vector3)
	local cf, h = p.CFrame, p.Size / 2
	local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
	local e = V(
		math.abs(r.X) * h.X + math.abs(u.X) * h.Y + math.abs(l.X) * h.Z,
		math.abs(r.Y) * h.X + math.abs(u.Y) * h.Y + math.abs(l.Y) * h.Z,
		math.abs(r.Z) * h.X + math.abs(u.Z) * h.Y + math.abs(l.Z) * h.Z
	)
	return cf.Position - e, cf.Position + e
end

-- Checks the stored levels and the plots. Returns "PLOT FENCES OK ..." or the faults.
function PlotFences.check(opts: CheckOpts?): string
	local o: CheckOpts = opts or {}
	local root = o.root or (workspace :: any).World.Surface
	local faults: { string } = {}
	local info: { string } = {}
	local function fault(s: string)
		table.insert(faults, s)
	end
	local templates = node(PlotFences.TEMPLATES)
	-- lihfolk-ignore: findfirstchild-chain (nil-checked before use)
	local post0 = templates and templates:FindFirstChild(PlotFences.POST) :: Model
	-- lihfolk-ignore: findfirstchild-chain (nil-checked before use)
	local bay0 = templates and templates:FindFirstChild(PlotFences.BAY) :: Model
	local plots = plotsOf(root)
	local want = if post0 and bay0 and #plots > 0 then piecesOf(plots[1], post0, bay0) else {}
	local wantCount: { [string]: number } = { post = 0, corner = 0, bayA = 0, bayB = 0 }
	for _, pc in want do
		wantCount[pc.kind] += 1
	end
	local wantPosts, wantBays = wantCount.post + wantCount.corner, wantCount.bayA + wantCount.bayB
	-- the plots: today's fence tagged, no gate part tagged, the expansions above KEEP gone
	for _, plot in plotsOf(root) do
		local tagged, gate, fence, exp = 0, 0, 0, {}
		for _, d in plot:GetDescendants() do
			if d:IsA("BasePart") then
				local t = CollectionService:HasTag(d, PlotFences.TAG)
				if t then tagged += 1 end
				if t and (string.match(d.Name, "^Gate") or d:GetAttribute("Prop") == "FenceGate") then gate += 1 end
				if isTemplateFence(d) then fence += 1 end
			end
			local e = tonumber(string.match(d.Name, "^Expansion(%d+)$"))
			if e then exp[e] = true end
		end
		if tagged ~= fence or fence == 0 or gate > 0 then
			fault(`{plot.Name}: {tagged} parts tagged {PlotFences.TAG} of {fence} fence and bunting parts, {gate} gate parts tagged`)
		end
		for e = 1, PlotFences.KEEP_EXPANSIONS do
			if not exp[e] then fault(`{plot.Name}: Expansion{e} is missing`) end
		end
		for e in exp do
			if e > PlotFences.KEEP_EXPANSIONS then fault(`{plot.Name}: Expansion{e} is still there`) end
		end
		if plot:FindFirstChild("FenceLevel") then fault(`{plot.Name}: a FenceLevel preview is left in the plot`) end
	end
	-- the levels
	local folder = ServerStorage:FindFirstChild(PlotFences.FOLDER)
	if not folder then
		fault("no ServerStorage." .. PlotFences.FOLDER)
	else
		for n = 1, PlotFences.LEVELS do
			local level = folder:FindFirstChild(`Level{n}`)
			if not (level and level:IsA("Model")) then
				fault(`no Level{n} Model`)
				continue
			end
			if level:GetAttribute("StandIn") and not o.allowStandIn then
				fault(`Level{n} is a stand-in, not the props chat's kit`)
			end
			if level.WorldPivot ~= CFrame.identity then fault(`Level{n}'s pivot is not the plot frame's origin`) end
			local parts, colliders, solid, loose, tagged, gateGap, low = 0, 0, 0, 0, 0, 0, math.huge
			local standIn = level:GetAttribute("StandIn")
			local lo, hi = V(math.huge, math.huge, math.huge), V(-math.huge, -math.huge, -math.huge)
			local props: { [string]: number } = {}
			for _, d in level:GetDescendants() do
				if #CollectionService:GetTags(d) > 0 then tagged += 1 end
				if d:IsA("BasePart") then
					parts += 1
					if not d.Anchored then loose += 1 end
					local a, z = bounds(d)
					lo, hi = lo:Min(a), hi:Max(z)
					low = math.min(low, a.Y)
					if d.Name == "PostCollider" or d.Name == "BayCollider" then
						colliders += 1
						if not d.CanCollide or d.Transparency < 1 then fault(`Level{n}: {d.Name} is not an unseen colliding box`) end
					else
						local prop = d:GetAttribute("Prop")
						if typeof(prop) == "string" then props[prop] = (props[prop] or 0) + 1 end
						if n >= 2 and d.CanCollide then solid += 1 end
					end
					-- nothing in the gate's opening: the 12 studs between the gate's rail stubs at X = +-9, at the front
					if a.X < 9 - 0.01 and z.X > -9 + 0.01 and a.Z < -24 + 3 then gateGap += 1 end
				end
			end
			local posts, bays = level:GetAttribute("Posts"), level:GetAttribute("Bays")
			if posts ~= wantPosts or bays ~= wantBays then fault(`Level{n}: {posts} posts and {bays} bays, the plots have {wantPosts} and {wantBays}`) end
			if n >= 2 and colliders ~= wantPosts + wantBays then fault(`Level{n}: {colliders} collision boxes, want {wantPosts + wantBays}`) end
			if standIn == "tinted" and solid > 0 then fault(`Level{n}: {solid} tinted stand-in parts collide (only the boxes should)`) end
			local corners, baysA, baysB = level:GetAttribute("Corners"), level:GetAttribute("BaysA"), level:GetAttribute("BaysB")
			if corners ~= wantCount.corner or baysA ~= wantCount.bayA or baysB ~= wantCount.bayB then
				fault(`Level{n}: {corners} corners, {baysA} A bays, {baysB} B bays; the plots give {wantCount.corner}, {wantCount.bayA}, {wantCount.bayB}`)
			end
			if loose > 0 then fault(`Level{n}: {loose} parts not anchored`) end
			if tagged > 0 then fault(`Level{n}: {tagged} instances carry tags`) end
			if gateGap > 0 then fault(`Level{n}: {gateGap} parts in the gate's opening`) end
			-- a corner piece is up to 8 x 8 on the corner post's place: 4 studs past the fence line at most
			local reach = 4 + PlotFences.TOLERANCE
			if lo.X < -32 - reach or hi.X > 32 + reach or lo.Z < -24 - reach or hi.Z > 24 + reach then
				fault(string.format("Level%d reaches (%.1f, %.1f) to (%.1f, %.1f), past the fence line by more than 4 studs", n, lo.X, lo.Z, hi.X, hi.Z))
			end
			if low < -0.3 - PlotFences.TOLERANCE then fault(string.format("Level%d: a part reaches %.2f below the grass top (the fence stands at -0.3)", n, -low)) end
			-- the pieces measure within KIT.md's bounds (measured on the kit, or on the blocks, when the level was built)
			local bf = level:GetAttribute("BoundsFaults")
			if n >= 2 and standIn ~= "tinted" and typeof(bf) ~= "string" then
				fault(`Level{n}: no BoundsFaults attribute (built before the bounds were measured)`)
			elseif typeof(bf) == "string" and bf ~= "" then
				fault(`Level{n}: {bf}`)
			end
			local ps = {}
			for k, v in props do table.insert(ps, `{k} {v}`) end
			table.sort(ps)
			table.insert(info, string.format("Level%d %d parts (%s; %d boxes; %d of the pieces' parts collide)%s, %.0f x %.1f x %.0f", n, parts, table.concat(ps, ", "), colliders, solid, if standIn then ` STAND-IN: {standIn}` else "", hi.X - lo.X, hi.Y - low, hi.Z - lo.Z))
		end
	end
	-- Level1 pivoted to each plot's frame (as PlotService does) must land on today's fence, part for part: this shows the
	-- levels' frame is the plots' frame
	local one = folder and folder:FindFirstChild("Level1")
	if one and one:IsA("Model") then
		for _, plot in plots do
			-- matched within 0.01 stud, name for name, each of today's parts used once
			local here: { BasePart } = {}
			for _, d in plot:GetDescendants() do
				if d:IsA("BasePart") and (d:GetAttribute("Prop") == PlotFences.POST or d:GetAttribute("Prop") == PlotFences.BAY) then
					table.insert(here, d)
				end
			end
			local copy = one:Clone()
			copy:PivotTo(PlotFences.frame(plot))
			local missed, used = 0, {}
			for _, d in copy:GetDescendants() do
				if d:IsA("BasePart") then
					local found = false
					for k, t in here do
						if not used[k] and t.Name == d.Name and (t.Position - d.Position).Magnitude < 0.01 then
							used[k] = true
							found = true
							break
						end
					end
					if not found then
						missed += 1
					end
				end
			end
			copy:Destroy()
			local left = #here
			for _ in used do
				left -= 1
			end
			if missed > 0 or left > 0 then
				fault(`{plot.Name}: Level1 at the plot's frame misses today's fence by {missed} parts ({left} of today's not matched)`)
			end
		end
		table.insert(info, `Level1 at each plot's frame lands on today's fence part for part ({#plots} plots)`)
	end
	if #faults > 0 then
		return "PLOT FENCES FAULTS: " .. table.concat(faults, "; ")
	end
	return string.format("PLOT FENCES OK: %d plots tagged, %d posts (%d corners) and %d bays (%d A, %d B) a level\n  %s", #plots, wantPosts, wantCount.corner, wantBays, wantCount.bayA, wantCount.bayB, table.concat(info, "\n  "))
end

return PlotFences
]==]
local function ck(s: string): (number, number)
	s = s:gsub("\r\n", "\n")
	local k = 0
	for i = 1, #s do
		k = (k * 31 + string.byte(s, i)) % 2147483647
	end
	return #s, k
end

local a, b = ck(SOURCE)
assert(a == LEN and b == SUM, string.format("the pasted text is %d/%d, the repo's is %d/%d: paste again", a, b, LEN, SUM))
local parent = game:GetService("ServerStorage"):FindFirstChild("WorldGen")
assert(parent, "no ServerStorage.WorldGen: stop and look")
local old = parent:FindFirstChild(NAME)
if old then
	local c, d = ck((old :: ModuleScript).Source)
	assert(c == LEN and d == SUM, string.format("ServerStorage.WorldGen.%s is already there (%d/%d), not the repo's: stop and ask", NAME, c, d))
	return string.format("ServerStorage.WorldGen.%s already there, unchanged: %d/%d", NAME, c, d)
end
local m = Instance.new("ModuleScript")
m.Name = NAME
m.Source = SOURCE
m.Parent = parent
local c, d = ck(m.Source)
assert(c == LEN and d == SUM, "written but reads back differently")
return string.format("ServerStorage.WorldGen.%s written: %d/%d", NAME, c, d)
