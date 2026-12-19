--!strict
-- The CP2 capture list (WORLD_BRIEF section 14): the fixed shots of art/world/shots.json on the built world, plus the
-- tests' own views. Edit time only.
--   ShotList.all(cfg)      the list: { file, about, ... } in capture order
--   ShotList.park(cfg, i)  prepares shot i (test floor, ambience, plug, shadows, graphics quality, phone simulator),
--                          parks the Edit camera and returns "<file> | <about>"; capture with screen_capture
--                          afterwards and save the picture as art/world/screens/cp2/<file>.jpg
--   ShotList.done(cfg)     puts the editor back: no simulator, automatic quality, no plug, the surface's ambience
-- Camera numbers in PARAMS belong to the shot list (where to stand), they are not world dimensions.
-- Status: run in Studio 2026-11-30 (Phase 2): shots 1 to 98 were taken with this version before the rim-down view
-- leaned out over the rim; shot 14 was taken again after that change and shots 99 and 100 added, and `describe`
-- wrote shots.json v007. 2026-12-01: the CP2 list is frozen at its two biomes (P.cp2Biomes) and the Phase 3 list
-- ShotList.cp3 added (per-biome views shared through biomeViews, phoneViews and scaleViews): reviewed, not run.

local Lighting = game:GetService("Lighting")

local Shots = require(script.Parent.Shots)
local Tools = require(script.Parent.AmbienceTools) :: any
local Ambience = require(script.Parent.BiomeAmbience) :: any
local BandTests = require(script.Parent.BandTests) :: any

local ShotList = {}

ShotList.PARAMS = {
	prefix = "WCP2_",
	prefix3 = "WCP3_", -- the Phase 3 list (ShotList.cp3)
	cp2Biomes = 2, -- the CP2 list keeps the two biomes it was taken with, so its indices never move
	version = "_v001",
	phone = "iphone_7", -- the smallest phone preset: 667 x 375
	hubFloor = -4, -- the test dig floor for hub shots: one layer dug
	stall = { side = 14, up = 10, back = 32, lookUp = 6 }, -- a stall from the ring path: beside, above and in front of its pivot
	plot = { out = 52, up = 34, side = 26, lookUp = 5 }, -- a plot from outside the hub, looking at the pit across it
	tower = { camera = Vector3.new(0, 12, 86), look = Vector3.new(0, 62, -77) }, -- the Dig Tower and its biome map from the south rim (on the axis: off it the camera stood against a rim mast)
	edgeIn = 14, -- the "edge" view: a character this far from the pit wall, looking at it
	orbitTilt = 15, -- the "orbit" view: Roblox's own camera tilted up this many degrees round the head (more puts it under the floor)
	orbitZoom = 12.5, -- its distance from the head (the default zoom)
	stallStand = 12, -- the dummy stands this far in front of a stall
	dummyPark = Vector3.new(2000, 3, -5400), -- where the dummy waits when a shot has none (beside the probe scenes)
	dummyColors = { skin = Color3.fromRGB(255, 204, 153), shirt = Color3.fromRGB(13, 105, 172), legs = Color3.fromRGB(40, 127, 71) },
	levels = { "top", "middle", "bottom" },
	compass = { { 0, "N" }, { 90, "E" }, { 180, "S" }, { 270, "W" } },
}

export type Shot = { [string]: any }

local function need(parent: Instance, name: string): Instance
	local found = parent:FindFirstChild(name)
	assert(found, `{parent:GetFullName()} has no {name}`)
	return found
end

-- One biome's views (the CP2 set): the player camera from the pit centre, level and raised, to the four sides, on three
-- floors; the two close-ups; straight up from the top and the bottom floor; the bottom raised look at graphics quality 1.
local function biomeViews(add: (Shot) -> (), index: number)
	local P = ShotList.PARAMS
	local tag = string.format("b%02d_", index)
	for _, level in P.levels do
		for _, c in P.compass do
			add({ file = tag .. level .. "_level_" .. c[2], about = `biome {index}, {level} floor, level look {c[2]}`, pose = "centre", index = index, level = level, angle = c[1] })
			add({ file = tag .. level .. "_raised_" .. c[2], about = `biome {index}, {level} floor, raised look {c[2]}`, pose = "raised", index = index, level = level, angle = c[1] })
		end
	end
	add({ file = tag .. "middle_close_S", about = `biome {index}, 8 studs from the pit wall at south, middle floor`, pose = "close", index = index, level = "middle", angle = 180 })
	add({ file = tag .. "bottom_close_S", about = `biome {index}, 8 studs from the pit wall at south, bottom floor`, pose = "close", index = index, level = "bottom", angle = 180 })
	add({ file = tag .. "top_up", about = `biome {index}, straight up from the top floor`, pose = "up", index = index, level = "top", angle = 0 })
	add({ file = tag .. "bottom_up", about = `biome {index}, straight up from the bottom floor`, pose = "up", index = index, level = "bottom", angle = 0 })
	add({ file = tag .. "bottom_raised_S_quality1", about = `biome {index}, bottom floor, raised look S, graphics quality 1`, pose = "raised", index = index, level = "bottom", angle = 180, quality1 = true })
