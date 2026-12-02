--!strict
-- Dig for Animals: Gui/DiveSummary
-- Install: StarterPlayerScripts/Client/Gui/DiveSummary (ModuleScript)
--
-- The card after every dig (draft, round 5, 2026-12-02), in place of the old DiveController's
-- banners: why the dig ended (its END_TEXT reasons: the lantern went out, the cage was full, you
-- pulled the rope, the bottom of the world, or the rock was too hard for your Dig Power), where
-- and how deep, and a card for every animal caught (rarity, mutation, NEW! for a first catch).
-- Animals that did not fit your burrow wait for the burrow-full choice that follows
-- (BurrowController.OfferHeld), so their cards say NO ROOM and the note says what comes next.
-- One button. Renders data handed to set(); the server decides the haul. Not wired into the
-- game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Assets = require(script.Parent.Assets)

local DiveSummary = {}

export type Catch = {
	id: string,
	name: string,
	rarity: string,
	mutation: { name: string, color: Color3 }?,
	new: boolean?, -- first of its kind in the Index
	held: boolean?, -- did not fit the burrow (the burrow-full choice comes next)
}
export type State = {
	reason: string, -- "Lantern" | "CageFull" | "Surface" | "Floor" | "Limit"
	depth: number, -- metres
	biome: { name: string, chip: Color3 },
	record: boolean?, -- the deepest you have ever been
	haul: { Catch },
	income: string?, -- what the banked animals add: "+46/s"
	locked: { name: string, need: string }?, -- Limit: the biome training opens next
	note: string?, -- overrides the note line
}
export type DiveSummary = {
	root: Frame,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	open: () -> (),
	close: () -> (),
	closeButton: TextButton,
	ok: TextButton,
}

local WIDTH, HEIGHT = 720, 430
local CARD_W, CARD_H = 124, 152

local REASONS = {
	Lantern = { title = "LANTERN OUT!", icon = "icon_lantern", line = "Your light ran out. Up you go!" },
	CageFull = { title = "CAGE FULL!", icon = "icon_cage", line = "No room for more. Up you go!" },
	Surface = { title = "BACK UP!", icon = "icon_rope", line = "You pulled the rope." },
	Floor = { title = "ROCK BOTTOM!", icon = "icon_lantern", line = "You reached the bottom of the world!" },
	Limit = { title = "TOO HARD!", icon = "icon_hammer", line = "The rock below is too hard for your Dig Power." },
}

local function clear(container: Instance)
	for _, child in container:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

