--!strict
-- Dig for Animals: Gui/Kit
-- Install: StarterPlayerScripts/Client/Gui/Kit (ModuleScript)
--
-- Builders for every piece of the dig-journal GUI: text, images, brick buttons, HUD icon
-- buttons, the crate panel, the journal book, tape, stamps, tags, badges, progress bars,
-- and the motion that goes with them. All sizes are design units (Theme.Size); a screen
-- puts one UIScale on its root (Device.luau picks it), and UIScale grows text, strokes
-- and offsets together (measured in Studio 2026-12-01: a stroke of 2 under UIScale 3 draws
-- like a stroke of 6).
--
-- Button anatomy (vault, UI Style and Build Guide): input on the outer button; a centred
-- visual wrapper that scales on hover and press; an ink outline and a hue gradient; a
-- translucent stud tile; a narrow top shine; text, icon and badge on their own layers.
-- A brick button also stands on a darker lip; pressing pushes the face down onto it.
-- Motion values: Theme.Motion (from the vault's UI Motion and Interaction note); every animation
-- runs through Motion.luau (round 13).
-- Round 13 (2026-12-02): the dig-site look. A panel is a slice of ground (soil round the edge, a
-- grass edge on top, a dark tunnel for a body), its title is on a wooden sign, and decor lives
-- round it (tufts, a lantern, gems in the bottom layer, rocks; with room to spare an animal pops
-- out of the grass and a shovel stands in a dirt pile). Panels rise out of the ground with a burst
-- of dirt and sink back on close. A backdrop gui behind each panel dims the world and darkens the
-- screen's edges like the walls of a hole, with roots in the top corners.
-- Status: drafts, run in the UI preview place (2026-12-01); hover, press and open motion
-- written but not yet tried by hand.

local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")

local Theme = require(script.Parent.Theme)
local Assets = require(script.Parent.Assets)
local Motion = require(script.Parent.Motion)

local Kit = {}

local INK = Theme.Ink
local WHITE = Theme.White

---------------------------------------------------------------------------
-- Instances
---------------------------------------------------------------------------

-- Creates an instance, sets its properties, adds children, and parents it last.
function Kit.new(className: string, props: { [string]: any }?, children: { Instance }?): any
	local instance = Instance.new(className) :: any
	local parent: Instance? = nil
	if props then
		for key, value in props do
			if key == "Parent" then
				parent = value
			else
				instance[key] = value
			end
		end
	end
	if children then
		for _, child in children do
			child.Parent = instance
		end
	end
	if parent then
		instance.Parent = parent
	end
	return instance
end

-- A plain frame: no border, see-through unless a colour is given.
function Kit.frame(props: { [string]: any }): Frame
	local base: { [string]: any } = { BorderSizePixel = 0, BackgroundTransparency = 1 }
	for key, value in props do
		base[key] = value
	end
	if props.BackgroundColor3 and props.BackgroundTransparency == nil then
		base.BackgroundTransparency = 0
	end
	return Kit.new("Frame", base)
end

function Kit.corner(parent: Instance, radius: number?): UICorner
	return Kit.new("UICorner", { CornerRadius = UDim.new(0, radius or Theme.Size.corner), Parent = parent })
end

function Kit.round(parent: Instance): UICorner
	return Kit.new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = parent })
end

function Kit.stroke(parent: Instance, thickness: number?, color: Color3?, transparency: number?): UIStroke
	return Kit.new("UIStroke", {
		Thickness = thickness or Theme.Size.stroke,
		Color = color or INK,
		Transparency = transparency or 0,
		LineJoinMode = Enum.LineJoinMode.Round,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent,
	})
end

-- Top-to-bottom gradient (rotation 90). Colours multiply the object's own colour, so the
-- object is white underneath.
function Kit.gradient(parent: Instance, top: Color3, bottom: Color3, rotation: number?): UIGradient
	return Kit.new("UIGradient", {
		Color = ColorSequence.new(top, bottom),
		Rotation = rotation or 90,
		Parent = parent,
	})
end

function Kit.padding(parent: Instance, all: number, top: number?, right: number?, bottom: number?): UIPadding
	return Kit.new("UIPadding", {
		PaddingLeft = UDim.new(0, all),
		PaddingTop = UDim.new(0, top or all),
		PaddingRight = UDim.new(0, right or all),
		PaddingBottom = UDim.new(0, bottom or top or all),
		Parent = parent,
	})
end

function Kit.list(parent: Instance, horizontal: boolean, gap: number, align: string?): UIListLayout
	return Kit.new("UIListLayout", {
		FillDirection = if horizontal then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical,
		Padding = UDim.new(0, gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = if align == "center" then Enum.HorizontalAlignment.Center elseif align == "right" then Enum.HorizontalAlignment.Right else Enum.HorizontalAlignment.Left,
		VerticalAlignment = if horizontal then Enum.VerticalAlignment.Center else Enum.VerticalAlignment.Top,
		Parent = parent,
	})
end

---------------------------------------------------------------------------
-- Text and images
---------------------------------------------------------------------------

export type TextOpts = {
	Text: string,
	Size: UDim2?,
	Position: UDim2?,
	AnchorPoint: Vector2?,
	TextSize: number?,
	Font: string?, -- "Display" | "Body" | "Hand"
	Color: Color3?,
	Stroke: number?, -- outline thickness; 0 = none
	StrokeColor: Color3?,
	X: string?, -- "left" | "center" | "right"
	Y: string?, -- "top" | "center" | "bottom"
	Wrap: boolean?,
	Rotation: number?,
	ZIndex: number?,
	Name: string?,
	Parent: Instance?,
	LayoutOrder: number?,
	AutoX: boolean?, -- grow width to fit the text
	Rich: boolean?,
	Transparency: number?,
}

function Kit.text(o: TextOpts): TextLabel
	local fontName = o.Font or "Body"
	local label = Kit.new("TextLabel", {
		Name = o.Name or "Text",
		BackgroundTransparency = 1,
		Text = o.Text,
		Size = o.Size or UDim2.fromScale(1, 1),
		Position = o.Position or UDim2.new(),
		AnchorPoint = o.AnchorPoint or Vector2.zero,
		TextSize = o.TextSize or 20,
		FontFace = (Theme.Font :: any)[fontName],
		TextColor3 = o.Color or WHITE,
		TextTransparency = o.Transparency or 0,
		TextXAlignment = if o.X == "left" then Enum.TextXAlignment.Left elseif o.X == "right" then Enum.TextXAlignment.Right else Enum.TextXAlignment.Center,
		TextYAlignment = if o.Y == "top" then Enum.TextYAlignment.Top elseif o.Y == "bottom" then Enum.TextYAlignment.Bottom else Enum.TextYAlignment.Center,
		TextWrapped = o.Wrap == true,
		RichText = o.Rich == true,
		Rotation = o.Rotation or 0,
		ZIndex = o.ZIndex or 1,
		LayoutOrder = o.LayoutOrder or 0,
		AutomaticSize = if o.AutoX then Enum.AutomaticSize.X else Enum.AutomaticSize.None,
		Parent = o.Parent,
	})
	local thickness = o.Stroke
	if thickness == nil then
		thickness = if o.Color == nil or o.Color == WHITE then Theme.Size.textStroke else 0
	end
	if thickness > 0 then
		Kit.new("UIStroke", {
			Thickness = thickness,
			Color = o.StrokeColor or INK,
			LineJoinMode = Enum.LineJoinMode.Round,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
			Parent = label,
		})
	end
	return label
end

-- An image by name (Assets): fitted unless props say otherwise.
function Kit.image(name: string, props: { [string]: any }?): ImageLabel
	local base: { [string]: any } = { Name = name, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit }
	if props then
		for key, value in props do
			base[key] = value
		end
	end
	local image = Kit.new("ImageLabel", base)
	Assets.Apply(image, name)
	return image
end

-- A repeating texture laid over a surface (studs, paper, patterns).
function Kit.tile(name: string, tile: number, props: { [string]: any }?): ImageLabel
	local base: { [string]: any } = {
		Size = UDim2.fromScale(1, 1),
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(tile, tile),
	}
	if props then
		for key, value in props do
			base[key] = value
		end
	end
	return Kit.image(name, base)
end

-- A soft dark shadow under a shape, same corner, pushed down.
function Kit.shadow(parent: Instance, offset: number, radius: number?, transparency: number?): Frame
	local shadow = Kit.frame({
		Name = "Shadow",
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromOffset(0, offset),
		BackgroundColor3 = INK,
		BackgroundTransparency = transparency or 0.55,
		ZIndex = 0,
		Parent = parent,
	})
	Kit.corner(shadow, radius)
	return shadow
end

---------------------------------------------------------------------------
-- Motion (round 13: everything goes through Motion.luau)
---------------------------------------------------------------------------

-- Legacy: a tween with its own timing. New code uses Motion.tween with a named token.
local function tween(target: Instance, time: number, style: Enum.EasingStyle, direction: Enum.EasingDirection, goal: { [string]: any }): Tween
	local t = game:GetService("TweenService"):Create(target, TweenInfo.new(time, style, direction), goal)
	t:Play()
	return t
end
Kit.tween = tween

-- Hover and press on a visual wrapper (it owns a UIScale named "Press"). A face that sits
-- on a lip moves down onto it while held. Desktop gets the hover; touch only the press.
function Kit.pressable(button: GuiButton, visual: GuiObject, face: GuiObject?, lip: number?)
	-- lihfolk-ignore: findfirstchild-chain (the result is checked on the next line; the cast is not an index)
	local scale = visual:FindFirstChild("Press") :: UIScale?
	if not scale then
		scale = Kit.new("UIScale", { Name = "Press", Parent = visual })
	end
	local s = scale :: UIScale
	local M = Theme.Motion
	local hovered, held = false, false
	local faceHome = if face then face.Position else nil
	local faceSize = if face then face.Size else nil
	local function apply()
		local target = if held then M.pressScale elseif hovered then M.hoverScale else 1
		if Motion.reduced() then
			s.Scale = 1
		else
			Motion.tween(s, if held then "press" elseif hovered then "hover" else "release", { Scale = target })
		end
		if face and faceHome and faceSize and lip then
			local down = if held then lip * 0.7 else 0
			face.Position = faceHome + UDim2.fromOffset(0, down)
		end
	end
	button.MouseEnter:Connect(function()
		if UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
			hovered = true
			apply()
		end
	end)
	button.MouseLeave:Connect(function()
		hovered, held = false, false
		apply()
	end)
	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.ButtonA then
			held = true
			apply()
			-- the press cue, pitch 0.93 to 1.06 like the library's buttons
			Kit.sound("click", 0.93 + math.random() * 0.13)
		end
	end)
	button.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.ButtonA then
			held = false
			apply()
		end
	end)
end

-- Every panel built by Kit.panel, by its root (for the open burst and the decor), and the latest
-- open or close asked of each root: an animation that is no longer the latest stops, so ten taps
-- a second end in the last state asked for.
local PANELS: { [GuiObject]: any } = setmetatable({}, { __mode = "k" }) :: any
local INTENT: { [GuiObject]: number } = setmetatable({}, { __mode = "k" }) :: any
-- 2026-12-18: each panel gui's backdrop fade (Kit.backdrop makes it): fade(1) in, fade(0) out
local BACKDROP_FADE: { [ScreenGui]: (number) -> () } = setmetatable({}, { __mode = "k" }) :: any

-- The backdrop of root's gui fades in with the panel and out with it: out only when no other panel of that gui is
-- still open.
local function backdropFade(root: GuiObject, to: number)
	local found = root:FindFirstAncestorWhichIsA("ScreenGui")
	if not found or not found:IsA("ScreenGui") then
		return
	end
	local gui: ScreenGui = found
	local fade = BACKDROP_FADE[gui]
	if not fade then
		return
	end
	if to == 0 then
		for _, child in gui:GetChildren() do
			if child ~= root and child:IsA("GuiObject") and child.Visible and child:GetAttribute("KitPanel") then
				return
			end
		end
	end
	fade(to)
