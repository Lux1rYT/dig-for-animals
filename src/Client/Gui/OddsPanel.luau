--!strict
-- Dig for Animals: Gui/OddsPanel
-- Install: StarterPlayerScripts/Client/Gui/OddsPanel (ModuleScript)
--
-- The Odds panel (draft, round 2, 2026-12-01): the same numbers the server rolls, shown
-- per biome. Top: biome chips and your luck. A line says where the luck comes from (shovel
-- x snack, capped) and what it does (the rarest animal in a biome becomes that many times
-- as likely; GameConfig.Luck.ranked). Then one row per animal: portrait (a silhouette until
-- found, the name always shown), rarity, percent and "1 in N" (LihFolk Odds.Format and
-- Odds.OneIn formats), then the mutation and size odds, which luck does not move.
-- The HUD button carries the word ODDS (paid random item rules, see HudController).
-- Renders rows handed to set(); the server's Den.GetOdds reply is the source.
-- Round 27 (sky events, 2026-12-05): while a sky event runs (GameConfig.SkyEvents: two a day, 3 minutes each, its
-- mutation x4), the list opens with the event's row (its picture, its name, the time left, and that the mutation odds
-- below include it), and the boosted mutation's cell gets an edge in its colour and an "x4" tag. The reply's mutation
-- rows already include the boost: the panel only marks them. It has no clock: at event.endsAt, and when Sky.state()
-- reports a new event while it is open, the caller asks Den.GetOdds again and calls set() (after the end: event nil,
-- the plain rows). setTime alone never removes the event's row or the x4 marks.
-- Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Assets = require(script.Parent.Assets)

local OddsPanel = {}

