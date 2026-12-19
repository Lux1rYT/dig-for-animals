--!strict
-- Dig for Animals: Gui/Loading
-- Install: the loading screen runs from ReplicatedFirst, before StarterPlayerScripts arrive, so this module and the ones
-- it requires (Theme, Kit, Device, Assets, AssetMap, Motion) must be reachable from there: game code decides how
-- (a copy of the Gui folder under ReplicatedFirst, or a Rojo mapping). Its gui: a ScreenGui with ScreenInsets None,
-- IgnoreGuiInset true and a DisplayOrder over the HUD (the picture fills the whole screen; the words keep 14 px in).
--
-- The loading screen, rebuilt 2026-12-18 from the first-minute sample Max approved ("Build it"). Max: "when i load in
-- it just spawns me in and then an arrow. That makes the game look bad."
--   while loading   our picture fills the screen: sky, grass, four biome layers with an animal in each pocket and a
--                   "???" in the deep. A shaft is dug down the layers as the game loads, the shovel at its tip. On the
--                   left a HOW TO PLAY board says the whole game in three rows (THROW / DIG UP / TAKE THEM HOME), under
--                   it the bar ("DIGGING IN... 64%") and a tip. DIG FOR ANIMALS at the top right.
--   when ready      the bar and tip give way to "WELCOME, <NAME>!" with "Your first dig is ready." (a returning
--                   player: "WELCOME BACK, <NAME>!" and a tip) and a big green PLAY! that rocks gently.
--   PLAY!           the caller hides the screen (hide()): it lifts up and away, and the first-minute guide starts.
-- The picture is one image, "loading_backdrop" (art/ui/loading/loading_backdrop_upload.png, made by
-- art/ui/loading/make_loading_art.py), uploaded on its own: until Max uploads it and its id is in Assets.Ids, the
-- screen shows tunnel brown behind the same board, bar and title. Renders what set() is given: the caller measures
-- the loading (ContentProvider) and knows the player's name and whether they played before. Preload the backdrop
-- and the icon sheet first, or the first frames show empty plates.
-- Status: reviewed, not run in the game; built and checked in the UI preview place (Preview.luau, states "loading"
-- and "loading_ready").

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Motion = require(script.Parent.Motion)

local Loading = {}

export type State = {
	progress: number, -- 0..1
	tip: string?, -- under the bar while loading; under WELCOME BACK when ready (a returning player)
	done: boolean, -- ready: WELCOME and PLAY! instead of the bar
	name: string?, -- the player's display name, for WELCOME
	returning: boolean?, -- played before: WELCOME BACK and the tip instead of "Your first dig is ready."
}
export type Loading = {
	root: Frame,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	play: TextButton,
	hide: () -> (),
}

-- tips the caller may rotate (GUI words, true of the game; the caller may send its own)
Loading.TIPS = {
	"Tip: the deeper you dig, the rarer the animals!",
	"Tip: every biome hides its own animals.",
	"Tip: open the Index to see every animal you can find.",
}

-- the picture (1920 x 1080 when drawn, make_loading_art.py): where the shaft is, as shares of its width and height.
-- TOP, BAND, SHAFT, SW = 330, 170, 1231, 104 there; the shaft starts 26 px over the first layer and ends 20 px over
-- the fourth layer's floor
local SHAFT_X, SHAFT_W = 1231 / 1920, 104 / 1920
local SHAFT_TOP, SHAFT_END = (330 - 26) / 1080, (330 + 4 * 170 - 20) / 1080
-- the picture covers the screen; what it loses goes 62% off the top (the sky) and 38% off the bottom
local ART_ANCHOR_Y = 0.62
-- the words: the left group's design size (units), the screen padding (px), the title's size (units)
local LEFT_W, LEFT_H = 620, 560
local PAD = 14
local TITLE = "DIG FOR ANIMALS"
local TITLE_SIZE = 80
local WELCOME_W = 360 -- the welcome line's room left of PLAY!

local ROWS = {
	{ icon = "icon_shovel", head = "THROW", sub = "your shovel into the pit" },
	{ icon = "icon_animals", head = "DIG UP", sub = "animals hiding underground" },
	{ icon = "icon_coin", head = "TAKE THEM HOME", sub = "they earn coins for you" },
}

