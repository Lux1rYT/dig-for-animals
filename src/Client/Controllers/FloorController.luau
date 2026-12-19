--!strict
-- Dig for Animals: FloorController (client)
-- Install: StarterPlayerScripts/Client/Controllers/FloorController (ModuleScript)
--
-- The dig floors in the shared pit (S1 of the game scripting plan; Max, 2026-12-02: each player digs on an own floor
-- across the whole pit, other players' floors are never solid, and "your floor is the lift").
--   * Your floor: built on this client only, a full 24-sided plate that meets the pit wall (Shared/PitGeometry, the
--     world's test floor), solid for you. It sits at the Depth the server publishes and sinks smoothly as you dig.
--     Your client simulates your character, so a part only this client has holds it up (the old shafts' dirt plugs
--     did the same).
--   * The resting floor (the server's Workspace.GameWorld.RestFloor, the "full pit"): solid for everyone not diving.
--     While your own floor is below it, this client makes it glass with no collision, for you only.
--   * Other divers' floors: glass (GameConfig.Floors, the world's OtherFloor look), never solid, only above yours and
--     at most Floors.maxOthers of the nearest (each is a see-through layer over the whole screen).
--   * Rides: DiveController calls Ride() for the free ride down to a biome and the ride back up; the character is
--     moved with the floor, so it never slides off it.
--   * Dens: a mound in the floor at your feet, in the biome's colour with a rim in the rarity's colour.
-- Floor looks (2026-12-02, a test for Max): built by Shared/FloorLooks, switched live by the FloorLook attribute; run
-- in Studio (V0-V3 switched mid-dive; V3 stepped a player 50 studs out onto its small floor).
-- Status: run in Studio 2026-12-02 (S1 play test in build/DigForAnimalsDev-World.rbxl, play solo: your floor shown, ridden down to biome 3 and back up, level after the pivot fix; the resting floor
-- glass while below it and solid again after; the fall guard). Not run: other divers' glass floors (needs two players).

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local GameShared = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local PitGeometry = require(GameShared:WaitForChild("PitGeometry"))
local FloorLooks = require(GameShared:WaitForChild("FloorLooks"))
local GroundFill = require(GameShared:WaitForChild("GroundFill"))
local DigMath = require(GameShared:WaitForChild("Pure"):WaitForChild("DigMath"))
local World = require(script.Parent.World)

local F = GameConfig.Floors
local P = GameConfig.Pit

local FloorController = {}
FloorController.Changed = Instance.new("BindableEvent") -- (look) the floor was rebuilt in another look

type Glass = { disc: Model, edge: Model, y: number, userId: number? }
type Den = { model: Model, at: Vector3 }

local player = Players.LocalPlayer
local folder: Folder
local pit: PitGeometry.Pit
local own: Model? = nil
local ownY = 0 -- the top of your floor (world Y)
local mode = "hidden" -- hidden | hold (shown, still) | follow (at the server's Depth) | ride
local colourIndex = 0
local glass: { Glass } = {}
local dens: { [number]: Den } = {}
local restSaved: { [BasePart]: { transparency: number, collide: boolean } } = {}
local restGlass = false
local rideToken = 0 -- a new ride ends any older one (the ride up after a death mid-ride down; S1 review)
-- The floor's look (GameConfig.FloorLooks, a test for Max): the server's ReplicatedStorage attribute FloorLook
-- (DevTools "FloorLook") wins over the config's default.
local look = "V0" -- the look your floor is built in now (the chosen one, or the shovel drop's override)
local chosenLook = "V0"
local overrideLook: string? = nil -- the shovel drop's ending B digs on a dirt floor (V1) whatever the chosen look
local fittedY = math.huge -- the floor's height when its shading bands were last fitted to the wall
-- The ground from your floor's edge out to the biome's walls, and the cap under the world (Shared/GroundFill; Max,
-- 2026-12-02: no see-through gap round the floor). Not with V3, whose small floor is meant to have open air round it.
local ground: GroundFill.Fill? = nil
local cap: BasePart? = nil

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function rootPart(): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function biomeAt(depth: number): any
	local rows = World.rows()
	return rows[math.clamp(DigMath.layerIndex(depth, rows), 1, #rows)]
end

local function setOwnVisible(visible: boolean)
	if own then
		FloorLooks.show(own :: Model, visible)
	end
	if ground then
		GroundFill.show(ground, visible)
	end
end

-- The colour of your floor's top (the ground continues it).
local function topColour(): Color3
	local disc = own and own:FindFirstChild("Disc", true)
	return if disc and disc:IsA("BasePart") then disc.Color else Color3.fromRGB(108, 88, 72)
end

-- Your floor's colour at `depth` and its key (the biome row's index, or -1 for the resting floor's dirt): while it is
-- still at rest it wears the resting floor's dirt (FloorLooks.restDirt, 2026-12-18), so it does not turn the top biome's
-- colour before you dig.
local function ownColour(depth: number): (number, Color3)
	local L = GameConfig.FloorLooks
	if L.restDirt and depth < L.restDirtStuds then
		return -1, rgb(L.dirt)
	end
	local row = biomeAt(depth)
	return row.index, rgb(row.color)
end

local function paintOwn(depth: number)
	local key, colour = ownColour(depth)
	if not own or key == colourIndex then
		return
	end
	colourIndex = key
	FloorLooks.paint(own :: Model, colour) -- V0 wears the biome's colour, V4 a tint of it
	if ground then
		GroundFill.paint(ground, topColour())
	end
end

-- A point kept inside the floor's reach: the whole pit, or V3's smaller floor.
local function clampToFloor(position: Vector3): Vector3
	local keep = FloorLooks.keepRadius(look)
	if not keep then
		return position
	end
	local offset = Vector3.new(position.X - pit.centre.X, 0, position.Z - pit.centre.Z)
	if offset.Magnitude <= keep then
		return position
	end
	local inside = offset.Unit * keep
	return Vector3.new(pit.centre.X + inside.X, position.Y, pit.centre.Z + inside.Z)
end

-- (Re)builds your floor in the current look at its current height, shown or hidden as the mode says.
local function buildOwn()
	if own then
		(own :: Model):Destroy()
	end
	local key, colour = ownColour(math.max(World.restY() - ownY, 0))
	own = FloorLooks.build(folder, pit, look, ownY, colour)
	colourIndex = key
	if ground then
		ground.model:Destroy()
		ground = nil
	end
	if GroundFill.enabled() and look ~= "V3" then
		ground = GroundFill.build(folder, pit, Workspace:FindFirstChild("World"), ownY, topColour())
	end
	setOwnVisible(mode ~= "hidden")
	fittedY = math.huge -- fit the shading at the next frame
end

-- The shading bands follow the wall behind them as the floor moves (FloorLooks.fitShade).
local function fitShade()
	if not own or mode == "hidden" or math.abs(ownY - fittedY) < GameConfig.FloorLooks.shade.refitStuds then
		return
	end
	local world = Workspace:FindFirstChild("World")
	if world then
		fittedY = ownY
		FloorLooks.fitShade(own :: Model, pit, world, true)
	end
end

local function placeOwn(y: number)
	ownY = y
	if own then
		PitGeometry.move(own :: Model, pit, y)
	end
end

-- The server's resting floor, made glass (and walk-through) for this player while their own floor is below it.
local function setRestGlass(on: boolean)
	if restGlass == on then
		return
	end
	local gameWorld = Workspace:FindFirstChild("GameWorld")
	local rest = gameWorld and gameWorld:FindFirstChild("RestFloor")
	if not rest then
		return
	end
	restGlass = on
	for _, d in rest:GetDescendants() do
		if d:IsA("BasePart") then
			if on then
				if not restSaved[d] then
					restSaved[d] = { transparency = d.Transparency, collide = d.CanCollide }
				end
				d.Transparency = math.max(d.Transparency, F.glassTransparency)
				d.CanCollide = false
			else
				local saved = restSaved[d]
				if saved then
					d.Transparency = saved.transparency
					d.CanCollide = saved.collide
				end
			end
		end
	end
	if not on then
		table.clear(restSaved)
	end
end

local function newGlass(): Glass
	local glassLook = { color = Color3.fromRGB(200, 200, 200), transparency = F.glassTransparency, collide = false }
	local disc = PitGeometry.floor(folder, pit, "OtherFloor", 0, 1, glassLook, P.floorInset, P.edgeRing)
	local edge = PitGeometry.edgeRing(folder, pit, "OtherFloorEdge", 0, F.edgeWidth, F.edgeThickness, {
		color = rgb(F.edgeColor),
		transparency = F.edgeTransparency,
		collide = false,
	}, P.floorInset)
	local g: Glass = { disc = disc, edge = edge, y = 0, userId = nil }
	return g
end

local function showGlass(g: Glass, y: number?, colour: Color3?)
	local visible = y ~= nil
	for _, model in { g.disc, g.edge } do
		model.Parent = if visible then folder else nil
	end
	if y then
		if math.abs(g.y - y) > 1e-3 then
			g.y = y
			PitGeometry.move(g.disc, pit, y)
			PitGeometry.move(g.edge, pit, y + 0.05)
		end
		if colour then
			for _, d in g.disc:GetDescendants() do
				if d:IsA("BasePart") then
					d.Color = colour
				end
			end
		end
	end
end

-- Other divers' floors: the nearest above yours, at most Floors.maxOthers, within Floors.drawAboveStuds.
local function updateGlass(dt: number)
	local mine = if mode == "hidden" then World.restY() else ownY
	local wanted: { { userId: number, y: number, depth: number } } = {}
	for _, other in Players:GetPlayers() do
		if other ~= player and other:GetAttribute("Diving") == true and other:GetAttribute("Charging") ~= true then
			local depth = other:GetAttribute("Depth")
			if type(depth) == "number" then
				local y = World.y(depth)
				if y > mine + 0.5 and y - mine <= F.drawAboveStuds and depth > 0.5 then
					table.insert(wanted, { userId = other.UserId, y = y, depth = depth })
				end
			end
		end
	end
	table.sort(wanted, function(a, b)
		return a.y < b.y -- nearest above first
	end)
	for i, g in glass do
		local w = wanted[i]
		if w then
			-- glide toward the diver's depth as they dig, but jump on a ride or a new diver
			local y = if g.userId == w.userId and math.abs(g.y - w.y) < F.snapStuds then g.y + math.clamp(w.y - g.y, -F.followSpeed * dt, F.followSpeed * dt) else w.y
			g.userId = w.userId
			showGlass(g, y, rgb(biomeAt(w.depth).color))
		else
			g.userId = nil
			showGlass(g, nil)
		end
	end
end

-- A diver who fell through their floor (a hitch, streaming) is put back on it.
local function keepOnFloor()
	local root = rootPart()
	if not root or mode == "hidden" then
		return
	end
	local fell = root.Position.Y < ownY - P.diverDrop
	-- off the side of V3's smaller floor (past its invisible wall somehow) and dropping
	local offSmall = FloorLooks.keepRadius(look) ~= nil and root.Position.Y < ownY - 2 and clampToFloor(root.Position) ~= root.Position
	if fell or offSmall then
		local character = player.Character
		if character then
			local at = clampToFloor(root.Position)
			character:PivotTo(CFrame.new(at.X, ownY + 3, at.Z) * root.CFrame.Rotation)
			root.AssemblyLinearVelocity = Vector3.zero
		end
	end
end

local function frame(dt: number)
	if mode == "follow" then
		local depth = player:GetAttribute("Depth")
		if type(depth) == "number" then
			local goal = World.y(depth)
			local gap = goal - ownY
			if math.abs(gap) > F.snapStuds then
				placeOwn(goal)
			elseif math.abs(gap) > 1e-3 then
				placeOwn(ownY + math.clamp(gap, -F.followSpeed * dt, F.followSpeed * dt))
			end
			paintOwn(depth)
		end
	end
	setRestGlass(mode ~= "hidden" and ownY < World.restY() - 0.5)
	fitShade()
	-- the ground follows your floor (hidden while riding: it would refit every frame, and the camera is moving)
	if ground then
		local showing = mode ~= "hidden" and mode ~= "ride"
		GroundFill.show(ground, showing)
		if showing and math.abs(ownY - ground.y) >= GameConfig.GroundFill.refitStuds then
			GroundFill.fit(ground, ownY)
		end
	end
	updateGlass(dt)
	keepOnFloor()
end

---------------------------------------------------------------------------
-- API (DiveController)
---------------------------------------------------------------------------

-- Shows your floor at the resting floor's height, holding still: the server's Depth can jump at the strike before
-- the ride starts, so following starts only with Follow() or at the end of Ride().
function FloorController.Begin()
	placeOwn(World.y(0))
	colourIndex = 0
	paintOwn(0)
	setOwnVisible(true)
	mode = "hold"
	-- V3's floor is smaller than the pit: step onto it before it starts to sink
	local root = rootPart()
	local character = player.Character
	if root and character and FloorLooks.keepRadius(look) then
		local at = clampToFloor(root.Position)
		if at ~= root.Position then
			character:PivotTo(CFrame.new(at) * root.CFrame.Rotation)
		end
	end
end

-- Your floor follows the server's Depth from now on.
function FloorController.Follow()
	if mode ~= "hidden" then
		mode = "follow"
	end
end

-- Hides your floor (the dive is over and you are back on the resting floor).
function FloorController.Finish()
	mode = "hidden"
	setOwnVisible(false)
	FloorController.SetLookOverride(nil)
	setRestGlass(false)
	FloorController.ClearDens()
end

-- Carries your floor, and you on it, to `depth` over `seconds` (eased). Yields until it arrives, then follows the
-- server's Depth (or holds still with then = "hold": the ride up, whose Depth resets only after it). With reduced
-- motion it is a cut. Returns false if the character went away on the way.
function FloorController.Ride(depth: number, seconds: number, after: string?): boolean
	local character = player.Character
	local root = rootPart()
	if not character or not root then
		return false
	end
	rideToken += 1
	local mine = rideToken
	mode = "ride"
	local fromY, toY = ownY, World.y(depth)
	local lift = math.max(root.Position.Y - fromY, 3) -- how high the root stands above the floor's top
	-- inside the pit: a ride goes straight down, so it must start over the floor (the server checks the pit too)
	local x, z = root.Position.X, root.Position.Z
	if not PitGeometry.inside(pit, root.Position, P.edgeMargin + 2) then
		x, z = pit.centre.X, pit.centre.Z
	end
	local kept = clampToFloor(Vector3.new(x, 0, z))
	x, z = kept.X, kept.Z
	local rotation = root.CFrame.Rotation
	local length = if GuiService.ReducedMotionEnabled then 0 else math.max(seconds, 0)
	local started = os.clock()
	while character.Parent and rideToken == mine do
		local alpha = if length > 0 then math.clamp((os.clock() - started) / length, 0, 1) else 1
		local eased = alpha * alpha * (3 - 2 * alpha) -- smoothstep
		local y = fromY + (toY - fromY) * eased
		placeOwn(y)
		paintOwn(World.info().restY - y)
		character:PivotTo(CFrame.new(x, y + lift, z) * rotation)
		root.AssemblyLinearVelocity = Vector3.zero
		if alpha >= 1 then
			break
		end
		RunService.RenderStepped:Wait()
	end
	local arrived = character.Parent ~= nil and rideToken == mine
	if mode == "ride" and rideToken == mine then
		mode = after or "follow"
	end
	return arrived
end

-- The parts of your floor (for the reveal, which hides them while its camera passes under the floor).
function FloorController.OwnFloor(): { Instance }
	return if own then { own :: Model } else {}
end

-- The top of your floor (world Y).
function FloorController.FloorY(): number
	return ownY
end

-- Your floor's look (V0..V3): the shovel drop's ending B lands on a floor in the same look, so the cut to yours is
-- seamless.
function FloorController.Look(): string
	return look
end

-- Builds your floor in `override` (V0..V3) until Finish(), whatever look is chosen; nil goes back to the chosen one.
-- The shovel drop's ending B (a dirt floor, V1).
function FloorController.SetLookOverride(override: string?)
	overrideLook = if override and table.find(FloorLooks.NAMES, override) then override else nil
	local wanted = overrideLook or chosenLook
	if wanted ~= look and folder then
		look = wanted
		buildOwn()
		FloorController.Changed:Fire(look)
	end
end

-- A den opening in your floor at your feet. Returns where the animal comes out.
function FloorController.ShowDen(index: number, rarityColour: Color3): Vector3
	FloorController.RemoveDen(index)
	local root = rootPart()
	local x = if root then root.Position.X else pit.centre.X
	local z = if root then root.Position.Z else pit.centre.Z
	-- a step in front of the character, so the animal comes out where the camera looks
	if root then
		local ahead = root.CFrame.LookVector * Vector3.new(1, 0, 1)
		if ahead.Magnitude > 1e-3 then
			x += ahead.Unit.X * 3
			z += ahead.Unit.Z * 3
		end
	end
	local base = Color3.fromRGB(110, 90, 70)
	local row = biomeAt(math.max(World.info().restY - ownY, 0))
	if row then
		base = rgb(row.color):Lerp(Color3.new(0, 0, 0), 0.3)
	end
	local model = Instance.new("Model")
	model.Name = `Den{index}`
	local function block(name: string, size: Vector3, cf: CFrame, colour: Color3, material: Enum.Material)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Size = size
		p.CFrame = cf
		p.Color = colour
		p.Material = material
		p.Parent = model
	end
	local top = ownY
	block("Mound", Vector3.new(5, 1.2, 5), CFrame.new(x, top + 0.6, z), base, Enum.Material.Plastic)
	block("Hole", Vector3.new(2.6, 0.2, 2.6), CFrame.new(x, top + 1.25, z), Color3.fromRGB(24, 18, 16), Enum.Material.SmoothPlastic)
	for i = 0, 3 do
		local a = math.rad(i * 90)
		local offset = Vector3.new(math.sin(a), 0, math.cos(a)) * 2.7
		local size = if i % 2 == 0 then Vector3.new(5.6, 0.3, 0.3) else Vector3.new(0.3, 0.3, 5.6)
		block("Rim", size, CFrame.new(x + offset.X, top + 0.15, z + offset.Z), rarityColour, Enum.Material.Neon)
	end
	model.Parent = folder
	local at = Vector3.new(x, top + 1.3, z)
	dens[index] = { model = model, at = at }
	return at
end

-- Removes a den's mound. Returns where it was.
function FloorController.RemoveDen(index: number): Vector3?
	local den = dens[index]
	if not den then
		return nil
	end
	dens[index] = nil
	den.model:Destroy()
	return den.at
end

function FloorController.ClearDens()
	for index in dens do
		FloorController.RemoveDen(index)
	end
end

function FloorController.Start()
	local newFolder = Instance.new("Folder")
	newFolder.Name = "FloorsLocal"
	newFolder.Parent = Workspace
	folder = newFolder
	pit = World.pit()
	local chosen = ReplicatedStorage:GetAttribute("FloorLook")
	chosenLook = if type(chosen) == "string" and table.find(FloorLooks.NAMES, chosen) then chosen else GameConfig.FloorLooks.use
	look = chosenLook
	ownY = World.restY()
	buildOwn()
	local function placeCap()
		if cap then
			cap:Destroy()
			cap = nil
		end
		-- the stand-in cap only while the world has no floor of its own under the deepest biome (WorldMap publishes it)
		if GroundFill.enabled() and type(ReplicatedStorage:GetAttribute("WorldBottomCap")) ~= "number" then
			local rows = World.rows()
			cap = GroundFill.cap(folder, pit, World.y(rows[#rows].to))
		end
	end
	placeCap()
	ReplicatedStorage:GetAttributeChangedSignal("WorldBottomCap"):Connect(placeCap)
	ReplicatedStorage:GetAttributeChangedSignal("GroundFill"):Connect(function()
		buildOwn()
		placeCap()
	end)
	-- The test switch (DevTools "FloorLook"): rebuild in the new look where the floor is now.
	ReplicatedStorage:GetAttributeChangedSignal("FloorLook"):Connect(function()
		local next = ReplicatedStorage:GetAttribute("FloorLook")
		if type(next) == "string" and table.find(FloorLooks.NAMES, next) then
			chosenLook = next
			if not overrideLook and next ~= look then
				look = next
				buildOwn()
				FloorController.Changed:Fire(look)
			end
		end
	end)
	for _ = 1, F.maxOthers do
		local g = newGlass()
		showGlass(g, nil)
		table.insert(glass, g)
	end
	-- The dive ending (the ride up is DiveController's) or the character going away: back to the resting floor.
	player:GetAttributeChangedSignal("Diving"):Connect(function()
		if player:GetAttribute("Diving") ~= true and mode ~= "hidden" then
			FloorController.Finish()
		end
	end)
	RunService.RenderStepped:Connect(frame)
end

return FloorController