-- One caught animal on a paper card: its portrait on a plate in its rarity's colour, the name,
-- a rarity chip, and a tag for NEW! or NO ROOM.
local function animalCard(parent: Instance, c: Catch, order: number)
	local holder = Kit.frame({ Name = c.id, Size = UDim2.fromOffset(CARD_W, CARD_H), LayoutOrder = order, ZIndex = 6, Parent = parent })
	local card = Kit.frame({ Name = "Card", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Color.Paper, ZIndex = 6, Parent = holder })
	Kit.corner(card, 12)
	Kit.stroke(card, 2.5)
	local grain = Kit.tile("paper", 128, { ImageTransparency = 0.3, ZIndex = 6, Parent = card })
	Kit.corner(grain, 12)
	local rarity = Theme.Rarity[c.rarity] or Theme.Rarity.Common
	local plate = Kit.frame({ Name = "Plate", Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, 72), BackgroundColor3 = rarity:Lerp(Color3.new(1, 1, 1), 0.4), ZIndex = 7, Parent = card })
	Kit.corner(plate, 9)
	Kit.stroke(plate, 2.5)
	local studs = Kit.tile("stud", 18, { ImageTransparency = 0.6, ZIndex = 7, Parent = plate })
	Kit.corner(studs, 9)
	Kit.image("animal_" .. c.id, { Name = "Portrait", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(84, 84), ZIndex = 8, Parent = plate })
	if c.mutation then
		Kit.chip({ Parent = plate, Text = string.upper(c.mutation.name), Color = c.mutation.color, Height = 26, TextSize = 17, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, -2, 1, 6), ZIndex = 9 })
	end
	-- 17 units: 12.7 px on the smallest phone (panels draw at 0.747 there); long names wrap
	Kit.text({ Name = "Name", Text = string.upper(c.name), Position = UDim2.fromOffset(4, 82), Size = UDim2.new(1, -8, 0, 38), TextSize = 17, Font = "Display", Color = Theme.Color.PaperInk, Stroke = 0, Wrap = true, ZIndex = 7, Parent = card })
	Kit.chip({ Parent = card, Text = string.upper(c.rarity), Color = rarity, Height = 26, TextSize = 17, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 121), ZIndex = 7 })
	if c.held then
		card.BackgroundColor3 = Theme.Color.Paper:Lerp(Color3.fromRGB(150, 150, 160), 0.35)
		Kit.tag({ Text = "NO ROOM", Swatch = "Grey", Position = UDim2.new(0.5, 0, 0, 4), Rotation = -6, TextSize = 17, Height = 28, ZIndex = 10, Parent = holder })
	elseif c.new then
		local tag = Kit.tag({ Text = "NEW!", Swatch = "Yellow", Position = UDim2.new(1, -14, 0, 6), Rotation = 12, TextSize = 18, Height = 28, ZIndex = 10, Parent = holder })
		Kit.rock(tag, 6, 1.4)
	end
end