end

-- One biome's phone views (667 x 375).
local function phoneViews(add: (Shot) -> (), index: number)
	local tag = string.format("phone_b%02d_", index)
	add({ file = tag .. "top_level_S", about = `phone: biome {index}, top floor, level look S (first sight)`, pose = "centre", index = index, level = "top", angle = 180, phone = true })
	add({ file = tag .. "middle_raised_S", about = `phone: biome {index}, middle floor, raised look S`, pose = "raised", index = index, level = "middle", angle = 180, phone = true })
	add({ file = tag .. "bottom_raised_S", about = `phone: biome {index}, bottom floor, raised look S`, pose = "raised", index = index, level = "bottom", angle = 180, phone = true })
	add({ file = tag .. "bottom_raised_N", about = `phone: biome {index}, bottom floor, raised look N (the landing)`, pose = "raised", index = index, level = "bottom", angle = 0, phone = true })
end

-- One biome's scale views: an R15 dummy where the player stands.
local function scaleViews(add: (Shot) -> (), index: number)
	local tag = string.format("scale_b%02d_", index)
	add({ file = tag .. "bottom_raised_S", about = `scale: biome {index}, an R15 dummy at the pit centre, bottom floor, the default camera orbited low to look up S`, pose = "orbit", index = index, level = "bottom", angle = 180, dummy = true })
	add({ file = tag .. "bottom_edge_E", about = `scale: biome {index}, an R15 dummy near the pit wall at east, bottom floor`, pose = "edge", index = index, level = "bottom", angle = 90, dummy = true })
	add({ file = tag .. "top_level_S", about = `scale: biome {index}, an R15 dummy at the pit centre, top floor, level look S`, pose = "centre", index = index, level = "top", angle = 180, dummy = true })
end