end

-- Opens a panel: it rises out of the ground (Pop scale from Theme.Motion.openFrom and a short
-- climb, Back Out), dirt bursts from its bottom edge and the grass tufts pop up after it lands.
-- Input works from the first frame. Under Reduced Motion it simply appears. The dim behind it fades in either way
-- (Kit.backdrop).
function Kit.open(root: GuiObject, pop: UIScale)
	local M = Theme.Motion
	local intent = (INTENT[root] or 0) + 1
	INTENT[root] = intent
	local popFrame = pop.Parent :: GuiObject
	local rec = PANELS[root]
	local wasOpen = root.Visible and pop.Scale > M.closeTo + 0.01
	root.Visible = true
	backdropFade(root, 1) -- a close that this open overtakes had begun to fade the dim out
	if not wasOpen then
		Kit.sound("open")
	end
	if Motion.reduced() then
		pop.Scale = 1
		popFrame.Position = UDim2.new()
		return
	end
	local s0 = if wasOpen then pop.Scale else M.openFrom
	local y0 = if wasOpen then popFrame.Position.Y.Offset else M.openRise
	local decor = rec and rec.decor
	if decor then
		decor.openedAt = Motion.now()
	end
	Motion.run(function(t)
		if INTENT[root] ~= intent then
			return true
		end
		local e = Motion.ease(t / M.openTime, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		pop.Scale = s0 + (1 - s0) * e
		popFrame.Position = UDim2.fromOffset(0, y0 * (1 - e))
		if decor and not wasOpen then
			for i, tuft in decor.tufts do
				local u = (t - M.openTime * 0.5 - i * M.stagger) / M.decorPop
				tuft.pop.Scale = Motion.ease(u, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			end
		end
		return t >= M.openTime + M.decorPop + 6 * M.stagger
	end, root)
	if rec and not wasOpen then
		local size = root.Size
		-- the clods leave the bottom edge sideways and fall away below the panel: they never fly
		-- over its buttons (a first try threw them up over REBIRTH!)
		Motion.burst(rec.fx, Vector2.new(size.X.Offset / 2, size.Y.Offset + 2), { count = M.burstCount, spread = size.X.Offset * 0.86, up = 210, side = 420, life = M.burstLife, zIndex = 60 })
	end
end

-- Closes a panel: it sinks back (faster than it opened, Quad In, no overshoot), then hides. A
-- close that is overtaken by a newer open or close never hides the panel.
function Kit.close(root: GuiObject, pop: UIScale, done: (() -> ())?)
	local M = Theme.Motion
	local intent = (INTENT[root] or 0) + 1
	INTENT[root] = intent
	local popFrame = pop.Parent :: GuiObject
	local function finish()
		root.Visible = false
		pop.Scale = 1
		popFrame.Position = UDim2.new()
		if done then
			done()
		end
	end
	if Motion.reduced() or not root.Visible then
		finish()
		return
	end
	backdropFade(root, 0) -- the dim leaves with the panel, not a frame after it
	Kit.sound("close")
	local s0, y0 = pop.Scale, popFrame.Position.Y.Offset
	Motion.run(function(t)
		if INTENT[root] ~= intent then
			return true
		end
		local a = math.clamp(t / M.closeTime, 0, 1)
		local e = Motion.ease(a, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		pop.Scale = s0 + (M.closeTo - s0) * e
		popFrame.Position = UDim2.fromOffset(0, y0 + (M.closeSink - y0) * e)
		if a >= 1 then
			finish()
			return true
		end
		return false
	end, root)
end

export type Spinner = { Disconnect: (any) -> (), stop: () -> () }

-- Turns an image slowly while it is on screen (sunbursts behind featured cards). Stops by itself
-- while hidden. The result has :Disconnect() like the connection it used to be.
function Kit.spin(image: GuiObject, degreesPerSecond: number): Spinner
	local base = image.Rotation
	local handle = Motion.idle(image, function(t)
		if not Motion.reduced() then
			image.Rotation = (base + degreesPerSecond * t) % 360
		end
	end)
	return {
		Disconnect = function()
			handle.stop()
		end,
		stop = handle.stop,
	}
end

-- Rocks a badge either way (Theme.Motion.badgeRock), like a "NEW" sticker; only while shown.
function Kit.rock(target: GuiObject, degrees: number?, period: number?)
	local d = degrees or Theme.Motion.badgeRock
	local p = period or 1.3
	target.Rotation = -d
	Motion.idle(target, function(t)
		target.Rotation = if Motion.reduced() then 0 else d * math.sin(t * math.pi * 2 / p - math.pi / 2)
	end)
end

-- Plays a UI sound slot (Theme.Sounds) once; nothing happens while the slot has no id.
local soundCache: { [string]: Sound } = {}
-- Launch (2026-12-09, the UI sound list): the game can route every UI sound through its own player (Sfx.play, with
-- AudioConfig's ids, bus, takes, pitch jitter and cooldown): Kit.setSoundPlayer(function(name, pitch) ... end), where
-- name is a Theme.Sounds slot ("click", "open", "close", "banner", ...) and pitch the GUI's own (nil: 1). With no
-- player set, Theme.Sounds' ids play as before (empty slots stay silent).
local soundPlayer: ((string, number?) -> ())? = nil
function Kit.setSoundPlayer(fn: ((string, number?) -> ())?)
	soundPlayer = fn
end

function Kit.sound(name: string, pitch: number?)
	local player = soundPlayer
	if player then
		pcall(player, name, pitch)
		return
	end
	local id = (Theme.Sounds :: any)[name]
	if not id then
		return
	end
	local sound = soundCache[name]
	if not sound then
		sound = Instance.new("Sound")
		sound.Name = "Ui_" .. name
		sound.SoundId = id
		sound.Volume = (Theme.SoundGain :: any)[name] or 0.7
		soundCache[name] = sound
	end
	sound.PlaybackSpeed = pitch or 1
	pcall(function()
		game:GetService("SoundService"):PlayLocalSound(sound)
	end)
end

-- Shop art that floats (Theme.Motion float values, after the RobloxDev UI library): a gentle bob
-- and sway, out of step between cards, and only while the card shows inside its scroller.
function Kit.float(image: GuiObject, phase: number?)
	local M = Theme.Motion
	local home = image.Position
	local tilt = image.Rotation
	local p = phase or 0
	local scroller: ScrollingFrame? = image:FindFirstAncestorOfClass("ScrollingFrame")
	Motion.idle(image, function(t)
		if Motion.reduced() then
			image.Position = home
			image.Rotation = tilt
			return
		end
		local box = scroller
		if box then
			local a, b = image.AbsolutePosition, box.AbsolutePosition
			if a.Y + image.AbsoluteSize.Y < b.Y or a.Y > b.Y + box.AbsoluteSize.Y then
				return -- scrolled out of view: no work
			end
		end
		image.Position = home + UDim2.fromOffset(0, M.floatAmp * math.sin((t + p) * math.pi * 2 / M.floatPeriod))
		image.Rotation = tilt + M.floatSway * math.sin((t + p * 1.7) * math.pi * 2 / M.floatSwayPeriod)
	end)
end

-- Round 17: slides HUD clusters off their nearest screen edge and back (the biome reveal hides the HUD;
-- the game scripting plan, section 2.5). add(frame) the frames; placed() after every layout (a frame the
-- layout moved gets its new home; one it left alone keeps its home); set(hidden) animates: out in 0.22 s
-- Quad In, back in 0.3 s Back Out. Reduced Motion: at once.
export type Hider = { add: (GuiObject) -> (), placed: () -> (), set: (boolean) -> (), hidden: () -> boolean }

function Kit.hider(): Hider
	local frames: { GuiObject } = {}
	local homes: { [GuiObject]: UDim2 } = {}
	local applied: { [GuiObject]: UDim2 } = {}
	local away: { [GuiObject]: Vector2 } = {}
	local progress = 0
	local isHidden = false
	local intent = 0
	local function apply()
		for _, f in frames do
			local home = homes[f]
			if home then
				local a = away[f] or Vector2.zero
				f.Position = home + UDim2.fromOffset(a.X * progress, a.Y * progress)
				applied[f] = f.Position
			end
		end
	end
	-- which way each frame leaves: up from the top 40 %, down from the bottom 40 %, else to its side
	local function measure()
		for _, f in frames do
			local collector = f:FindFirstAncestorWhichIsA("LayerCollector")
			local screen: Vector2 = if collector then (collector :: any).AbsoluteSize else Vector2.new(1000, 600)
			local size = f.AbsoluteSize
			local centre = f.AbsolutePosition + size / 2
			if centre.Y < screen.Y * 0.4 then
				away[f] = Vector2.new(0, -(centre.Y + size.Y / 2 + 24))
			elseif centre.Y > screen.Y * 0.6 then
				away[f] = Vector2.new(0, screen.Y - centre.Y + size.Y / 2 + 24)
			elseif centre.X < screen.X / 2 then
				away[f] = Vector2.new(-(centre.X + size.X / 2 + 24), 0)
			else
				away[f] = Vector2.new(screen.X - centre.X + size.X / 2 + 24, 0)
			end
		end
	end
	return {
		add = function(f: GuiObject)
			table.insert(frames, f)
			homes[f] = f.Position
		end,
		placed = function()
			for _, f in frames do
				if applied[f] == nil or f.Position ~= applied[f] then
					homes[f] = f.Position
				end
			end
			apply()
		end,
		set = function(hidden: boolean)
			if hidden == isHidden then
				return
			end
			isHidden = hidden
			intent += 1
			local mine = intent
			if hidden and progress == 0 then
				measure()
			end
			if Motion.reduced() then
				progress = if hidden then 1 else 0
				apply()
				return
			end
			local p0 = progress
			Motion.run(function(t)
				if intent ~= mine then
					return true
				end
				if hidden then
					local a = math.clamp(t / 0.22, 0, 1)
					progress = p0 + (1 - p0) * Motion.ease(a, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
					apply()
					return a >= 1
				end
				local a = math.clamp(t / 0.3, 0, 1)
				progress = p0 * (1 - Motion.ease(a, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
				apply()
				return a >= 1
			end)
		end,
		hidden = function()
			return isHidden
		end,
	}
end

-- Round 18 (Max: "the grass cuts off at the top because its straight and not curved like the buttons"): grass on
-- the top of a rounded shape. The green band is a frame with the shape's own corner radius whose lower part is
-- see-through, so its top follows the corners exactly; blades grow only along the flat top (between the corners),
-- and drips may hang under the band there. radius: the target's corner radius (units); band: the band's height;
-- fringe: the blades' height (0 = none); drips: their height (0 = none). Never takes input.
export type GrassOpts = { radius: number, band: number, z: number?, fringe: number?, drips: number? }
export type Grass = { band: Frame, fringe: ImageLabel?, drips: ImageLabel? }

local GRASS_LIT = Color3.fromRGB(150, 224, 88)
local GRASS_MID = Color3.fromRGB(98, 184, 58)
local GRASS_DARK = Color3.fromRGB(58, 136, 44)

function Kit.grassTop(target: GuiObject, o: GrassOpts): Grass
	local r, b = o.radius, o.band
	local z = o.z or target.ZIndex
	local h = math.max(2 * r, b + r) + 2
	local f = b / h
	local band = Kit.frame({ Name = "GrassBand", Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = WHITE, ZIndex = z, Parent = target })
	Kit.corner(band, r)
	Kit.new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, GRASS_LIT),
			ColorSequenceKeypoint.new(f * 0.24, GRASS_MID),
			ColorSequenceKeypoint.new(f * 0.66, GRASS_MID),
			ColorSequenceKeypoint.new(f * 0.68, GRASS_DARK),
			ColorSequenceKeypoint.new(f * 0.84, GRASS_DARK),
			ColorSequenceKeypoint.new(f * 0.86, INK),
			ColorSequenceKeypoint.new(1, INK),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(f, 0),
			NumberSequenceKeypoint.new(math.min(f + 0.002, 0.999), 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = band,
	})
	local out: Grass = { band = band }
	local fh = o.fringe or 0
	if fh > 0 then
		-- the blades' tile is 128 x 40 px; they stand on the edge (their bottom 1 unit inside the band)
		out.fringe = Kit.tile("grass_blades", 0, { Name = "GrassBlades", TileSize = UDim2.fromOffset(fh * 3.2, fh), Position = UDim2.new(0, r, 0, -fh + 1), Size = UDim2.new(1, -2 * r, 0, fh), ZIndex = z + 1, Parent = target })
	end
	local dh = o.drips or 0
	if dh > 0 then
		-- the drips' tile is 128 x 32 px; it hangs over the band's ink line, so the drips join the band
		out.drips = Kit.tile("grass_drips", 0, { Name = "GrassDrips", TileSize = UDim2.fromOffset(dh * 4, dh), Position = UDim2.new(0, r, 0, b * 0.84), Size = UDim2.new(1, -2 * r, 0, dh), ZIndex = z + 1, Parent = target })
	end
	return out
end

-- A shine that sweeps across a featured button now and then (Theme.Motion.shineEvery).
function Kit.shine(b: any)
	local face = b.face :: Frame
	local radius = 10
	local corner = face:FindFirstChildOfClass("UICorner")
	if corner then
		radius = corner.CornerRadius.Offset
	end
	local sweep = Kit.frame({ Name = "Sweep", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0, ZIndex = face.ZIndex, Parent = face })
	Kit.corner(sweep, radius)
	local gradient = Kit.new("UIGradient", {
		Rotation = 20,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.42, 1),
			NumberSequenceKeypoint.new(0.5, 0.45),
			NumberSequenceKeypoint.new(0.58, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Offset = Vector2.new(-1, 0),
		Parent = sweep,
	})
	Motion.idle(face, function(t)
		if Motion.reduced() then
			gradient.Offset = Vector2.new(-1, 0)
			return
		end
		local u = (t % Theme.Motion.shineEvery) / 0.55
		gradient.Offset = Vector2.new(if u < 1 then -1 + 2 * Motion.ease(u, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut) else 1, 0)
	end)
end

---------------------------------------------------------------------------
-- Buttons
---------------------------------------------------------------------------

export type ButtonOpts = {
	Name: string?,
	Size: UDim2,
	Position: UDim2?,
	AnchorPoint: Vector2?,
	Swatch: string?,
	Text: string?,
	TextSize: number?,
	Font: string?,
	Icon: string?, -- Assets name, drawn left of the text
	IconSize: number?,
	Corner: number?,
	Lip: number?,
	Studs: boolean?,
	ZIndex: number?,
	LayoutOrder: number?,
	Parent: Instance?,
	Rich: boolean?,
	HitBelow: number?, -- extra tap area under the visible button (units), e.g. a tab whose foot hides under a panel
}

export type Button = {
	button: TextButton,
	visual: Frame,
	body: Frame,
	face: Frame,
	content: Frame,
	label: TextLabel?,
	icon: ImageLabel?,
	gradient: UIGradient,
}

-- The brick button: a face on a lip, ink outline, gradient, studs, shine.
function Kit.button(o: ButtonOpts): Button
	local swatch: Theme.Swatch = Theme.Swatch[o.Swatch or "Green"] or Theme.Swatch.Green
	local lip = o.Lip or Theme.Size.lip
	local radius = o.Corner or 10
	local z = o.ZIndex or 1
	local below = o.HitBelow or 0
	local button = Kit.new("TextButton", {
		Name = o.Name or "Button",
		Size = o.Size + UDim2.fromOffset(0, below),
		Position = o.Position or UDim2.new(),
		AnchorPoint = o.AnchorPoint or Vector2.zero,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = z,
		LayoutOrder = o.LayoutOrder or 0,
		Parent = o.Parent,
	})
	local visual = Kit.frame({ Name = "Visual", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -below / 2), Size = UDim2.new(1, 0, 1, -below), ZIndex = z, Parent = button })
	local body = Kit.frame({ Name = "Body", Size = UDim2.fromScale(1, 1), BackgroundColor3 = swatch.lip, ZIndex = z, Parent = visual })
	Kit.corner(body, radius)
	Kit.stroke(body, Theme.Size.stroke)
	local face = Kit.frame({ Name = "Face", Size = UDim2.new(1, 0, 1, -lip), BackgroundColor3 = WHITE, ZIndex = z, Parent = body })
	Kit.corner(face, radius)
	local gradient = Kit.gradient(face, swatch.top, swatch.bottom)
	if o.Studs ~= false then
		local studs = Kit.tile("stud", 22, { Name = "Studs", ImageTransparency = 0.35, ZIndex = z, Parent = face })
		Kit.corner(studs, radius)
	end
	local shine = Kit.frame({ Name = "Shine", Position = UDim2.new(0, 6, 0, 4), Size = UDim2.new(1, -12, 0.3, 0), BackgroundColor3 = WHITE, BackgroundTransparency = 0.72, ZIndex = z, Parent = face })
	Kit.corner(shine, math.max(radius - 4, 3))
	local content = Kit.frame({ Name = "Content", Size = UDim2.fromScale(1, 1), ZIndex = z + 1, Parent = face })
	Kit.list(content, true, 6, "center")
	local icon: ImageLabel? = nil
	if o.Icon then
		local size = o.IconSize or 28
		icon = Kit.image(o.Icon, { Name = "Icon", Size = UDim2.fromOffset(size, size), ZIndex = z + 1, LayoutOrder = 1, Parent = content })
	end
	local label: TextLabel? = nil
	if o.Text then
		label = Kit.text({ Text = o.Text, Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = o.TextSize or 24, Font = o.Font or "Display", ZIndex = z + 1, LayoutOrder = 2, Rich = o.Rich, Parent = content })
	end
	Kit.pressable(button, visual, face, lip)
	return { button = button, visual = visual, body = body, face = face, content = content, label = label, icon = icon, gradient = gradient }
end

-- Recolours a brick button (state changes: Buy -> Equip -> Equipped).
function Kit.setSwatch(b: Button, swatchName: string)
	local swatch = Theme.Swatch[swatchName] or Theme.Swatch.Green
	b.body.BackgroundColor3 = swatch.lip
	b.gradient.Color = ColorSequence.new(swatch.top, swatch.bottom)
end

-- The square red close button.
function Kit.closeButton(parent: Instance, size: number, position: UDim2, z: number?): Button
	local b = Kit.button({ Name = "Close", Swatch = "Red", Size = UDim2.fromOffset(size, size), Position = position, AnchorPoint = Vector2.new(0.5, 0.5), Text = "X", TextSize = size * 0.56, Corner = 12, Lip = 6, ZIndex = z or 20, Parent = parent })
	return b
end

-- 2026-12-17: keeps a close button's tap area at Theme.Size.minTap pixels (44) when its panel is drawn small (the game's
-- shop on a Galaxy A16: 0.62, so the 62-unit X was 38 px). The X looks the same; the extra area is above it and to its
-- right, where no other button stands. The anchor moves with it, so the button's Position is still the X's centre.
function Kit.closeHit(close: Button, scale: number)
	local look = close.button:GetAttribute("Look") or close.button.Size.X.Offset
	close.button:SetAttribute("Look", look)
	local hit = math.max(look, math.ceil(Theme.Size.minTap / math.max(scale, 0.01)))
	local half = look / 2
	close.button.Size = UDim2.fromOffset(hit, hit)
	close.button.AnchorPoint = Vector2.new(half / hit, (hit - half) / hit)
	close.visual.Size = UDim2.fromOffset(look, look)
	close.visual.Position = UDim2.fromOffset(half, hit - half)
end

---------------------------------------------------------------------------
-- Wooden signs (round 13)
---------------------------------------------------------------------------

local ENUM_FONT = { Display = Enum.Font.LuckiestGuy, Body = Enum.Font.FredokaOne, Hand = Enum.Font.PatrickHand }

-- Round 22c: luck as text, one rule for every screen. Below x100 as before ("x1.25", "x31.25"); from x100 whole
-- numbers with thousands commas ("x250", "x2,000"): Max's Robux rainbow snack lifts the luck cap for its throw (x32 is the
-- cap for everything else), so a throw's luck can pass x1,000.
-- Round 25 (D3): luck has no cap now and reaches millions deep down, so from x10,000 it is written short ("x12.3K",
-- "x4.5M", "x2B"): Kit.short, the same text as the game's Pure/RollMath.format gives from 10,000 (the GUI drafts run
-- without the game modules, so the rule is repeated here; keep the two alike).
local SHORT = { "K", "M", "B", "T", "Qa", "Qi" }
function Kit.short(n: number): string
	local k = 0
	while n >= 999.5 and k < #SHORT do
		n /= 1000
		k += 1
	end
	local text = if n < 10 then string.format("%.2f", n) elseif n < 100 then string.format("%.1f", n) else string.format("%.0f", n)
	if text:find("%.") then
		text = (text:gsub("0+$", ""):gsub("%.$", ""))
	end
	return text .. (SHORT[k] or "")
end

function Kit.luckText(luck: number): string
	if luck >= 10000 then
		return "x" .. Kit.short(luck)
	end
	if luck >= 100 then
		local digits = tostring(math.floor(luck + 1e-6))
		local grouped = digits:reverse():gsub("(%d%d%d)", "%1,"):reverse()
		if string.sub(grouped, 1, 1) == "," then
			grouped = string.sub(grouped, 2)
		end
		return "x" .. grouped
	end
	local text = string.format("%.2f", math.floor(luck * 100 + 1e-6) / 100)
	return "x" .. (text:gsub("0+$", ""):gsub("%.$", ""))
end

-- How wide a line of text draws, in units (TextService; a guess if that fails).
function Kit.textWidth(text: string, size: number, font: string?): number
	local ok, v = pcall(function()
		return TextService:GetTextSize(text, size, (ENUM_FONT :: any)[font or "Body"] or Enum.Font.FredokaOne, Vector2.new(10000, 1000))
	end)
	if ok then
		return (v :: Vector2).X
	end
	return #text * size * 0.62
end

-- Round 26: the size at which a name fits `width` units on one line, from `from` down to `floor`, and how many lines
-- it needs there: a name too long even at `floor` (the D3 sizes: "COLOSSAL ALBINO CROCODILE") wraps to two.
-- Round 27: a mutation's colour as text on a dark plate (the HUD, the tunnel body, banners). Shadow (70, 50, 100) and
-- Muddy (110, 80, 50) are too dark as they are, pale ones keep their hue: the hue stays, saturation is capped at 0.72
-- and the value lifted to at least 0.94.
function Kit.mutationText(c: Color3): Color3
	local h, s, v = c:ToHSV()
	return Color3.fromHSV(h, math.min(s, 0.72), math.max(v, 0.94))
end

function Kit.fitName(text: string, width: number, from: number, floor: number, font: string?): (number, number)
	local size = from
	while size > floor and Kit.textWidth(text, size, font or "Display") > width do
		size -= 1
	end
	return size, if Kit.textWidth(text, size, font or "Display") > width then 2 else 1
end

export type SignOpts = {
	Text: string,
	Height: number?,
	TextSize: number?,
	Font: string?,
	Width: number?, -- fixed width; otherwise the sign grows with its text
	Pad: number?,
	Position: UDim2?,
	AnchorPoint: Vector2?,
	Rotation: number?,
	ZIndex: number?,
	LayoutOrder: number?,
	Nails: boolean?,
	Name: string?,
	Parent: Instance?,
}

-- A wooden sign: two boards on a darker lip, grain, an ink edge, a nail at each end and white
-- text with an ink outline. Titles, section headings and name boards. Returns the sign and text.
function Kit.sign(o: SignOpts): (Frame, TextLabel)
	local h = o.Height or 40
	local z = o.ZIndex or 6
	local size = o.TextSize or math.floor(h * 0.62)
	local font = o.Font or "Display"
	local pad = o.Pad or math.max(16, math.floor(h * 0.5))
	local lip = if h >= 48 then 5 else 4
	local r = math.max(6, math.floor(h * 0.2))
	local sign = Kit.frame({
		Name = o.Name or "Sign",
		Size = UDim2.fromOffset(o.Width or 100, h),
		Position = o.Position or UDim2.new(),
		AnchorPoint = o.AnchorPoint or Vector2.zero,
		Rotation = o.Rotation or 0,
		BackgroundColor3 = Theme.Color.WoodLip,
		ZIndex = z,
		LayoutOrder = o.LayoutOrder or 0,
		Parent = o.Parent,
	})
	Kit.corner(sign, r)
	Kit.stroke(sign, if h >= 48 then 3.5 else 2.5)
	local face = Kit.frame({ Name = "Face", Size = UDim2.new(1, 0, 1, -lip), BackgroundColor3 = WHITE, ZIndex = z, Parent = sign })
	Kit.corner(face, r)
	Kit.gradient(face, Theme.Color.WoodTop, Theme.Color.WoodBottom)
	local grain = Kit.tile("wood", 0, { Name = "Grain", TileSize = UDim2.fromOffset(h * 3.2, h * 0.8), ImageTransparency = 0.08, ZIndex = z, Parent = face })
	Kit.corner(grain, r)
	if h >= 44 then
		Kit.frame({ Name = "Groove", Position = UDim2.new(0, r, 0.5, -1), Size = UDim2.new(1, -r * 2, 0, 2), BackgroundColor3 = Theme.Color.WoodLip, BackgroundTransparency = 0.45, ZIndex = z, Parent = face })
	end
	local shine = Kit.frame({ Name = "Shine", Position = UDim2.fromOffset(r * 0.7, 3), Size = UDim2.new(1, -r * 1.4, 0, math.max(3, math.floor(h * 0.09))), BackgroundColor3 = WHITE, BackgroundTransparency = 0.55, ZIndex = z, Parent = face })
	Kit.round(shine)
	if o.Nails ~= false then
		local n = math.max(6, math.floor(h * 0.15))
		for _, side in { 0, 1 } do
			local nail = Kit.frame({ Name = "Nail", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(side, if side == 0 then pad * 0.42 else -pad * 0.42, 0.5, -lip / 2), Size = UDim2.fromOffset(n, n), BackgroundColor3 = Theme.Color.Nail, ZIndex = z + 1, Parent = sign })
			Kit.round(nail)
			Kit.stroke(nail, 1.5)
			local dot = Kit.frame({ Position = UDim2.fromScale(0.2, 0.18), Size = UDim2.fromScale(0.38, 0.38), BackgroundColor3 = WHITE, BackgroundTransparency = 0.25, ZIndex = z + 1, Parent = nail })
			Kit.round(dot)
		end
	end
	local label = Kit.text({ Name = "Text", Text = o.Text, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -lip / 2 + 1), Size = UDim2.new(1, -pad, 1, -lip), TextSize = size, Font = font, Stroke = if size >= 36 then 3.5 else 2.5, ZIndex = z + 2, Parent = sign })
	if not o.Width then
		local function fitWidth()
			sign.Size = UDim2.fromOffset(math.ceil(Kit.textWidth(label.Text, label.TextSize, font) + pad * 2), h)
		end
		fitWidth()
		label:GetPropertyChangedSignal("Text"):Connect(fitWidth)
		label:GetPropertyChangedSignal("TextSize"):Connect(fitWidth)
	end
	return sign, label
