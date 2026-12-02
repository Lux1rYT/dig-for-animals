--!strict
-- Dig for Animals: LeaderboardController
-- Install: StarterPlayerScripts/Client/Controllers/LeaderboardController (ModuleScript)
--
-- Draws the three global boards on the Dig Cup stand (GameConfig.Leaderboards; Max, 2026-12-02: "Yes, those
-- three"). Server-fed: the rows come from the LihFolk Leaderboard module (one Leaderboard.Get per board at start,
-- then the Leaderboard.Updated pushes), the viewer's own values from the attributes LB_<boardId> the server
-- publishes (LeaderboardService). The client sends nothing else and decides nothing.
-- Every LeaderboardStand that streams in (the hub nests it in Station<n>_Leaderboards: never a fixed path) gets one
-- invisible part per board face and per title plate, just off the face, each with a SurfaceGui: placed from the
-- stand's Root sockets Board<Key> and Board<Key>Title, turned to their Aim points, sized by the stand's
-- Board<Key>Size and Board<Key>TitleSize attributes (X wide, Z high). The parts sit under the stand, so they leave
-- when it streams out. Layout, colours and text: GameConfig.Leaderboards.display (the code map's "client" section,
-- art/world/kit/research/leaderboard_code_map_v001.md).
-- Status: run in Studio 2026-12-02 (local test place) on a test-only stand-in with the Dig Cup's real sockets and
-- sizes: all six faces, the rows pushed through Leaderboard.Updated, the viewer's own row and line, "50+", the empty
-- board, the cap in the unit band, and a rebuild after the stand left and came back. Then on a copy of the hub's own
-- LeaderboardStand template (the real meshes, copied read-only from the world place): every list and title fits its face.
-- Faces are placed once per stand: a stand moved while in the workspace keeps its old faces (the hub never moves one).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage:WaitForChild("LihFolk"):WaitForChild("Net"))
local GameShared = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local LeaderboardMath = require(GameShared:WaitForChild("Pure"):WaitForChild("LeaderboardMath"))
local Ui = require(script.Parent.Ui)

local LeaderboardController = {}

local player = Players.LocalPlayer
local C = GameConfig.Leaderboards
local D = C.display
local FONT = Enum.Font.FredokaOne
local MAX_ROWS = 100 -- the server reads at most 100 rows per board
local MAX_NAME = 32 -- characters kept of a pushed name (Roblox display names have at most 20)
local CARRIER = "LeaderboardFace_" -- the invisible parts this controller adds under a stand

type Row = LeaderboardMath.Row
type RowView = { frame: Frame, stroke: UIStroke, disc: Frame, rank: TextLabel, name: TextLabel, value: TextLabel }
type ListView = { rows: { RowView }, status: TextLabel, rank: TextLabel, value: TextLabel }

local boardById: { [string]: any } = {}
for _, board in C.boards do
	boardById[board.id] = board
end

local rowsOf: { [string]: { Row } } = {} -- the latest rows per board id
local ready: { [string]: boolean } = {} -- a read has arrived: a push, or a Get that had rows
local views: { [Model]: { [string]: ListView } } = {} -- the drawn lists, per stand and board id
local building: { [Model]: boolean } = {}

---------------------------------------------------------------------------
-- Text (the rules are LeaderboardMath, with specs)
---------------------------------------------------------------------------

local function valueText(board: any, value: number): string
	return if board.format == "minutes" then LeaderboardMath.minutes(value, Ui.number) else Ui.number(value)
end

local function cleanRows(raw: any): { Row }?
	return LeaderboardMath.clean(raw, MAX_ROWS, MAX_NAME)
end

-- The unit band's text: the playtime board also says its daily cap (GameConfig.ActiveTime.dailyCapMinutes).
local function unitText(board: any): string
	local cap = GameConfig.ActiveTime.dailyCapMinutes
	if board.format == "minutes" and cap > 0 then
		return string.format(D.text.capUnit, board.unit, string.upper(LeaderboardMath.minutes(cap, Ui.number)))
	end
	return board.unit
end

---------------------------------------------------------------------------
-- Building
---------------------------------------------------------------------------

