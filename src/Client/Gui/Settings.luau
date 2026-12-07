--!strict
-- Dig for Animals: Gui/Settings
-- Install: StarterPlayerScripts/Client/Gui/Settings (ModuleScript)
--
-- Settings (draft, round 2, 2026-12-01): the crate panel with paper rows, each a title, a
-- short note and a control on the right. Two sliders (music, sounds) and switches. The
-- rows are the vault's usual set (Miner guide: sound volumes, performance mode, screen
-- shake; Settings Menu Design note) fitted to this game. Values come in through set() and
-- leave through the changed event; saving them is the game's job.
-- Round 28 (2026-12-05, Max: "settings, like a music volume slider and more, low graphics medium graphics and high
-- graphics and etc."): the rows stand in three sections under section signs (Kit.section): SOUND (MUSIC, SOUNDS),
-- GRAPHICS (QUALITY, CAMERA SHAKE, OTHERS' EFFECTS) and GAMEPLAY (QUICK REVEALS, SERVER MESSAGES), then the footer.
-- QUALITY, a choice of LOW, MEDIUM or HIGH, replaces the LOW GRAPHICS switch: three brick buttons in a trench, the
-- chosen one lit green, the others tunnel brown (the dark body's colours; the Dark swatch is navy). It sits right of
-- its title like every row's control; under it a note says what the chosen level does, and a hint says that Roblox's
-- own graphics level is in the Roblox menu (scripts cannot change that one, so this setting changes the game's own
-- effects only). Two new switches: OTHERS' EFFECTS (other players' digs and bursts) and SERVER MESSAGES (the
-- server-wide announcements of other players' rare catches).
-- Round 30 (2026-12-05; Max, in the animation chat, on the dig cinematic's white flash: "Keep the flash but add a
-- setting for the people that have Epilepsy"; the game-code chat asked for the row): FLASHING EFFECTS in GRAPHICS,
-- under CAMERA SHAKE. On by default; off, the dig cinematic draws no white flash (the game's saved setting
-- "FlashingEffects", the player attribute Setting_FlashingEffects).
--   State         { Music: number 0..1, Sounds: number 0..1, Graphics: "Low" | "Medium" | "High",
--                   CameraShake, FlashingEffects, OthersEffects, QuickReveals, ServerMessages: boolean }
--   set(state)    shows any subset of the keys: unknown keys and values of the wrong type are ignored, missing keys
--                 keep what they show; the QUALITY note follows the level (on a tap and on set)
--   changed       fires (id, value) when the player changes one: Music and Sounds a number 0..1 (while the slider
--                 is dragged), Graphics "Low" | "Medium" | "High" (a tap on an unlit segment; the lit one does
--                 nothing), the switches a boolean
--   list          the ScrollingFrame that holds the rows
--   jump(where)   scrolls the list (any case): "top"; "sound", "graphics" or "gameplay" (that section's sign at the
--                 top); a row's title ("music", "quality", "camera shake", "others' effects", ...: that row at the
--                 top); or "end" (the last row and the footer). Any other name does nothing. CanvasPosition is in
--                 screen pixels and the panel is scaled, so the place is measured from the rows' drawn positions
--                 (AbsolutePosition): the target's distance below the top row (SOUND), which stays the same as the
--                 list scrolls. Call it with the gui on, laid out and the panel open (not while it pops); it sets the
--                 place again after the next Heartbeat (a frame later, past a layout), in case the canvas had no size
--                 yet, unless another jump() came first. The GRAPHICS section (366 units with one-line notes) is
--                 taller than the list (330), so "quality" is the place that shows its three rows whole (the sign
--                 just above it)
-- No GameConfig key holds these settings: their defaults are the game code's. Until set() names a level no QUALITY
-- segment is lit.
-- Not wired into the game yet.

local RunService = game:GetService("RunService") -- round 28: jump() sets its place again after the next Heartbeat

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)

local Settings = {}

-- round 28: values are numbers (the volumes), booleans (the switches) or a string (Graphics)
export type State = { [string]: number | boolean | string }
export type Graphics = "Low" | "Medium" | "High" -- round 28
export type Settings = {
	root: Frame,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	open: () -> (),
	close: () -> (),
	closeButton: TextButton,
	changed: BindableEvent, -- fires (id, value)
	list: ScrollingFrame, -- round 28: the rows' scroller
	jump: (string) -> (), -- round 28: "top" | "end" | a section's or a row's name (see the header)
}

-- id, title, note, kind ("slider" | "toggle")
-- Round 28: kind "section" is a section sign (id: its jump() name, title: the sign's words) and kind "quality" the
-- LOW / MEDIUM / HIGH choice (its note follows the level: LEVEL_NOTES); LOW GRAPHICS (a switch) is gone.
local ROWS = {
	{ "sound", "SOUND", "", "section" },
	{ "Music", "MUSIC", "Background music", "slider" },
	{ "Sounds", "SOUNDS", "Digs, catches and buttons", "slider" },
	{ "graphics", "GRAPHICS", "", "section" },
	{ "Graphics", "QUALITY", "", "quality" },
	{ "CameraShake", "CAMERA SHAKE", "Shakes when you dig and catch", "toggle" }, -- round 30 (Max: "Yes, both shakes": the dig cinematic's shake too)
	{ "FlashingEffects", "FLASHING EFFECTS", "White flashes when you dig", "toggle" }, -- round 30
	{ "OthersEffects", "OTHERS' EFFECTS", "Other players' digs and bursts", "toggle" },
	{ "gameplay", "GAMEPLAY", "", "section" },
	{ "QuickReveals", "QUICK REVEALS", "Shorter catch animations", "toggle" },
	{ "ServerMessages", "SERVER MESSAGES", "Rare catches by other players", "toggle" },
}

-- Round 28: the graphics levels in their order, what each one does (QUALITY's note), the hint under it and the note
-- before set() names a level.
local LEVELS: { string } = { "Low", "Medium", "High" }
local LEVEL_NOTES: { [string]: string } = {
	Low = "No shadows, fewer effects. Smoothest on older phones.",
	Medium = "Shadows on, fewer effects.",
	High = "Every effect, shadows and glow.",
}
local QUALITY_HINT = "Roblox's own graphics level is in the Roblox menu."
local QUALITY_NONE = "How many effects the game draws."

local WIDTH = 640
-- round 28: a row's width in units: the body (WIDTH - 28), the list in it (16 less) and the list's padding (4 + 12)
local ROW_W = WIDTH - 60
-- round 28: QUALITY's measures. The trench is 72 units tall round 60-unit segments (44.8 px on the smallest phone);
-- 12 units between segments (9 px there; 8 px is the minimum); a line of 17-unit text is given 24 units (as the footer).
local TRENCH_H = 72
local SEG_GAP = 12
local LINE_H = 24

function Settings.new(gui: ScreenGui): Settings
	local panel = Kit.panel({ Name = "Settings", Title = "SETTINGS", Icon = "icon_gear", IconSize = 104, Width = WIDTH, Body = "Dark", Parent = gui })
	local changed = Instance.new("BindableEvent")
	local list = Kit.scroll({ Name = "List", Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -16, 1, -20), ZIndex = 5, Parent = panel.body })
	Kit.padding(list, 4, 4, 12, 8)
	Kit.list(list, false, 10)
	-- round 28: the controls by id, typed (sliders, switches); jump()'s targets: the section signs by their jump() name,
	-- the rows by their title in lower case; first: the top row (SOUND), which jump() measures from
	local sliders: { [string]: Kit.Slider } = {}
	local toggles: { [string]: Kit.Toggle } = {}
	local valueLabels: { [string]: TextLabel } = {}
	local targets: { [string]: Frame } = {}
	local first: Frame? = nil
	local function keep(key: string, frame: Frame)
		targets[key] = frame
		if not first then
			first = frame
		end
	end

	-- round 28: QUALITY. level: the lit segment (nil until set() or a tap names one)
	local level: string? = nil
	local segments: { [string]: Kit.Button } = {}
	local qualityNote: TextLabel? = nil

	local function paint()
		for name, b in segments do
			if name == level then
				Kit.setSwatch(b, "Green")
			else
				-- unlit: a tunnel-brown brick (BodyCard into BodyTop on a BodyBottom lip)
				b.body.BackgroundColor3 = Theme.Color.BodyBottom
				b.gradient.Color = ColorSequence.new(Theme.Color.BodyCard, Theme.Color.BodyTop)
			end
		end
		if qualityNote then
			qualityNote.Text = if level then LEVEL_NOTES[level] else QUALITY_NONE
		end
	end

	-- Round 28: the QUALITY row. The title on the left, the trench of three segments right of it (as wide as the row
	-- leaves), and under both the level's note and the hint, each one line where it fits with room to spare (small
	-- text draws wider on the Galaxy A16), else two. With one line each the row is 144 units tall. Returns the row
	-- (a jump() target).
	local function qualityRow(order: number, title: string): Frame
		local noteW = ROW_W - 32
		local function lines(text: string): number
			return if Kit.textWidth(text, 17, "Body") * 1.12 > noteW then 2 else 1
		end
		local noteLines = lines(QUALITY_NONE)
		for _, name in LEVELS do
			noteLines = math.max(noteLines, lines(LEVEL_NOTES[name]))
		end
		local noteH = noteLines * LINE_H
		local hintH = lines(QUALITY_HINT) * LINE_H
		local bandH = 8 + TRENCH_H
		local h = bandH + 6 + noteH + 2 + hintH + 8
		local row, _, note = Kit.paperRow({ Parent = list, Title = title, Note = QUALITY_NONE, Height = h, LayoutOrder = order, SlotWidth = 0 })
		-- the title, measured, beside the trench and centred on it
		local titleW = math.ceil(Kit.textWidth(title, 24, "Display")) + 4
		local titleLabel = row:FindFirstChild("Title")
		if titleLabel and titleLabel:IsA("TextLabel") then
			titleLabel.Position = UDim2.fromOffset(16, 8)
			titleLabel.Size = UDim2.fromOffset(titleW, TRENCH_H)
		end
		-- the segments share what is left of the row (16 units after the title, 14 at the right edge, 6 inside the
		-- trench's edge): about 125 units each, the widest word fitted from 22 units down to no less than 19
		local trenchRoom = ROW_W - 14 - (16 + titleW + 16)
		local segW = math.floor((trenchRoom - 12 - 2 * SEG_GAP) / 3)
		local trenchW = segW * 3 + 2 * SEG_GAP + 12
		local trench = Kit.frame({ Name = "Choice", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 8), Size = UDim2.fromOffset(trenchW, TRENCH_H), BackgroundColor3 = Theme.Color.Trench, ZIndex = 6, Parent = row })
		Kit.corner(trench, 16)
		Kit.stroke(trench, 2.5)
		local textSize = 22
		for _, name in LEVELS do
			local size = Kit.fitName(string.upper(name), segW - 20, 22, 19, "Display")
			textSize = math.min(textSize, size)
		end
		for i, name in LEVELS do
			local b = Kit.button({ Name = name, Swatch = "Green", Size = UDim2.fromOffset(segW, 60), Position = UDim2.fromOffset(6 + (i - 1) * (segW + SEG_GAP), 6), Text = string.upper(name), TextSize = textSize, Corner = 10, ZIndex = 7, Parent = trench })
			segments[name] = b
			b.button.Activated:Connect(function()
				if level ~= name then
					level = name
					paint()
					changed:Fire("Graphics", name)
				end
			end)
		end
		-- the level's note in paper ink (it changes with the choice), the hint fainter under it
		note.Position = UDim2.fromOffset(16, bandH + 6)
		note.Size = UDim2.new(1, -32, 0, noteH)
		note.TextColor3 = Theme.Color.PaperInk
		qualityNote = note
		Kit.text({ Name = "Hint", Text = QUALITY_HINT, Position = UDim2.fromOffset(16, bandH + 6 + noteH + 2), Size = UDim2.new(1, -32, 0, hintH), TextSize = 17, Font = "Body", Color = Theme.Color.PaperFaint, Stroke = 0, X = "left", Y = "top", Wrap = true, ZIndex = 6, Parent = row })
		paint()
		return row
	end

	for order, def in ROWS do
		local id, title, note, kind = def[1], def[2], def[3], def[4]
		if kind == "section" then
			keep(id, Kit.section(list, title, order, ROW_W))
			continue
		elseif kind == "quality" then
			keep(string.lower(title), qualityRow(order, title))
			continue
		end
		-- rows of 76 units hold the 60-unit switches and sliders (44.8 px on the smallest phone)
		local slotW = if kind == "slider" then 250 else 128
		local row, slot = Kit.paperRow({ Parent = list, Title = title, Note = note, Height = 76, LayoutOrder = order, SlotWidth = slotW })
		keep(string.lower(title), row) -- round 28: a jump() target
		if kind == "slider" then
			local slider = Kit.slider({ Parent = slot, Position = UDim2.new(0, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), Width = slotW - 70, Value = 0.5, Swatch = if id == "Music" then "Purple" else "Orange" })
			local valueText = Kit.text({ Text = "50%", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(60, 30), TextSize = 22, Font = "Display", Color = Theme.Color.PaperInk, Stroke = 0, X = "right", ZIndex = 7, Parent = slot })
			valueLabels[id] = valueText
			slider.changed.Event:Connect(function(v: number)
				valueText.Text = `{math.floor(v * 100 + 0.5)}%`
				changed:Fire(id, v)
			end)
			sliders[id] = slider
		else
			local toggle = Kit.toggle({ Parent = slot, Position = UDim2.new(1, 0, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), On = false })
			toggle.changed.Event:Connect(function(on: boolean)
				changed:Fire(id, on)
			end)
			toggles[id] = toggle
		end
	end
	Kit.text({ Name = "Footer", Text = "Your settings are saved with your game.", Size = UDim2.new(1, -8, 0, 24), TextSize = 17, Font = "Body", Color = Color3.fromRGB(190, 196, 225), Stroke = 0, LayoutOrder = #ROWS + 1, ZIndex = 6, Parent = list })

	-- round 28: each key goes to its own kind of control, only with a value of that kind (a volume a number, a switch
	-- a boolean, Graphics one of LEVELS)
	local function set(s: State)
		for id, value in s do
			local slider = sliders[id]
			local toggle = toggles[id]
			if slider and type(value) == "number" then
				slider.set(value)
				local label = valueLabels[id]
				if label then
					label.Text = `{math.floor(math.clamp(value, 0, 1) * 100 + 0.5)}%`
				end
			elseif toggle and type(value) == "boolean" then
				toggle.set(value)
			elseif id == "Graphics" and type(value) == "string" and LEVEL_NOTES[value] ~= nil then
				level = value
				paint()
			end
		end
	end

	-- Round 28: scrolls the list (see the header). The place is the target's drawn distance below the top row (SOUND,
	-- 4 units under the list's top: its padding), so the target sits where SOUND sits at the top. Both are in the
	-- canvas and move together, so the distance is the same before and after a scroll (setting it twice cannot add a
	-- scroll to itself) and is already in screen pixels. Clamped to the canvas. Set now and again after the next
	-- Heartbeat (task.defer runs in the same frame, before any layout); jumps counts the calls, so an older jump()'s
	-- second setting does not undo a newer one.
	local jumps = 0
	local function jump(where: string)
		local key = string.lower(where)
		local target = targets[key]
		if key ~= "top" and key ~= "end" and not target then
			return
		end
		jumps += 1
		local this = jumps
		local function apply()
			local maxY = math.max(list.AbsoluteCanvasSize.Y - list.AbsoluteWindowSize.Y, 0)
			local y = 0
			if key == "end" then
				y = maxY
			elseif target and first then
				y = target.AbsolutePosition.Y - first.AbsolutePosition.Y
			end
			list.CanvasPosition = Vector2.new(0, math.clamp(y, 0, maxY))
		end
		apply()
		task.spawn(function()
			RunService.Heartbeat:Wait()
			if jumps == this then
				apply()
			end
		end)
	end

	local function layout(p: Device.Profile)
		Kit.fitPanel(panel, p, gui, WIDTH, Theme.Size.panelHeight)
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
		changed = changed,
		list = list,
		jump = jump,
	}
end

return Settings
