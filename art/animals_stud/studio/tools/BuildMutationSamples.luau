-- The mutation sample scene (2026-12-02, Lava and Toxic for Max): Fox (small), Tiger (medium) and T-Rex (showpiece)
-- at their true size in None, Golden, Lava and Toxic, each on its own stage for a close "reveal" view, the Fox and
-- Tiger also in a lineup with a player figure for the plot view, and a Tiger lineup of the three proposals
-- (Electric, Shadow, Cosmic). The T-Rex has one stage: swap(look) re-applies its mutation between captures.
-- Usage: local S = require(game.ServerStorage.BuildMutationSamples:Clone()); local cams = S.build(); S.swap("Lava")
-- Everything goes into Workspace.MutationSamples (rebuilt each run). West of the parade: cameras look west (-X).
local S = {}
local SS = game:GetService("ServerStorage")
local FACES = { "TopSurface", "BottomSurface", "FrontSurface", "BackSurface", "LeftSurface", "RightSurface" }
local LOOKS = { "None", "Golden", "Lava", "Toxic" }
local FACING, SIDE = Vector3.xAxis, -Vector3.zAxis -- the animals face +X; the 3/4 views come from the -Z side
local state = {}

local function modules()
	local old = SS:FindFirstChild("_StudAnimalsTmp")
	if old then
		old:Destroy()
	end
	local tmp = game:GetService("ReplicatedStorage").StudAnimals:Clone()
	tmp.Name = "_StudAnimalsTmp"
	tmp.Parent = SS
	return tmp, require(tmp.Variants)
end

local function player(set, x: number, z: number)
	local fig = Instance.new("Model")
	fig.Name = "PlayerSize"
	local cf = CFrame.lookAt(Vector3.new(x, 0, z), Vector3.new(x, 0, z) + FACING)
	local function part(size, pos, color)
		local b = Instance.new("Part")
		b.Anchored, b.Size, b.CFrame, b.Color, b.Material = true, size, cf * CFrame.new(pos), color, Enum.Material.SmoothPlastic
		for _, f in FACES do
			(b :: any)[f] = Enum.SurfaceType.Smooth
		end
		b.CanCollide, b.CanQuery, b.CanTouch = false, false, false
		b.Parent = fig
	end
	local skin, shirt, trousers, ink = Color3.fromRGB(245, 205, 48), Color3.fromRGB(13, 105, 172), Color3.fromRGB(75, 151, 75), Color3.fromRGB(30, 30, 36)
	part(Vector3.new(1.05, 2.2, 1.05), Vector3.new(-0.55, 1.1, 0), trousers)
	part(Vector3.new(1.05, 2.2, 1.05), Vector3.new(0.55, 1.1, 0), trousers)
	part(Vector3.new(2.15, 2.1, 1.1), Vector3.new(0, 3.25, 0), shirt)
	part(Vector3.new(1.0, 2.1, 1.0), Vector3.new(-1.6, 3.25, 0), skin)
	part(Vector3.new(1.0, 2.1, 1.0), Vector3.new(1.6, 3.25, 0), skin)
	part(Vector3.new(1.3, 1.2, 1.3), Vector3.new(0, 4.9, 0), skin)
	part(Vector3.new(0.18, 0.3, 0.06), Vector3.new(-0.28, 5.02, -0.66), ink)
	part(Vector3.new(0.18, 0.3, 0.06), Vector3.new(0.28, 5.02, -0.66), ink)
	part(Vector3.new(0.6, 0.1, 0.06), Vector3.new(0, 4.62, -0.66), ink)
	fig.Parent = set
end

local function vec(v: Vector3)
	return { math.floor(v.X * 10 + 0.5) / 10, math.floor(v.Y * 10 + 0.5) / 10, math.floor(v.Z * 10 + 0.5) / 10 }
end

-- a close view from the front three-quarter, framed on the plain animal's bounding box (the same offset for every look)
local function closeCam(box: CFrame, size: Vector3)
	local R = size.Magnitude / 2
	local dir = (FACING * math.cos(math.rad(50)) + SIDE * math.sin(math.rad(50))).Unit
	return dir * 1.6 * R + Vector3.new(0, 0.55 * R, 0), box.Position
end