local function corner(target: Instance, radius: UDim)
	Ui.make("UICorner", { CornerRadius = radius }, target)
end

local function label(props: { [string]: any }, parent: Instance): TextLabel
	local base: { [string]: any } = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Font = FONT,
		Text = "",
		TextColor3 = Ui.rgb(D.colors.ink),
	}
	for key, value in props do
		base[key] = value
	end
	return Ui.make("TextLabel", base, parent)
end

-- An invisible part just off one face of the stand, turned to the face's Aim point, with a SurfaceGui on its front.
-- nil when the stand has no such face. Also returns the face's size in pixels.
local function face(stand: Model, root: BasePart, socket: string): (SurfaceGui?, Vector2)
	local at = root:FindFirstChild(socket)
	local aim = root:FindFirstChild(socket .. "Aim")
	local size = stand:GetAttribute(socket .. "Size")
	if not (at and at:IsA("Attachment") and aim and aim:IsA("Attachment") and typeof(size) == "Vector3") then
		return nil, Vector2.zero
	end
	local toward = aim.WorldPosition - at.WorldPosition
	if toward.Magnitude < 1e-3 then
		return nil, Vector2.zero
	end
	local old = stand:FindFirstChild(CARRIER .. socket)
	if old then
		old:Destroy() -- the same stand back in the workspace: draw it once
	end
	local middle = at.WorldPosition + toward.Unit * D.gap
	local carrier = Ui.make("Part", {
		Name = CARRIER .. socket,
		Size = Vector3.new(size.X, size.Z, D.depth),
		CFrame = CFrame.lookAt(middle, middle + toward.Unit),
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Transparency = 1,
	}, stand)
	local gui = Ui.make("SurfaceGui", {
		Name = "Board",
		Face = Enum.NormalId.Front,
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
		PixelsPerStud = D.pixels,
		LightInfluence = 0,
		Brightness = 1,
		AlwaysOnTop = false,
		MaxDistance = D.maxDistance,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, carrier)
	return gui, Vector2.new(size.X, size.Z) * D.pixels
end

-- The title plate: the board's icon and title, centred, in its dark colour on the parchment.
local function buildTitle(gui: SurfaceGui, canvas: Vector2, board: any)
	local back = Ui.make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Ui.rgb(D.colors.parchment), BorderSizePixel = 0 }, gui)
	Ui.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, D.title.gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, back)
	if board.icon then
		Ui.icon(board.icon, { Size = UDim2.fromOffset(D.title.icon, D.title.icon), LayoutOrder = 1 }, back)
	end
	label({
		Text = board.title,
		TextSize = D.title.text,
		TextColor3 = Ui.rgb(board.dark),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, canvas.Y),
		LayoutOrder = 2,
	}, back)
end

