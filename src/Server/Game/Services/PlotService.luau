--!strict
-- Dig for Animals: PlotService
-- Install: ServerScriptService/Game/Services/PlotService (ModuleScript)
--
-- One plot per player: the world's fenced plots round the hub (WorldMap.Plots, S1 of the game scripting plan). A plot
-- is given on joining, with no claim step (Max, 2026-12-02: phone first), and freed when the player leaves; a server
-- holds as many players as there are plots (MaxPlayers is a game setting). Characters spawn on their plot's spawn pad,
-- facing the pit. The owner sign shows the owner's name ("Unclaimed" when free; the world's text).
-- Fall recovery: dig floors are drawn by each client, so a character far below the resting floor while NOT diving
-- (a late join, a dropped frame, streaming) is put back on its plot.
-- S2 (2026-12-05): the plot's space opens its expansions (SetSpace: the expansion's ropes and stakes go, GameConfig.Plot.
-- expansionAt); clients draw the animals (PlotView) from BurrowService's pushes; WorldMap makes the Boulder Smash pad.
-- S2 status: run in Studio 2026-12-05 (play solo): Space set on the plot, Expansion1's rope and stakes hidden at space 15,
-- Expansion2's kept. Not run: Expansion2 opening, the markers coming back when a player leaves.
-- Fence levels (Max, 2026-12-18, for the launch): SetSpace also puts up the plot's fence level (GearMath.fenceLevel,
-- GameConfig.Plot.fences): level 1 is the template's own fence; level 2 to 6 are clones of ServerStorage.PlotFences.
-- Level<n>, in the template fence's place. The gate is never touched. The plot's FenceLevel attribute says the level to
-- clients; FenceUpgradedAt (server time) is set only when the same owner goes up a level, for the client's build-in
-- (FenceController). Status: reviewed, not run.
-- Status: run in Studio 2026-12-02 (S1 play test in build/DigForAnimalsDev-World.rbxl, play solo: plot 1 given on joining, spawn on its pad, the same after a death). Not run: two or more players,
-- leaving, fall recovery.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Signal = require(ReplicatedStorage:WaitForChild("LihFolk"):WaitForChild("Signal"))
local GameConfig = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("GameConfig")) :: any
local WorldMap = require(script.Parent.WorldMap)
local Funnel = require(script.Parent.Funnel)
local PassService = require(script.Parent.PassService) -- S5: the VIP pass's plot sign
local GearMath = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("Pure"):WaitForChild("GearMath"))

local FREE_TEXT = "Unclaimed" -- the world's own text on a free plot's sign

local PlotService = {}
PlotService.Assigned = Signal.new() -- (player, index)
PlotService.Freed = Signal.new() -- (index, player)

export type Plot = WorldMap.Plot

local plots: { Plot } = {}
local ownerOf: { [number]: Player } = {}
local indexOf: { [Player]: number } = {}
local belowSince: { [Player]: number } = {}
local restY = 0

local function place(player: Player, character: Model)
	local index = indexOf[player]
	if not index then
		return
	end
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if not root then
		return
	end
	-- CharacterAdded can fire before the character is parented to Workspace.
	local deadline = os.clock() + 5
	while not character:IsDescendantOf(Workspace) and os.clock() < deadline do
		task.wait()
	end
	if not character:IsDescendantOf(Workspace) then
		return
	end
	local spawn = plots[index].spawn
	character:PivotTo(spawn)
	-- The engine may finish its own spawn placement after CharacterAdded; check once more.
	task.wait(0.25)
	if character.Parent and (character:GetPivot().Position - spawn.Position).Magnitude > 12 then
		character:PivotTo(spawn)
	end
	Funnel.start(player)
end

local signColour: { [number]: Color3 } = {} -- each sign's own text colour, as built
local function setSign(index: number, text: string, vip: boolean?)
	local label = plots[index].sign
	if label then
		signColour[index] = signColour[index] or label.TextColor3
		local c = GameConfig.Passes.Vip.color
		label.Text = if vip then `VIP {text}` else text
		label.TextColor3 = if vip then Color3.fromRGB(c[1], c[2], c[3]) else signColour[index]
	end
end

-- The expansion markers of a plot: its Expansion<i>Rope and Expansion<i>Stake parts, with their look as built.
local markers: { [number]: { { part: BasePart, transparency: number, collide: boolean, expansion: number } } } = {}

local function markersOf(index: number)
	local list = markers[index]
	if list then
		return list
	end
	list = {}
	for _, d in plots[index].model:GetDescendants() do
		local n = if d:IsA("BasePart") then (string.match(d.Name, "^Expansion(%d+)Rope$") or string.match(d.Name, "^Expansion(%d+)Stake$")) else nil
		if n then
			table.insert(list, { part = d :: BasePart, transparency = (d :: BasePart).Transparency, collide = (d :: BasePart).CanCollide, expansion = tonumber(n) :: number })
		end
	end
	markers[index] = list
	return list