end

-- HUD menu button: big icon art with its name over the bottom edge, and an optional badge.
export type IconButton = { button: TextButton, visual: Frame, icon: ImageLabel, label: TextLabel, badge: Frame? }

function Kit.iconButton(o: { Name: string, Icon: string, Label: string, Size: number, Position: UDim2?, AnchorPoint: Vector2?, LayoutOrder: number?, Parent: Instance?, Plate: Color3? }): IconButton
	local button = Kit.new("TextButton", {
		Name = o.Name,
		Size = UDim2.fromOffset(o.Size, o.Size),
		Position = o.Position or UDim2.new(),
		AnchorPoint = o.AnchorPoint or Vector2.zero,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = o.LayoutOrder or 0,
		Parent = o.Parent,
	})
	local visual = Kit.frame({ Name = "Visual", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), Parent = button })
	-- a round plate in the button's colour behind the art, so it reads on bright and dark ground
	local plate = Kit.frame({ Name = "Plate", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.46), Size = UDim2.fromScale(0.9, 0.9), BackgroundColor3 = o.Plate or Theme.Color.CrateBottom, ZIndex = 1, Parent = visual })
	Kit.corner(plate, math.floor(o.Size * 0.24))
	Kit.stroke(plate, Theme.Size.stroke)
	Kit.gradient(plate, WHITE, Color3.fromRGB(190, 190, 200))
	local studs = Kit.tile("stud", 18, { Name = "Studs", ImageTransparency = 0.4, ZIndex = 1, Parent = plate })
	Kit.corner(studs, math.floor(o.Size * 0.24))
	-- round 14: a grass cap on the plate (the panels' grass edge, small), blades just over its top
	-- round 18: grass that follows the plate's rounded top (a straight strip ran past the corners)
	Kit.grassTop(plate, { radius = math.floor(o.Size * 0.24), band = math.floor(o.Size * 0.15), z = 1, fringe = math.floor(o.Size * 0.13) })
	local icon = Kit.image(o.Icon, { Name = "Icon", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.4), Size = UDim2.fromScale(0.86, 0.86), ZIndex = 2, Parent = visual })
	local label = Kit.text({ Name = "Label", Text = o.Label, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 4), Size = UDim2.new(1.3, 0, 0, math.floor(o.Size * 0.28)), TextSize = math.floor(o.Size * 0.235), Font = "Display", Stroke = 3, ZIndex = 3, Parent = visual })
	Kit.pressable(button, visual)
	-- round 14: a tap throws little copies of the icon outwards (the RobloxDev UI library's menu
	-- icon burst: 0.58 s Quad Out travel, a 0.12 s grow, a 0.30 s shrink and fade after 0.16 s)
	button.Activated:Connect(function()
		Kit.iconBurst(visual, o.Icon, o.Size)
	end)
	return { button = button, visual = visual, icon = icon, label = label, badge = nil }
