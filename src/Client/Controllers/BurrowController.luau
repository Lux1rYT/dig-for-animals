--!strict
-- Dig for Animals: BurrowController (client, greybox)
-- Install: StarterPlayerScripts/Client/Controllers/BurrowController (ModuleScript)
--
-- Draws every player's burrow as rooms in the cliff cutaway, beside their
-- shaft, from the lists the server pushes. The server sends plain data (uid,
-- species, traits); the room panels, the animal blocks and their pacing exist
-- only on this client. Also shows the keep/release choice for haul animals
-- that did not fit.
-- Layout (Phase 3): one row per strip of cliff. Showpieces (the big rare animals) stand in tall halls, two to a
-- row, above the galleries, where every other animal has a lane of its own.
-- Status: run in Studio (Phase 1; on screen 2026-11-26: the burrow labels, the burrow-full panel, a swap and the 45 s expiry); halls reviewed, not run. Not run either: a real burrow of 3+ rooms, two players.
-- Fixes of 2026-11-26, run in Studio that evening: the countdown from the server's deadline (31 s down to 1 s, "1 of 3"), "Time's up" with a running total (three at once: +2.7K, the coins matched), the server's let-go price (+900; the Let go row paid its +150), an entry kept after a failed choice (a stale swap row after a scripted release), the list scrolling (8 rows added by script). A new dive is refused on the server while the panel waits (DiveService "Held"), so the panel no longer meets a dive. Not seen: phones.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local Feedback = require(Shared:WaitForChild("Feedback"))
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local IncomeMath = require(GameShared:WaitForChild("Pure"):WaitForChild("IncomeMath"))
local Ui = require(script.Parent.Ui)
local World = require(script.Parent.World)
local HudController = require(script.Parent.HudController)
local AnimalModels = require(script.Parent.AnimalModels)
local ArtConfig = require(GameShared:WaitForChild("ArtConfig")) :: any

local R = ArtConfig.Rooms
local HELD = ArtConfig.Held
local ROOM_W, ROOM_H = R.width, R.height
local PER_ROW = R.perRow
local WALK = 1.6 -- studs per second

-- lane = this animal's lane centre, in studs from the strip centre; offset = where it is inside its lane.
type Entry = { part: BasePart, full: Vector3, row: number, lane: number, laneWidth: number, offset: number, dir: number, model: boolean, phase: number, show: boolean }
type Row = { hall: boolean, centreY: number, height: number }
type Burrow = { rooms: { Part }, rows: { Row }, signature: string, animals: { [string]: Entry } }

local BurrowController = {}

local player = Players.LocalPlayer
local folder: Folder
local burrows: { [number]: Burrow } = {}
local ownList: { any } = {}
local heldQueue: { any } = {}
local heldPanel: Frame
local heldTitle: TextLabel
local heldTimer: TextLabel
local heldList: ScrollingFrame
local resolving = false -- a Burrow.ResolveOverflow request is in flight: the panel stays hidden until it answers
-- Animals let go at the deadline while the "Time's up" banner still shows: one banner keeps a running total, because
-- every held animal of one haul expires in the same moment and a later banner would replace the earlier ones.
local expiredCount, expiredCoins, expiredUntil = 0, 0, 0
local rng = Random.new()

local function stripCentreX(x: number): number
	return x + World.shaftSize / 2 + R.fromShaft + ROOM_W / 2
end

-- Rows from the top down: halls for the showpieces, then galleries for everything else. There are always enough
-- galleries to show the room the player still has.
local function planRows(rooms: number, shows: number, normals: number): { Row }
	local perRoom = GameConfig.Burrow.animalsPerRoom
	local hallRows = math.ceil(shows / R.hallPerRow)
	local galleryRows = math.max(math.ceil(normals / perRoom), math.ceil((rooms * perRoom - shows) / perRoom), 0)
	local rows: { Row } = {}
	local top = R.fromTop - ROOM_H / 2 -- studs below the surface
	for index = 1, hallRows + galleryRows do
		local hall = index <= hallRows
		local height = if hall then R.hallHeight else ROOM_H
		table.insert(rows, { hall = hall, height = height, centreY = World.surfaceY - top - height / 2 })
		top += height + R.gapY
	end
	return rows
end