end

local function showExpansions(index: number, open: number)
	for _, m in markersOf(index) do
		local gone = m.expansion <= open
		m.part.Transparency = if gone then 1 else m.transparency
		m.part.CanCollide = if gone then false else m.collide
	end
end

-- Fence levels (2026-12-18). The template's own fence (level 1): the plot's parts tagged Plot.fences.tag, else the parts
-- named FencePost or Fence<Back|Left|Right|Front...> and everything inside a model of such a name; never a Gate part.
local templateFence: { [number]: { { part: BasePart, transparency: number, collide: boolean, query: boolean, faces: { { face: Decal, transparency: number } } } } } = {}
local fenceLevel: { [number]: number } = {} -- the level shown on each plot
local ownerLevel: { [number]: number } = {} -- the level set for the plot's current owner (nil until their first)
local reportedMissing: { [number]: boolean } = {}

local function isFenceName(name: string): boolean
	return name == "FencePost" or string.match(name, "^Fence[BLRF]") ~= nil
end

local function templateFenceOf(index: number)
	local list = templateFence[index]
	if list then
		return list
	end
	list = {}
	local seen: { [BasePart]: boolean } = {}
	local tag = GameConfig.Plot.fences.tag
	local function add(part: BasePart)
		if not seen[part] and not string.match(part.Name, "^Gate") then
			seen[part] = true
			-- its decals and textures too (they draw on a transparent part)
			local faces = {}
			for _, c in part:GetChildren() do
				if c:IsA("Decal") then
					table.insert(faces, { face = c, transparency = c.Transparency })
				end
			end
			table.insert(list, { part = part, transparency = part.Transparency, collide = part.CanCollide, query = part.CanQuery, faces = faces })
		end
	end
	local function addAll(root: Instance)
		if root:IsA("BasePart") then
			add(root)
		end
		for _, d in root:GetDescendants() do
			if d:IsA("BasePart") then
				add(d)
			end
		end
	end
	local model = plots[index].model
	local tagged = false
	for _, d in model:GetDescendants() do
		if CollectionService:HasTag(d, tag) then
			tagged = true
			addAll(d)
		end
	end
	if not tagged then
		for _, d in model:GetDescendants() do
			if isFenceName(d.Name) and (d:IsA("BasePart") or d:IsA("Model") or d:IsA("Folder")) then
				addAll(d)
			end
		end
	end
	templateFence[index] = list
	return list
end

local function showFence(index: number, level: number)
	if fenceLevel[index] == level then
		return
	end
	local plot = plots[index]
	local F = GameConfig.Plot.fences
	local folder = ServerStorage:FindFirstChild(F.folder)
	local source = if level >= 2 and folder then folder:FindFirstChild(`Level{level}`) else nil
	if level >= 2 and not (source and source:IsA("Model")) then
		if not reportedMissing[level] then
			reportedMissing[level] = true
			warn(`[PlotService] no fence model ServerStorage.{F.folder}.Level{level}: the plot keeps its template fence`)
		end
		source = nil
	end
	local old = plot.model:FindFirstChild("FenceLevel")
	if old then
		old:Destroy()
	end
	local hide = source ~= nil
	for _, f in templateFenceOf(index) do
		f.part.Transparency = if hide then 1 else f.transparency
		f.part.CanCollide = if hide then false else f.collide
		f.part.CanQuery = if hide then false else f.query
		for _, d in f.faces do
			d.face.Transparency = if hide then 1 else d.transparency
		end
	end
	if source then
		local fence = (source :: Model):Clone()
		fence.Name = "FenceLevel"
		-- Streaming (2026-12-18, rehearsal test): a Default model reached the client empty, with its parts a moment
		-- after the FenceUpgradedAt stamp, so the build-in found no pieces. Atomic sends the fence whole; Parts lets
		-- FenceController wait for every piece all the same.
		fence.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		local parts = 0
		for _, d in fence:GetDescendants() do
			if d:IsA("BasePart") then
				parts += 1
			end
		end
		fence:SetAttribute("Parts", parts)
		fence:PivotTo(plot.frame)
		fence.Parent = plot.model
	end
	fenceLevel[index] = level
	plot.model:SetAttribute("FenceLevel", level)
end