end

-- Little copies of an icon fly out from a button and fade (see Kit.iconButton). Never takes input.
function Kit.iconBurst(visual: GuiObject, iconName: string, size: number)
	if Motion.reduced() then
		return
	end
	local copies = {}
	local count = 6
	for i = 1, count do
		local a = (i - 1) / count * math.pi * 2 + 0.3
		local image = Kit.image(iconName, { Name = "Burst", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.4), Size = UDim2.fromOffset(0, 0), ZIndex = 6, Parent = visual })
		copies[i] = { image = image, dir = Vector2.new(math.cos(a), math.sin(a) * 0.8) }
	end
	local travel = size * 0.62
	local target = size * 0.36
	Motion.run(function(t)
		for _, c in copies do
			local e = Motion.ease(t / 0.58, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			local grow = Motion.ease(t / 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			local fade = Motion.ease((t - 0.16) / 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			local sz = target * (0.56 + (0.45 - 0.56) * e) / 0.56 * grow * (1 - fade)
			c.image.Position = UDim2.new(0.5, c.dir.X * travel * e, 0.4, c.dir.Y * travel * e)
			c.image.Size = UDim2.fromOffset(sz, sz)
			c.image.ImageTransparency = fade
		end
		if t >= 0.5 then
			for _, c in copies do
				c.image:Destroy()
			end
			return true
		end
		return false
	end, visual)
end

-- A notification badge at a GUI's top-right corner: a red "!" or a count.
-- Round 18 (Max: "align so the exclamation mark and numbers are inside and in the middle of the red little
-- circle"): Roblox centres Luckiest Guy text by its line box, which puts the glyphs 0.145 of the text size above the
-- middle (its ascent 1440 and descent 608 of 2048; measured in Studio at size 100: "!" 15 px high, "2" 16 px). The
-- text now fills the badge, centred, nudged down by that much; the badge is a circle for one character and a pill
-- just wide enough for more (it used AutomaticSize, which left a narrow "!" against the circle's left padding).
Kit.DisplayLift = 0.145

function Kit.badge(parent: GuiObject, text: string, swatchName: string?, size: number?): Frame
	local h = size or 26
	local swatch = Theme.Swatch[swatchName or "Red"] or Theme.Swatch.Red
	local badge = Kit.frame({
		Name = "Badge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -h * 0.25, 0, h * 0.25),
		Size = UDim2.fromOffset(h, h),
		BackgroundColor3 = WHITE,
		ZIndex = 8,
		Parent = parent,
	})
	Kit.round(badge)
	Kit.stroke(badge, 2.5)
	Kit.gradient(badge, swatch.top, swatch.bottom)
	local textSize = math.floor(h * 0.72)
	local label = Kit.text({ Text = text, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, math.floor(textSize * Kit.DisplayLift + 0.5)), Size = UDim2.fromScale(1, 1), TextSize = textSize, Font = "Display", Stroke = 2, ZIndex = 9, Parent = badge })
	local function fit()
		local w = Kit.textWidth(label.Text, textSize, "Display")
		badge.Size = UDim2.fromOffset(math.max(h, math.ceil(w + h * 0.56)), h)
	end
	fit()
	label:GetPropertyChangedSignal("Text"):Connect(fit)
	return badge
end

---------------------------------------------------------------------------
-- Labels, tape, stamps, tags
---------------------------------------------------------------------------

-- A strip of sticky tape (decor).
function Kit.tape(parent: Instance, position: UDim2, width: number, rotation: number?, z: number?): ImageLabel
	return Kit.image("tape", {
		Name = "Tape",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position,
		Size = UDim2.fromOffset(width, width * 0.28),
		ScaleType = Enum.ScaleType.Stretch,
		Rotation = rotation or 0,
		ZIndex = z or 6,
		Parent = parent,
	})
end

-- A paper label stuck on with tape, slightly crooked (journal titles and names).
-- Returns the label and its text.
function Kit.paperLabel(o: { Text: string, Size: UDim2, Position: UDim2, AnchorPoint: Vector2?, TextSize: number?, Rotation: number?, Font: string?, Parent: Instance, ZIndex: number?, Tape: boolean? }): (Frame, TextLabel)
	local z = o.ZIndex or 4
	local label = Kit.frame({
		Name = "PaperLabel",
		Size = o.Size,
		Position = o.Position,
		AnchorPoint = o.AnchorPoint or Vector2.zero,
		BackgroundColor3 = Color3.fromRGB(255, 250, 236),
		Rotation = o.Rotation or 0,
		ZIndex = z,
		Parent = o.Parent,
	})
	Kit.corner(label, 4)
	Kit.stroke(label, 2.5)
	local text = Kit.text({ Name = "Text", Text = o.Text, Size = UDim2.new(1, -14, 1, 0), Position = UDim2.fromOffset(7, 2), TextSize = o.TextSize or 26, Font = o.Font or "Display", Color = Theme.Color.PaperInk, Stroke = 0, ZIndex = z + 1, Parent = label })
	if o.Tape ~= false then
		Kit.tape(label, UDim2.fromScale(0.5, 0), 70, -4, z + 2)
	end
	return label, text
end

-- An ink stamp: coloured outline box and letters, tilted. Returns the stamp and its text.
function Kit.stamp(o: { Text: string, Color: Color3, Size: UDim2, Position: UDim2, AnchorPoint: Vector2?, Rotation: number?, TextSize: number?, Parent: Instance, ZIndex: number? }): (Frame, TextLabel)
	local z = o.ZIndex or 5
	local stamp = Kit.frame({ Name = "Stamp", Size = o.Size, Position = o.Position, AnchorPoint = o.AnchorPoint or Vector2.new(0.5, 0.5), Rotation = o.Rotation or 6, ZIndex = z, Parent = o.Parent })
	Kit.corner(stamp, 8)
	Kit.stroke(stamp, 3.5, o.Color, 0.08)
	local inner = Kit.frame({ Name = "Inner", Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8), ZIndex = z, Parent = stamp })
	Kit.corner(inner, 6)
	Kit.stroke(inner, 1.5, o.Color, 0.35)
	local text = Kit.text({ Text = o.Text, Size = UDim2.new(1, -8, 1, 0), Position = UDim2.fromOffset(4, 2), TextSize = o.TextSize or 26, Font = "Display", Color = o.Color, Stroke = 0, Transparency = 0.04, ZIndex = z + 1, Parent = stamp })
	return stamp, text
end

-- A small tilted sticker ("NEW!", "BEST LUCK!", "LIMITED!").
function Kit.tag(o: { Text: string, Swatch: string?, Position: UDim2, AnchorPoint: Vector2?, Rotation: number?, TextSize: number?, Parent: Instance, ZIndex: number?, Height: number? }): Frame
	local z = o.ZIndex or 7
	local swatch = Theme.Swatch[o.Swatch or "Yellow"] or Theme.Swatch.Yellow
	local h = o.Height or 28
	local tag = Kit.frame({
		Name = "Tag",
		Size = UDim2.fromOffset(0, h),
		AutomaticSize = Enum.AutomaticSize.X,
		Position = o.Position,
		AnchorPoint = o.AnchorPoint or Vector2.new(0.5, 0.5),
		Rotation = o.Rotation or -6,
		BackgroundColor3 = WHITE,
		ZIndex = z,
		Parent = o.Parent,
	})
	Kit.corner(tag, 8)
	Kit.stroke(tag, 2.5)
	Kit.gradient(tag, swatch.top, swatch.bottom)
	Kit.padding(tag, 10, 0, 10, 0)
	local dark = (o.Swatch == "Yellow" or o.Swatch == nil)
	Kit.text({ Text = o.Text, Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = o.TextSize or 18, Font = "Display", Color = if dark then Color3.fromRGB(150, 40, 30) else WHITE, Stroke = if dark then 0 else 2, ZIndex = z + 1, Parent = tag })
	return tag
end

-- Round 25 (D3): a catch's luck tag ("SUPER LUCKY!"), coloured by its level in GameConfig.Roll.tags (Theme.LuckTags;
-- the last level is gold with a rainbow edge). Level nil: by the four default texts, else the first colour. A
-- measured width (sized automatically under a UIScale, a tag cut its last letter). Returns the tag, its width, its level.
function Kit.luckTag(o: { Text: string, Level: number?, Position: UDim2, AnchorPoint: Vector2?, Rotation: number?, TextSize: number?, Height: number?, Parent: Instance, ZIndex: number? }): (Frame, number, number)
	local z = o.ZIndex or 9
	local level = math.clamp(o.Level or Theme.LuckTagLevel[o.Text] or 1, 1, #Theme.LuckTags)
	local swatch = Theme.Swatch[Theme.LuckTags[level]] or Theme.Swatch.Green
	local gold = level == #Theme.LuckTags
	local size = o.TextSize or 24
	local w = math.ceil(Kit.textWidth(o.Text, size, "Display")) + 4 + math.floor(size * 1.17)
	local tag = Kit.frame({ Name = "LuckTag", AnchorPoint = o.AnchorPoint or Vector2.new(0.5, 0.5), Position = o.Position, Size = UDim2.fromOffset(w, o.Height or 42), Rotation = o.Rotation or -4, BackgroundColor3 = WHITE, ZIndex = z, Parent = o.Parent })
	Kit.corner(tag, 9)
	local edge = Kit.stroke(tag, if gold then 3.5 else 3)
	Kit.gradient(tag, swatch.top, swatch.bottom)
	if gold then
		edge.Color = WHITE
		Kit.new("UIGradient", { Color = Theme.RarityEdge.Secret, Rotation = 20, Parent = edge })
	end
	local label = Kit.text({ Name = "Text", Text = o.Text, Size = UDim2.fromScale(1, 1), TextSize = size, Font = "Display", Color = if gold then Color3.fromRGB(150, 40, 30) else WHITE, Stroke = if gold then 0 else 2.5, ZIndex = z + 1, Parent = tag })
	Kit.padding(label, 0, math.floor(size * Kit.DisplayLift + 0.5), 0, 0)
	return tag, w, level
end

---------------------------------------------------------------------------
-- Bars and pills
---------------------------------------------------------------------------

export type Progress = { root: Frame, fill: Frame, text: TextLabel, set: (number, string?) -> () }

function Kit.progress(o: { Size: UDim2, Position: UDim2?, AnchorPoint: Vector2?, Fill: number, Swatch: string?, Text: string?, TextSize: number?, Parent: Instance, ZIndex: number? }): Progress
	local z = o.ZIndex or 3
	local swatch = Theme.Swatch[o.Swatch or "Green"] or Theme.Swatch.Green
	local root = Kit.frame({ Name = "Progress", Size = o.Size, Position = o.Position or UDim2.new(), AnchorPoint = o.AnchorPoint or Vector2.zero, BackgroundColor3 = Theme.Color.Trench, ZIndex = z, Parent = o.Parent })
	Kit.round(root)
	Kit.stroke(root, 2.5)
	local fill = Kit.frame({ Name = "Fill", Size = UDim2.fromScale(math.clamp(o.Fill, 0, 1), 1), BackgroundColor3 = WHITE, ZIndex = z, Parent = root })
	Kit.round(fill)
	Kit.gradient(fill, swatch.top, swatch.bottom)
	local stripes = Kit.tile("stripes", 24, { Name = "Stripes", ImageTransparency = 0.8, ZIndex = z, Parent = fill })
	Kit.round(stripes)
	local shine = Kit.frame({ Name = "Shine", Position = UDim2.new(0, 4, 0.12, 0), Size = UDim2.new(1, -8, 0.28, 0), BackgroundColor3 = WHITE, BackgroundTransparency = 0.6, ZIndex = z, Parent = fill })
	Kit.round(shine)
	local text = Kit.text({ Text = o.Text or "", TextSize = o.TextSize or 18, Font = "Body", Stroke = 2.5, ZIndex = z + 1, Parent = root })
	local function set(value: number, label: string?)
		fill.Size = UDim2.fromScale(math.clamp(value, 0, 1), 1)
		fill.Visible = value > 0.001
		if label then
			text.Text = label
		end
	end
	set(o.Fill, o.Text)
	return { root = root, fill = fill, text = text, set = set }
end

---------------------------------------------------------------------------
-- Panels (round 13: the dig site)
---------------------------------------------------------------------------

export type Decor = {
	tufts: { { image: ImageLabel, pop: UIScale, phase: number } },
	flower: ImageLabel,
	mushroom: ImageLabel,
	lantern: Frame,
	glow: ImageLabel,
	gems: { { gem: ImageLabel, sparkle: ImageLabel } },
	peek: Frame,
	peekImage: ImageLabel,
	pile: Frame,
	openedAt: number,
	peekName: string?,
	-- round 20 (the advent calendar): this panel's own peeking animals, in place of the shared list (Kit.setPeekers)
	peekOnly: { string }?,
}

export type Panel = {
	root: Frame, -- design-sized, holds the device scale ("Fit")
	pop: UIScale, -- the open and close animation scale
	fit: UIScale,
	crate: Frame, -- the ground round the body (the orange crate until round 12)
	header: Frame,
	title: TextLabel,
	sign: Frame, -- the wooden sign the title is on
	turf: ImageLabel,
	body: Frame,
	close: Button,
	icon: ImageLabel?,
	decor: Decor,
	fx: Frame, -- see-through layer for bursts (does not scale with the open animation)
}

-- Animals that pop out of the grass above a panel (screens with room above). The game hands over
-- the player's own found animals with Kit.setPeekers; these are the drafts' sample.
local peekers = { "animal_Mole", "animal_Bunny", "animal_Meerkat", "animal_Fox", "animal_Hedgehog" }
function Kit.setPeekers(names: { string })
	if #names > 0 then
		peekers = names
	end
end

-- One backdrop per panel gui: the dim and the edge art, in its own gui with no insets (edge art
-- never goes in the safe-area gui), one DisplayOrder below the panel's, shown and hidden with it.
local BACKDROPS: { [ScreenGui]: ScreenGui } = setmetatable({}, { __mode = "k" }) :: any
-- round 22: each backdrop's refresh (it shows while its gui is on and one of the gui's panels is open)
local BACKDROP_REFRESH: { [ScreenGui]: () -> () } = setmetatable({}, { __mode = "k" }) :: any

function Kit.backdrop(gui: ScreenGui): ScreenGui?
	if BACKDROPS[gui] then
		return BACKDROPS[gui]
	end
	if not gui.Parent then
		return nil
	end
	local back = Kit.new("ScreenGui", {
		Name = gui.Name .. "Backdrop",
		ScreenInsets = Enum.ScreenInsets.None,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = gui.DisplayOrder - 1,
		Enabled = gui.Enabled,
	})
	pcall(function()
		(back :: any).SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
	end)
	local DIM, ROOTS = 0.5, 0.15 -- the dim's and the roots' transparency when fully shown
	local dim = Kit.frame({ Name = "Dim", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(12, 8, 6), BackgroundTransparency = DIM, Parent = back })
	local edges: { Frame } = {}
	local rootImages: { ImageLabel } = {}
	-- the walls of the hole: soil darkening every edge
	local wall = Color3.fromRGB(30, 19, 14)
	local function edge(name: string, size: UDim2, pos: UDim2, anchor: Vector2, rotation: number)
		local f = Kit.frame({ Name = name, Size = size, Position = pos, AnchorPoint = anchor, BackgroundColor3 = wall, BackgroundTransparency = 0, Parent = back })
		table.insert(edges, f)
		Kit.new("UIGradient", {
			Rotation = rotation,
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(0.55, 0.6), NumberSequenceKeypoint.new(1, 1) }),
			Parent = f,
		})
	end
	edge("Top", UDim2.fromScale(1, 0.2), UDim2.fromScale(0, 0), Vector2.zero, 90)
	edge("Bottom", UDim2.fromScale(1, 0.2), UDim2.fromScale(0, 1), Vector2.new(0, 1), -90)
	edge("Left", UDim2.fromScale(0.14, 1), UDim2.fromScale(0, 0), Vector2.zero, 0)
	edge("Right", UDim2.fromScale(0.14, 1), UDim2.fromScale(1, 0), Vector2.new(1, 0), 180)
	for _, side in { "l", "r" } do
		local roots = Kit.image("decor_roots_" .. side, {
			Name = "Roots_" .. side,
			AnchorPoint = Vector2.new(if side == "l" then 0 else 1, 0),
			Position = UDim2.fromScale(if side == "l" then 0 else 1, 0),
			Size = UDim2.fromScale(0.42, 0.42),
			ImageTransparency = ROOTS,
			Parent = back,
		})
		Kit.new("UIAspectRatioConstraint", { AspectRatio = 1, DominantAxis = Enum.DominantAxis.Height, Parent = roots })
		table.insert(rootImages, roots)
	end
	-- 2026-12-18 (Max: "Make the animation for the background ... better because they just spawn in"): the backdrop
	-- fades in as its panel opens and out as it closes; it was on or off in one frame. Fades only (nothing moves), so
	-- Reduced Motion keeps them. It never takes input, so the panel is tappable from its first frame as before.
	-- shown: 0 clear, 1 as designed
	local shown, target, fadeId, fading = 1, 1, 0, false
	local function apply(a: number)
		shown = a
		dim.BackgroundTransparency = 1 - (1 - DIM) * a
		for _, f in edges do
			f.BackgroundTransparency = 1 - a
		end
		for _, image in rootImages do
			image.ImageTransparency = 1 - (1 - ROOTS) * a
		end
	end
	-- stops a fade and sets the backdrop at once
	local function settle(a: number)
		fadeId += 1
		fading = false
		target = a
		apply(a)
	end
	local function fade(to: number)
		if target == to and (fading or shown == to) then
			return
		end
		local from = shown
		local seconds = (if to > from then Theme.Motion.dimIn else Theme.Motion.dimOut) * math.abs(to - from)
		-- the preview's frozen clock: no fade (a capture would catch it half way)
		if seconds <= 0 or Motion.isFrozen() then
			settle(to)
			return
		end
		fadeId += 1
		local id = fadeId
		target = to
		fading = true
		local direction = if to > from then Enum.EasingDirection.Out else Enum.EasingDirection.In
		Motion.run(function(t)
			if fadeId ~= id then
				return true
			end
			local a = math.clamp(t / seconds, 0, 1)
			apply(from + (to - from) * Motion.ease(a, Enum.EasingStyle.Quad, direction))
			if a >= 1 then
				fading = false
				return true
			end
			return false
		end)
	end
	BACKDROP_FADE[gui] = fade
	-- round 22 (the game-code chat, wiring My Animals: the dim covered the screen while the panel was closed): the dim
	-- shows while the gui is on and one of its panels (a root marked KitPanel) is open
	local function refresh()
		local open = false
		if gui.Enabled then
			for _, child in gui:GetChildren() do
				if child:IsA("GuiObject") and child.Visible and child:GetAttribute("KitPanel") then
					open = true
					break
				end
			end
		end
		if open and not back.Enabled then
			-- coming on: from clear
			settle(0)
			back.Enabled = true
			fade(1)
		elseif not open and back.Enabled then
			back.Enabled = false
			settle(0)
		end
	end
	gui:GetPropertyChangedSignal("Enabled"):Connect(refresh)
	BACKDROP_REFRESH[gui] = refresh
	refresh()
	back.Parent = gui.Parent
	BACKDROPS[gui] = back
	return back