function DiveSummary.new(gui: ScreenGui): DiveSummary
	local panel = Kit.panel({ Name = "DiveSummary", Title = "BACK UP!", Icon = "icon_rope", Width = WIDTH, Height = HEIGHT, Body = "Dark", Parent = gui })
	local body = panel.body

	-- where and how deep: [biome colour] BIOME  23 m  (NEW RECORD!)
	local where = Kit.frame({ Name = "Where", Position = UDim2.fromOffset(0, 6), Size = UDim2.new(1, 0, 0, 38), ZIndex = 5, Parent = body })
	Kit.list(where, true, 10, "center")
	local chip = Kit.frame({ Name = "Chip", Size = UDim2.fromOffset(24, 24), BackgroundColor3 = Color3.new(1, 1, 1), LayoutOrder = 1, ZIndex = 6, Parent = where })
	Kit.corner(chip, 6)
	Kit.stroke(chip, 2.5)
	local biomeText = Kit.text({ Name = "Biome", Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 26, Font = "Display", Stroke = 3, LayoutOrder = 2, ZIndex = 6, Parent = where })
	local depthText = Kit.text({ Name = "Depth", Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 26, Font = "Display", Color = Theme.Color.Coin, Stroke = 3, LayoutOrder = 3, ZIndex = 6, Parent = where })
	local record = Kit.tag({ Text = "NEW RECORD!", Swatch = "Yellow", Position = UDim2.new(), TextSize = 18, Height = 30, ZIndex = 7, Parent = where })
	record.LayoutOrder = 4
	local reasonText = Kit.text({ Name = "Reason", Text = "", Position = UDim2.fromOffset(12, 44), Size = UDim2.new(1, -24, 0, 24), TextSize = 19, Font = "Body", Color = Color3.fromRGB(200, 206, 235), Stroke = 0, ZIndex = 5, Parent = body })

	local section = Kit.section(body, "YOUR CATCH", 1, WIDTH - 28)
	section.Position = UDim2.fromOffset(0, 70)

	-- the cards: one row, centred; a big cage's haul scrolls sideways. 14 units of room above
	-- the cards for the tilted NEW! stickers (the scroller clips; 2 cut their tops off)
	local row = Kit.scroll({ Name = "Cards", Position = UDim2.fromOffset(8, 100), Size = UDim2.new(1, -16, 0, CARD_H + 26), ScrollingDirection = Enum.ScrollingDirection.X, AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollBarThickness = 6, ZIndex = 5, Parent = body })
	local rowList = Kit.list(row, true, 10, "center")
	rowList.VerticalAlignment = Enum.VerticalAlignment.Top
	Kit.padding(row, 6, 14, 6, 6)
	local empty = Kit.frame({ Name = "Empty", Position = UDim2.fromOffset(20, 120), Size = UDim2.new(1, -40, 0, 140), ZIndex = 5, Parent = body })
	Kit.image("icon_paw", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(64, 64), ImageTransparency = 0.3, ZIndex = 6, Parent = empty })
	Kit.text({ Text = "NO ANIMALS THIS TIME", Position = UDim2.fromOffset(0, 70), Size = UDim2.new(1, 0, 0, 30), TextSize = 26, Font = "Display", Stroke = 3, ZIndex = 6, Parent = empty })
	Kit.text({ Text = "Dens hide all the way down. Dig deeper before your light runs out!", Position = UDim2.fromOffset(0, 102), Size = UDim2.new(1, 0, 0, 36), TextSize = 19, Font = "Body", Color = Color3.fromRGB(200, 206, 235), Stroke = 0, Wrap = true, ZIndex = 6, Parent = empty })

	-- the note (what comes next) and the button share the bottom row
	local note = Kit.text({ Name = "Note", Text = "", Position = UDim2.new(0, 14, 1, -66), Size = UDim2.new(1, -270, 0, 58), TextSize = 19, Font = "Body", Color = Color3.fromRGB(200, 206, 235), Stroke = 0, X = "left", Wrap = true, Rich = true, ZIndex = 5, Parent = body })
	local ok = Kit.button({ Name = "Ok", Swatch = "Green", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -10, 1, -8), Size = UDim2.fromOffset(220, 62), Text = "NICE!", TextSize = 32, Corner = 12, Lip = 6, ZIndex = 8, Parent = body })

	local profile: Device.Profile? = nil

	local function set(s: State)
		local r = REASONS[s.reason] or REASONS.Surface
		panel.title.Text = r.title
		local icon = panel.icon
		if icon then
			Assets.Apply(icon, r.icon)
		end
		chip.BackgroundColor3 = s.biome.chip
		biomeText.Text = string.upper(s.biome.name)
		depthText.Text = `{math.floor(s.depth)} m`
		record.Visible = s.record == true
		reasonText.Text = r.line

		clear(row)
		local held = 0
		for i, c in s.haul do
			animalCard(row, c, i)
			if c.held then
				held += 1
			end
		end
		row.Visible = #s.haul > 0
		empty.Visible = #s.haul == 0
		local label = ok.label
		if label then
			label.Text = if #s.haul > 0 then "NICE!" else "OK"
		end

		local gold = "#FFD648"
		local text = s.note
		if not text then
			if held > 0 then
				text = `{held} did not fit your burrow. <font color="{gold}">Pick who stays next.</font>`
			elseif s.reason == "Limit" and s.locked then
				text = `Train at your boulder: <font color="{gold}">{s.locked.need} Dig Power</font> opens {string.upper(s.locked.name)}.`
			elseif s.income and #s.haul > 0 then
				text = `Your burrow now earns <font color="{gold}">{s.income}</font> more.`
			else
				text = ""
			end
		end
		note.Text = text
		-- the title's length moves the header icon on phones (Kit.panelCompact)
		local p = profile
		if p then
			Kit.fitPanel(panel, p, gui, WIDTH, HEIGHT)
		end
	end

	local function layout(p: Device.Profile)
		profile = p
		Kit.fitPanel(panel, p, gui, WIDTH, HEIGHT)
	end

	return {
		root = panel.root,
		set = set,
		layout = layout,
		open = function()
			Kit.open(panel.root, panel.pop)
		end,
		close = function()
			Kit.close(panel.root, panel.pop)
		end,
		closeButton = panel.close.button,
		ok = ok.button,
	}
end

return DiveSummary