-- A warm hollow in the cliff face (colour, not lights: dozens of rooms would blow the phone light budget) with a
-- studded floor and a brick frame. Halls are darker with a gold frame, so a showpiece has a stage.
local function buildRoom(x: number, row: Row, index: number): Part
	local centre = Vector3.new(stripCentreX(x), row.centreY, -0.4)
	local height = row.height
	local wall = if row.hall then Ui.rgb(R.hall.wall) else Color3.fromRGB(196, 146, 98)
	local frame = if row.hall then Ui.rgb(R.hall.trim) else Color3.fromRGB(120, 84, 56)
	local floor = if row.hall then Ui.rgb(R.hall.floor) else Color3.fromRGB(110, 160, 80)
	local panel = Instance.new("Part")
	panel.Name = `Row{index}`
	panel.Anchored = true
	panel.CanCollide = false
	panel.CanQuery = false
	panel.CanTouch = false
	panel.CastShadow = false
	panel.Size = Vector3.new(ROOM_W, height, 0.4)
	panel.Color = wall
	panel.Material = Enum.Material.Plastic
	panel.FrontSurface = Enum.SurfaceType.Studs
	panel.Position = centre
	local function trim(size: Vector3, offset: Vector3, colour: Color3)
		local t = Instance.new("Part")
		t.Anchored = true
		t.CanCollide = false
		t.CanQuery = false
		t.CanTouch = false
		t.CastShadow = false
		t.Size = size
		t.Color = colour
		t.Material = Enum.Material.Plastic
		t.TopSurface = Enum.SurfaceType.Studs
		t.FrontSurface = Enum.SurfaceType.Studs
		t.Position = centre + offset
		t.Parent = panel
	end
	trim(Vector3.new(ROOM_W, 0.8, 2), Vector3.new(0, -height / 2 + 0.4, -1), floor)
	trim(Vector3.new(ROOM_W + 1, 0.8, 1), Vector3.new(0, height / 2 + 0.4, -0.5), frame) -- lintel
	trim(Vector3.new(0.8, height, 1), Vector3.new(-ROOM_W / 2 - 0.1, 0, -0.5), frame)
	trim(Vector3.new(0.8, height, 1), Vector3.new(ROOM_W / 2 + 0.1, 0, -0.5), frame)
	panel.Parent = folder
	return panel
end

-- Shrinks an animal that is too big for its lane or its row (never enlarges), and keeps its label above its head.
local function fit(entry: Entry, laneWidth: number, rowHeight: number)
	local full = entry.full
	local width = if entry.show then full.X else math.max(full.X, full.Z)
	local scale = math.min(1, (laneWidth - 2 * R.laneMargin) / width, (rowHeight - 1.4) / full.Y)
	entry.part.Size = full * scale
	local label = entry.part:FindFirstChild("Label")
	if label and label:IsA("BillboardGui") then
		label.StudsOffset = Vector3.new(0, entry.part.Size.Y / 2 + 1.3, 0)
	end
end

local function rarityRank(rarity: string): number
	return table.find(GameConfig.RarityOrder, rarity) or 1
end