end

-- The decor round a panel. Positions that depend on the title sign and on the room round the
-- panel are set by Kit.layoutDecor (from Kit.fitPanel).
local function decorate(popFrame: Frame, W: number): Decor
	local tufts = {}
	for i, name in { "decor_tuft1", "decor_tuft2", "decor_tuft3", "decor_tuft2" } do
		local image = Kit.image(name, { Name = "Tuft" .. i, AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(40, 40), ZIndex = 5, Parent = popFrame })
		local pop = Kit.new("UIScale", { Name = "Pop", Parent = image })
		tufts[i] = { image = image, pop = pop, phase = i * 1.7 }
	end
	local flower = Kit.image("decor_flower", { Name = "Flower", AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(34, 34), ZIndex = 5, Parent = popFrame })
	local mushroom = Kit.image("decor_mushroom", { Name = "Mushroom", AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(34, 34), ZIndex = 5, Parent = popFrame })
	-- the lantern swings round the knot of its rope: the frame is centred on the knot (GUI
	-- rotation turns round the centre), the rope and lamp hang in its lower half
	local lantern = Kit.frame({ Name = "Lantern", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(56, 132), ZIndex = 5, Parent = popFrame })
	local rope = Kit.frame({ Name = "Rope", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(4, 18), BackgroundColor3 = Theme.Color.Rope, ZIndex = 5, Parent = lantern })
	Kit.stroke(rope, 1.5)
	local glow = Kit.image("glow", { Name = "Glow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 44), Size = UDim2.fromOffset(120, 120), ImageColor3 = Theme.Color.Lantern, ImageTransparency = 0.5, ZIndex = 4, Parent = lantern })
	Kit.image("icon_lantern", { Name = "Lamp", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.5, 12), Size = UDim2.fromOffset(52, 52), ZIndex = 6, Parent = lantern })
	-- gems in the bottom layer, each with its own sparkle; rocks in the bottom corners
	local gems = {}
	for i, spec in { { "decor_gem_blue", 0.27, -14 }, { "decor_gem_purple", 0.73, 12 } } do
		-- in the bottom layer, clear of the body (its edge is 14 units up): they never sit on a button
		local gem = Kit.image(spec[1], { Name = "Gem", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(spec[2], 0, 1, -2), Size = UDim2.fromOffset(22, 22), Rotation = spec[3], ZIndex = 5, Parent = popFrame })
		local sparkle = Kit.image("decor_sparkle", { Name = "Sparkle", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(spec[2], 9, 1, -2), Size = UDim2.fromOffset(22, 22), ImageTransparency = 1, ZIndex = 6, Parent = popFrame })
		gems[i] = { gem = gem, sparkle = sparkle }
	end
	-- tucked into the bottom corners: at most 4 units over the body's rounded corner, where no
	-- button sits (at 9 units in, the right one covered OK and SELL buttons on the iPad)
	Kit.image("decor_rock1", { Name = "RockLeft", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 2, 1, -3), Size = UDim2.fromOffset(34, 34), ZIndex = 5, Parent = popFrame })
	Kit.image("decor_rock2", { Name = "RockRight", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -2, 1, -3), Size = UDim2.fromOffset(30, 30), Rotation = 8, ZIndex = 5, Parent = popFrame })
	-- an animal popping out of the grass, behind the ground (clipped, so it hides below the edge)
	local peek = Kit.frame({ Name = "Peek", AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(78, 74), ClipsDescendants = true, ZIndex = 1, Visible = false, Parent = popFrame })
	local peekImage = Kit.image(peekers[1], { Name = "Animal", Size = UDim2.fromScale(1, 1.06), Position = UDim2.fromOffset(0, 80), ZIndex = 1, Parent = peek })
	-- a shovel standing in a pile of dug-up dirt beside the bottom-right corner (room to spare only)
	local pile = Kit.frame({ Name = "Pile", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(1, 4, 1, 6), Size = UDim2.fromOffset(150, 124), ZIndex = 1, Visible = false, Parent = popFrame })
	Kit.image("shovel_FieldSpade", { Name = "Shovel", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 6, 0.42, 0), Size = UDim2.fromOffset(112, 112), Rotation = -35, ZIndex = 1, Parent = pile })
	Kit.image("decor_pile", { Name = "Dirt", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromOffset(150, 75), ZIndex = 2, Parent = pile })
	return {
		tufts = tufts,
		flower = flower,
		mushroom = mushroom,
		lantern = lantern,
		glow = glow,
		gems = gems,
		peek = peek,
		peekImage = peekImage,
		pile = pile,
		openedAt = -100,
		peekName = peekers[1],
	}
