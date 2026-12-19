-- Christmas hand-over, dev place: write ServerStorage.WorldGen.XmasDressing from gen/XmasDressing.luau (5823 characters, checksum 835525608).
local NAME, LEN, SUM = "XmasDressing", 5823, 835525608
local SOURCE = [==[
--!strict
-- PORTED to art/world/gen on 2026-12-12 by the world chat, unchanged below this header, from the props chat's
-- art/world/props_stud/studio/XmasDressing.luau (2026-12-11), so Dev.load serves it. XmasHub.bake is its only caller.
-- XmasDressing: lays the Christmas set (kit "Xmas", out/xmas/build/XmasKit.glb) onto the hub, and takes it off again.
-- Props chat, 2026-12-11 (Max approved the snowy hub for the Christmas update on Dec 24). For the world chat to port
-- behind its Christmas switch: nothing here runs by itself, and the launch build must not call it.
--
--   local D = require(XmasDressing)
--   local folder = D.apply({
--       surface = workspace.World.Surface,            -- the hub's props: Kit models, and loose prop parts in the plots
--       make = function(name) return ServerStorage.PropKit.Xmas[name]:Clone() end,  -- a Christmas prop by name
--       hubData = require(PropKitData_HubV2),         -- the data of the hub kit that is in the world (part centres)
--       lightPlots = nil,                             -- nil: lights on every plot's rail bays; or { "Plot3", ... }
--       placements = D.PLACEMENTS,                    -- the tree and the gift piles (world chat's to change)
--   })
--   D.remove()                                        -- or folder:Destroy()
--
-- What it places (each at its prop's pivot and scale, so it sits exactly on the prop; the hub kit is unchanged):
--   SnowCap_<Kit> on every Model under `surface` whose Kit attribute is one of D.CAPPED;
--   SnowCap_<Prop> on hub props built from loose parts (the plots' fences, gates, hay, troughs): a prop's origin is
--   its first part's CFrame less that part's data centre (hubData), so the data must be the version in the world;
--   FenceLights on every FenceRails bay of the plots in `lightPlots` (they lie on the rails' snow: always with the cap);
--   the ChristmasTree and GiftPiles at `placements`.
-- The caps are made from the hub v2 props: on v1 props TreeM, TreeL, BushWide, Rock and Trough do not fit.
-- Nothing collides (setup collide = {}), nothing is hidden or changed in the hub itself.

local D = {}

D.CAPPED = { "TreeS", "TreeM", "TreeL", "Bush", "BushWide", "Rock", "Lamp", "Bench", "Signpost", "Crates", "Barrel",
	"Hay", "Trough", "FencePost", "FenceRails", "FenceGate" }

-- the sample's spots (2026-12-09 preview): the tree on the lawn between plots 3 and 4, three gift piles round its foot
D.PLACEMENTS = {
	{ name = "ChristmasTree", cframe = CFrame.new(0, 0, 112) },
	{ name = "GiftPile", cframe = CFrame.new(-8, 0, 104) * CFrame.Angles(0, math.rad(30), 0) },
	{ name = "GiftPile", cframe = CFrame.new(8, 0, 105) * CFrame.Angles(0, math.rad(-25), 0) },
	{ name = "GiftPile", cframe = CFrame.new(1, 0, 121) * CFrame.Angles(0, math.rad(180), 0) },
}

local FOLDER = "_Christmas"

type Opts = {
	surface: Instance,
	make: (string) -> Model,
	hubData: any,
	lightPlots: { string }?,
	placements: { { name: string, cframe: CFrame } }?,
	parent: Instance?,
}

local function isCapped(name: string): boolean
	return table.find(D.CAPPED, name) ~= nil
end

local function put(make: (string) -> Model, name: string, cf: CFrame, scale: number, parent: Instance): Model
	local m = make(name)
	if math.abs(scale - 1) > 1e-4 then
		m:ScaleTo(scale)
	end
	m:PivotTo(cf)
	m.Parent = parent
	return m
end

function D.apply(opts: Opts): Folder
	assert(opts.surface and opts.make and opts.hubData, "XmasDressing.apply needs surface, make and hubData")
	D.remove(opts.parent)
	local root = Instance.new("Folder")
	root.Name = FOLDER
	local caps = Instance.new("Folder")
	caps.Name = "Caps"
	caps.Parent = root
	local lights = Instance.new("Folder")
	lights.Name = "Lights"
	lights.Parent = root
	local count = { caps = 0, loose = 0, lights = 0, placed = 0 }

	-- 1. Kit models
	for _, m in opts.surface:GetDescendants() do
		local kit = m:IsA("Model") and m:GetAttribute("Kit")
		if type(kit) == "string" and isCapped(kit) then
			put(opts.make, "SnowCap_" .. kit, m:GetPivot(), m:GetScale(), caps)
			count.caps += 1
		end
	end

	-- 2. loose prop parts (not inside a capped Kit model): the first part of each capped prop marks one instance
	local anchor: { [string]: { prop: string, centre: Vector3 } } = {}
	for _, prop in D.CAPPED do
		local data = opts.hubData.props[prop]
		local first = data and data.parts[1]
		if first then
			anchor[first.name] = { prop = prop, centre = Vector3.new(first.centre[1], first.centre[2], first.centre[3]) }
		end
	end
	local lightAll = opts.lightPlots == nil
	for _, p in opts.surface:GetDescendants() do
		local a = p:IsA("BasePart") and anchor[p.Name]
		if a then
			local par = p.Parent
			local inKit = par ~= nil and par:IsA("Model") and isCapped(tostring(par:GetAttribute("Kit")))
			if not inKit then
				local cf = (p :: BasePart).CFrame * CFrame.new(-a.centre)
				put(opts.make, "SnowCap_" .. a.prop, cf, 1, caps)
				count.loose += 1
				if a.prop == "FenceRails" then
					local plot = p:FindFirstAncestorWhichIsA("Model")
					while plot and plot.Parent and plot.Parent.Name ~= "Plots" do
						plot = plot.Parent:FindFirstAncestorWhichIsA("Model")
					end
					if plot and (lightAll or table.find(opts.lightPlots :: { string }, plot.Name)) then
						put(opts.make, "FenceLights", cf, 1, lights)
						count.lights += 1
					end
				end
			end
		end
	end

	-- 3. the tree and the gifts
	for _, pl in opts.placements or D.PLACEMENTS do
		put(opts.make, pl.name, pl.cframe, 1, root)
		count.placed += 1
	end

	root:SetAttribute("Caps", count.caps + count.loose)
	root:SetAttribute("Lights", count.lights)
	root:SetAttribute("Placed", count.placed)
	root.Parent = opts.parent or workspace
	return root
end

function D.remove(parent: Instance?)
	local f = (parent or workspace):FindFirstChild(FOLDER)
	if f then
		f:Destroy()
	end
end

return D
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
