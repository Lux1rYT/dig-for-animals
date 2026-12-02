--!strict
-- Dig for Animals: ShaftController (client, greybox)
-- Install: StarterPlayerScripts/Client/Controllers/ShaftController (ModuleScript)
--
-- Draws what changes in the shafts. The cliff itself is static and built by
-- the server; the DIRT is not a server object at all. For every plot this
-- client keeps one local "plug" part that fills the shaft from the bottom up
-- to that plot owner's replicated Depth, and moves it smoothly as the number
-- changes. Digging therefore costs the network one number per swing, and a
-- dive ending "resets the shaft" by Depth going back to 0.
-- Also local: a name-and-depth marker over every diver, a Personal Record
-- line per shaft, the dens of the local player's own dive, and dig debris
-- (its pool is only built while ArtConfig.DigFx.debris is on; it is off).
-- Status: Phase 1-3 parts run in Studio, and on screen 2026-11-26 the Q18 ride snap, the Record and Dig Limit lines and the last-den check; the debris switch run only while off.
-- Fixes of 2026-11-26, run in Studio that evening: at 300 m the Record rod draws across the Dig Limit bar and both labels stay clear of the cliff with the camera turned 8 degrees either way (scripted camera at the dive distance). Not seen from the viewing deck.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local GameConfig = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("GameConfig")) :: any
local Ui = require(script.Parent.Ui)
local World = require(script.Parent.World)
local ArtConfig = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("ArtConfig")) :: any

local S = ArtConfig.Shaft
local DEBRIS = 14 -- pooled debris parts
local SOIL = Color3.fromRGB(95, 70, 50)

type Shaft = { plugs: { Part }, shown: number, marker: BillboardGui, markerText: TextLabel, record: Part, recordText: TextLabel, limit: Part, limitText: TextLabel }
type DenVisual = { part: Part, gui: BillboardGui }

local ShaftController = {}

local player = Players.LocalPlayer
local folder: Folder
local shafts: { [number]: Shaft } = {}
local dens: { [number]: DenVisual } = {}
local debris: { Part } = {}
local debrisNext = 1
local rng = Random.new()