end

-- The idle life of the decor, only while the panel is on screen (Motion.idle): the grass sways,
-- the lantern swings (harder just after the panel lands) and glows, a gem sparkles now and then,
-- and an animal pops out of the grass, looks round and ducks back.
local function animateDecor(root: Frame, d: Decor)
	local M = Theme.Motion
	Motion.idle(root, function(t)
		if Motion.reduced() then
			for _, tuft in d.tufts do
				tuft.image.Rotation = 0
				tuft.pop.Scale = 1
			end
			d.lantern.Rotation = 0
			d.peekImage.Position = UDim2.fromOffset(0, 80)
			for _, g in d.gems do
				g.sparkle.ImageTransparency = 1
			end
			return
		end
		for _, tuft in d.tufts do
			tuft.image.Rotation = M.tuftSway * math.sin(t * math.pi * 2 / M.tuftPeriod + tuft.phase)
		end
		d.flower.Rotation = 3 * math.sin(t * math.pi * 2 / 3.1 + 0.6)
		d.mushroom.Rotation = 1.5 * math.sin(t * math.pi * 2 / 3.7)
		local since = Motion.now() - d.openedAt
		local amp = M.lanternSwing + M.lanternKick * math.exp(-math.max(since, 0) * 1.4)
		d.lantern.Rotation = amp * math.sin(t * math.pi * 2 / M.lanternPeriod)
		d.glow.ImageTransparency = 0.5 + 0.12 * math.sin(t * math.pi * 2 / 1.7)
		local which = math.floor(t / M.glintEvery) % #d.gems + 1
		local u = (t % M.glintEvery) / 0.6
		for i, g in d.gems do
			if i == which and u < 1 then
				local b = Motion.hump(u)
				g.sparkle.ImageTransparency = 1 - b
				g.sparkle.Size = UDim2.fromOffset(6 + 18 * b, 6 + 18 * b)
				g.sparkle.Rotation = u * 90
			else
				g.sparkle.ImageTransparency = 1
			end
		end
		if d.peek.Visible then
			local cycle = t % M.peekEvery
			local up = 0
			if cycle < 0.3 then
				up = Motion.ease(cycle / 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			elseif cycle < 2.3 then
				up = 1
			elseif cycle < 2.5 then
				up = 1 - Motion.ease((cycle - 2.3) / 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			end
			-- a little hop half way (it looks round)
			local hop = if cycle > 1.1 and cycle < 1.4 then 5 * Motion.hump((cycle - 1.1) / 0.3) else 0
			d.peekImage.Position = UDim2.fromOffset(0, (1 - up) * 80 - hop)
			local list = d.peekOnly or peekers
			local name = list[(math.floor(t / M.peekEvery) % #list) + 1]
			if d.peekName ~= name then
				Assets.Apply(d.peekImage, name)
				d.peekName = name
			end
		end
	end)
end

-- The dig site: soil round the edge with a grass edge on top, the title on a wooden sign, a dark
-- tunnel (or a paper page) for a body, a red close button, an optional big icon over the header's
-- left, and decor round it all. Also makes the panel gui's backdrop.
function Kit.panel(o: { Name: string, Title: string, Icon: string?, IconSize: number?, Width: number, Height: number?, Body: string?, Parent: Instance, HeaderHeight: number? }): Panel
	local W, H = o.Width, o.Height or Theme.Size.panelHeight
	local headerH = o.HeaderHeight or 58
	local C = Theme.Color
	-- round 22: a panel starts closed; open() shows it (the game-code chat found My Animals open from new())
	local root = Kit.frame({ Name = o.Name, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W, H), Active = true, Visible = false, Parent = o.Parent })
	root:SetAttribute("KitPanel", true)
	local fit = Kit.new("UIScale", { Name = "Fit", Parent = root })
	local popFrame = Kit.frame({ Name = "Pop", Size = UDim2.fromScale(1, 1), Parent = root })
	local pop = Kit.new("UIScale", { Name = "Pop", Parent = popFrame })
	Kit.shadow(popFrame, 8, 24, 0.5)
	-- the ground: soil with pebbles, a darker topsoil band behind the sign, a faint light rim
	local crate = Kit.frame({ Name = "Crate", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, ZIndex = 2, Parent = popFrame })
	Kit.corner(crate, 24)
	Kit.stroke(crate, Theme.Size.strokeHeavy)
	Kit.gradient(crate, C.SoilTop, C.SoilBottom)
	local soil = Kit.tile("soil", 0, { Name = "Soil", TileSize = UDim2.fromOffset(96, 96), ImageTransparency = 0.12, ZIndex = 2, Parent = crate })
	Kit.corner(soil, 24)
	local topsoil = Kit.frame({ Name = "Topsoil", Size = UDim2.new(1, 0, 0, headerH + 14), BackgroundColor3 = C.Topsoil, ZIndex = 2, Parent = crate })
	Kit.corner(topsoil, 24)
	Kit.new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.75, 0.55), NumberSequenceKeypoint.new(1, 1) }),
		Parent = topsoil,
	})
	local rim = Kit.frame({ Name = "Rim", Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6), ZIndex = 2, Parent = crate })
	Kit.corner(rim, 21)
	Kit.stroke(rim, 2, WHITE, 0.78)
	local header = Kit.frame({ Name = "Header", Size = UDim2.new(1, 0, 0, headerH + 8), ZIndex = 3, Parent = crate })
	-- the body: a dark tunnel dug into the ground (or a paper page)
	local bodyKind = o.Body or "Dark"
	local body = Kit.frame({ Name = "Body", Position = UDim2.fromOffset(14, headerH + 8), Size = UDim2.new(1, -28, 1, -headerH - 22), BackgroundColor3 = WHITE, ZIndex = 3, ClipsDescendants = true, Parent = crate })
	Kit.corner(body, 16)
	Kit.stroke(body, 3)
	if bodyKind == "Dark" then
		Kit.gradient(body, C.BodyTop, C.BodyBottom)
		local grit = Kit.tile("soil", 0, { Name = "Grit", TileSize = UDim2.fromOffset(110, 110), ImageTransparency = 0.84, ZIndex = 3, Parent = body })
		Kit.corner(grit, 16)
		-- a shadow under the top edge: the body sits lower than the ground round it
		local inner = Kit.frame({ Name = "InnerShadow", Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = INK, ZIndex = 3, Parent = body })
		Kit.corner(inner, 16)
		Kit.new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.45, 1), Parent = inner })
	else
		body.BackgroundColor3 = C.Paper
		local paper = Kit.tile("paper", 256, { Name = "Paper", ZIndex = 3, Parent = body })
		Kit.corner(paper, 16)
	end
	-- the grass edge (round 18: a band that follows the ground's rounded corners, blades and drips along its flat
	-- top; a straight strip ran past the corners). Under the sign.
	local grass = Kit.grassTop(crate, { radius = 24, band = 13, z = 4, fringe = 14, drips = 11 })
	local turf = grass.fringe :: ImageLabel
	-- the title on a wooden sign
	local sign, title = Kit.sign({ Name = "TitleSign", Text = o.Title, Height = 56, TextSize = 44, Position = UDim2.fromOffset(if o.Icon then 96 else 18, -6), Rotation = -1, ZIndex = 6, Parent = popFrame })
	title.Name = "Title"
	local icon: ImageLabel? = nil
	if o.Icon then
		local size = o.IconSize or 112
		icon = Kit.image(o.Icon, { Name = "HeaderIcon", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(56, 22), Size = UDim2.fromOffset(size, size), Rotation = -8, ZIndex = 7, Parent = popFrame })
	end
	-- 62 units: 46 px on the smallest phone (58 drew 43)
	local close = Kit.closeButton(popFrame, 62, UDim2.new(1, -8, 0, 8), 8)
	local decor = decorate(popFrame, W)
	local fx = Kit.frame({ Name = "Fx", Size = UDim2.fromScale(1, 1), ZIndex = 60, Parent = root })
	local panel: Panel = { root = root, pop = pop, fit = fit, crate = crate, header = header, title = title, sign = sign, turf = turf, body = body, close = close, icon = icon, decor = decor, fx = fx }
	PANELS[root] = panel
	animateDecor(root, decor)
	if o.Parent:IsA("ScreenGui") then
		local gui = o.Parent :: ScreenGui
		Kit.backdrop(gui)
		-- the dim follows the panel: on when it opens, off once it has closed
		root:GetPropertyChangedSignal("Visible"):Connect(function()
			local refresh = BACKDROP_REFRESH[gui]
			if refresh then
				refresh()
			end
		end)
	end
	return panel