local function apply(plot: number, userId: number, rooms: number, list: { any })
	local x = World.plotX(plot)
	if not x then
		return
	end
	local burrow = burrows[plot]
	if not burrow then
		burrow = { rooms = {}, rows = {}, signature = "", animals = {} }
		burrows[plot] = burrow
	end
	local shows, normals = {}, {}
	for _, item in list do
		table.insert(if AnimalModels.isShowpiece(item.a) then shows else normals, item)
	end
	-- Rows: rebuilt only when their pattern changes (a new room, or a first showpiece).
	local rows = planRows(rooms, #shows, #normals)
	local pattern = {}
	for _, row in rows do
		table.insert(pattern, if row.hall then "H" else "G")
	end
	local signature = table.concat(pattern)
	if signature ~= burrow.signature then
		for _, panel in burrow.rooms do
			panel:Destroy()
		end
		burrow.rooms = {}
		for index, row in rows do
			burrow.rooms[index] = buildRoom(x, row, index)
		end
		burrow.signature = signature
	end
	burrow.rows = rows
	-- Animals.
	local wanted: { [string]: boolean } = {}
	for _, item in list do
		wanted[item.uid] = true
	end
	for uid, entry in burrow.animals do
		if not wanted[uid] then
			entry.part:Destroy()
			burrow.animals[uid] = nil
		end
	end
	for _, item in list do
		local animal = GameConfig.Animals[item.a]
		if animal and not burrow.animals[item.uid] then
			-- The model when there is one; a plain cube until then.
			local modelled = AnimalModels.make(item.a, item.m, item.s)
			local part: BasePart
			if modelled then
				part = modelled
			else
				local size = 1.6 + 0.3 * rarityRank(animal.rarity)
				local cube = Instance.new("Part")
				cube.Anchored = true
				cube.CanCollide = false
				cube.CanQuery = false
				cube.CanTouch = false
				cube.Size = Vector3.new(size, size, size)
				cube.Color = Ui.rgb(animal.color)
				cube.Material = Enum.Material.SmoothPlastic
				AnimalModels.tint(cube, item.m)
				part = cube
			end
			part.Name = item.a
			part.Parent = folder
			-- Rarity must show without reading: Rare and above stand in a soft halo of their rarity colour.
			local rank = rarityRank(animal.rarity)
			if rank >= R.haloFrom then
				local span = math.max(part.Size.X, part.Size.Y, part.Size.Z) * (R.haloScale + 0.05 * rank)
				local halo = Ui.make("BillboardGui", { Name = "Halo", Size = UDim2.fromScale(span, span), LightInfluence = 0, MaxDistance = 400, Adornee = part }, part)
				local disc = Ui.make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Ui.rgb(GameConfig.Rarities[animal.rarity].color), BackgroundTransparency = R.haloTransparency }, halo)
				Ui.corner(disc, 0.5)
				Ui.make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.6, 0.35), NumberSequenceKeypoint.new(1, 1) }), Rotation = 90 }, disc)
			end
			local gui = Ui.make("BillboardGui", { Name = "Label", Size = UDim2.fromOffset(150, 40), StudsOffset = Vector3.new(0, part.Size.Y / 2 + 1.3, 0), MaxDistance = R.labelDistance, Adornee = part }, part)
			Ui.label({ Size = UDim2.fromScale(1, 0.55), Text = HudController.DisplayName(item.a, item.m, item.s), TextColor3 = Ui.rgb(GameConfig.Rarities[animal.rarity].color) }, gui)
			Ui.label({ Size = UDim2.fromScale(1, 0.45), Position = UDim2.fromScale(0, 0.55), Text = `+{Ui.number(HudController.Income(item.a, item.m, item.s))}/s`, TextColor3 = Color3.fromRGB(150, 235, 150) }, gui)
			burrow.animals[item.uid] = {
				part = part, full = part.Size, row = 0, lane = 0, laneWidth = ROOM_W, offset = rng:NextNumber(-0.5, 0.5),
				dir = if rng:NextNumber() < 0.5 then -1 else 1, model = modelled ~= nil, phase = rng:NextNumber(0, 6),
				show = AnimalModels.isShowpiece(item.a),
			}
		end
	end
	-- Every animal has its own lane, recomputed on each change so a release never leaves two in one lane.
	local hallRows = 0
	for _, row in rows do
		if row.hall then
			hallRows += 1
		end
	end
	local function place(items: { any }, firstRow: number, perRow: number)
		for position, item in items do
			local entry = burrow.animals[item.uid]
			local rowIndex = math.min(firstRow + math.floor((position - 1) / perRow), #rows)
			local row = rows[rowIndex]
			if entry and row then
				local laneWidth = ROOM_W / perRow
				entry.row = rowIndex
				entry.laneWidth = laneWidth
				entry.lane = (((position - 1) % perRow) + 0.5) * laneWidth - ROOM_W / 2
				fit(entry, laneWidth, row.height)
			end
		end
	end
	place(shows, 1, R.hallPerRow)
	place(normals, hallRows + 1, GameConfig.Burrow.animalsPerRoom)
	if userId == player.UserId then
		ownList = list
	end
end

---------------------------------------------------------------------------
-- Haul animals that did not fit: keep one by releasing another, or let it go
---------------------------------------------------------------------------

local showNextHeld: () -> ()

local function hideHeld()
	heldPanel.Visible = false
	for _, child in heldList:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

-- Seconds until the server lets this animal go (its expiresAt is server time), or nil from an older server.
local function secondsLeft(entry: any): number?
	if type(entry.expiresAt) ~= "number" then
		return nil
	end
	return math.max(0, math.ceil(entry.expiresAt - Workspace:GetServerTimeNow()))
end

-- The countdown line under the title. Only its text changes, so the choice buttons never rebuild under a click.
local function refreshTimer()
	local current = heldQueue[1]
	if not heldPanel.Visible or not current then
		return
	end
	local left = secondsLeft(current)
	local more = if #heldQueue > 1 then `1 of {#heldQueue}` else nil
	local text = if left then `{left} s to choose{if more then "  -  " .. more else ""}` else (more or "")
	if heldTimer.Text ~= text then
		heldTimer.Text = text
	end
	local warn = left ~= nil and left <= HELD.warnFrom
	heldTimer.TextColor3 = Ui.rgb(if warn then HELD.warnColor else HELD.timerColor)
end

showNextHeld = function()
	hideHeld()
	local current = heldQueue[1]
	if not current or resolving then
		return
	end
	local name = HudController.DisplayName(current.species, current.mutation, current.size)
	local income = HudController.Income(current.species, current.mutation, current.size)
	heldTitle.Text = `Burrow full! Keep the {name}  (+{Ui.number(income)}/s)?`
	local function choice(text: string, color: Color3, uid: string?)
		local button = Ui.button({ Size = UDim2.new(1, 0, 0, HELD.rowHeight), Text = text, TextScaled = false, TextSize = HELD.textSize, BackgroundColor3 = color, ZIndex = 13 }, heldList)
		button.Activated:Connect(function()
			if resolving then
				return
			end
			resolving = true
			hideHeld()
			local result = Net.Request("Burrow.ResolveOverflow", current.heldId, uid)
			resolving = false
			-- Drop the entry only on a definite answer. After any other failure it stays and the panel comes back,
			-- so the player can choose again (it used to vanish while the server still held the animal, bug 21).
			if result.ok or result.code == "NoHeld" then
				local at = table.find(heldQueue, current)
				if at then
					table.remove(heldQueue, at)
				end
			else
				Feedback.Show("Burrow", Feedback.Text(result.code))
			end
			showNextHeld()
		end)
	end
	-- What letting it go pays comes from the server (no rebirth multiplier, unlike income); older servers: estimate.
	local letGo = if type(current.letGoCoins) == "number"
		then current.letGoCoins
		else IncomeMath.releaseCoins(income, GameConfig.Economy.releaseCoinsPerIncome)
	choice(`Let the {name} go  (+{Ui.number(letGo)} coins)`, Color3.fromRGB(170, 70, 70), nil)
	for _, item in ownList do
		if GameConfig.Animals[item.a] then
			choice(`Swap out {HudController.DisplayName(item.a, item.m, item.s)}  (+{Ui.number(HudController.Income(item.a, item.m, item.s))}/s)`, Color3.fromRGB(60, 120, 90), item.uid)
		end
	end
	heldList.CanvasPosition = Vector2.zero -- the "Let go" row first
	heldPanel.Visible = true
	refreshTimer()
end

-- Called with a dive's haul: entries that carry a heldId did not fit.
function BurrowController.OfferHeld(haul: { any })
	for _, entry in haul do
		if entry.heldId then
			table.insert(heldQueue, entry)
		end
	end
	if not heldPanel.Visible then
		showNextHeld()
	end
end

function BurrowController.Start()
	local newFolder = Instance.new("Folder")
	newFolder.Name = "BurrowLocal"
	newFolder.Parent = Workspace
	folder = newFolder

	local gui = Ui.screen("Burrow", 4)
	heldPanel = Ui.make("Frame", {
		Name = "Held",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.52),
		Size = UDim2.fromScale(0.42, 0.52),
		BackgroundColor3 = Color3.fromRGB(20, 30, 45),
		BackgroundTransparency = 0.05,
		Visible = false,
		Active = true, -- a click on the panel is not a dig
		ZIndex = 12,
	}, gui)
	Ui.corner(heldPanel, 0.05)
	heldTitle = Ui.label({ Size = UDim2.fromScale(0.9, 0.11), Position = UDim2.fromScale(0.05, 0.03), ZIndex = 13 }, heldPanel)
	-- No outline: on a phone this line is only about 12 px tall and the 2 px outline would blur its digits (vault:
	-- UIStroke on Text); light text on the dark panel reads without one.
	heldTimer = Ui.label({ Size = UDim2.fromScale(0.9, 0.075), Position = UDim2.fromScale(0.05, 0.145), ZIndex = 13, TextStrokeTransparency = 1 }, heldPanel)
	-- A scrolling list: with 3 or more rooms the swap rows ran out of the panel (bug 19).
	heldList = Ui.make("ScrollingFrame", {
		Position = UDim2.fromScale(0.05, 0.235),
		Size = UDim2.fromScale(0.9, 0.735),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
		ScrollBarThickness = HELD.scrollBar,
		ZIndex = 13,
	}, heldPanel)
	Ui.make("UIListLayout", { Padding = UDim.new(0, HELD.rowGap), SortOrder = Enum.SortOrder.LayoutOrder }, heldList)

	Net.On("Burrow.Changed", apply)
	-- The server let a waiting animal go for coins at the deadline: say so (it used to vanish without a word).
	Net.On("Burrow.HeldExpired", function(heldId: string, coins: number?)
		local name: string? = nil
		for position, entry in heldQueue do
			if entry.heldId == heldId then
				name = HudController.DisplayName(entry.species, entry.mutation, entry.size)
				table.remove(heldQueue, position)
				break
			end
		end
		local paid = if type(coins) == "number" then coins else 0
		if name or paid > 0 then
			local now = os.clock()
			if now >= expiredUntil then
				expiredCount, expiredCoins = 0, 0
			end
			expiredCount += 1
			expiredCoins += paid
			expiredUntil = now + HELD.expiredBannerSeconds
			local text = if expiredCount > 1 then `Time's up! {expiredCount} animals were let go: +{Ui.number(expiredCoins)} coins`
				elseif name then `Time's up! The {name} was let go: +{Ui.number(paid)} coins`
				else `Time's up! An animal that did not fit was let go: +{Ui.number(paid)} coins`
			HudController.Banner(text, Ui.rgb(HELD.expiredColor), HELD.expiredBannerSeconds)
		end
		showNextHeld()
	end)
	local nextTimer = 0
	RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if now >= nextTimer then
			nextTimer = now + HELD.refreshSeconds
			refreshTimer()
		end
	end)
	task.spawn(function()
		if World.wait(30) then
			local result = Net.Request("Burrow.Snapshot")
			if result.ok then
				for _, burrow in result.data do
					apply(burrow.plot, burrow.userId, burrow.rooms, burrow.animals)
				end
			end
		end
	end)

	RunService.Heartbeat:Connect(function(dt: number)
		for plot, burrow in burrows do
			local x = World.plotX(plot)
			if x then
				for _, entry in burrow.animals do
					local row = burrow.rows[entry.row]
					if row then
						local centreX = stripCentreX(x) + entry.lane
						local floorY = row.centreY - row.height / 2 + 0.8 + entry.part.Size.Y / 2
						local A = ArtConfig.Animals
						if entry.show then
							-- A showpiece stands facing out of the cliff and breathes.
							local bob = math.sin((os.clock() + entry.phase) * 1.6) * A.breathe
							entry.part.CFrame = CFrame.new(centreX, floorY + bob, -1.6 - entry.part.Size.Z * 0.35) * AnimalModels.facing(Vector3.new(0, 0, -1))
						else
							entry.offset += entry.dir * WALK * dt
							local reach = math.max(entry.part.Size.X, entry.part.Size.Z) / 2
							local limit = math.max(entry.laneWidth / 2 - reach - R.laneMargin, 0)
							if entry.offset > limit then
								entry.offset, entry.dir = limit, -1
							elseif entry.offset < -limit then
								entry.offset, entry.dir = -limit, 1
							end
							if entry.model then
								-- A little hop as it walks, turned part-way toward the viewer so the face shows.
								local hop = math.abs(math.sin((os.clock() + entry.phase) * math.pi * A.hopsPerSecond)) * A.hopHeight
								local heading = Vector3.new(entry.dir * (1 - A.towardViewer), 0, -A.towardViewer)
								entry.part.CFrame = CFrame.new(centreX + entry.offset, floorY + hop, -1.6 - entry.part.Size.Z * 0.25) * AnimalModels.facing(heading)
							else
								entry.part.Position = Vector3.new(centreX + entry.offset, floorY - 0.8, -1.4)
							end
						end
					end
				end
			end
		end
	end)
end

return BurrowController