local function localPart(name: string, size: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.CanQuery = false
	part.CanTouch = false
	return part
end

local function ensureShaft(index: number): Shaft?
	local existing = shafts[index]
	if existing then
		return existing
	end
	local x = World.plotX(index)
	if not x then
		return nil -- the plot has not streamed in yet
	end
	-- One dirt block per layer, in that layer's colour, so an undug shaft reads
	-- as part of the cliff's cross-section (Phase 3 look, ArtConfig).
	local plugs: { Part } = {}
	for index, layer in GameConfig.Layers do
		local style = ArtConfig.Layers[layer.id]
		local colour = if style then Ui.rgb(style.shades[1]):Lerp(Color3.new(0, 0, 0), 0.15) else SOIL
		local plug = localPart(`Dirt{index}`, Vector3.new(World.shaftSize, GameConfig.Map.layerStuds, World.shaftSize), colour)
		plug.Material = Enum.Material.Plastic
		plug.FrontSurface = Enum.SurfaceType.Studs
		plug.TopSurface = Enum.SurfaceType.Studs
		plug.Position = Vector3.new(x, World.surfaceY - (index - 0.5) * GameConfig.Map.layerStuds, World.shaftZ)
		plug.Parent = folder
		plugs[index] = plug
	end

	local anchor = localPart("Marker", Vector3.new(1, 1, 1), SOIL)
	anchor.Transparency = 1
	anchor.CanCollide = false
	anchor.Parent = folder
	local marker = Ui.make("BillboardGui", { Size = UDim2.fromOffset(220, 30), MaxDistance = 900, Adornee = anchor, Enabled = false }, anchor)
	local markerText = Ui.label({ Size = UDim2.fromScale(1, 1) }, marker)

	local record = localPart("Record", Vector3.new(World.shaftSize + 4, 0.35, 0.35), Color3.fromRGB(255, 220, 90))
	record.Material = Enum.Material.Neon
	record.CanCollide = false
	record.Transparency = 1
	record.Parent = folder
	-- The cliff labels are offset in world space, out of the face toward the viewer (-z): a camera-space offset let a
	-- turned camera push them into the cliff. Seen from the front (looking +z), world -x is screen right.
	local recordGui = Ui.make("BillboardGui", { Size = UDim2.fromOffset(170, 22), StudsOffsetWorldSpace = Vector3.new(-(World.shaftSize / 2 + S.recordLabelGap), 0, -S.labelOut), MaxDistance = S.labelDistance, Adornee = record }, record)
	local recordText = Ui.label({ Size = UDim2.fromScale(1, 1), TextColor3 = Color3.fromRGB(255, 220, 90) }, recordGui)

	-- The Dig Limit line: the floor of the deepest layer the owner's Dig Power has opened (decision Q18).
	local limit = localPart("Limit", Vector3.new(World.shaftSize + 4, S.limit.height, 0.35), Ui.rgb(S.limit.color))
	limit.CanCollide = false
	limit.Transparency = 1
	limit.Parent = folder
	local limitGui = Ui.make("BillboardGui", { Size = UDim2.fromOffset(180, 40), StudsOffsetWorldSpace = Vector3.new(World.shaftSize / 2 + S.limit.labelGap, 0, -S.labelOut), MaxDistance = S.labelDistance, Adornee = limit }, limit)
	local limitText = Ui.label({ Size = UDim2.fromScale(1, 1), TextColor3 = Color3.fromRGB(235, 235, 245) }, limitGui)

	local shaft: Shaft = { plugs = plugs, shown = 0, marker = marker, markerText = markerText, record = record, recordText = recordText, limit = limit, limitText = limitText }
	shafts[index] = shaft
	return shaft
end

local function step(dt: number)
	for index = 1, GameConfig.Map.plotCount do
		local shaft = ensureShaft(index)
		local x = World.plotX(index)
		if shaft and x then
			local owner = World.owner(index)
			local depth = if owner then (owner:GetAttribute("Depth") or 0) else 0
			local target = World.studs(depth)
			-- Move the dirt surface toward the replicated depth. Digging slides it; a
			-- big downward jump (the free ride to a chosen layer) snaps it at once, so
			-- the diver being lowered never meets dirt.
			local gap = target - shaft.shown
			local move = if gap > S.snapStuds then gap else math.clamp(gap, -S.plugSpeed * dt * S.plugUpFactor, S.plugSpeed * dt)
			shaft.shown += move
			-- Each layer's block keeps only the part below the dirt surface.
			local surface = World.surfaceY - shaft.shown
			local step = GameConfig.Map.layerStuds
			for index, plug in shaft.plugs do
				local layerTop = World.surfaceY - (index - 1) * step
				local layerBottom = layerTop - step
				local visibleTop = math.min(layerTop, surface)
				local height = visibleTop - layerBottom
				-- Collision follows visibility: an emptied layer must not stay a solid invisible block (the
				-- ride down passes the diver straight through the layers above the chosen one).
				if height <= 0.05 then
					plug.Transparency = 1
					plug.CanCollide = false
				else
					plug.Transparency = 0
					plug.CanCollide = true
					plug.Size = Vector3.new(World.shaftSize, height, World.shaftSize)
					plug.Position = Vector3.new(x, layerBottom + height / 2, World.shaftZ)
				end
			end

			local diving = owner ~= nil and owner:GetAttribute("Diving") == true
			shaft.marker.Enabled = diving
			if diving and owner then
				(shaft.marker.Adornee :: BasePart).Position = Vector3.new(x, World.surfaceY - shaft.shown + 9, -1.5)
				shaft.markerText.Text = `{owner.DisplayName}  {string.format("%.1f", depth)} m`
			end

			local best = if owner then (owner:GetAttribute("RecordDepth") or 0) else 0
			if best > 0 then
				shaft.record.Transparency = 0.2
				shaft.record.Position = Vector3.new(x, World.y(best), S.recordZ) -- in front of the Dig Limit bar (bug 11)
				shaft.recordText.Text = `Record {best} m`
			else
				shaft.record.Transparency = 1
				shaft.recordText.Text = ""
			end

			local open = if owner then owner:GetAttribute("OpenLayer") else nil
			local nextLayer = if type(open) == "number" then GameConfig.Layers[open + 1] else nil
			if type(open) == "number" and nextLayer and nextLayer.powerRequired then
				local floor = GameConfig.Layers[open].to
				shaft.limit.Transparency = 0
				shaft.limit.Position = Vector3.new(x, World.y(floor), -0.3)
				shaft.limitText.Text = `Dig Limit {floor} m\nNext: {Ui.number(nextLayer.powerRequired)} Dig Power`
			else
				shaft.limit.Transparency = 1
				shaft.limitText.Text = ""
			end
		end
	end
end

---------------------------------------------------------------------------
-- Dens of the local player's own dive
---------------------------------------------------------------------------

-- How many of the local dive's dens are still shown (not coaxed or skipped).
function ShaftController.DensLeft(): number
	local count = 0
	for _ in dens do
		count += 1
	end
	return count
end

function ShaftController.ClearDens()
	for index, visual in dens do
		visual.part:Destroy()
		dens[index] = nil
	end
end

-- list = { { i, d, s, r } }: index, depth in metres, wall side, rarity tier.
function ShaftController.AddDens(list: { any })
	local x = World.plotX(player:GetAttribute("Plot") or 0)
	if not x then
		return
	end
	for _, den in list do
		local rarity = GameConfig.Rarities[den.r]
		local color = if rarity then Ui.rgb(rarity.color) else Color3.new(1, 1, 1)
		local side = if den.s == "L" then -1 else 1
		local part = localPart(`Den{den.i}`, Vector3.new(3, 3, 3), color)
		part.Shape = Enum.PartType.Ball
		part.Material = Enum.Material.Neon
		part.CanCollide = false
		part.Position = Vector3.new(x + side * (World.shaftSize / 2 - 1), World.y(den.d) + 1.5, World.shaftZ)
		part.Parent = folder
		-- The den itself is buried in the dirt until the digger reaches it, so a
		-- glowing spot on the cliff face beside the shaft shows where it waits.
		local spot = localPart("Spot", Vector3.new(2.4, 2.4, 0.4), color)
		spot.Material = Enum.Material.Neon
		spot.CanCollide = false
		spot.Position = Vector3.new(x + side * (World.shaftSize / 2 + 2.2), World.y(den.d) + 1.5, -0.25)
		spot.Parent = part
		local gui = Ui.make("BillboardGui", { Size = UDim2.fromScale(2.2, 2.2), StudsOffsetWorldSpace = Vector3.new(0, 0, -0.4), MaxDistance = 500, Adornee = spot }, spot)
		Ui.label({ Size = UDim2.fromScale(1, 1), Text = "?", TextColor3 = Color3.fromRGB(40, 30, 25), TextStrokeTransparency = 1 }, gui)
		dens[den.i] = { part = part, gui = gui }
	end
end

-- A den that was coaxed or skipped stops glowing.
function ShaftController.RemoveDen(index: number): Vector3?
	local visual = dens[index]
	if visual then
		local at = visual.part.Position
		visual.part:Destroy()
		dens[index] = nil
		return at
	end
	return nil
end

---------------------------------------------------------------------------
-- Dig debris (the "cap block" breaking): local, pooled, cosmetic
---------------------------------------------------------------------------

function ShaftController.Burst(position: Vector3, color: Color3)
	if #debris == 0 then
		return -- the pool is only built while ArtConfig.DigFx.debris is on
	end
	for _ = 1, 5 do
		local part = debris[debrisNext]
		debrisNext = debrisNext % DEBRIS + 1
		part.Color = color:Lerp(Color3.new(0, 0, 0), rng:NextNumber(0, 0.3))
		part.Anchored = false
		part.Position = position + Vector3.new(rng:NextNumber(-3, 3), 0.6, rng:NextNumber(-3, 3))
		part.AssemblyLinearVelocity = Vector3.new(rng:NextNumber(-14, 14), rng:NextNumber(16, 30), rng:NextNumber(-10, 2))
		part.Transparency = 0
		task.delay(0.55, function()
			part.Transparency = 1
			part.Anchored = true
			part.Position = Vector3.new(0, World.bottomY - 60, 0)
		end)
	end
end

function ShaftController.Start()
	local newFolder = Instance.new("Folder")
	newFolder.Name = "ShaftLocal"
	newFolder.Parent = Workspace
	folder = newFolder
	for index = 1, if ArtConfig.DigFx.debris then DEBRIS else 0 do
		local part = localPart("Chunk", Vector3.new(0.9, 0.9, 0.9), SOIL)
		part.CanCollide = false
		part.Transparency = 1
		part.Position = Vector3.new(0, World.bottomY - 60, 0)
		part.Parent = newFolder
		debris[index] = part
	end
	RunService.RenderStepped:Connect(step)
end

return ShaftController