function ShotList.all(cfg: any): { Shot }
	local P = ShotList.PARAMS
	local list: { Shot } = {}
	local function add(shot: Shot)
		shot.file = P.prefix .. shot.file .. P.version
		table.insert(list, shot)
	end
	local deep = Shots.floors(cfg, 1).bottom
	-- the hub, 16:9
	add({ file = "hub_gate", about = "plot 4's spawn pad looking at the pit", pose = "gate", floor = P.hubFloor })
	add({ file = "hub_rim", about = "at the rim in front of plot 4's path", pose = "rim", floor = P.hubFloor })
	add({ file = "hub_rim_deep", about = "the same with the dig floor at the bottom of biome 1", pose = "rim", floor = deep })
	add({ file = "hub_overview", about = "from the south-east, high", pose = "overview", floor = P.hubFloor })
	add({ file = "hub_plan", about = "straight down, north up", pose = "plan", floor = P.hubFloor })
	add({ file = "hub_thumbnail", about = "three-quarter view over the rim", pose = "thumbnail", floor = P.hubFloor })
	add({ file = "hub_thumbnail_deep", about = "the same with the dig floor at the bottom of biome 1", pose = "thumbnail", floor = deep })
	add({ file = "hub_stall_sell", about = "the Sell stall from the ring path", stall = "Station2_Sell1", floor = P.hubFloor })
	add({ file = "hub_stall_upgrade", about = "the Upgrade stall from the ring path", stall = "Station5_Upgrade", floor = P.hubFloor })
	-- the Pets and Spare stalls were removed with Task C (2026-12-19): the Rebirth ring and the leaderboards instead
	add({ file = "hub_stall_rebirth", about = "the Rebirth ring from the ring path", stall = "Station12_Rebirth", floor = P.hubFloor })
	add({ file = "hub_stall_leaderboards", about = "the leaderboards from the ring path", stall = "Station7_Leaderboards", floor = P.hubFloor })
	add({ file = "hub_plot", about = "plot 3 from outside the hub", plot = "Plot3", floor = P.hubFloor })
	add({ file = "hub_tower", about = "the Dig Tower and the biome map from the south rim", tower = true, floor = P.hubFloor })
	-- at 135 degrees: at 180 the camera stood over the south diving board, which filled the frame (CP2 review)
	add({ file = "hub_rimdown_SE", about = "from the south-east rim down into the pit, dig floor at the bottom of biome 1", pose = "rimDown", index = 1, angle = 135 })
	add({ file = "hub_gate_noshadow", about = "the gate shot without shadows (a phone below quality 4)", pose = "gate", floor = P.hubFloor, shadows = false })
	add({ file = "hub_gate_quality1", about = "the gate shot at graphics quality 1", pose = "gate", floor = P.hubFloor, quality1 = true })
	-- both biomes, 16:9: the player camera from the pit centre, level and raised, to the four sides, on three floors
	for index = 1, P.cp2Biomes do
		biomeViews(add, index)
	end
	-- the partly dug test, looking straight up, in Blossom Valley: in Crystal Falls the plug's dig colour is so dark that
	-- the shaft read as a black screen (CP2 review; that finding goes into the report, the picture said nothing)
	add({ file = "partlydug_hole40_up", about = "biome 1, middle floor under a plug with a 40-stud hole, straight up", pose = "up", index = 1, level = "middle", angle = 0, hole = 40 })
	add({ file = "partlydug_hole12_up", about = "biome 1, middle floor under a plug with a 12-stud hole, straight up", pose = "up", index = 1, level = "middle", angle = 0, hole = 12 })
	-- phone size (667 x 375)
	add({ file = "phone_hub_gate", about = "phone: plot 4's spawn pad looking at the pit", pose = "gate", floor = P.hubFloor, phone = true })
	add({ file = "phone_hub_rim", about = "phone: at the rim in front of plot 4's path", pose = "rim", floor = P.hubFloor, phone = true })
	add({ file = "phone_hub_thumbnail_deep", about = "phone: three-quarter view, dig floor at the bottom of biome 1", pose = "thumbnail", floor = deep, phone = true })
	add({ file = "phone_hub_stall_sell", about = "phone: the Sell stall", stall = "Station2_Sell1", floor = P.hubFloor, phone = true })
	add({ file = "phone_hub_plot", about = "phone: plot 3", plot = "Plot3", floor = P.hubFloor, phone = true })
	for index = 1, P.cp2Biomes do
		phoneViews(add, index)
	end
	-- scale against an R15 avatar: the same views with a dummy where the player stands (after the phone shots, so the
	-- numbers of the earlier shots stay as they were)
	add({ file = "scale_hub_gate", about = "scale: an R15 dummy on plot 4's spawn pad", pose = "gate", floor = P.hubFloor, dummy = true })
	add({ file = "scale_hub_rim", about = "scale: an R15 dummy at the rim", pose = "rim", floor = P.hubFloor, dummy = true })
	add({ file = "scale_hub_stall_sell", about = "scale: an R15 dummy at the Sell stall", stall = "Station2_Sell1", floor = P.hubFloor, dummy = true })
	for index = 1, P.cp2Biomes do
		scaleViews(add, index)
	end
	-- added after the claim check (indices 99 and 100, so the ones above keep theirs): what a player under the 40-stud
	-- plug sees with the camera tilted up (in the 12-stud shaft the camera cannot stand behind the character: it would be
	-- inside the dirt), and the look down from the rim with the pit open through Crystal Falls
	add({ file = "partlydug_hole40_raised", about = "biome 1, middle floor under a plug with a 40-stud hole, raised look S", pose = "raised", index = 1, level = "middle", angle = 180, hole = 40 })
	add({ file = "hub_rimdown_SE_b02", about = "from the south-east rim down into the pit, dig floor at the bottom of biome 2", pose = "rimDown", index = 2, angle = 135 })
	return list
end

-- The Phase 3 capture list (2026-12-01, prefix WCP3_): for every built biome its CP2 views, phone and scale views, the
-- landing (where the elevator stops) seen from the deck, and the rim-down view with the dig floor at its bottom. A biome
-- added later adds its block at the end, so the indices of the earlier ones stay.
function ShotList.cp3(cfg: any): { Shot }
	local P = ShotList.PARAMS
	local list: { Shot } = {}
	local function add(shot: Shot)
		shot.file = P.prefix3 .. shot.file .. P.version
		table.insert(list, shot)
	end
	for index = 1, cfg.BuiltBiomes do
		biomeViews(add, index)
		phoneViews(add, index)
		scaleViews(add, index)
		local tag = string.format("b%02d_", index)
		add({ file = tag .. "landing_N", about = `biome {index}, the player camera on the landing deck facing north and down (the arrival view)`, pose = "landing", index = index, level = "top", angle = 0 })
		add({ file = "hub_rimdown_SE_" .. tag:sub(1, 3), about = `from the south-east rim down into the pit, dig floor at the bottom of biome {index}`, pose = "rimDown", index = index, angle = 135 })
	end
	return list