-- round 25 (D3): base = the animal's base odds ("1 in 800"); oneIn and percent = for you now (Den.GetOdds' rows)
-- Christmas 2026: `event` is true on a season's event animal (Den.GetOdds row.event): drawn after the biome's own, under
-- the season's sign, with a striped band and edge (Theme.Season)
export type Row = { id: string, name: string, rarity: string, found: boolean, percent: string, oneIn: string, base: string?, event: boolean? }
-- round 27: boost = the sky event's multiplier (4), set on the one mutation row it boosts (its percent and oneIn, like
-- every row's, already include it). The reply's rows carry no boost: the caller sets boost = event.boost on the row
-- whose id == event.mutation, nil on every other row and on the sizes
export type Simple = { id: string, color: Color3?, percent: string, oneIn: string, boost: number? }
-- round 27: the sky event running now: Den.GetOdds' event { id, name, mutation, boost, endsAt }, with its mutation's
-- colour (GameConfig.Mutations) and time, m:ss left until endsAt, added by the caller. The picture is "sky_" .. id.
-- The reply's mutation rows include the boost only until endsAt: then the caller fetches Den.GetOdds again and calls
-- set() with its reply (event nil, the plain rows)
export type Event = { id: string, name: string, mutation: string, color: Color3, boost: number, time: string }
export type State = {
	biomes: { { name: string, chip: Color3, locked: boolean } },
	biome: number,
	luck: string, -- "x1.25"
	luckNote: string,
	rows: { Row },
	mutations: { Simple },
	sizes: { Simple },
	footer: string,
	-- round 25 (D3), per biome: the depth luck at its top and bottom and per level (the reply's entryLuck, bottomLuck,
	-- roll.perLevel), and the soft pity on its rarest animal (pity { name, mult, progress } with roll.pity's startAt, max)
	depth: { top: number, bottom: number, perLevel: number }?,
	pity: { name: string, mult: number, progress: number, startAt: number?, max: number? }?,
	event: Event?, -- round 27: the sky event running now; nil when none runs
	season: string?, -- Christmas 2026: the season of the rows with event = true ("Christmas2026"; Theme.Season), nil: Default
}
export type OddsPanel = {
	root: Frame,
	set: (State) -> (),
	setTime: (string) -> (), -- round 27: every second while an event runs: its time left alone ("2:31"), without a full set()
	-- (it never ends the event: at endsAt the caller fetches Den.GetOdds again and calls set())
	layout: (Device.Profile) -> (),
	open: () -> (),
	close: () -> (),
	closeButton: TextButton,
	biomePicked: BindableEvent, -- fires (biome index); the caller fetches that biome's odds and calls set()
}

local function clear(container: Instance)
	for _, child in container:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

function OddsPanel.new(gui: ScreenGui): OddsPanel
	local W = 900
	local panel = Kit.panel({ Name = "Odds", Title = "ODDS", Icon = "icon_magnifier", IconSize = 104, Width = W, Body = "Dark", Parent = gui })
	local body = panel.body
	-- biome chips are 58-unit tap areas round 42-unit pills (43 px on the smallest phone; the
	-- first 34-unit chips drew 25 px)
	local strip = Kit.frame({ Name = "Strip", Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 60), ZIndex = 5, Parent = body })
	local chips = Kit.scroll({ Name = "Chips", Size = UDim2.new(1, -190, 1, 0), ScrollingDirection = Enum.ScrollingDirection.X, AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollBarThickness = 0, ZIndex = 5, Parent = strip })
	-- 12 units apart: the pills 13 px on the smallest phone, the tap areas 9 px (2 drew 4.5 and 1.5 px;
	-- round 12's panel gap check)
	local chipList = Kit.list(chips, true, 12)
	chipList.VerticalAlignment = Enum.VerticalAlignment.Center
	Kit.padding(chips, 2, 0, 2, 0)
	local luckPill = Kit.frame({ Name = "Luck", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(176, 40), BackgroundColor3 = Color3.fromRGB(18, 20, 40), BackgroundTransparency = 0.25, ZIndex = 5, Parent = strip })
	Kit.round(luckPill)
	Kit.stroke(luckPill, 2.5)
	Kit.image("icon_clover", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4, 0.5, 0), Size = UDim2.fromOffset(36, 36), ZIndex = 6, Parent = luckPill })
	local luckText = Kit.text({ Text = "", Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -52, 1, 0), TextSize = 21, Font = "Body", Color = Color3.fromRGB(160, 250, 120), Stroke = 2.5, X = "left", ZIndex = 6, Parent = luckPill })
	local luckNote = Kit.text({ Name = "LuckNote", Text = "", Position = UDim2.fromOffset(12, 68), Size = UDim2.new(1, -24, 0, 44), TextSize = 17, Font = "Body", Color = Color3.fromRGB(205, 210, 238), Stroke = 0, X = "left", Y = "top", Wrap = true, ZIndex = 5, Parent = body })
	local list = Kit.scroll({ Name = "List", Position = UDim2.fromOffset(8, 114), Size = UDim2.new(1, -12, 1, -118), ZIndex = 5, Parent = body })
	Kit.padding(list, 4, 4, 14, 10)
	Kit.list(list, false, 8)

	local state: State? = nil
	local rowWidth = 0
	local biomePicked = Instance.new("BindableEvent")
	-- round 27: the event row's time label, and the time setTime gave since the last set()
	local timeLabel: TextLabel? = nil
	local liveTime: string? = nil

	-- round 27: a sky event's mutation colour as an edge inside the ink outline (Kit.mutationText, so Shadow and Muddy
	-- read on the brown; Rainbow drawn as its rainbow, Theme.MutationGradients)
	local function skyEdge(parent: GuiObject, mutation: string, color: Color3, radius: number, inset: number, thickness: number)
		local special = Theme.MutationGradients[string.upper(mutation)]
		local ring = Kit.frame({ Name = "SkyEdge", Position = UDim2.fromOffset(inset, inset), Size = UDim2.new(1, -inset * 2, 1, -inset * 2), ZIndex = parent.ZIndex + 1, Parent = parent })
		Kit.corner(ring, radius - inset)
		local edge = Kit.stroke(ring, thickness, if special then Theme.White else Kit.mutationText(color))
		if special then
			Kit.new("UIGradient", { Name = "Special", Color = special, Rotation = 0, Parent = edge })
		end
	end

	local function header(order: number, text: string)
		Kit.section(list, text, order, rowWidth)
	end

	local function animalRow(order: number, r: Row, look: { name: string, base: Color3, stripe: Color3 }?)
		local rarity = Theme.Rarity[r.rarity] or Theme.Rarity.Common
		local row = Kit.frame({ Name = r.id, Size = UDim2.fromOffset(rowWidth, 60), BackgroundColor3 = Theme.Color.BodyCard, LayoutOrder = order, ZIndex = 6, Parent = list })
		Kit.corner(row, 12)
		Kit.stroke(row, 2.5)
		local band = Kit.frame({ Name = "Band", Size = UDim2.new(0, 10, 1, 0), BackgroundColor3 = if r.rarity == "Secret" then Color3.fromRGB(60, 60, 70) else rarity, ZIndex = 6, Parent = row })
		Kit.corner(band, 12)
		if look then
			-- Christmas 2026: a season's event animal: a candy-stripe band (the rarity stays in its chip) and an edge in the
			-- stripe colour inside the ink outline, as the sky event's row has one
			band.BackgroundColor3 = look.base
			local stripes = Kit.tile("stripes", 12, { Name = "Stripes", ImageColor3 = look.stripe, ZIndex = 6, Parent = band })
			Kit.corner(stripes, 12)
			local ring = Kit.frame({ Name = "EventEdge", Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6), ZIndex = 7, Parent = row })
			Kit.corner(ring, 9)
			Kit.stroke(ring, 3, look.stripe)
		end
		local portraitBox = Kit.frame({ Name = "Portrait", Position = UDim2.fromOffset(18, 5), Size = UDim2.fromOffset(50, 50), BackgroundColor3 = if r.found then rarity:Lerp(Color3.new(1, 1, 1), 0.45) else Color3.fromRGB(70, 74, 104), ZIndex = 6, Parent = row })
		Kit.corner(portraitBox, 10)
		Kit.stroke(portraitBox, 2)
		local img = Kit.image("animal_" .. r.id, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.05, 1.05), ZIndex = 7, Parent = portraitBox })
		if not r.found then
			img.ImageColor3 = Color3.fromRGB(28, 22, 34)
		end
		local w = rowWidth
		local nameLabel = Kit.text({ Name = "Name", Text = string.upper(r.name), Position = UDim2.fromOffset(78, 0), Size = UDim2.new(0, math.floor(w * 0.34) - 78, 1, 0), TextSize = 21, Font = "Display", Stroke = 2.5, X = "left", ZIndex = 7, Parent = row })
		nameLabel.TextScaled = true
		Kit.new("UITextSizeConstraint", { MaxTextSize = 21, MinTextSize = 15, Parent = nameLabel })
		Kit.chip({ Parent = row, Text = string.upper(r.rarity), Color = if r.rarity == "Secret" then Color3.fromRGB(70, 60, 90) else rarity, Height = 29, TextSize = 17, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, math.floor(w * 0.36), 0.5, 0), ZIndex = 7 })
		if r.base then
			-- round 25 (D3): the base odds, then what they are for you now (your luck at the biome's top, pity) with
			-- the percent under it. Body font: "1 in 2.4Qa" keeps its small letters
			Kit.text({ Name = "Base", Text = r.base, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0, math.floor(w * 0.74), 0.5, 0), Size = UDim2.fromOffset(math.floor(w * 0.2), 30), TextSize = 20, Font = "Body", Color = Color3.fromRGB(222, 226, 246), Stroke = 2, X = "right", ZIndex = 7, Parent = row })
			Kit.text({ Name = "OneIn", Text = r.oneIn, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 5), Size = UDim2.fromOffset(math.floor(w * 0.24), 28), TextSize = 22, Font = "Body", Color = Theme.Color.Coin, Stroke = 2.5, X = "right", ZIndex = 7, Parent = row })
			Kit.text({ Name = "Percent", Text = r.percent, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 32), Size = UDim2.fromOffset(math.floor(w * 0.24), 22), TextSize = 17, Font = "Body", Color = Color3.fromRGB(205, 210, 238), Stroke = 0, X = "right", ZIndex = 7, Parent = row })
		else
			Kit.text({ Name = "Percent", Text = r.percent, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0, math.floor(w * 0.76), 0.5, 0), Size = UDim2.fromOffset(150, 30), TextSize = 21, Font = "Body", Stroke = 2, X = "right", ZIndex = 7, Parent = row })
			Kit.text({ Name = "OneIn", Text = r.oneIn, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(math.floor(w * 0.22), 30), TextSize = 22, Font = "Display", Color = Theme.Color.Coin, Stroke = 2.5, X = "right", ZIndex = 7, Parent = row })
		end
	end

	-- round 27: the sky event running now, as the list's first item (a phone shows it, the biome's header, the column
	-- names and the first animal without scrolling): its picture, its name, the time left (setTime moves it) and what it
	-- does, "Golden animals x4. The mutation odds below include it." 64 units tall, Body text 18 (the line takes 493
	-- units at most, with "Diamond"; the narrowest row leaves 628); if it ever does not fit, the second sentence takes a
	-- line of its own (86 units)
	local function eventRow(order: number, e: Event)
		local w = rowWidth
		local x = 72 -- where the words start: right of the 54-unit picture
		local room = w - x - 14
		local times = `animals {Kit.luckText(e.boost)}.`
		local note = "The mutation odds below include it."
		local wordW = math.ceil(Kit.textWidth(e.mutation, 18, "Body"))
		local timesW = math.ceil(Kit.textWidth(times, 18, "Body"))
		local noteW = math.ceil(Kit.textWidth(note, 18, "Body"))
		local oneLine = wordW + 5 + timesW + 5 + noteW <= room
		local row = Kit.frame({ Name = "SkyEvent", Size = UDim2.fromOffset(w, if oneLine then 64 else 86), BackgroundColor3 = Theme.Color.BodyCard, LayoutOrder = order, ZIndex = 6, Parent = list })
		Kit.corner(row, 12)
		Kit.stroke(row, 2.5)
		local studs = Kit.tile("stud", 22, { Name = "Studs", ImageTransparency = 0.9, ZIndex = 6, Parent = row })
		Kit.corner(studs, 12)
		skyEdge(row, e.mutation, e.color, 12, 3, 3)
		Kit.image(if Assets.Has("sky_" .. e.id) then "sky_" .. e.id else "sky_GoldenHour", { Name = "Picture", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.fromOffset(54, 54), ZIndex = 8, Parent = row })
		-- line 1: the event's name, and the time left at the right (room kept for the widest time, "0:00 left")
		local shown = `{liveTime or e.time} left`
		local timeW = math.ceil(math.max(Kit.textWidth(shown, 20, "Body"), Kit.textWidth("0:00 left", 20, "Body")))
		local title = string.upper(e.name)
		local titleRoom = room - timeW - 12
		Kit.text({ Name = "Title", Text = title, Position = UDim2.fromOffset(x, 5), Size = UDim2.fromOffset(titleRoom, 28), TextSize = Kit.fitName(title, titleRoom, 21, 18), Font = "Display", Stroke = 2.5, X = "left", ZIndex = 8, Parent = row })
		timeLabel = Kit.text({ Name = "Time", Text = shown, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 5), Size = UDim2.fromOffset(timeW + 4, 28), TextSize = 20, Font = "Body", Color = Theme.Color.Section, Stroke = 2, X = "right", ZIndex = 8, Parent = row })
		-- line 2: the mutation in its colour, "animals x4." (Body: a multiplier keeps its small x), then the note
		local word = Kit.text({ Name = "Mutation", Text = e.mutation, Position = UDim2.fromOffset(x, 35), Size = UDim2.fromOffset(wordW + 2, 22), TextSize = 18, Font = "Body", Stroke = 2, X = "left", ZIndex = 8, Parent = row })
		local special = Theme.MutationGradients[string.upper(e.mutation)]
		if special then
			Kit.new("UIGradient", { Name = "Special", Color = special, Parent = word })
		else
			word.TextColor3 = Kit.mutationText(e.color)
		end
		Kit.text({ Name = "Boost", Text = times, Position = UDim2.fromOffset(x + wordW + 5, 35), Size = UDim2.fromOffset(timesW + 2, 22), TextSize = 18, Font = "Body", Stroke = 2, X = "left", ZIndex = 8, Parent = row })
		Kit.text({ Name = "Note", Text = note, Position = if oneLine then UDim2.fromOffset(x + wordW + 5 + timesW + 5, 35) else UDim2.fromOffset(x, 57), Size = UDim2.fromOffset(math.min(noteW + 2, room), 22), TextSize = 18, Font = "Body", Color = Color3.fromRGB(205, 210, 238), Stroke = 0, X = "left", ZIndex = 8, Parent = row })
	end

	-- round 25 (D3): the two column names over the animal rows
	local function columns(order: number)
		local w = rowWidth
		local f = Kit.frame({ Name = "Columns", Size = UDim2.fromOffset(w, 22), LayoutOrder = order, ZIndex = 6, Parent = list })
		Kit.text({ Name = "Base", Text = "BASE", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(0, math.floor(w * 0.74), 0, 0), Size = UDim2.fromOffset(math.floor(w * 0.2), 22), TextSize = 17, Font = "Body", Color = Color3.fromRGB(190, 196, 225), Stroke = 0, X = "right", ZIndex = 6, Parent = f })
		Kit.text({ Name = "You", Text = "FOR YOU NOW", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 0), Size = UDim2.fromOffset(math.floor(w * 0.24), 22), TextSize = 17, Font = "Body", Color = Theme.Color.Coin, Stroke = 0, X = "right", ZIndex = 6, Parent = f })
	end

	-- round 25 (D3): deeper is luckier, in this biome's numbers
	local function depthRow(order: number, d: { top: number, bottom: number, perLevel: number })
		local row = Kit.frame({ Name = "Depth", Size = UDim2.fromOffset(rowWidth, 50), BackgroundColor3 = Theme.Color.BodyCard, LayoutOrder = order, ZIndex = 6, Parent = list })
		Kit.corner(row, 12)
		Kit.stroke(row, 2.5)
		Kit.image("icon_clover", { Name = "Icon", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(34, 34), ZIndex = 7, Parent = row })
		Kit.text({ Name = "Text", Text = `Deeper is luckier: {Kit.luckText(d.top)} luck at this biome's top, {Kit.luckText(d.bottom)} at its bottom ({Kit.luckText(d.perLevel)} for every level).`, Position = UDim2.fromOffset(54, 0), Size = UDim2.new(1, -66, 1, 0), TextSize = 17, Font = "Body", Color = Color3.fromRGB(196, 240, 176), Stroke = 0, X = "left", Wrap = true, ZIndex = 7, Parent = row })
	end

	-- round 25 (D3): the soft pity on the biome's rarest animal: a meter that fills until the pity starts, then its
	-- multiplier in gold. Words and numbers only: nothing is promised
	local function pityRow(order: number, p: { name: string, mult: number, progress: number, startAt: number?, max: number? })
		local on = p.mult > 1
		local startAt = p.startAt or 2
		local max = p.max or 2
		local fill = if on then (p.mult - 1) / math.max(max - 1, 0.01) else p.progress / math.max(startAt, 0.01)
		fill = math.clamp(fill, 0, 1)
		local row = Kit.frame({ Name = "Pity", Size = UDim2.fromOffset(rowWidth, 64), BackgroundColor3 = Theme.Color.BodyCard, LayoutOrder = order, ZIndex = 6, Parent = list })
		Kit.corner(row, 12)
		Kit.stroke(row, 2.5, if on then Theme.Color.Coin else nil)
		local barW = 220
		Kit.text({ Name = "Title", Text = (if on then "PITY ON: " else "PITY: ") .. string.upper(p.name), Position = UDim2.fromOffset(14, 5), Size = UDim2.new(1, -barW - 40, 0, 28), TextSize = 20, Font = "Display", Color = if on then Theme.Color.Coin else Color3.new(1, 1, 1), Stroke = 2.5, X = "left", ZIndex = 7, Parent = row })
		Kit.text({ Name = "Note", Text = if on then `{Kit.luckText(p.mult)} as likely until you catch one. It can reach {Kit.luckText(max)}.` else `Miss it for long and its chance starts to grow, up to {Kit.luckText(max)}.`, Position = UDim2.fromOffset(14, 34), Size = UDim2.new(1, -barW - 40, 0, 24), TextSize = 17, Font = "Body", Color = Color3.fromRGB(205, 210, 238), Stroke = 0, X = "left", ZIndex = 7, Parent = row })
		Kit.progress({ Size = UDim2.fromOffset(barW, 32), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Fill = fill, Swatch = if on then "Yellow" else "Blue", Text = if on then `{Kit.luckText(p.mult)} CHANCE` else `{math.floor(fill * 100 + 0.5)}%`, TextSize = 17, Parent = row, ZIndex = 7 })
	end

	local function smallGrid(order: number, items: { Simple }, columns: number)
		local gap = 8
		local cellW = math.floor((rowWidth - (columns - 1) * gap) / columns)
		local grid = Kit.frame({ Name = "Grid", Size = UDim2.fromOffset(rowWidth, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order, ZIndex = 6, Parent = list })
		Kit.new("UIGridLayout", { CellSize = UDim2.fromOffset(cellW, 54), CellPadding = UDim2.fromOffset(gap, gap), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
		-- round 26: a long odds line ("0.05%  (1 in 2,000)") does not fit beside the 30-unit dot: then the grid's dots
		-- are small ones beside the names, and the odds lines take the cell's width
		local smallDots = false
		for _, item in items do
			if item.color and Kit.textWidth(`{item.percent}  ({item.oneIn})`, 17, "Body") > cellW - 46 - 8 - 4 then
				smallDots = true
			end
		end
		for i, item in items do
			local cell = Kit.frame({ Name = item.id, BackgroundColor3 = Theme.Color.BodyCard, LayoutOrder = i, ZIndex = 6, Parent = grid })
			Kit.corner(cell, 10)
			Kit.stroke(cell, 2)
			-- round 27: the row the sky event boosts: an edge in its colour inside the ink outline, and its multiplier
			-- ("x4", Body 18) on a tag in that colour (a chip's look) at the top right, beside the name. The tag is 37
			-- units wide; the narrowest cell (248 units, 3 columns) still leaves the name 151 ("RAINBOW" takes 79), and
			-- the tag stays above the odds line in both dot layouts
			local tagW = 0
			if item.boost then
				local special = Theme.MutationGradients[string.upper(item.id)]
				local c = item.color or Theme.Color.Section
				skyEdge(cell, item.id, c, 10, 2, 2.5)
				local times = Kit.luckText(item.boost)
				tagW = math.ceil(Kit.textWidth(times, 18, "Body")) + 16
				local tag = Kit.frame({ Name = "Boost", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -7, 0, 4), Size = UDim2.fromOffset(tagW, 22), BackgroundColor3 = if special then Theme.White else c, ZIndex = 8, Parent = cell })
				Kit.round(tag)
				Kit.stroke(tag, 2)
				if special then
					Kit.new("UIGradient", { Name = "Special", Color = special, Rotation = 0, Parent = tag })
				else
					Kit.gradient(tag, Theme.White, Theme.Chip.shade)
				end
				-- round 27: styled as the round's chips (Kit.chipEdge, Theme.Chip): a dark fill (Muddy, Shadow) gets a light
				-- rim in its own colour inside the ink edge (it matches the cell's edge and does not melt into the brown
				-- card), a pale fill (Golden, Electric, Toxic, Frozen, Diamond, the rainbow) the thicker text stroke
				local rim, textStroke = Kit.chipEdge(c, special)
				if rim then
					local ring = Kit.frame({ Name = "Rim", Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -4), ZIndex = 8, Parent = tag })
					Kit.round(ring)
					Kit.stroke(ring, Theme.Chip.rim, rim, Theme.Chip.rimTransparency)
				end
				Kit.text({ Name = "Times", Text = times, Size = UDim2.fromScale(1, 1), TextSize = 18, Font = "Body", Stroke = textStroke, ZIndex = 9, Parent = tag })
				tagW += 6
			end
			local x, x2 = 10, 10
			if item.color and smallDots then
				local coin = Kit.frame({ Position = UDim2.fromOffset(9, 5), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = item.color, ZIndex = 7, Parent = cell })
				Kit.round(coin)
				Kit.stroke(coin, 2)
				x = 33
			elseif item.color then
				local coin = Kit.frame({ AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.fromOffset(30, 30), BackgroundColor3 = item.color, ZIndex = 7, Parent = cell })
				Kit.round(coin)
				Kit.stroke(coin, 2)
				x, x2 = 46, 46
			end
			Kit.text({ Text = string.upper(item.id), Position = UDim2.fromOffset(x, 3), Size = UDim2.new(1, -x - 8 - tagW, 0, 22), TextSize = 18, Font = "Display", Stroke = 2, X = "left", ZIndex = 7, Parent = cell })
			Kit.text({ Text = `{item.percent}  ({item.oneIn})`, Position = UDim2.fromOffset(x2, 27), Size = UDim2.new(1, -x2 - 8, 0, 21), TextSize = 17, Font = "Body", Color = Color3.fromRGB(205, 210, 238), Stroke = 0, X = "left", ZIndex = 7, Parent = cell })
		end
	end

	-- round 32 wiring (Ember Core opened, 2026-12-08: six chips overflow the strip, even on a computer screen): the picked
	-- chip is brought into view. CanvasPosition is in screen pixels, so the chip is measured on screen; the panel's open
	-- tween scales everything from 0.86, and a measure taken then landed short (the game-code chat, in Play: 129 of the
	-- 157 px needed, the chip clipped by 24 px), so it runs again whenever the strip's drawn size changes (every frame of
	-- the open tween, a device turn) and settles on the final size. It moves the strip only while the chip is out of view.
	local function revealPicked()
		local s = state
		if not s then
			return
		end
		for _, c in chips:GetChildren() do
			if c:IsA("GuiButton") and c.LayoutOrder == s.biome then
				local left = c.AbsolutePosition.X - chips.AbsolutePosition.X + chips.CanvasPosition.X
				local right = left + c.AbsoluteSize.X
				local view = chips.AbsoluteWindowSize.X
				local x = chips.CanvasPosition.X
				if left < x then
					x = left - 8
				elseif right > x + view then
					x = right - view + 8
				end
				local most = math.max(0, chips.AbsoluteCanvasSize.X - view)
				chips.CanvasPosition = Vector2.new(math.clamp(x, 0, most), 0)
			end
		end
	end
	chips:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(revealPicked)

	local function render(s: State)
		state = s
		clear(chips)
		for i, b in s.biomes do
			local picked = i == s.biome
			-- the button is the 58-unit tap area; the pill inside is what shows
			local chip = Kit.new("TextButton", { Name = b.name, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 60), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = i, ZIndex = 6, Parent = chips })
			Kit.padding(chip, 2, 0, 2, 0)
			local pill = Kit.frame({ Name = "Pill", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(0, 42), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = if picked then b.chip elseif b.locked then Color3.fromRGB(60, 64, 92) else Color3.fromRGB(40, 46, 82), ZIndex = 6, Parent = chip })
			Kit.corner(pill, 10)
			Kit.stroke(pill, 2.5, if picked then nil else b.chip:Lerp(Color3.new(0, 0, 0), 0.2))
			Kit.padding(pill, 12, 0, 12, 0)
			local row = Kit.frame({ Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 6, Parent = pill })
			Kit.list(row, true, 4)
			if b.locked then
				Kit.image("icon_lock", { Size = UDim2.fromOffset(22, 22), LayoutOrder = 0, ZIndex = 7, Parent = row })
			end
			Kit.text({ Text = b.name, Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 17, Font = "Body", Color = if b.locked and not picked then Color3.fromRGB(170, 175, 205) else Color3.new(1, 1, 1), Stroke = 2, LayoutOrder = 1, ZIndex = 7, Parent = row })
			chip.Activated:Connect(function()
				-- the rows come from the server for each biome: ask for them, do not reuse these
				biomePicked:Fire(i)
			end)
		end
		-- round 32 wiring: bring the picked chip into view once the strip has laid out (revealPicked, above)
		task.defer(revealPicked)
		luckText.Text = `LUCK {s.luck}`
		luckNote.Text = s.luckNote
		clear(list)
		timeLabel = nil
		local order = 0
		local function nextOrder(): number
			order += 1
			return order
		end
		-- round 27: a sky event running: its row above the biome's header
		if s.event then
			eventRow(nextOrder(), s.event)
		end
		header(nextOrder(), string.upper(s.biomes[s.biome].name))
		local withBase = false
		for _, r in s.rows do
			withBase = withBase or r.base ~= nil
		end
		if withBase then
			columns(nextOrder())
		end
		-- Common first, rarest last; within a rarity the likelier animal first
		local sorted = table.clone(s.rows)
		local rank: { [string]: number } = {}
		for i, name in Theme.RarityOrder do
			rank[name] = i
		end
		local function chance(r: Row): number
			return tonumber((r.percent:gsub("%%", ""))) or 0
		end
		table.sort(sorted, function(a: Row, b: Row)
			local ra, rb = rank[a.rarity] or 0, rank[b.rarity] or 0
			if ra ~= rb then
				return ra < rb
			end
			return chance(a) > chance(b)
		end)
		-- Christmas 2026: a season's event animals after the biome's own, under the season's sign with a one-line note
		local seasonal: { Row } = {}
		for i = #sorted, 1, -1 do
			if sorted[i].event then
				table.insert(seasonal, 1, table.remove(sorted, i))
			end
		end
		for _, r in sorted do
			animalRow(nextOrder(), r)
		end
		if #seasonal > 0 then
			local look = Theme.Season[s.season or ""] or Theme.Season.Default
			header(nextOrder(), look.name)
			Kit.text({ Name = "SeasonNote", Text = "They dig up in every biome while the event runs.", Size = UDim2.fromOffset(rowWidth, 26), TextSize = 18, Font = "Body", Color = Color3.fromRGB(205, 210, 238), Stroke = 0, LayoutOrder = nextOrder(), ZIndex = 6, Parent = list })
			for _, r in seasonal do
				animalRow(nextOrder(), r, look)
			end
		end
		-- round 25 (D3): under the animals (above them they filled a phone's first screen): the pity, the depth luck
		if s.pity then
			pityRow(nextOrder(), s.pity)
		end
		if s.depth then
			depthRow(nextOrder(), s.depth)
		end
		header(nextOrder(), "MUTATIONS")
		smallGrid(nextOrder(), s.mutations, if rowWidth >= 760 then 3 else 2)
		header(nextOrder(), "SIZES")
		smallGrid(nextOrder(), s.sizes, 4)
		Kit.text({ Name = "Footer", Text = s.footer, Size = UDim2.fromOffset(rowWidth, 48), TextSize = 17, Font = "Body", Color = Color3.fromRGB(190, 196, 225), Stroke = 0, Wrap = true, LayoutOrder = nextOrder(), ZIndex = 6, Parent = list })
	end

	local function layout(p: Device.Profile)
		Kit.fitPanel(panel, p, gui, W, p.panelHeight)
		local width = panel.root.Size.X.Offset
		rowWidth = width - 28 - 12 - 4 - 14 - 8
		if state then
			render(state)
		end
	end

	-- round 27: a new reply brings its own time; setTime only moves the label (and keeps the time for a relayout)
	local function set(s: State)
		-- round 27: an event new to the panel (it started, or this is the first reply) brings the list back to its top,
		-- where the event's row is; a biome pick or a refetch under the same event keeps the scroll
		local was = if state and state.event then state.event.id else nil
		liveTime = nil
		render(s)
		if s.event and s.event.id ~= was then
			list.CanvasPosition = Vector2.zero
		end
	end

	local function setTime(text: string)
		liveTime = text
		local label = timeLabel
		if label then
			local shown = `{text} left`
			label.Text = shown
			label.Size = UDim2.fromOffset(math.ceil(math.max(Kit.textWidth(shown, 20, "Body"), Kit.textWidth("0:00 left", 20, "Body"))) + 4, 28)
		end
	end

	return {
		root = panel.root,
		set = set,
		setTime = setTime,
		layout = layout,
		open = function()
			-- round 27: while an event runs the panel opens at the top of its list, on the event's row (the list keeps
			-- its scroll between opens)
			if state and state.event then
				list.CanvasPosition = Vector2.zero
			end
			Kit.open(panel.root, panel.pop)
		end,
		close = function()
			Kit.close(panel.root, panel.pop)
		end,
		closeButton = panel.close.button,
		biomePicked = biomePicked,
	}
end

return OddsPanel