-- The list face: the unit band, the rows, a status line while there are none, and the viewer's own line.
local function buildList(gui: SurfaceGui, canvas: Vector2, board: any): ListView
	local col, R, S = D.colors, D.rows, D.strip
	local inner = canvas.X - 2 * D.margin
	local back = Ui.make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Ui.rgb(col.parchment), BorderSizePixel = 0 }, gui)

	local band = Ui.make("Frame", {
		Position = UDim2.fromOffset(D.margin, D.header.top),
		Size = UDim2.fromOffset(inner, D.header.height),
		BackgroundColor3 = Ui.rgb(board.dark),
		BorderSizePixel = 0,
	}, back)
	corner(band, UDim.new(0, D.header.corner))
	local unit = label({
		Position = UDim2.fromOffset(D.header.pad, 0),
		Size = UDim2.new(1, -2 * D.header.pad, 1, 0),
		Text = unitText(board),
		TextScaled = true,
		TextColor3 = Ui.rgb(board.unitColor),
	}, band)
	Ui.make("UITextSizeConstraint", { MaxTextSize = D.header.text }, unit)

	local stripTop = canvas.Y - S.bottom - S.height
	local count = math.clamp(math.floor((stripTop - R.top) / R.pitch), 0, D.rowsShown)
	local nameWidth = inner - R.rank - R.value - 2 * R.gap
	local rows: { RowView } = {}
	for i = 1, count do
		local frame = Ui.make("Frame", {
			Position = UDim2.fromOffset(D.margin, R.top + (i - 1) * R.pitch),
			Size = UDim2.fromOffset(inner, R.pitch),
			BackgroundColor3 = Ui.rgb(col.own),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Visible = false,
		}, back)
		corner(frame, UDim.new(0, R.corner))
		local stroke = Ui.make("UIStroke", { Color = Ui.rgb(col.stroke), Thickness = D.ownStroke, Enabled = false }, frame)
		Ui.make("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, R.line),
			BackgroundColor3 = Ui.rgb(col.line),
			BorderSizePixel = 0,
		}, frame)
		local disc = Ui.make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, R.rank / 2, 0.5, 0),
			Size = UDim2.fromOffset(R.disc, R.disc),
			BorderSizePixel = 0,
			Visible = false,
		}, frame)
		corner(disc, UDim.new(0.5, 0))
		table.insert(rows, {
			frame = frame,
			stroke = stroke,
			disc = disc,
			rank = label({ Size = UDim2.fromOffset(R.rank, R.pitch), TextSize = R.text, AutoLocalize = false }, frame),
			name = label({
				Position = UDim2.fromOffset(R.rank + R.gap, 0),
				Size = UDim2.fromOffset(nameWidth, R.pitch),
				TextSize = R.text,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				AutoLocalize = false,
			}, frame),
			value = label({
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.fromScale(1, 0),
				Size = UDim2.fromOffset(R.value, R.pitch),
				TextSize = R.text,
				TextColor3 = Ui.rgb(board.dark),
				TextXAlignment = Enum.TextXAlignment.Right,
				AutoLocalize = false,
			}, frame),
		})
	end
	local status = label({
		Position = UDim2.fromOffset(D.margin, R.top),
		Size = UDim2.fromOffset(inner, math.max(count, 1) * R.pitch),
		Text = D.text.loading,
		TextSize = D.statusText,
		TextWrapped = true,
	}, back)

	local strip = Ui.make("Frame", {
		Position = UDim2.fromOffset(D.margin, stripTop),
		Size = UDim2.fromOffset(inner, S.height),
		BackgroundColor3 = Ui.rgb(board.dark),
		BorderSizePixel = 0,
	}, back)
	corner(strip, UDim.new(0, S.corner))
	Ui.make("UIStroke", { Color = Ui.rgb(col.stroke), Thickness = S.stroke }, strip)
	local left = Ui.make("Frame", {
		Position = UDim2.fromOffset(S.inset, 0),
		Size = UDim2.new(1, -2 * S.inset, 1, 0),
		BackgroundTransparency = 1,
	}, strip)
	Ui.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, S.gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, left)
	local white = Ui.rgb(col.white)
	label({ Text = D.text.you, TextSize = S.text, TextColor3 = white, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromScale(0, 1), LayoutOrder = 1 }, left)
	return {
		rows = rows,
		status = status,
		rank = label({
			TextSize = S.text,
			TextColor3 = white,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromScale(0, 1),
			LayoutOrder = 2,
			AutoLocalize = false,
		}, left),
		value = label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -S.inset, 0, 0),
			Size = UDim2.fromScale(0.5, 1),
			TextSize = S.text,
			TextColor3 = Ui.rgb(col.own),
			TextXAlignment = Enum.TextXAlignment.Right,
			AutoLocalize = false,
		}, strip),
	}
end

---------------------------------------------------------------------------
-- Drawing
---------------------------------------------------------------------------

local function drawStrip(view: ListView, board: any)
	view.rank.Text = LeaderboardMath.place(rowsOf[board.id], ready[board.id] == true, player.UserId, C.topN, D.text)
	local own = player:GetAttribute("LB_" .. board.id)
	view.value.Text = if LeaderboardMath.finite(own) then valueText(board, own :: number) else ""
end