end

-- The list a set name stands for: "cp3" or the CP2 list.
local function listOf(cfg: any, set: string?): { Shot }
	return if set == "cp3" then ShotList.cp3(cfg) else ShotList.all(cfg)
end
ShotList.listOf = listOf

-- The R15 dummy of the scale shots (World._Test.Dummy): made once, then moved. `feet` nil parks it out of sight.
local function dummy(feet: CFrame?)
	local P = ShotList.PARAMS
	local test = need(need(workspace, "World"), "_Test")
	local model = test:FindFirstChild("Dummy") :: Model?
	if not model then
		if not feet then
			return
		end
		local made = game:GetService("Players"):CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
		made.Name = "Dummy"
		made:SetAttribute("TestOnly", true)
		made:SetAttribute("Note", "An R15 dummy for scale in screenshots (WORLD_BRIEF 14). Test only.")
		for _, d in made:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
				d.CanQuery = false
				d.CanTouch = false
				local name = d.Name
				d.Color = if string.find(name, "Leg") or string.find(name, "Foot") then P.dummyColors.legs
					elseif string.find(name, "Torso") then P.dummyColors.shirt
					else P.dummyColors.skin
			end
		end
		made.Parent = test
		model = made
	end
	local m = model :: Model
	if not feet then
		m:PivotTo(CFrame.new(P.dummyPark))
		return
	end
	-- stand it on the point: the bounding box's bottom on the feet
	m:PivotTo(feet)
	local box, size = m:GetBoundingBox()
	m:PivotTo(feet * CFrame.new(0, feet.Position.Y - (box.Position.Y - size.Y / 2), 0))
end

local function simulator(on: boolean)
	local test = need(need(workspace, "World"), "_Test")
	if (test:GetAttribute("PhoneSimulator") == true) == on then
		return
	end
	local svc = game:GetService("StudioDeviceSimulatorService") :: any
	if on then
		svc:SetDeviceAsync(ShotList.PARAMS.phone)
		svc:SetOrientationAsync(Enum.ScreenOrientation.LandscapeRight) -- after the device: the other order errors
	else
		svc:StopSimulationAsync()
	end
	test:SetAttribute("PhoneSimulator", on)
	task.wait(1)
end

local function quality(low: boolean)
	local rendering = (settings() :: any).Rendering
	local want = if low then Enum.QualityLevel.Level01 else Enum.QualityLevel.Automatic
	if rendering.EditQualityLevel ~= want then
		rendering.EditQualityLevel = want
		task.wait(1)
	end
end

