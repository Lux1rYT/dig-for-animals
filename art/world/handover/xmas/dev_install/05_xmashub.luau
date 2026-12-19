-- Christmas hand-over, dev place: write ServerStorage.WorldGen.XmasHub from gen/XmasHub.luau (10688 characters, checksum 469182456).
local NAME, LEN, SUM = "XmasHub", 10688, 469182456
local SOURCE = [==[
--!strict
-- XmasHub: the hub's Christmas switch (the Christmas update, live 2026-12-24). Max, 2026-12-11, on the props chat's
-- sample: "Approve + whole bowl white". World chat, 2026-12-12. Two halves:
--
--   edit time  XmasHub.bake(opts) lays the props chat's Christmas set (XmasDressing: a snow cap on every hub prop,
--              FenceLights on the plots' rail bays, the tree and the gift piles) and the roof snow (XmasRoofs: the
--              stalls, the stands and the Dig Tower; Max, 2026-12-18) into ServerStorage.WorldXmas._Christmas, out of
--              the world. It needs the hub v2 props in the world (the caps are cut to them) and
--              ServerStorage.PropKit.Xmas (Max's import, then PropKitSetup). XmasHub.install() puts a copy of this
--              module at ServerStorage.WorldXmas.XmasHub, where the game's server code can require it.
--   runtime    XmasHub.set(true) hides the plots' bunting, turns the bowl white (the ground parts below, picked by
--              name: a test on "green" also catches the markers on the lawns), moves the baked set into workspace.World,
--              and sets the Season
--              attribute of ReplicatedStorage.WorldAmbience to "Winter" (BiomeAmbience.seasons.Winter, laid over the
--              Surface preset by the game's AmbienceController). XmasHub.set(false) undoes all of it. Server only,
--              idempotent, and nothing calls it by itself: the game's Christmas window does (game code), and the
--              launch build leaves it off. Without a baked set it still does the snow and the light.
--
-- The ground's own colour is kept on each part (attribute XmasFrom) while the snow is on, so set(false) puts back
-- exactly what was there. The plots' bunting is hidden the same way (attribute XmasShown keeps its Transparency): it
-- hangs where the FenceLights lie, and its pennants stuck out through the bulbs. The hub itself is never rebuilt or
-- changed otherwise.
-- Plan, status and what was run: art/world/handover/xmas/PLAN.md.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local C = Color3.fromRGB

local XmasHub = {}

XmasHub.FOLDER = "WorldXmas" -- ServerStorage.WorldXmas: this module and the baked Dressing
XmasHub.DRESSING = "_Christmas" -- XmasDressing's folder name; parked in WorldXmas while off
XmasHub.SEASON = "Winter"

-- The snow on the ground, by part name (and the folder it sits in). Values from the props chat's whole-bowl stand-in
-- (HANDOVER_world.md: ground (236, 242, 250), the hills (222, 233, 244)), with steps so edges still read: the plots'
-- lawns a touch cooler than the ground round them, the boundary's lip faces a shade darker than its caps, and the
-- hills' three tones kept in their order (far and high lightest). The caps on the props are `cloud` (250, 252, 255), a
-- little whiter than all of these, so they still read on the ground.
XmasHub.SNOW = {
	{ parent = "^Ground$", name = "^Grass", color = C(236, 242, 250) }, -- the hub's ground
	{ parent = "^Plot%d+$", name = "^Grass$", color = C(226, 234, 246) }, -- each plot's lawn
	{ parent = "^Plateau$", name = "^Plateau", color = C(236, 242, 250) }, -- the plateau ring outside the plots
	{ parent = "^Cap$", name = "^Cap", color = C(238, 244, 252) }, -- the boundary's top caps
	{ parent = "^Cap$", name = "^LipDrop", color = C(212, 222, 238) }, -- the boundary's lip faces
	{
		parent = "^Hill%d+$",
		name = "^Step", -- the hills, three tones each
		byColor = {
			["104,184,116"] = C(206, 218, 236),
			["132,196,160"] = C(222, 233, 244),
			["166,212,200"] = C(238, 244, 252),
		},
		color = C(222, 233, 244),
	},
}

-- The hub's own parts that are out of sight while Christmas is on: the bunting along each plot's front fence.
XmasHub.HIDE = {
	{ parent = "^Plot%d+$", name = "^Pennant$" },
	{ parent = "^Plot%d+$", name = "^BuntingLine$" },
}

-- The props chat's spots (2026-12-09 preview): the tree on the lawn between plots 3 and 4, by the pit, and three gift
-- piles round its foot. Checked in the world place 2026-12-12 (see the XMAS notes).
XmasHub.PLACEMENTS = {
	{ name = "ChristmasTree", cframe = CFrame.new(0, 0, 112) },
	{ name = "GiftPile", cframe = CFrame.new(-8, 0, 104) * CFrame.Angles(0, math.rad(30), 0) },
	{ name = "GiftPile", cframe = CFrame.new(8, 0, 105) * CFrame.Angles(0, math.rad(-25), 0) },
	{ name = "GiftPile", cframe = CFrame.new(1, 0, 121) * CFrame.Angles(0, math.rad(180), 0) },
}

XmasHub.LIGHT_PLOTS = nil :: { string }? -- nil: FenceLights on every plot's rail bays (all six)

local function key(c: Color3): string
	return string.format("%d,%d,%d", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
end

local function snowFor(p: BasePart): Color3?
	local parentName = if p.Parent then p.Parent.Name else ""
	for _, rule in XmasHub.SNOW do
		if string.match(p.Name, rule.name) and (rule.parent == nil or string.match(parentName, rule.parent)) then
			local from = p:GetAttribute("XmasFrom")
			local own = if typeof(from) == "Color3" then from else p.Color
			return (rule.byColor and rule.byColor[key(own)]) or rule.color
		end
	end
	return nil
end

local function world(): Instance
	return workspace:WaitForChild("World")
end

local function store(): Folder
	local f = ServerStorage:FindFirstChild(XmasHub.FOLDER)
	if not f then
		f = Instance.new("Folder")
		f.Name = XmasHub.FOLDER
		f:SetAttribute("Note", "The hub's Christmas switch (art/world/gen/XmasHub.luau). Dressing is parked here while off.")
		f.Parent = ServerStorage
	end
	return f :: Folder
end

-- Snow on (true) or off (false) on the ground parts; returns how many parts changed.
function XmasHub.snow(on: boolean): number
	local n = 0
	for _, d in world():WaitForChild("Surface"):GetDescendants() do
		if d:IsA("BasePart") then
			local from = d:GetAttribute("XmasFrom")
			if on then
				local c = snowFor(d)
				if c then
					if typeof(from) ~= "Color3" then
						d:SetAttribute("XmasFrom", d.Color)
					end
					if d.Color ~= c then
						d.Color = c
						n += 1
					end
				end
			elseif typeof(from) == "Color3" then
				d.Color = from
				d:SetAttribute("XmasFrom", nil)
				n += 1
			end
		end
	end
	return n
end

-- The parts of XmasHub.HIDE out of sight (true) or back as they were (false); returns how many parts changed.
function XmasHub.hide(on: boolean): number
	local n = 0
	for _, d in world():WaitForChild("Surface"):GetDescendants() do
		if d:IsA("BasePart") then
			local shown = d:GetAttribute("XmasShown")
			if not on then
				if typeof(shown) == "number" then
					d.Transparency = shown
					d:SetAttribute("XmasShown", nil)
					n += 1
				end
			elseif typeof(shown) ~= "number" then
				local parentName = if d.Parent then d.Parent.Name else ""
				for _, rule in XmasHub.HIDE do
					if string.match(d.Name, rule.name) and string.match(parentName, rule.parent) then
						d:SetAttribute("XmasShown", d.Transparency)
						d.Transparency = 1
						n += 1
						break
					end
				end
			end
		end
	end
	return n
end

function XmasHub.isOn(): boolean
	return world():GetAttribute("Christmas") == true
end

-- The switch. Returns a one-line report.
function XmasHub.set(on: boolean): string
	local w = world()
	local parts = XmasHub.snow(on)
	local hidden = XmasHub.hide(on)
	local parked = store():FindFirstChild(XmasHub.DRESSING)
	local placed = w:FindFirstChild(XmasHub.DRESSING)
	if on and parked and not placed then
		parked.Parent = w
		placed = parked
	elseif not on and placed then
		placed.Parent = store()
	end
	local amb = ReplicatedStorage:FindFirstChild("WorldAmbience")
	if amb then
		amb:SetAttribute("Season", if on then XmasHub.SEASON else nil)
	end
	w:SetAttribute("Christmas", if on then true else nil) -- off leaves no trace
	local dressing = "not baked"
	local d = w:FindFirstChild(XmasHub.DRESSING)
	if d then
		dressing = string.format("in (%s caps, %s lights, %s placed, %s roof parts)", tostring(d:GetAttribute("Caps")),
			tostring(d:GetAttribute("Lights")), tostring(d:GetAttribute("Placed")), tostring(d:GetAttribute("Roofs") or 0))
	elseif store():FindFirstChild(XmasHub.DRESSING) then
		dressing = "parked"
	end
	local season = if amb then tostring(amb:GetAttribute("Season")) else "(no WorldAmbience)"
	return string.format("christmas %s: %d ground parts, %d bunting parts, dressing %s, season %s", if on then "on" else "off",
		parts, hidden, dressing, season)
end

-- Edit time: lays the Christmas set onto the hub into ServerStorage.WorldXmas.Dressing (replacing an earlier bake).
-- opts.hubData: the data module of the hub kit that is in the world (PropKitData_HubV2 after the hub v2 swap).
-- opts.kit: the folder of Christmas props (default ServerStorage.PropKit.Xmas).
function XmasHub.bake(opts: { hubData: any, kit: Instance?, lightPlots: { string }?, placements: any? }): string
	local D = require(script.Parent:WaitForChild("XmasDressing")) :: any
	local kit = opts.kit or (ServerStorage:FindFirstChild("PropKit") and (ServerStorage :: any).PropKit:FindFirstChild("Xmas"))
	assert(kit, "XmasHub.bake: no ServerStorage.PropKit.Xmas (Max's import of XmasKit.glb, then PropKitSetup)")
	local w = world()
	local wasOn = XmasHub.isOn()
	local old = store():FindFirstChild(XmasHub.DRESSING) or w:FindFirstChild(XmasHub.DRESSING)
	if old then
		old:Destroy()
	end
	local folder = D.apply({
		surface = w:WaitForChild("Surface"),
		make = function(name: string): Model
			local t = (kit :: Instance):FindFirstChild(name)
			assert(t, "XmasHub.bake: the kit has no " .. name)
			return (t :: Model):Clone()
		end,
		hubData = opts.hubData,
		lightPlots = opts.lightPlots or XmasHub.LIGHT_PLOTS,
		placements = opts.placements or XmasHub.PLACEMENTS,
		parent = store(),
	})
	local roofs = script.Parent:FindFirstChild("XmasRoofs")
	local roofReport = "no roof snow (no XmasRoofs module)"
	if roofs then
		roofReport = (require(roofs) :: any).apply(folder, w:WaitForChild("Surface"))
	end
	if wasOn then
		folder.Parent = w
	end
	return string.format("baked %s: %s caps, %s lights, %s placed (%d instances); %s", if wasOn then "into the world" else "and parked",
		tostring(folder:GetAttribute("Caps")), tostring(folder:GetAttribute("Lights")), tostring(folder:GetAttribute("Placed")),
		#folder:GetDescendants(), roofReport)
end

-- Edit time: a copy of this module at ServerStorage.WorldXmas.XmasHub (the runtime half needs nothing else).
function XmasHub.install(): string
	local f = store()
	local old = f:FindFirstChild("XmasHub")
	if old then
		old:Destroy()
	end
	local copy = (script :: Instance):Clone()
	copy.Parent = f
	return "installed ServerStorage." .. XmasHub.FOLDER .. ".XmasHub"
end

return XmasHub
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