function S.build()
	local tmp, Variants = modules()
	local old = workspace:FindFirstChild("MutationSamples")
	if old then
		old:Destroy()
	end
	local set = Instance.new("Folder")
	set.Name = "MutationSamples"
	set.Parent = workspace
	local fails, cams = {}, {}
	local function place(name: string, pos: Vector3, look: string, tag: string)
		local data = require(tmp.Data[name])
		local ok, m = pcall(Variants.build, data, CFrame.lookAt(pos, pos + FACING), name, { mutation = look })
		if not ok then
			table.insert(fails, tag .. ": " .. tostring(m))
			return nil
		end
		m.Parent = set
		local plain = Variants.build(data, CFrame.lookAt(pos, pos + FACING), name, {}) -- frame on the plain body
		local box, size = plain:GetBoundingBox()
		plain:Destroy()
		m:PivotTo(m:GetPivot() + Vector3.new(pos.X - box.Position.X, 0, pos.Z - box.Position.Z))
		m.Name = tag
		return m, CFrame.new(pos.X, box.Position.Y, pos.Z), size
	end
	-- close stages: Fox at z -245.. -155, Tiger at z 30 .. 180, one T-Rex at z -60
	local stages = { { "Fox", -230, { -245, -215, -185, -155 } }, { "Tiger", -225, { 30, 80, 130, 180 } } }
	for _, st in stages do
		for i, look in LOOKS do
			local m, box, size = place(st[1], Vector3.new(st[2], 0, st[3][i]), look, st[1] .. "_" .. look)
			if m then
				local off, target = closeCam(box, size)
				cams[st[1] .. "_" .. look] = { cam = vec(target + off), look = vec(target) }
			end
		end
	end
	local rex, box, size = place("TRex", Vector3.new(-210, 0, -60), "None", "TRex_Stage")
	state.rex = rex
	if rex then
		local off, target = closeCam(box, size)
		cams.TRex_close = { cam = vec(target + off), look = vec(target) }
		-- the plot view: 40 studs out at a player's camera height, a player figure beside the feet
		local dir = (FACING * math.cos(math.rad(25)) + SIDE * math.sin(math.rad(25))).Unit
		cams.TRex_plot = { cam = vec(Vector3.new(target.X, 12, target.Z) + dir * 40), look = vec(Vector3.new(target.X, size.Y * 0.4, target.Z)) }
		player(set, -210 + size.X * 0.5 + 3, -60 - size.Z * 0.5 - 2)
	end
	-- plot lineups with a player figure, 40 studs out at a player's camera height
	local lineups = { { "Fox", 230, 8 }, { "Tiger", 300, 13 } }
	for _, ln in lineups do
		local name, z0, gap = ln[1], ln[2], ln[3]
		player(set, -225, z0 - gap)
		for i, look in LOOKS do
			place(name, Vector3.new(-225, 0, z0 + (i - 1) * gap), look, name .. "_Plot_" .. look)
		end
		local mid = Vector3.new(-225, 0, z0 + 1.5 * gap - gap * 0.4)
		local dir = (FACING * math.cos(math.rad(20)) + SIDE * math.sin(math.rad(20))).Unit
		cams[name .. "_plot"] = { cam = vec(mid + dir * 40 + Vector3.new(0, 12, 0)), look = vec(mid + Vector3.new(0, 1.5, 0)) }
	end
	-- the proposals: three Tigers south of the parade, cameras looking south
	local props = { "Electric", "Shadow", "Cosmic" }
	for i, look in props do
		local data = require(tmp.Data.Tiger)
		local pos = Vector3.new(-120 + (i - 1) * 16, 0, -240)
		local ok, m = pcall(Variants.build, data, CFrame.lookAt(pos, pos + Vector3.zAxis), "Tiger", { mutation = look })
		if ok then
			m.Name = "Tiger_" .. look
			m.Parent = set
		else
			table.insert(fails, "Tiger_" .. look .. ": " .. tostring(m))
		end
	end
	cams.Proposals = { cam = vec(Vector3.new(-104 + 6, 7, -240 + 26)), look = vec(Vector3.new(-104, 2.6, -240)) }
	tmp:Destroy()
	return cams, fails
end

-- re-apply a mutation to the T-Rex stage (the one model, so every look is framed the same)
function S.swap(look: string)
	local tmp, Variants = modules()
	local rex = state.rex or (workspace:FindFirstChild("MutationSamples") and workspace.MutationSamples:FindFirstChild("TRex_Stage"))
	assert(rex, "build first")
	Variants.apply(rex, require(tmp.Data.TRex), look)
	tmp:Destroy()
	return rex:GetAttribute("Mutation")
end

return S