local SHAFT_COLOR = Color3.fromRGB(34, 22, 18)
local SUB_COLOR = Color3.fromRGB(236, 222, 200)

function Loading.new(gui: ScreenGui): Loading
	local root = Kit.frame({ Name = "Loading", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0, ClipsDescendants = true, Active = true, ZIndex = 50, Parent = gui })
	Kit.gradient(root, Theme.Color.BodyTop, Theme.Color.BodyBottom)

	---------------------------------------------------------------- the picture and the shaft
	local art = Kit.frame({ Name = "Art", AnchorPoint = Vector2.new(0.5, ART_ANCHOR_Y), Position = UDim2.fromScale(0.5, ART_ANCHOR_Y), Size = UDim2.fromScale(1, 1), ZIndex = 50, Parent = root })
	Kit.image("loading_backdrop", { Name = "Backdrop", Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Stretch, ZIndex = 50, Parent = art })
	local shaft = Kit.frame({ Name = "Shaft", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(SHAFT_X, SHAFT_TOP), Size = UDim2.fromScale(SHAFT_W, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0, ZIndex = 51, Parent = art })
	Kit.stroke(shaft, 3, Theme.Color.Topsoil)
	-- dark at both walls, a little lighter down the middle
	Kit.new("UIGradient", { Rotation = 0, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, SHAFT_COLOR), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(62, 43, 32)), ColorSequenceKeypoint.new(1, SHAFT_COLOR) }), Parent = shaft })
	-- the shovel at the shaft's tip, blade down (its picture leans 30 degrees: -25 stands it almost upright)
	local shovel = Kit.image("shovel_FieldSpade", { Name = "Shovel", AnchorPoint = Vector2.new(0.5, 0.9), Position = UDim2.fromScale(SHAFT_X, SHAFT_TOP), Size = UDim2.fromScale(0.13, 0.17), SizeConstraint = Enum.SizeConstraint.RelativeYY, Rotation = -25, ZIndex = 52, Parent = art })
	Motion.idle(shovel, function(t)
		-- it digs: a quick rock either way (still under Reduced Motion)
		shovel.Rotation = if Motion.reduced() then -25 else -25 + 7 * math.sin(t * 9)
	end)

	---------------------------------------------------------------- the left group: HOW TO PLAY, the bar or WELCOME
	local left = Kit.frame({ Name = "Left", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, PAD, 0.5, 0), Size = UDim2.fromOffset(LEFT_W, LEFT_H), ZIndex = 53, Parent = root })
	local fit = Kit.new("UIScale", { Name = "Fit", Parent = left })

	local board = Kit.frame({ Name = "Board", Position = UDim2.fromOffset(0, 26), Size = UDim2.fromOffset(LEFT_W, 380), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0, ZIndex = 53, Parent = left })
	Kit.corner(board, 24)
	Kit.stroke(board, 4)
	Kit.gradient(board, Theme.Color.SoilTop, Theme.Color.SoilBottom)
	Kit.grassTop(board, { radius = 24, band = 14, z = 54 })
	Kit.sign({ Name = "Sign", Text = "HOW TO PLAY", Height = 54, TextSize = 32, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(LEFT_W / 2, 26), ZIndex = 57, Parent = left })

	for i, r in ROWS do
		local row = Kit.frame({ Name = "Row" .. i, Position = UDim2.fromOffset(18, 48 + (i - 1) * 108), Size = UDim2.fromOffset(LEFT_W - 36, 98), BackgroundColor3 = Theme.Color.BodyCard, BackgroundTransparency = 0, ZIndex = 55, Parent = board })
		Kit.corner(row, 14)
		Kit.stroke(row, 3)
		local plate = Kit.frame({ Name = "Plate", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(74, 74), BackgroundColor3 = Theme.Color.Trench, BackgroundTransparency = 0, ZIndex = 56, Parent = row })
		Kit.round(plate)
		Kit.stroke(plate, 3)
		Kit.image(r.icon, { Name = "Icon", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(60, 60), ZIndex = 57, Parent = plate })
		Kit.text({ Name = "Num", Text = tostring(i), Position = UDim2.fromOffset(100, 10), Size = UDim2.fromOffset(24, 40), TextSize = 26, Font = "Display", Color = Theme.Color.Section, Stroke = 2.5, ZIndex = 56, Parent = row })
		Kit.text({ Name = "Head", Text = r.head, Position = UDim2.fromOffset(128, 6), Size = UDim2.fromOffset(LEFT_W - 36 - 140, 46), TextSize = 36, Font = "Display", X = "left", Stroke = 3, ZIndex = 56, Parent = row })
		Kit.text({ Name = "Sub", Text = r.sub, Position = UDim2.fromOffset(100, 54), Size = UDim2.fromOffset(LEFT_W - 36 - 112, 34), TextSize = 24, Font = "Body", X = "left", Color = SUB_COLOR, Stroke = 0, ZIndex = 56, Parent = row })
	end

	-- under the board (from y 422): the bar and the tip while loading; WELCOME and PLAY! when ready
	local loadBox = Kit.frame({ Name = "LoadBox", Position = UDim2.fromOffset(0, 422), Size = UDim2.fromOffset(LEFT_W, 138), ZIndex = 53, Parent = left })
	local bar = Kit.progress({ Size = UDim2.fromOffset(LEFT_W, 48), Position = UDim2.fromOffset(0, 0), Fill = 0, Swatch = "Yellow", Text = "", TextSize = 26, ZIndex = 54, Parent = loadBox })
	local tip = Kit.text({ Name = "Tip", Text = "", Position = UDim2.fromOffset(8, 58), Size = UDim2.fromOffset(LEFT_W - 16, 70), TextSize = 24, Font = "Body", X = "left", Y = "top", Wrap = true, ZIndex = 54, Parent = loadBox })

	local readyBox = Kit.frame({ Name = "ReadyBox", Position = UDim2.fromOffset(0, 422), Size = UDim2.fromOffset(LEFT_W, 138), Visible = false, ZIndex = 53, Parent = left })
	local welcome = Kit.text({ Name = "Welcome", Text = "", Position = UDim2.fromOffset(0, 8), Size = UDim2.fromOffset(WELCOME_W, 52), TextSize = 40, Font = "Display", X = "left", Y = "bottom", Color = Theme.Color.Coin, Stroke = 3.5, ZIndex = 54, Parent = readyBox })
	local sub = Kit.text({ Name = "Sub", Text = "", Position = UDim2.fromOffset(2, 64), Size = UDim2.fromOffset(WELCOME_W, 66), TextSize = 24, Font = "Body", X = "left", Y = "top", Wrap = true, ZIndex = 54, Parent = readyBox })
	local play = Kit.button({ Name = "Play", Swatch = "Green", AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(LEFT_W, 12), Size = UDim2.fromOffset(240, 104), Text = "PLAY!", TextSize = 54, Corner = 18, Lip = 8, ZIndex = 55, Parent = readyBox })
	local playPop = Kit.new("UIScale", { Name = "Pop", Parent = play.visual })
	Kit.rock(play.visual, 2.5, 1.6)

	---------------------------------------------------------------- the title, top right
	local titleWidth = math.ceil(Kit.textWidth(TITLE, TITLE_SIZE, "Display")) + 16
	local title = Kit.text({ Name = "Title", Text = TITLE, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -PAD, 0, PAD), Size = UDim2.fromOffset(titleWidth, TITLE_SIZE + 14), TextSize = TITLE_SIZE, Font = "Display", X = "right", Stroke = 6, ZIndex = 53, Parent = root })
	Kit.gradient(title, Color3.fromRGB(255, 238, 120), Color3.fromRGB(255, 178, 40))
	local titleFit = Kit.new("UIScale", { Name = "Fit", Parent = title })

	---------------------------------------------------------------- state
	local wasDone = false
	local function set(s: State)
		local p = math.clamp(s.progress, 0, 1)
		bar.set(p, `DIGGING IN...  {math.floor(p * 100)}%`)
		shaft.Size = UDim2.fromScale(SHAFT_W, (SHAFT_END - SHAFT_TOP) * p)
		shovel.Position = UDim2.fromScale(SHAFT_X, SHAFT_TOP + (SHAFT_END - SHAFT_TOP) * p)
		loadBox.Visible = not s.done
		readyBox.Visible = s.done
		tip.Text = s.tip or ""
		if s.done then
			local name = string.upper(s.name or "")
			local line = if s.returning then (if name ~= "" then `WELCOME BACK, {name}!` else "WELCOME BACK!") else (if name ~= "" then `WELCOME, {name}!` else "WELCOME!")
			-- a long name shrinks the line (to 26 units), then wraps it onto two lines
			local size, lines = Kit.fitName(line, WELCOME_W, 40, 26, "Display")
			welcome.Text = line
			welcome.TextSize = size
			welcome.TextWrapped = lines > 1
			welcome.Size = UDim2.fromOffset(WELCOME_W, if lines > 1 then 2 * size + 8 else 52)
			welcome.Position = UDim2.fromOffset(0, if lines > 1 then 60 - 2 * size - 8 else 8)
			sub.Text = if s.returning then (s.tip or "") else "Your first dig is ready."
			if not wasDone and not Motion.reduced() then
				playPop.Scale = 0.6
				Motion.tween(playPop, "pop", { Scale = 1 })
			end
		end
		wasDone = s.done
	end

	-- the words keep inside the device's safe area (a notch or a punch-hole camera in landscape) while the picture
	-- fills the whole screen: an empty ScreenGui with DeviceSafeInsets beside ours says where the safe area is
	local probe: ScreenGui? = nil
	local function safeInsets(): (number, number, number, number)
		if not probe and gui.Parent then
			local made = Kit.new("ScreenGui", { Name = gui.Name .. "SafeProbe", ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, IgnoreGuiInset = true, ResetOnSpawn = false, Enabled = true, Parent = gui.Parent })
			probe = made
		end
		local p = probe
		if not p then
			return 0, 0, 0, 0
		end
		local full, at, size = gui.AbsoluteSize, p.AbsolutePosition - gui.AbsolutePosition, p.AbsoluteSize
		if size.X <= 0 or size.Y <= 0 then
			return 0, 0, 0, 0
		end
		return math.max(at.X, 0), math.max(at.Y, 0), math.max(full.X - at.X - size.X, 0), math.max(full.Y - at.Y - size.Y, 0)
	end

	local function layout(_p: Device.Profile)
		local area = gui.AbsoluteSize
		-- the picture covers the screen at 16:9
		local w = math.max(area.X, area.Y * 16 / 9)
		art.Size = UDim2.fromOffset(w, w * 9 / 16)
		local l, t, r, b = safeInsets()
		local safeW, safeH = area.X - l - r, area.Y - t - b
		-- the left group fills the safe height and up to 60% of the safe width; 0.45 at the least keeps 24-unit words at
		-- 10.8 px (no device reaches it: the Galaxy A16 draws it at 0.593, the iPhone 7 at 0.62)
		local s = math.clamp(math.min((safeH - 2 * PAD) / LEFT_H, safeW * 0.6 / LEFT_W), 0.45, 1.3)
		fit.Scale = s
		left.Position = UDim2.new(0, l + PAD, 0, t + safeH / 2)
		-- the title takes what is left at the right (never larger than the group)
		titleFit.Scale = math.clamp((safeW - LEFT_W * s - 3 * PAD) / titleWidth, 0.3, s)
		title.Position = UDim2.new(1, -(r + PAD), 0, t + PAD)
	end

	return {
		root = root,
		set = set,
		layout = layout,
		play = play.button,
		hide = function()
			local p = probe
			if p then
				p:Destroy()
				probe = nil
			end
			if Motion.reduced() then
				root.Visible = false
				return
			end
			-- the screen lifts away like a lid off the dig site
			Kit.tween(root, 0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Position = UDim2.fromScale(0, -1.05) })
			task.delay(0.45, function()
				root.Visible = false
			end)
		end,
	}
end

return Loading