end

-- Phones show panels at full height, so the panel's top-left corner sits under Roblox's
-- own top bar buttons (menu and unibar, about 165 x 52 px) and an overhanging close button
-- would leave the screen. Compact mode centres the title sign (icon beside it) and pulls the
-- close button inside the frame.
function Kit.panelCompact(panel: Panel, compact: boolean, width: number, leftGap: number?, scale: number?)
	local sign, icon, close = panel.sign, panel.icon, panel.close.button
	local signW = sign.Size.X.Offset
	if icon then
		icon.Visible = true
	end
	if compact then
		local shift = if icon then 30 else 0
		sign.AnchorPoint = Vector2.new(0.5, 0)
		sign.Position = UDim2.new(0.5, shift, 0, -4)
		if icon then
			-- 84 units round y 22: its foot stays 2 units above the body, where the tabs are
			-- (92 at y 30 dipped into the tab row: round 13's decor check on the iPad)
			local centre = width / 2 + shift - signW / 2 - 14
			icon.Position = UDim2.fromOffset(centre, 22)
			icon.Size = UDim2.fromOffset(84, 84)
			-- a long title pushes the icon into Roblox's corner (about 170 px): drop it there
			if leftGap and scale and leftGap + (centre - 42) * scale < 172 then
				icon.Visible = false
				sign.Position = UDim2.new(0.5, 0, 0, -4)
			end
		end
		close.Position = UDim2.new(1, -36, 0, 34)
	else
		sign.AnchorPoint = Vector2.zero
		sign.Position = UDim2.fromOffset(if icon then 96 else 18, -6)
		if icon then
			-- 100 units round (56, 14): over the sign's left end, clear of the body (120 at y 22
			-- reached 16 units into the first tab)
			icon.Position = UDim2.fromOffset(56, 14)
			icon.Size = UDim2.fromOffset(100, 100)
		end
		close.Position = UDim2.new(1, -8, 0, 8)
	end
end

export type DecorRoom = { compact: boolean, top: number, side: number, width: number, height: number }

-- Places the decor for the panel's size, its header (sign and close button) and the room round
-- it (units): the grass and tufts stay on screen, the lantern hangs between the sign and the
-- close button when there is room, the animal only peeks out with room above, the shovel and
-- its dirt pile only stand there with room beside the panel.
function Kit.layoutDecor(panel: Panel, room: DecorRoom)
	local d = panel.decor
	local W = room.width
	-- the blades stand on the ground's top edge; shorter when the screen leaves little room above the panel
	local fh = math.clamp(room.top + 2, 6, 14)
	panel.turf.Size = UDim2.new(1, -48, 0, fh)
	panel.turf.Position = UDim2.new(0, 24, 0, -fh + 1)
	panel.turf.TileSize = UDim2.fromOffset(fh * 3.2, fh)
	local grassTop = 0 -- the ground's top edge: tufts and the lantern stand on it
	local tuftSize = math.clamp(room.top + 24, 28, 42)
	local sign = panel.sign
	local signW = sign.Size.X.Offset
	local signLeft = if room.compact then W / 2 + sign.Position.X.Offset - signW / 2 else sign.Position.X.Offset
	local signRight = signLeft + signW
	local closeLeft = if room.compact then W - 36 - 31 else W - 8 - 31
	local a, b = signRight + 16, closeLeft - 12
	local function place(image: GuiObject, x: number?, size: number)
		image.Visible = x ~= nil
		if x then
			image.Position = UDim2.fromOffset(x, grassTop + 6)
			image.Size = UDim2.fromOffset(size, size)
		end
	end
	-- the two ends of the grass (the left one hides behind the icon on wide screens)
	place(d.tufts[1].image, 20, tuftSize)
	place(d.tufts[2].image, W - 20, tuftSize)
	-- the lantern hangs near the close button
	local lanternX = b - 28
	d.lantern.Visible = lanternX - 28 >= a
	d.lantern.Position = UDim2.fromOffset(lanternX, grassTop + 4)
	local right = if d.lantern.Visible then lanternX - 34 else b
	local free = right - a
	place(d.mushroom, if free > 44 then a + 20 else nil, math.min(34, tuftSize))
	place(d.tufts[3].image, if free > 110 then a + 78 else nil, tuftSize)
	place(d.flower, if free > 170 then a + 140 else nil, math.min(34, tuftSize))
	place(d.tufts[4].image, if free > 250 then a + free * 0.82 else nil, tuftSize)
	-- an animal pops out of the grass when there is room above the panel
	d.peek.Visible = room.top >= 66 and free > 90
	d.peek.Position = UDim2.fromOffset(a + math.min(free * 0.45, 150), grassTop + 12)
	-- a shovel in a dirt pile beside the panel when there is room at the side
	d.pile.Visible = room.side >= 160
end

