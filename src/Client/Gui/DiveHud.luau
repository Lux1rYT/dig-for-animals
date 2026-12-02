--!strict
-- Dig for Animals: Gui/DiveHud
-- Install: StarterPlayerScripts/Client/Gui/DiveHud (ModuleScript)
--
-- The dig loop's screens (draft, round 5, 2026-12-02), on the game's own rules (Phases 1 to 3:
-- GameConfig.Dive, Lanterns, Cages, Coax; decisions Q4, Q5, Q18) and the old DiveController's
-- flow: at your dig spot pick a biome Dig Power has opened and a snack; ride down for free; dig
-- while the lantern burns; at a den COAX (or SKIP it) and tap as the ring hits the snack; up you
-- go when the lantern is out, the cage is full or you PULL UP. The world brief changes the map,
-- not these rules.
--   picker   at the dig spot: "DIG TO" with < > over the open biomes, a note line for the
--            controller's hints ("Free ride down!", "Lantern back in 12 s", "Next: 2.5K Dig
--            Power"), and this dig's snack with the luck the dig rolls with (tap: the snack
--            picker). Phones: centred above the big DIG in the bottom centre (round 20; until then
--            between the move stick and DIG), scaled to fit between the stick and the jump button;
--            bigger screens: the context slot. Toasts.setLift(
--            bottomTaken()) keeps toasts above it
--   dig bar  while digging, in the depth gauge's place (phones: Roblox's top bar row): the
--            biome, how deep you are, and the lantern's light running out (red under 10 s)
--   cage     phones: a counter beside the dig bar (the daily gift's place in that row); bigger
--            screens: a strip of slots with each catch's portrait, under the coins (the menu's
--            place while digging)
--   buttons  PULL UP (end the dig) in the Odds button's slot; SKIP (leave a den) beside it on
--            phones (under it would reach Roblox's jump button), under it elsewhere
--   hint     one line on paper: under the top bar on the left (phones), else under the cage
--   ring     the coax ring, mid-screen, shrinking onto the snack. Drawn from CoaxMath: scale 3 at
--            the start, 1 on the snack, the tap window is the green band (scale 1 +- 2 x
--            windowMs / durationMs); EASY / TRICKY / WILD by rarity; NOW! inside the window
-- Hud.setMode("dive") hides the menu, the depth gauge, Odds and the gift; Hud.setAction("dig" |
-- "coax" | "tap" | "wait") sets the round button. Renders data handed to set(); the server runs
-- the dig. Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Assets = require(script.Parent.Assets)

local DiveHud = {}

export type Biome = { name: string, chip: Color3 }
export type Ring = {
	class: string, -- "Easy" | "Tricky" | "Wild" (GameConfig.Coax.classByRarity)
	scale: number, -- CoaxMath.ringScale(elapsedMs, class)
	band: number, -- the tap window in scale: 2 x windowMs / durationMs
	now: boolean, -- inside the window
}
export type State = {
	mode: string, -- "off" | "spot" | "dive"
	biomes: { Biome },
	target: number, -- the picked biome (an open one)
	open: number, -- the deepest open biome
	note: string?, -- the picker's note line; nil: "Free ride down!"
	snack: { id: string, name: string, count: number }?,
	luck: number, -- shovel x snack, capped: what this dig rolls with
	depth: number, -- metres
	lanternLeft: number, -- seconds
	lanternMax: number,
	capacity: number,
	caught: { { id: string, rarity: string } },
	den: boolean?, -- at a den: SKIP shows
	ring: Ring?,
	hint: string?,
	calm: boolean?, -- round 7: the first dig shows no PULL UP or SKIP (the first minute has one button)
	rush: { biome: number, left: string }?, -- round 9: a Gold Rush in this biome, "2:41" left
}
export type DiveHud = {
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	prevButton: TextButton,
	nextButton: TextButton,
	snackButton: TextButton,
	pullButton: TextButton,
	skipButton: TextButton,
	bottomTaken: () -> number, -- px the picker takes at the bottom of a phone (0 when hidden)
	setHidden: (boolean) -> (), -- round 17: slides away for the biome reveal, and back
	reserveTop: (number?) -> (), -- round 7: keep the ring under this screen line (the guide's), nil frees it
	topTaken: () -> number?, -- round 7: the dig bar's lower edge when it stands under the top bar (bigger screens)
}

local CLASS = {
	Easy = { swatch = "Green", text = "EASY" },
	Tricky = { swatch = "Orange", text = "TRICKY" },
	Wild = { swatch = "Red", text = "WILD" },
}
local PICK_W, PICK_H = 440, 178
local BAR_W = 304
local STRIP_W = 560
local PLATE = 104 -- the snack plate: the ring's size at scale 1
local RING_BOX = 3 * PLATE + 32 -- the ring at scale 3 with its strokes
local LOW_LIGHT = 10 -- seconds of light left when the bar turns red
local SNACK_NOW = Color3.fromRGB(255, 236, 120) -- ArtConfig.Coax.snackNow

local function luckText(luck: number): string
	local text = string.format("%.2f", math.floor(luck * 100 + 1e-6) / 100)
	return "x" .. (text:gsub("0+$", ""):gsub("%.$", ""))
end

local function clear(container: Instance)
	for _, child in container:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

-- The navy plate the depth gauge uses, for the HUD's own cards.
local function navy(parent: Instance, radius: number, z: number): Frame
	local plate = Kit.frame({ Name = "Plate", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = z, Parent = parent })
	Kit.corner(plate, radius)
	Kit.stroke(plate, 3)
	Kit.gradient(plate, Theme.Color.BodyTop, Theme.Color.BodyBottom)
	return plate
end

function DiveHud.new(gui: ScreenGui, topRow: GuiObject?): DiveHud
	-- round 17: every cluster slides off its nearest edge while the biome reveal plays (Kit.hider)
	local hider = Kit.hider()
	local function cluster(name: string, w: number, h: number, anchor: Vector2): (Frame, UIScale)
		local frame = Kit.frame({ Name = name, Size = UDim2.fromOffset(w, h), AnchorPoint = anchor, ZIndex = 10, Parent = gui })
		local fit = Kit.new("UIScale", { Name = "Fit", Parent = frame })
		hider.add(frame)
		return frame, fit
	end

	-------------------------------------------------------------------- picker (at the dig spot)
	local picker, pickerFit = cluster("DigPicker", PICK_W, PICK_H, Vector2.zero)
	Kit.shadow(picker, 5, 18, 0.5)
	local card = navy(picker, 18, 10)
	local cardStuds = Kit.tile("stud", 26, { ImageTransparency = 0.9, ZIndex = 10, Parent = card })
	Kit.corner(cardStuds, 18)
	local rim = Kit.frame({ Name = "Rim", Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6), ZIndex = 10, Parent = card })
	Kit.corner(rim, 15)
	Kit.stroke(rim, 3, Theme.Color.CrateBottom)
	-- 72-unit buttons: 46 px on the smallest phone, where the card draws at 0.92 of the HUD
	-- scale (0.644); 64 units would draw 41 px, under the 44 px rule
	local prev = Kit.button({ Name = "Prev", Swatch = "Dark", Size = UDim2.fromOffset(72, 72), Position = UDim2.fromOffset(10, 10), Text = "<", TextSize = 36, Corner = 14, Lip = 6, ZIndex = 11, Parent = card })
	local nextB = Kit.button({ Name = "Next", Swatch = "Dark", AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(72, 72), Position = UDim2.new(1, -10, 0, 10), Text = ">", TextSize = 36, Corner = 14, Lip = 6, ZIndex = 11, Parent = card })
	local plate = Kit.frame({ Name = "Biome", Position = UDim2.fromOffset(90, 10), Size = UDim2.new(1, -180, 0, 72), BackgroundColor3 = Color3.new(1, 1, 1), ClipsDescendants = true, ZIndex = 11, Parent = card })
	Kit.corner(plate, 14)
	Kit.stroke(plate, 3)
	local plateGradient = Kit.gradient(plate, Color3.new(1, 1, 1), Color3.new(1, 1, 1))
	local plateStuds = Kit.tile("stud", 22, { ImageTransparency = 0.6, ZIndex = 11, Parent = plate })
	Kit.corner(plateStuds, 14)
	local cream = Color3.fromRGB(255, 245, 220)
	Kit.text({ Name = "DigTo", Text = "DIG TO", Position = UDim2.fromOffset(0, 2), Size = UDim2.new(1, 0, 0, 20), TextSize = 19, Font = "Display", Color = cream, Stroke = 2, ZIndex = 12, Parent = plate })
	local biomeName = Kit.text({ Name = "Name", Text = "", Position = UDim2.fromOffset(6, 21), Size = UDim2.new(1, -12, 0, 30), TextSize = 26, Font = "Display", Stroke = 3, ZIndex = 12, Parent = plate })
	biomeName.TextScaled = true
	Kit.new("UITextSizeConstraint", { MaxTextSize = 26, MinTextSize = 20, Parent = biomeName })
	-- 19 units: 12.2 px on the smallest phone; notes are kept to about 24 letters
	local note = Kit.text({ Name = "Note", Text = "", Position = UDim2.fromOffset(4, 50), Size = UDim2.new(1, -8, 0, 20), TextSize = 19, Font = "Body", Color = cream, Stroke = 2, ZIndex = 12, Parent = plate })
	note.TextTruncate = Enum.TextTruncate.AtEnd
	-- round 9: a Gold Rush on the picked biome: a gold sticker over the card's top-right corner, above the
	-- arrow, with the time left (on the top edge's middle it covered "DIG TO" on the iPhone 7 capture)
	local rushTag = Kit.tag({ Text = "GOLD RUSH!", Swatch = "Yellow", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 12, 0, -6), Rotation = 6, TextSize = 19, Height = 30, ZIndex = 14, Parent = picker })
	rushTag.Visible = false
	-- this dig's snack: the whole row is one button that opens the snack picker (Q5: one a dig).
	-- 14 units under the arrows: 9 px on the smallest phone (6 units drew 3.9 px)
	local snack = Kit.button({ Name = "Snack", Swatch = "Yellow", Size = UDim2.new(1, -20, 0, 72), Position = UDim2.fromOffset(10, 96), Corner = 14, Lip = 6, ZIndex = 11, Parent = card })
	local snackIcon = Kit.image("snack_Carrot", { Name = "SnackIcon", Size = UDim2.fromOffset(50, 50), LayoutOrder = 1, ZIndex = 13, Parent = snack.content })
	local snackText = Kit.text({ Name = "SnackName", Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 22, Font = "Display", Stroke = 2.5, LayoutOrder = 2, ZIndex = 13, Parent = snack.content })
	local luckPill = Kit.frame({ Name = "Luck", Size = UDim2.fromOffset(0, 40), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Ink, BackgroundTransparency = 0.3, LayoutOrder = 3, ZIndex = 12, Parent = snack.content })
	Kit.round(luckPill)
	Kit.padding(luckPill, 6, 0, 14, 0)
	Kit.list(luckPill, true, 4)
	Kit.image("icon_clover", { Size = UDim2.fromOffset(32, 32), LayoutOrder = 1, ZIndex = 13, Parent = luckPill })
	-- the body font, like the HUD's luck chip ("x1.25"; the display font has no small x)
	local luckValue = Kit.text({ Name = "Value", Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 23, Font = "Body", Color = Color3.fromRGB(160, 250, 120), Stroke = 2, LayoutOrder = 2, ZIndex = 13, Parent = luckPill })

	-------------------------------------------------------------------- dig bar (the depth gauge's place)
	local bar, barFit = cluster("DigBar", BAR_W, 92, Vector2.new(0.5, 0))
	Kit.shadow(bar, 4, 16, 0.6)
	navy(bar, 16, 10)
	local barChip = Kit.frame({ Name = "BiomeChip", BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 11, Parent = bar })
	Kit.corner(barChip, 4)
	Kit.stroke(barChip, 2)
	local barTitle = Kit.text({ Name = "Biome", Text = "", TextSize = 22, Font = "Display", Stroke = 2.5, X = "left", ZIndex = 11, Parent = bar })
	local titleFit = Kit.new("UITextSizeConstraint", { MaxTextSize = 22, MinTextSize = 18, Parent = barTitle })
	local depthText = Kit.text({ Name = "Depth", Text = "", AnchorPoint = Vector2.new(1, 0), TextSize = 22, Font = "Display", Color = Theme.Color.Coin, Stroke = 2.5, X = "right", ZIndex = 11, Parent = bar })
	local lamp = Kit.image("icon_lantern", { Name = "Lantern", ZIndex = 12, Parent = bar })
	local fuel = Kit.progress({ Size = UDim2.new(1, -64, 0, 28), Fill = 1, Swatch = "Yellow", Text = "", TextSize = 18, ZIndex = 11, Parent = bar })
	local fuelGradient = fuel.fill:FindFirstChildOfClass("UIGradient")

	-------------------------------------------------------------------- cage (strip, or a counter on phones)
	local strip, stripFit = cluster("Cage", STRIP_W, 76, Vector2.new(0.5, 0))
	Kit.image("icon_cage", { Name = "Icon", Position = UDim2.fromOffset(0, 2), Size = UDim2.fromOffset(64, 64), ZIndex = 12, Parent = strip })
	local stripCount = Kit.text({ Name = "Count", Text = "", Position = UDim2.fromOffset(0, 50), Size = UDim2.fromOffset(64, 26), TextSize = 21, Font = "Display", Stroke = 2.5, ZIndex = 13, Parent = strip })
	local slots = Kit.frame({ Name = "Slots", Position = UDim2.fromOffset(72, 6), Size = UDim2.new(1, -72, 0, 64), ZIndex = 11, Parent = strip })
	Kit.list(slots, true, 6)
	local counter, counterFit = cluster("CageCount", 132, 56, Vector2.new(1, 0.5))
	navy(counter, 14, 10)
	Kit.image("icon_cage", { Name = "Icon", Position = UDim2.fromOffset(4, 2), Size = UDim2.fromOffset(52, 52), ZIndex = 12, Parent = counter })
	local counterText = Kit.text({ Name = "Count", Text = "", Position = UDim2.fromOffset(56, 0), Size = UDim2.new(1, -62, 1, 0), TextSize = 24, Font = "Display", Stroke = 2.5, ZIndex = 12, Parent = counter })

	-------------------------------------------------------------------- PULL UP and SKIP
	local pull, pullFit = cluster("PullUp", 164, 64, Vector2.new(1, 0))
	local pullButton = Kit.button({ Name = "PullUp", Swatch = "Red", Size = UDim2.fromScale(1, 1), Text = "PULL UP", TextSize = 22, Icon = "icon_rope", IconSize = 42, Corner = 12, Lip = 6, ZIndex = 10, Parent = pull })
	local skip, skipFit = cluster("Skip", 124, 64, Vector2.new(1, 0))
	-- navy, not grey: grey is this GUI's "can't" (the picker's dead arrow); SKIP is a real choice
	local skipButton = Kit.button({ Name = "Skip", Swatch = "Dark", Size = UDim2.fromScale(1, 1), Text = "SKIP", TextSize = 26, Corner = 12, Lip = 6, ZIndex = 10, Parent = skip })

	-------------------------------------------------------------------- hint (one line on paper)
	local hint, hintFit = cluster("Hint", 0, 0, Vector2.zero)
	hint.AutomaticSize = Enum.AutomaticSize.XY
	hint.BackgroundColor3 = Theme.Color.Paper
	hint.BackgroundTransparency = 0.04
	Kit.corner(hint, 10)
	Kit.stroke(hint, 2.5)
	Kit.padding(hint, 12, 6, 12, 6)
	local hintText = Kit.text({ Name = "Text", Text = "", Size = UDim2.new(), TextSize = 19, Font = "Body", Color = Theme.Color.PaperInk, Stroke = 0, X = "left", Wrap = true, ZIndex = 11, Parent = hint })
	hintText.AutomaticSize = Enum.AutomaticSize.XY
	Kit.new("UISizeConstraint", { MaxSize = Vector2.new(460, 120), Parent = hintText })

	-------------------------------------------------------------------- coax ring (mid-screen)
	local ringRoot, ringFit = cluster("CoaxRing", RING_BOX, RING_BOX, Vector2.new(0.5, 0.5))
	local centre = UDim2.fromScale(0.5, 0.5)
	-- the tap window: a band from scale 1 - band to 1 + band (sized in set())
	local window = Kit.frame({ Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = centre, ZIndex = 11, Parent = ringRoot })
	Kit.round(window)
	local windowStroke = Kit.stroke(window, 10, Theme.Swatch.Green.top, 0.45)
	local target = Kit.frame({ Name = "Snack", AnchorPoint = Vector2.new(0.5, 0.5), Position = centre, Size = UDim2.fromOffset(PLATE, PLATE), BackgroundColor3 = Theme.Color.Paper, ZIndex = 12, Parent = ringRoot })
	Kit.round(target)
	Kit.stroke(target, 4)
	local snackOnTarget = Kit.image("snack_Carrot", { AnchorPoint = Vector2.new(0.5, 0.5), Position = centre, Size = UDim2.fromScale(0.76, 0.76), ZIndex = 13, Parent = target })
	-- the shrinking ring: ink, white, ink (a sticker edge), above the snack so it stays in
	-- sight in the late half of the window, when it is smaller than the plate
	local ring = Kit.frame({ Name = "Ring", AnchorPoint = Vector2.new(0.5, 0.5), Position = centre, Size = UDim2.fromOffset(PLATE, PLATE), ZIndex = 14, Parent = ringRoot })
	Kit.round(ring)
	Kit.stroke(ring, 14)
	local ringFace = Kit.frame({ Name = "Face", AnchorPoint = Vector2.new(0.5, 0.5), Position = centre, Size = UDim2.new(1, 6, 1, 6), ZIndex = 14, Parent = ring })
	Kit.round(ringFace)
	local ringStroke = Kit.stroke(ringFace, 8, Color3.new(1, 1, 1))
	-- the class hangs under the plate like a name tag (in the box's corner it floated far from the
	-- ring on the iPad capture); NOW! sits on top of the plate
	local classHolder = Kit.frame({ Name = "Class", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.5, PLATE / 2 - 10), Size = UDim2.fromOffset(0, 34), ZIndex = 15, Parent = ringRoot })
	local nowTag = Kit.tag({ Text = "NOW!", Swatch = "Green", Position = UDim2.new(0.5, 0, 0.5, -PLATE / 2 - 4), Rotation = -8, TextSize = 22, Height = 34, ZIndex = 16, Parent = ringRoot })

	-------------------------------------------------------------------- state
	local profile: Device.Profile? = nil
	local last: State? = nil
	local reserveAbs: number? = nil -- the guide's line bottom, absolute px (round 7)
	local stripNormal, stripCalm = UDim2.new(), UDim2.new() -- the cage strip's two places (bigger screens)

	local function setSlots(s: State)
		clear(slots)
		local cap = math.max(s.capacity, 1)
		-- 60 units a slot, smaller for a big cage so the strip keeps one row (40 at the least)
		local slotSize = math.clamp(math.floor((STRIP_W - 72 - (cap - 1) * 6) / cap), 40, 60)
		-- the strip is as wide as its slots (a 3-slot pouch at the full 560 units ran into the dig bar)
		strip.Size = UDim2.fromOffset(math.min(STRIP_W, 72 + cap * slotSize + (cap - 1) * 6), 76)
		for i = 1, cap do
			local a = s.caught[i]
			local tint = if a then (Theme.Rarity[a.rarity] or Theme.Rarity.Common):Lerp(Color3.new(1, 1, 1), 0.45) else Color3.fromRGB(30, 34, 60)
			local slot = Kit.frame({ Name = "Slot" .. i, Size = UDim2.fromOffset(slotSize, slotSize), BackgroundColor3 = tint, BackgroundTransparency = if a then 0 else 0.25, LayoutOrder = i, ZIndex = 11, Parent = slots })
			Kit.corner(slot, 10)
			Kit.stroke(slot, if a then 3 else 2.5, if a then nil else Color3.fromRGB(150, 156, 196))
			if a then
				Kit.image("animal_" .. a.id, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.05, 1.05), ZIndex = 12, Parent = slot })
			end
		end
	end

	local function set(s: State)
		last = s
		local spot, diving = s.mode == "spot", s.mode == "dive"
		local phone = profile ~= nil and (profile :: Device.Profile).kind == "phone"
		local coaxing = diving and s.ring ~= nil
		picker.Visible = spot
		bar.Visible = diving
		strip.Visible = diving and not phone
		counter.Visible = diving and phone
		pull.Visible = diving and not s.calm
		skip.Visible = diving and s.den == true and not coaxing and not s.calm
		hint.Visible = diving and s.hint ~= nil and s.hint ~= ""
		ringRoot.Visible = coaxing

		-- picker
		local b = s.biomes[math.clamp(s.target, 1, #s.biomes)]
		plateGradient.Color = ColorSequence.new(b.chip:Lerp(Color3.new(1, 1, 1), 0.2), b.chip:Lerp(Color3.new(0, 0, 0), 0.25))
		biomeName.Text = string.upper(b.name)
		local rush = s.rush
		local rushHere = rush ~= nil and rush.biome == s.target
		local rushOpen = rush ~= nil and rush.biome <= s.open and not rushHere
		rushTag.Visible = rushHere
		if rush and rushHere then
			local label = rushTag:FindFirstChildWhichIsA("TextLabel")
			if label then
				label.Text = `GOLD RUSH!  {rush.left}`
			end
		end
		-- the controller's own note first; then a pointer to a rush in another open biome
		note.Text = s.note or (if rush and rushOpen then `Gold Rush in {s.biomes[rush.biome].name}!` else "Free ride down!")
		Kit.setSwatch(prev, if s.target > 1 then "Dark" else "Grey")
		Kit.setSwatch(nextB, if s.target < s.open then "Dark" else "Grey")
		if s.snack then
			Assets.Apply(snackIcon, "snack_" .. s.snack.id)
			snackIcon.Visible = true
			snackText.Text = `{string.upper(s.snack.name)} x{s.snack.count}`
		else
			snackIcon.Visible = false
			snackText.Text = "NO SNACK"
		end
		luckValue.Text = luckText(s.luck)

		-- dig bar
		barChip.BackgroundColor3 = b.chip
		barTitle.Text = string.upper(b.name)
		depthText.Text = `{math.floor(s.depth)} m`
		local low = s.lanternLeft < LOW_LIGHT
		fuel.set(s.lanternLeft / math.max(s.lanternMax, 1), `{math.ceil(s.lanternLeft)} s`)
		if fuelGradient then
			local from = if low then Theme.Swatch.Red.top else Theme.Swatch.Yellow.top
			local to = if low then Theme.Swatch.Red.bottom else Theme.Swatch.Orange.bottom
			fuelGradient.Color = ColorSequence.new(from, to)
		end
		lamp.ImageColor3 = if low then Color3.fromRGB(255, 170, 160) else Color3.new(1, 1, 1)

		-- cage
		local full = #s.caught >= s.capacity
		stripCount.Text = `{#s.caught}/{s.capacity}`
		counterText.Text = stripCount.Text
		stripCount.TextColor3 = if full then Theme.Color.Coin else Color3.new(1, 1, 1)
		counterText.TextColor3 = stripCount.TextColor3
		if strip.Visible then
			-- the calm first dig shows no coins yet (Hud.setOnly), so the strip takes their place at the top
			strip.Position = if s.calm then stripCalm else stripNormal
			setSlots(s)
		end

		hintText.Text = s.hint or ""

		-- ring
		local r = s.ring
		if r then
			local c = CLASS[r.class] or CLASS.Easy
			clear(classHolder)
			Kit.chip({ Parent = classHolder, Text = c.text, Color = Theme.Swatch[c.swatch].bottom, Height = 34, TextSize = 21, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), ZIndex = 15 })
			local inner = PLATE * (1 - r.band)
			window.Size = UDim2.fromOffset(inner, inner)
			windowStroke.Thickness = PLATE * r.band
			windowStroke.Transparency = if r.now then 0.2 else 0.5
			local d = PLATE * math.clamp(r.scale, 0.4, 3)
			ring.Size = UDim2.fromOffset(d, d)
			ringStroke.Color = if r.now then Theme.Swatch.Green.top else Color3.new(1, 1, 1)
			target.BackgroundColor3 = if r.now then SNACK_NOW else Theme.Color.Paper
			nowTag.Visible = r.now
			if s.snack then
				Assets.Apply(snackOnTarget, "snack_" .. s.snack.id)
			end
		end
		hider.placed()
	end

	-------------------------------------------------------------------- layout
	local function layout(p: Device.Profile)
		profile = p
		local u = p.hud
		local edge = math.floor(10 * math.max(u, 1))
		local top = edge + (p.insetTop or 0)
		local phone = p.kind == "phone"
		local area = gui.AbsoluteSize
		-- Roblox's top bar row is about 58 px: on the biggest phones 64 units at the HUD scale
		-- stuck out of it (measured), so what sits in the row is capped to the row
		local rowH = if topRow then topRow.AbsoluteSize.Y else 58
		local gearFit = math.min(u, (rowH - 2) / 64) -- Hud's gear and gift: the same rule
		local rowFit = math.min(u, (rowH - 2) / 56)
		local beside = edge + (64 + 14) * gearFit -- the gift's slot, left of the gear
		for _, fit in { stripFit, pullFit, skipFit, hintFit } do
			fit.Scale = u
		end
		barFit.Scale = if phone then rowFit else u
		counterFit.Scale = rowFit

		-- picker
		if phone then
			-- round 20: above the big DIG, which Hud puts in the bottom centre in the hub (where the picker shows),
			-- centred, as wide as fits between the move stick's usual spot and Roblox's jump button; 0.632 is the
			-- least that keeps its text at 12 px and its buttons at 44 px
			local small = math.min(p.viewport.X, p.viewport.Y) <= 500
			local stickRight = if small then 40 + 110 else 60 + 160
			local jumpLeft = area.X - (if small then 95 else 170)
			local edge = math.floor(10 * math.max(u, 1))
			-- and left of the HUD's right-hand stack (the stats are 260 units wide at the right edge; MY ANIMALS
			-- and Odds sit under them), 12 px clear
			local statsLeft = area.X - edge - 260 * u
			local left, right = stickRight + 10, math.min(jumpLeft - 10, statsLeft - 12)
			pickerFit.Scale = math.min(u * 0.92, (right - left) / PICK_W)
			local digTop = area.Y - (edge + 8 * u) - Theme.Size.digH * u
			picker.AnchorPoint = Vector2.new(0.5, 1)
			picker.Position = UDim2.fromOffset((left + right) / 2, digTop - 12)
		else
			-- the context slot (SmashHud and CatchCard use it too)
			pickerFit.Scale = u
			picker.AnchorPoint = Vector2.new(0.5, 0)
			local below = if p.touch then 122 + 16 + 88 + 18 else 108
			picker.Position = UDim2.new(0.5, 0, 0, top + below * u)
		end

		-- dig bar: the depth gauge's place; phones put it in the top bar row, 56 units tall
		local compact = phone and topRow ~= nil
		if compact and topRow then
			bar.Parent = topRow
			bar.AnchorPoint = Vector2.new(0.5, 0.5)
			-- centred in the room left of the cage counter (centred in the whole row it ran into
			-- the counter on the iPhone 7), and as wide as that room allows up to 320 units (268
			-- cut "CRYSTAL FALLS" on the Galaxy A16)
			local counterLeft = topRow.AbsoluteSize.X - beside - 132 * rowFit
			bar.Size = UDim2.fromOffset(math.clamp(math.floor((counterLeft - 16) / rowFit), 268, 320), 56)
			bar.Position = UDim2.new(0, counterLeft / 2, 0.5, 0)
		else
			bar.Parent = gui
			bar.AnchorPoint = Vector2.new(0.5, 0)
			bar.Position = UDim2.new(0.5, 0, 0, top)
			bar.Size = UDim2.fromOffset(BAR_W, 92)
		end
		-- compact: an 18-unit title (12.6 px on the smallest phone); the longest biome name fits
		barChip.Position = UDim2.fromOffset(if compact then 8 else 10, if compact then 5 else 8)
		barChip.Size = UDim2.fromOffset(if compact then 14 else 16, if compact then 14 else 16)
		barTitle.Position = UDim2.fromOffset(if compact then 26 else 32, if compact then 0 else 2)
		barTitle.Size = if compact then UDim2.new(1, -110, 0, 22) else UDim2.new(1, -132, 0, 28)
		barTitle.TextScaled = not compact
		-- TextScaled on (bigger screens) leaves TextWrapped on: off again in the compact bar, so a long name stays on
		-- one line instead of dropping onto the lantern bar (round 12's text check)
		barTitle.TextWrapped = not compact
		barTitle.TextSize = if compact then 18 else 22
		titleFit.MaxTextSize = if compact then 18 else 22
		depthText.Position = UDim2.new(1, if compact then -8 else -10, 0, if compact then 0 else 2)
		depthText.Size = UDim2.fromOffset(if compact then 70 else 90, if compact then 22 else 28)
		depthText.TextSize = if compact then 19 else 22
		lamp.Position = UDim2.fromOffset(if compact then 4 else 8, if compact then 22 else 40)
		lamp.Size = UDim2.fromOffset(if compact then 32 else 42, if compact then 32 else 42)
		fuel.root.Position = UDim2.fromOffset(if compact then 40 else 56, if compact then 28 else 48)
		fuel.root.Size = UDim2.new(1, if compact then -50 else -68, 0, if compact then 22 else 28)
		fuel.text.TextSize = 18

		-- cage: phones count it in the top bar row, in the daily gift's place (Hud hides the
		-- gift while digging); bigger screens show the strip under the coins, in the menu's
		-- place (centred under the dig bar it ran into the coin card's chips on tablets)
		if phone then
			counter.Parent = topRow or gui
			counter.AnchorPoint = Vector2.new(1, 0.5)
			counter.Position = if topRow then UDim2.new(1, -beside, 0.5, 0) else UDim2.new(1, -beside, 0, edge + 28 * u)
		end
		strip.AnchorPoint = Vector2.zero
		stripNormal = UDim2.fromOffset(edge + 4 * u, top + (122 + 16) * u)
		stripCalm = UDim2.fromOffset(edge + 4 * u, top)
		strip.Position = stripNormal

		-- PULL UP in the Odds slot; SKIP beside it on phones (under it reaches the jump button)
		if phone then
			pull.AnchorPoint = Vector2.new(1, 0)
			pull.Position = UDim2.new(1, -edge, 0, top + (122 + 14) * u)
			skip.AnchorPoint = Vector2.new(1, 0)
			skip.Position = UDim2.new(1, -edge - (164 + 14) * u, 0, top + (122 + 14) * u)
		else
			pull.AnchorPoint = Vector2.new(1, 0.5)
			pull.Position = UDim2.new(1, -edge, 0.42, 0)
			skip.AnchorPoint = Vector2.new(1, 0)
			skip.Position = UDim2.new(1, -edge, 0.42, (32 + 14) * u)
		end

		-- hint: phones under the top bar on the left (the menu row's place while digging);
		-- elsewhere under the cage strip
		hint.AnchorPoint = Vector2.zero
		hint.Position = if phone then UDim2.fromOffset(edge + 6, top + 4 * u) else UDim2.fromOffset(edge + 4 * u, top + 226 * u)

		-- ring: centred in the room under the hint, down to the bottom edge, and no bigger than
		-- that room (it is RING_BOX units only for the first moment, at scale 3)
		local from = top + (if phone then 68 else 290) * u
		local reserved = reserveAbs
		if reserved then
			-- under the guide's line (the first coax's two-line line covered the ring's top)
			from = math.max(from, reserved - gui.AbsolutePosition.Y + 8)
		end
		local room = math.max(area.Y - 8 - from, 120)
		ringFit.Scale = math.min(u, room / RING_BOX)
		ringRoot.Position = UDim2.fromOffset(area.X / 2, from + room / 2)
		if last then
			set(last)
		end
		hider.placed()
	end

	return {
		set = set,
		layout = layout,
		setHidden = function(on: boolean)
			hider.set(on)
		end,
		prevButton = prev.button,
		nextButton = nextB.button,
		snackButton = snack.button,
		pullButton = pullButton.button,
		skipButton = skipButton.button,
		topTaken = function(): number?
			local p = profile
			if not bar.Visible or not p or (p.kind == "phone" and topRow ~= nil) then
				return nil
			end
			return bar.AbsolutePosition.Y + bar.AbsoluteSize.Y
		end,
		reserveTop = function(absY: number?)
			reserveAbs = absY
			local p = profile
			if p then
				layout(p)
			end
		end,
		bottomTaken = function(): number
			local p = profile
			if not picker.Visible or not p or p.kind ~= "phone" then
				return 0
			end
			return gui.AbsolutePosition.Y + gui.AbsoluteSize.Y - picker.AbsolutePosition.Y + 6
		end,
	}
end

return DiveHud