-- The plot's space (its spots): opens Expansion1 / 2 at GameConfig.Plot.expansionAt (decision 5) and puts up its fence
-- level. The plot model's Space attribute says it to clients; their layout reads the space from the Burrow push.
function PlotService.SetSpace(index: number, space: number)
	local plot = plots[index]
	if not plot or plot.model:GetAttribute("Space") == space then
		return
	end
	plot.model:SetAttribute("Space", space)
	local open = 0
	for _, at in GameConfig.Plot.expansionAt do
		if space >= at then
			open += 1
		end
	end
	showExpansions(index, open)
	local level = GearMath.fenceLevel(space, GameConfig.Burrow)
	local before = ownerLevel[index]
	ownerLevel[index] = level
	showFence(index, level)
	if before ~= nil and level > before then
		-- the same owner bought a level: clients near the plot build the new fence in (FenceController)
		plot.model:SetAttribute("FenceUpgradedAt", Workspace:GetServerTimeNow())
	end
end

local function onPlayerAdded(player: Player)
	if indexOf[player] then
		return
	end
	for index, plot in plots do
		if not ownerOf[index] then
			ownerOf[index] = player
			indexOf[player] = index
			plot.model:SetAttribute("OwnerUserId", player.UserId)
			setSign(index, player.DisplayName, PassService.Owns(player, "Vip"))
			player:SetAttribute("Plot", index)
			PlotService.Assigned:Fire(player, index)
			break
		end
	end
	if not indexOf[player] then
		warn("[PlotService] no free plot: the server holds more players than plots")
	end
	player.CharacterAdded:Connect(function(character: Model)
		place(player, character)
	end)
	if player.Character then
		task.spawn(place, player, player.Character)
	end
end

local function onPlayerRemoving(player: Player)
	belowSince[player] = nil
	local index = indexOf[player]
	if not index then
		return
	end
	indexOf[player] = nil
	ownerOf[index] = nil
	plots[index].model:SetAttribute("OwnerUserId", 0)
	plots[index].model:SetAttribute("Space", nil)
	showExpansions(index, 0)
	ownerLevel[index] = nil
	showFence(index, 1) -- a free plot shows the template's fence
	setSign(index, FREE_TEXT)
	PlotService.Freed:Fire(index, player)
end

local function recoverFallen()
	local now = os.clock()
	local P = GameConfig.Pit
	for player, index in indexOf do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local below = root ~= nil and root:IsA("BasePart") and root.Position.Y < restY - P.recoverBelow
		if below and player:GetAttribute("Diving") ~= true then
			local since = belowSince[player]
			if not since then
				belowSince[player] = now
			elseif now - since >= P.recoverAfter and character then
				belowSince[player] = nil
				character:PivotTo(plots[index].spawn)
			end
		else
			belowSince[player] = nil
		end
	end
end

-- WorldMap.Init must have run.
function PlotService.Init()
	assert(#plots == 0, "PlotService.Init called twice")
	plots = WorldMap.Plots()
	restY = WorldMap.Info().restY
	for index in plots do
		plots[index].model:SetAttribute("OwnerUserId", 0)
		plots[index].model:SetAttribute("FenceLevel", 1)
		fenceLevel[index] = 1
	end
	-- fence levels: say once at start which level models the place has (the build log of the dev place and staging)
	local F = GameConfig.Plot.fences
	local folder = ServerStorage:FindFirstChild(F.folder)
	local have = {}
	for level = 2, 1 + #GameConfig.Burrow.roomPrices do
		if folder and folder:FindFirstChild(`Level{level}`) then
			table.insert(have, level)
		end
	end
	local parts = if plots[1] then #templateFenceOf(1) else 0
	print(`[PlotService] fence levels: template fence on {parts} parts of plot 1; models for levels {if #have > 0 then table.concat(have, ", ") else "none"}`)
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
	-- S5: the VIP pass is known a moment after joining (or bought later): VIP on the sign then
	PassService.OnVipChanged(function(player: Player, owns: boolean)
		local index = indexOf[player]
		if index and ownerOf[index] == player then
			setSign(index, player.DisplayName, owns)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(0.5)
			recoverFallen()
		end
	end)
end

function PlotService.Get(player: Player): Plot?
	local index = indexOf[player]
	return if index then plots[index] else nil
end

-- True when the SERVER sees this player's living character within `range`
-- studs of `position`. Every "you must be standing at X" rule uses this.
function PlotService.IsNear(player: Player, position: Vector3, range: number): boolean
	local character = player.Character
	if not character then
		return false
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not root or not root:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then
		return false
	end
	return (root.Position - position).Magnitude <= range
end

function PlotService.GetIndex(player: Player): number?
	return indexOf[player]
end

function PlotService.OwnerOf(index: number): Player?
	return ownerOf[index]
end

function PlotService.Count(): number
	return #plots
end

return PlotService