-- Sizes and places a panel for a device profile. width: the panel's preferred width in units
-- (it never exceeds Device's panel width); height: its preferred height (phones get at most 430).
-- The header turns compact when the panel's top-left corner would sit where Roblox's menu and
-- unibar are (about 175 x 60 px, plus the icon overhang). Then the decor is placed for the room left.
function Kit.fitPanel(panel: Panel, p: any, gui: ScreenGui, width: number?, height: number?)
	local w = math.floor(math.min(width or p.panelWidth, p.panelWidth))
	local h = height or p.panelHeight or Theme.Size.panelHeight
	if p.kind == "phone" then
		h = math.min(h, Theme.Size.panelHeight)
	end
	panel.root.Size = UDim2.fromOffset(w, h)
	local area = gui.AbsoluteSize
	-- phones keep Device's full-height scale; bigger screens scale a narrower panel by its
	-- own width (a 780-unit Rebirth panel sat at the 900-unit scale on the iPad capture)
	local scale = p.panel
	if p.kind ~= "phone" then
		local cap = if p.kind == "tablet" then 1.3 elseif p.kind == "tv" then 1.6 else 1.4
		scale = math.max(math.min(area.Y * 0.84 / h, area.X * 0.94 / w, cap), p.panel)
	end
	panel.fit.Scale = scale
	Kit.closeHit(panel.close, scale)
	local topGap = (area.Y - h * scale) / 2
	local leftGap = (area.X - w * scale) / 2
	local compact = topGap < 90 and leftGap < 175
	Kit.panelCompact(panel, compact, w, leftGap, scale)
	if panel.decor then
		Kit.layoutDecor(panel, { compact = compact, top = topGap / scale, side = leftGap / scale, width = w, height = h })
	end
end

-- A section heading: a small wooden sign on a rope stretched across the body.
function Kit.section(parent: Instance, text: string, order: number, width: number): Frame
	local row = Kit.frame({ Name = "Section_" .. text, Size = UDim2.fromOffset(width, 40), LayoutOrder = order, ZIndex = 4, Parent = parent })
	local sign = Kit.sign({ Name = "Sign", Text = text, Height = 36, TextSize = 23, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 6, Parent = row })
	local half = sign.Size.X.Offset / 2
	for _, side in { -1, 1 } do
		local rope = Kit.frame({
			Name = "Rope",
			AnchorPoint = Vector2.new(if side < 0 then 1 else 0, 0.5),
			Position = UDim2.new(0.5, side * (half - 4), 0.5, 0),
			Size = UDim2.new(0.5, -half - 2, 0, 6),
			BackgroundColor3 = Theme.Color.Rope,
			ZIndex = 5,
			Parent = row,
		})
		Kit.round(rope)
		Kit.stroke(rope, 1.5)
		local twist = Kit.tile("stripes", 12, { Name = "Twist", ImageTransparency = 0.55, ImageColor3 = Theme.Color.WoodLip, ZIndex = 5, Parent = rope })
		Kit.round(twist)
		-- a knot where the rope is tied off
		local knot = Kit.frame({ Name = "Knot", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(if side < 0 then 0 else 1, 0.5), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = Theme.Color.Rope, ZIndex = 5, Parent = rope })
		Kit.round(knot)
		Kit.stroke(knot, 1.5)
	end
	return row
end

---------------------------------------------------------------------------
-- Controls (round 2): switch, slider, paper rows, chips
---------------------------------------------------------------------------

export type Toggle = { button: TextButton, set: (boolean) -> (), get: () -> boolean, changed: BindableEvent }

-- An ON/OFF switch: a pill track (green on, dark off) with a round stud knob that slides.
function Kit.toggle(o: { Parent: Instance, Position: UDim2?, AnchorPoint: Vector2?, On: boolean, LayoutOrder: number?, ZIndex: number? }): Toggle
	local z = o.ZIndex or 6
	-- 124 x 60 units: 44.8 px tall on the smallest phone (panel scale 0.747; 46 units drew 34 px)
	local button = Kit.new("TextButton", {
		Name = "Toggle",
		Size = UDim2.fromOffset(124, 60),
		Position = o.Position or UDim2.new(),
		AnchorPoint = o.AnchorPoint or Vector2.zero,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = o.LayoutOrder or 0,
		ZIndex = z,
		Parent = o.Parent,
	})
	local track = Kit.frame({ Name = "Track", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, ZIndex = z, Parent = button })
	Kit.round(track)
	Kit.stroke(track, 3)
	local trackGradient = Kit.gradient(track, WHITE, WHITE)
	local studs = Kit.tile("stud", 20, { Name = "Studs", ImageTransparency = 0.5, ZIndex = z, Parent = track })
	Kit.round(studs)
	local label = Kit.text({ Name = "State", Text = "", Size = UDim2.new(0.55, 0, 1, 0), TextSize = 22, Font = "Display", Stroke = 2.5, ZIndex = z + 1, Parent = track })
	local knob = Kit.frame({ Name = "Knob", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(52, 52), BackgroundColor3 = WHITE, ZIndex = z + 2, Parent = track })
	Kit.round(knob)
	Kit.stroke(knob, 2.5)
	Kit.gradient(knob, WHITE, Color3.fromRGB(205, 208, 220))
	local shine = Kit.frame({ Position = UDim2.fromOffset(8, 5), Size = UDim2.fromOffset(16, 10), BackgroundColor3 = WHITE, BackgroundTransparency = 0.2, ZIndex = z + 3, Parent = knob })
	Kit.round(shine)
	local on = o.On
	local changed = Instance.new("BindableEvent")
	local function apply(animate: boolean)
		local swatch = if on then Theme.Swatch.Green else Theme.Swatch.Dark
		trackGradient.Color = ColorSequence.new(swatch.top, swatch.bottom)
		label.Text = if on then "ON" else "OFF"
		label.Position = if on then UDim2.fromScale(0.04, 0) else UDim2.fromScale(0.41, 0)
		local goal = UDim2.new(if on then 1 else 0, if on then -29 else 29, 0.5, 0)
		if animate then
			Motion.tween(knob, "toggle", { Position = goal })
		else
			knob.Position = goal
		end
	end
	apply(false)
	button.Activated:Connect(function()
		on = not on
		apply(true)
		changed:Fire(on)
	end)
	return {
		button = button,
		set = function(value: boolean)
			on = value
			apply(false)
		end,
		get = function()
			return on
		end,
		changed = changed,
	}
end

export type Slider = { root: Frame, set: (number) -> (), get: () -> number, changed: BindableEvent }

-- A slider: a dark track, a coloured fill and a round stud knob you drag (mouse or finger).
function Kit.slider(o: { Parent: Instance, Position: UDim2?, AnchorPoint: Vector2?, Width: number, Value: number, Swatch: string?, ZIndex: number? }): Slider
	local z = o.ZIndex or 6
	local swatch = Theme.Swatch[o.Swatch or "Orange"] or Theme.Swatch.Orange
	-- the touch area is the whole 60-unit-tall root (44.8 px on the smallest phone), not the track
	local root = Kit.frame({ Name = "Slider", Size = UDim2.fromOffset(o.Width, 60), Position = o.Position or UDim2.new(), AnchorPoint = o.AnchorPoint or Vector2.zero, Active = true, ZIndex = z, Parent = o.Parent })
	local track = Kit.frame({ Name = "Track", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = Color3.fromRGB(56, 44, 52), ZIndex = z, Parent = root })
	Kit.round(track)
	Kit.stroke(track, 2.5)
	local fill = Kit.frame({ Name = "Fill", Size = UDim2.fromScale(0.5, 1), BackgroundColor3 = WHITE, ZIndex = z, Parent = track })
	Kit.round(fill)
	Kit.gradient(fill, swatch.top, swatch.bottom)
	local shine = Kit.frame({ Position = UDim2.new(0, 4, 0.15, 0), Size = UDim2.new(1, -8, 0.3, 0), BackgroundColor3 = WHITE, BackgroundTransparency = 0.6, ZIndex = z, Parent = fill })
	Kit.round(shine)
	local knob = Kit.frame({ Name = "Knob", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(46, 46), BackgroundColor3 = WHITE, ZIndex = z + 2, Parent = root })
	Kit.round(knob)
	Kit.stroke(knob, 2.5)
	Kit.gradient(knob, swatch.top, swatch.bottom)
	local knobStuds = Kit.tile("stud", 21, { ImageTransparency = 0.35, ZIndex = z + 2, Parent = knob })
	Kit.round(knobStuds)
	local value = math.clamp(o.Value, 0, 1)
	local changed = Instance.new("BindableEvent")
	local function apply()
		fill.Size = UDim2.fromScale(value, 1)
		fill.Visible = value > 0.001
		knob.Position = UDim2.fromScale(value, 0.5)
	end
	apply()
	local dragging = false
	local function from(x: number)
		local left, width = track.AbsolutePosition.X, math.max(track.AbsoluteSize.X, 1)
		value = math.clamp((x - left) / width, 0, 1)
		apply()
		changed:Fire(value)
	end
	root.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			from(input.Position.X)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			from(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	return {
		root = root,
		set = function(v: number)
			value = math.clamp(v, 0, 1)
			apply()
		end,
		get = function()
			return value
		end,
		changed = changed,
	}
end

-- A paper strip for a list row: cream card, grain, ink outline. Returns the row and a slot on
-- its right for a control (the caller sizes the slot).
function Kit.paperRow(o: { Parent: Instance, Title: string, Note: string?, Height: number?, LayoutOrder: number?, SlotWidth: number?, ZIndex: number? }): (Frame, Frame, TextLabel)
	local z = o.ZIndex or 5
	local h = o.Height or 70
	local slotW = o.SlotWidth or 200
	local row = Kit.frame({ Name = o.Title, Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = Theme.Color.Paper, LayoutOrder = o.LayoutOrder or 0, ZIndex = z, Parent = o.Parent })
	Kit.corner(row, 12)
	Kit.stroke(row, 2.5)
	local grain = Kit.tile("paper", 128, { ImageTransparency = 0.3, ZIndex = z, Parent = row })
	Kit.corner(grain, 12)
	local hasNote = o.Note ~= nil and o.Note ~= ""
	Kit.text({ Name = "Title", Text = o.Title, Position = UDim2.fromOffset(16, if hasNote then 6 else 0), Size = UDim2.new(1, -slotW - 30, 0, if hasNote then 30 else h), TextSize = 24, Font = "Display", Color = Theme.Color.PaperInk, Stroke = 0, X = "left", ZIndex = z + 1, Parent = row })
	local note = Kit.text({ Name = "Note", Text = o.Note or "", Position = UDim2.fromOffset(16, 36), Size = UDim2.new(1, -slotW - 30, 0, h - 40), TextSize = 17, Font = "Body", Color = Theme.Color.PaperFaint, Stroke = 0, X = "left", Y = "top", Wrap = true, ZIndex = z + 1, Parent = row })
	note.Visible = hasNote
	local slot = Kit.frame({ Name = "Slot", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(slotW, h - 12), ZIndex = z + 1, Parent = row })
	return row, slot, note
end

-- Round 27: how a chip in `color` (drawn in `special` when that is a gradient: the rainbow) keeps its shape and its
-- words on every surface it sits on (Theme.Chip). Returns the colour of a light rim inside its ink edge, nil when the
-- fill needs none (only a fill darker than Theme.Chip.rimBelow: Muddy, Shadow; Kit.chip draws it on the mutation chips
-- only, Theme.Chip.mutations), and the words' ink stroke (Theme.Chip.paleStroke on a fill paler than
-- Theme.Chip.paleAbove: Frozen, Golden, Toxic, Electric, Diamond, the rainbow). A gradient is judged by its darkest and
-- its palest keypoint. Screens that draw a mutation's coin or dot themselves (the Odds panel's grid) can ask it too.
function Kit.chipEdge(color: Color3, special: ColorSequence?): (Color3?, number)
	local function channel(v: number): number
		return if v <= 0.04045 then v / 12.92 else ((v + 0.055) / 1.055) ^ 2.4
	end
	local function luminance(c: Color3): number
		return 0.2126 * channel(c.R) + 0.7152 * channel(c.G) + 0.0722 * channel(c.B)
	end
	local darkest, palest = color, color
	if special then
		darkest, palest = special.Keypoints[1].Value, special.Keypoints[1].Value
		for _, key in special.Keypoints do
			if luminance(key.Value) < luminance(darkest) then
				darkest = key.Value
			end
			if luminance(key.Value) > luminance(palest) then
				palest = key.Value
			end
		end
	end
	local rim = if luminance(darkest) < Theme.Chip.rimBelow then Kit.mutationText(darkest) else nil
	return rim, if luminance(palest) > Theme.Chip.paleAbove then Theme.Chip.paleStroke else Theme.Chip.stroke
end

-- A small rounded chip in a colour, white text with an ink edge (rarity, mutation, size). Round 22c: a mutation drawn
-- in a gradient (Theme.MutationGradients, by its upper-case name: RAINBOW) gets that gradient instead of its colour.
-- Round 27: all eleven mutation chips read on every surface (Kit.chipEdge, Theme.Chip): a dark fill (Muddy, Shadow)
-- gets a light rim in its own colour inside the ink edge, a pale fill (Frozen, Golden, Toxic, Electric, Diamond,
-- Rainbow) the thicker text stroke; the colour stays. The rim is for the mutation chips only, known by their upper-case
-- name (Theme.Chip.mutations, as Theme.MutationGradients is looked up): a rarity, queue or state chip keeps its approved
-- look however dark it is (Secret, the Shop's darkened rarities, Plot Full's "1 OF n"). Rim = true: the same rule on
-- any chip; Rim = false: no rim even on a dark mutation. The thicker words' stroke goes to every pale chip (the Divine
-- and Celestial rarity chips too: 2.5 is the house's text stroke). Without a TextSize the words are at least 17 units
-- (Theme.Chip.minText; 16 at the default height was under the phone minimum).
function Kit.chip(o: { Parent: Instance, Text: string, Color: Color3, Height: number?, TextSize: number?, LayoutOrder: number?, Position: UDim2?, AnchorPoint: Vector2?, ZIndex: number?, Rim: boolean? }): Frame
	local z = o.ZIndex or 6
	local h = o.Height or 26
	local special = Theme.MutationGradients[string.upper(o.Text)]
	local rim, textStroke = Kit.chipEdge(o.Color, special)
	local rimmed = o.Rim == true or (o.Rim == nil and Theme.Chip.mutations[string.upper(o.Text)] == true)
	local chip = Kit.frame({
		Name = "Chip",
		Size = UDim2.fromOffset(0, h),
		AutomaticSize = Enum.AutomaticSize.X,
		Position = o.Position or UDim2.new(),
		AnchorPoint = o.AnchorPoint or Vector2.zero,
		BackgroundColor3 = if special then WHITE else o.Color,
		LayoutOrder = o.LayoutOrder or 0,
		ZIndex = z,
		Parent = o.Parent,
	})
	Kit.round(chip)
	Kit.stroke(chip, 2)
	if special then
		Kit.new("UIGradient", { Name = "Special", Color = special, Rotation = 0, Parent = chip })
	else
		Kit.gradient(chip, WHITE, Theme.Chip.shade)
	end
	local pad = math.floor(h * 0.42)
	Kit.padding(chip, pad, 0, pad, 0)
	if rim and rimmed then
		-- round 27: the rim is a ring inset by the ink edge's 2 units, so it sits just inside the ink whether a stroke
		-- draws on the border or outside it; its position and size undo the padding, so it runs round the whole chip
		local ring = Kit.frame({ Name = "Rim", Position = UDim2.new(0, 2 - pad, 0, 2), Size = UDim2.new(1, 2 * pad - 4, 1, -4), ZIndex = z, Parent = chip })
		Kit.round(ring)
		Kit.stroke(ring, Theme.Chip.rim, rim, Theme.Chip.rimTransparency)
	end
	Kit.text({ Text = o.Text, Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = o.TextSize or math.max(Theme.Chip.minText, math.floor(h * 0.62)), Font = "Body", Stroke = textStroke, ZIndex = z + 1, Parent = chip })
	return chip
end

-- A vertical scroller with an ink scrollbar; children are laid out by the caller.
function Kit.scroll(props: { [string]: any }): ScrollingFrame
	local base: { [string]: any } = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = Theme.Color.Section,
		ScrollBarImageTransparency = 0.2,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
	}
	for key, value in props do
		base[key] = value
	end
	return Kit.new("ScrollingFrame", base)
end

return Kit