local function drawList(view: ListView, board: any)
	local rows = rowsOf[board.id] or {}
	for i, rv in view.rows do
		local row = rows[i]
		rv.frame.Visible = row ~= nil
		if row then
			local mine = row.userId == player.UserId
			local medal = D.colors.medals[row.rank]
			rv.rank.Text = tostring(row.rank)
			rv.name.Text = row.displayName
			rv.value.Text = valueText(board, row.value)
			rv.disc.Visible = medal ~= nil
			if medal then
				rv.disc.BackgroundColor3 = Ui.rgb(medal)
			end
			rv.frame.BackgroundTransparency = if mine then 0 else 1
			rv.stroke.Enabled = mine
		end
	end
	view.status.Visible = #rows == 0
	view.status.Text = if ready[board.id] then D.text.empty else D.text.loading
	drawStrip(view, board)
end

local function apply(boardId: string, rows: { Row })
	rowsOf[boardId] = rows
	ready[boardId] = true
	local board = boardById[boardId]
	for _, perStand in views do
		local view = perStand[boardId]
		if view then
			drawList(view, board)
		end
	end
end

---------------------------------------------------------------------------
-- Stands
---------------------------------------------------------------------------

local function buildStand(stand: Model)
	local root = stand:WaitForChild("Root", D.waitSeconds)
	if not (root and root:IsA("BasePart")) then
		warn(`[Leaderboards] {stand:GetFullName()} has no Root part: no boards drawn`)
		return
	end
	-- Registered before the faces are built, so a push that lands while a later face is still waiting reaches the
	-- lists already drawn (each list is drawn from the latest rows when it is built).
	local perStand: { [string]: ListView } = {}
	views[stand] = perStand
	for _, board in C.boards do
		local socket = "Board" .. board.key
		-- the stand streams in whole (Atomic); wait briefly in case its sockets trail it
		root:WaitForChild(socket .. "Aim", D.waitSeconds)
		root:WaitForChild(socket .. "TitleAim", D.waitSeconds)
		if not stand:IsDescendantOf(workspace) then
			views[stand] = nil
			return
		end
		local list, canvas = face(stand, root, socket)
		if list then
			local view = buildList(list, canvas, board)
			perStand[board.id] = view
			drawList(view, board)
		end
		local title, plate = face(stand, root, socket .. "Title")
		if title then
			buildTitle(title, plate, board)
		end
	end
end

local function watch(stand: Model)
	if views[stand] or building[stand] then
		return
	end
	building[stand] = true
	local gone: RBXScriptConnection? = nil
	gone = stand.AncestryChanged:Connect(function()
		if not stand:IsDescendantOf(workspace) then
			views[stand] = nil
			building[stand] = nil
			if gone then
				gone:Disconnect()
			end
		end
	end)
	task.spawn(function()
		buildStand(stand)
		building[stand] = nil
	end)
end

local function consider(instance: Instance)
	if instance.Name == D.standName and instance:IsA("Model") then
		watch(instance)
	end
end

---------------------------------------------------------------------------
-- Start (does not yield)
---------------------------------------------------------------------------

function LeaderboardController.Start()
	for _, instance in workspace:GetDescendants() do
		consider(instance)
	end
	workspace.DescendantAdded:Connect(consider)

	-- The viewer's own values (published by the server every few seconds).
	for _, board in C.boards do
		player:GetAttributeChangedSignal("LB_" .. board.id):Connect(function()
			for _, perStand in views do
				local view = perStand[board.id]
				if view then
					drawStrip(view, board)
				end
			end
		end)
	end

	-- The rows: pushed after every read; one Get per board at start (one at a time: the server refuses a second
	-- request while one is in flight). Before its first read the server answers {}: that stays "Loading...".
	task.spawn(function()
		Net.On("Leaderboard.Updated", function(boardId: any, raw: any)
			if type(boardId) ~= "string" or not boardById[boardId] then
				return
			end
			local rows = cleanRows(raw)
			if rows then
				apply(boardId, rows)
			end
		end)
		for _, board in C.boards do
			local result = Net.Request("Leaderboard.Get", board.id)
			if result.ok and not ready[board.id] then
				local rows = cleanRows(result.data)
				if rows and #rows > 0 then
					apply(board.id, rows)
				end
			end
		end
	end)
end

return LeaderboardController