-- The test floor's height and the camera of a shot, and where the player of that camera stands (for the dummy).
-- Reads the built world (stall and plot pivots) and changes nothing.
local function camera(cfg: any, shot: Shot): (CFrame, CFrame?, number?)
	local P = ShotList.PARAMS
	local o: Vector3 = cfg.ORIGIN
	local index: number? = shot.index
	local y: number? = shot.floor
	if index then
		y = Shots.floors(cfg, index)[shot.level or "bottom"]
	end
	local cf: CFrame
	local feet: CFrame? = nil
	if shot.pose == "orbit" then
		-- Roblox's camera tilted up: it orbits the head, so the character stays in the middle of the frame (the "raised"
		-- pose only lifts the look point, which drops a character out of the bottom of the frame)
		local SP = Shots.PARAMS
		local forward = Vector3.new(math.sin(math.rad(shot.angle)), 0, -math.cos(math.rad(shot.angle)))
		local at = o + Vector3.new(0, y :: number, 0)
		local head = at + Vector3.new(0, SP.headHeight, 0)
		local tilt = math.rad(P.orbitTilt)
		local dir = forward * math.cos(tilt) + Vector3.yAxis * math.sin(tilt)
		cf = CFrame.lookAt(head - dir * P.orbitZoom, head + dir * SP.lookAhead)
		feet = CFrame.lookAt(at, at + forward)
	elseif shot.pose == "edge" then
		-- the player camera behind a character who stands near the pit wall and looks at it
		local forward = Vector3.new(math.sin(math.rad(shot.angle)), 0, -math.cos(math.rad(shot.angle)))
		local at = o + forward * (cfg.PIT_RADIUS - P.edgeIn) + Vector3.new(0, y :: number, 0)
		cf = Shots.player(at, forward, false)
		feet = CFrame.lookAt(at, at + forward)
	elseif shot.pose then
		cf = Shots.pose(cfg, shot.pose, index, shot.level, shot.angle)
		-- where the player of that camera stands: under the point the camera looks from behind
		local SP = Shots.PARAMS
		local flat = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
		if flat.Magnitude > 0.1 then
			local forward = flat.Unit
			local head = cf.Position + forward * SP.cameraBack - Vector3.new(0, SP.cameraUp, 0)
			local at = head - Vector3.new(0, SP.headHeight, 0)
			if shot.pose == "centre" or shot.pose == "raised" then
				at = o + Vector3.new(0, y :: number, 0)
				forward = Vector3.new(math.sin(math.rad(shot.angle or 0)), 0, -math.cos(math.rad(shot.angle or 0)))
			end
			feet = CFrame.lookAt(at, at + forward)
		end
	elseif shot.stall then
		local pivot = (need(need(need(need(workspace, "World"), "Surface"), "Stations"), shot.stall) :: Model):GetPivot()
		local S = P.stall
		cf = CFrame.lookAt((pivot * CFrame.new(S.side, S.up, -S.back)).Position, (pivot * CFrame.new(0, S.lookUp, 0)).Position)
		local stand = (pivot * CFrame.new(0, 0, -P.stallStand)).Position
		feet = CFrame.lookAt(stand, Vector3.new(pivot.Position.X, stand.Y, pivot.Position.Z))
	elseif shot.plot then
		local at = (need(need(need(need(workspace, "World"), "Surface"), "Plots"), shot.plot) :: Model):GetPivot().Position
		local flat = Vector3.new(at.X - o.X, 0, at.Z - o.Z)
		local out, side = flat.Unit, Vector3.yAxis:Cross(flat.Unit)
		local Q = P.plot
		cf = CFrame.lookAt(at + out * Q.out + side * Q.side + Vector3.new(0, Q.up, 0), at + Vector3.new(0, Q.lookUp, 0))
	else
		cf = CFrame.lookAt(o + P.tower.camera, o + P.tower.look)
	end
	return cf, feet, y
end

function ShotList.park(cfg: any, i: number, set: string?): string
	local shot = listOf(cfg, set)[i]
	assert(shot, `no shot {i}`)
	simulator(shot.phone == true)
	quality(shot.quality1 == true)
	BandTests.clear()
	local cf, feet, y = camera(cfg, shot)
	-- the test floor
	if y then
		Shots.floor(cfg, y)
	end
	if shot.hole and y then
		BandTests.plug(cfg, y, shot.hole)
	end
	-- the ambience the preview script shows at the camera's depth
	local index: number? = shot.index
	local preset = if index and shot.pose ~= "rimDown" then Ambience.order[index + 1] else Ambience.order[1]
	Tools.apply(preset)
	if shot.shadows == false then
		Lighting.GlobalShadows = false
	end
	dummy(if shot.dummy then feet else nil)
	Shots.park(cf)
	return shot.file .. " | " .. shot.about
end

-- Every shot as plain data for art/world/shots.json: the camera and its look-at point 100 studs ahead, relative to
-- ORIGIN, the field of view, the test floor's height and the shot's settings. Changes nothing.
function ShotList.describe(cfg: any, set: string?): { any }
	local o: Vector3 = cfg.ORIGIN
	local list = {}
	for i, shot in listOf(cfg, set) do
		local cf, _, y = camera(cfg, shot)
		local p, l = cf.Position - o, cf.Position + cf.LookVector * 100 - o
		local function r(v: number): number
			return math.round(v * 100) / 100
		end
		table.insert(list, {
			index = i,
			file = shot.file,
			about = shot.about,
			camera = { r(p.X), r(p.Y), r(p.Z) },
			look = { r(l.X), r(l.Y), r(l.Z) },
			fieldOfView = Shots.PARAMS.fieldOfView,
			testFloorTop = y,
			phone = shot.phone == true or nil,
			quality1 = shot.quality1 == true or nil,
			noShadows = shot.shadows == false or nil,
			plugHole = shot.hole,
			dummy = shot.dummy == true or nil,
			ambience = if shot.index and shot.pose ~= "rimDown" then Ambience.order[shot.index + 1] else Ambience.order[1],
		})
	end
	return list
end

function ShotList.done(cfg: any): string
	simulator(false)
	quality(false)
	BandTests.clear()
	dummy(nil)
	Shots.floor(cfg, ShotList.PARAMS.hubFloor)
	Tools.apply(Ambience.order[1])
	return "editor back to normal: no phone simulator, automatic quality, no plug, surface ambience"
end

return ShotList
