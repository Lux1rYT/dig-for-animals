--!strict
-- Dig for Animals: Gui/SkyBanner
-- Install: StarterPlayerScripts/Client/Gui/SkyBanner (ModuleScript)
--
-- The sky event pill (draft, round 27, 2026-12-05; Max picked "Sky events"). Two sky events run every 20-minute
-- day (GameConfig.SkyEvents: one by day, one by night, 3 minutes each), and each makes one mutation 4 times as
-- likely. The pill is the HUD's clock for them:
--   an event runs   its picture, the mutation in its colour with the boost ("GOLDEN x4"), the time left, and a
--                   bar that drains with it; the time turns red in the last 30 seconds
--   none runs       quieter: the next event's picture, "Next event" and the time until it starts
-- Two shapes. Narrow (phones): 52 units tall, in Roblox's top bar row left of the depth gauge, as wide as the room
-- there. Wide (tablets, mouse screens): right of the depth gauge, with the event's name on the first line.
-- Hud makes the frame, places it and hides it with the depth gauge (while digging, under an announcement).
-- Renders what set() is given; the times come from the shared sky clock (Sky.state()). Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Motion = require(script.Parent.Motion)
local Assets = require(script.Parent.Assets)

local SkyBanner = {}

export type Event = {
	id: string, -- GameConfig.SkyEvents.events' id: the picture is "sky_" .. id
	name: string, -- "Golden Hour"
	mutation: string, -- "Golden"
	color: Color3, -- GameConfig.Mutations' colour
	boost: number?, -- 4
}
export type State = {
	event: Event?, -- running now
	next: Event?, -- the next one; shown while none runs
	time: string, -- "2:31": left of the running event, or until the next one starts
	left: number?, -- 0 to 1: how much of the running event is left (the bar)
	urgent: boolean?, -- the last 30 seconds of a running event
}
export type SkyBanner = {
	set: (State?) -> (),
	setTime: (string, number?, boolean?) -> (), -- every second: the time alone, without a full set()
	shape: (boolean, number) -> (), -- wide (the event's name on line 1), and the most units it may be wide
	size: () -> Vector2, -- the frame's size in units, for Hud's placing
	shown: () -> boolean,
}

local NARROW_H, WIDE_H = 52, 60
local NARROW_W, WIDE_W = 174, 292
local SOFT = Color3.fromRGB(240, 224, 200)
local URGENT = Color3.fromRGB(255, 122, 104)

-- a mutation's colour as text on the dark plate (Kit.mutationText)
local readable = Kit.mutationText

function SkyBanner.new(root: Frame): SkyBanner
	root.Size = UDim2.fromOffset(NARROW_W, NARROW_H)
	-- Hud scales the frame (its "Fit"); the pop when an event starts scales this body inside it
	local frame = root
	local root = Kit.frame({ Name = "Body", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), Parent = frame })
	local pop = Kit.new("UIScale", { Name = "Pop", Parent = root })
	local shadow = Kit.shadow(root, 3, 14, 0.65)
	local plate = Kit.frame({ Name = "Plate", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 1, Parent = root })
	Kit.corner(plate, 14)
	local edge = Kit.stroke(plate, 3)
	Kit.gradient(plate, Theme.Color.BodyTop, Theme.Color.BodyBottom)
	local studs = Kit.tile("stud", 22, { Name = "Studs", ImageTransparency = 0.9, ZIndex = 1, Parent = plate })
	Kit.corner(studs, 14)

	local picture = Kit.image("sky_GoldenHour", { Name = "Picture", AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 4, Parent = root })
	local line1 = Kit.text({ Name = "Line1", Text = "", TextSize = 18, Font = "Display", Stroke = 2.5, X = "left", ZIndex = 3, Parent = root })
	local line1Gradient = Kit.new("UIGradient", { Name = "Special", Enabled = false, Parent = line1 })
	local boost = Kit.text({ Name = "Boost", Text = "", TextSize = 18, Font = "Body", Stroke = 2, X = "left", ZIndex = 3, Parent = root })
	-- wide only: the mutation under the event's name
	local what = Kit.text({ Name = "What", Text = "", TextSize = 18, Font = "Body", Stroke = 2, X = "left", ZIndex = 3, Parent = root })
	local whatGradient = Kit.new("UIGradient", { Name = "Special", Enabled = false, Parent = what })
	local time = Kit.text({ Name = "Time", Text = "", TextSize = 19, Font = "Body", Color = Theme.Color.Section, Stroke = 2, X = "left", ZIndex = 3, Parent = root })
	local track = Kit.frame({ Name = "Track", BackgroundColor3 = Theme.Color.Trench, ZIndex = 2, Parent = root })
	Kit.round(track)
	Kit.stroke(track, 2)
	local fill = Kit.frame({ Name = "Fill", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 2, Parent = track })
	Kit.round(fill)
	local fillGradient = Kit.new("UIGradient", { Name = "Colour", Rotation = 90, Parent = fill })

	local wide = false
	local most = NARROW_W
	local current: State? = nil
	local live = false
	local any = false
	local size = Vector2.new(NARROW_W, NARROW_H)

	local function paintTime(text: string, left: number?, urgent: boolean?)
		time.Text = text
		time.TextColor3 = if live then (if urgent then URGENT else Theme.Color.Section) else Color3.new(1, 1, 1)
		if left then
			fill.Size = UDim2.fromScale(math.clamp(left, 0.04, 1), 1)
		end
	end

	local function colour(label: TextLabel, gradient: UIGradient, mutation: string, color: Color3)
		local special = Theme.MutationGradients[string.upper(mutation)]
		gradient.Enabled = special ~= nil
		if special then
			gradient.Color = special
			label.TextColor3 = Color3.new(1, 1, 1)
		else
			label.TextColor3 = readable(color)
		end
	end

	local function render()
		local s = current
		local e = if s then (s.event or s.next) else nil
		if not s or not e then
			return
		end
		local h = if wide then WIDE_H else NARROW_H
		local icon = if wide then 58 else 48
		local x = icon + 4 -- where the words start
		local name = string.upper(e.mutation)
		local times = `x{e.boost or 4}`
		local timeW = math.ceil(Kit.textWidth(s.time, 19, "Body"))
		local w: number
		local shownTime = s.time
		Assets.Apply(picture, if Assets.Has("sky_" .. e.id) then "sky_" .. e.id else "sky_GoldenHour")
		picture.Size = UDim2.fromOffset(icon, icon)
		picture.Position = UDim2.fromOffset(icon / 2 + 1, h / 2)
		picture.ImageTransparency = if live then 0 else 0.12
		plate.BackgroundTransparency = if live then 0 else 0.18
		studs.Visible = live
		edge.Transparency = if live then 0 else 0.2
		shadow.Visible = live
		boost.Visible = live or wide
		track.Visible = live
		what.Visible = wide
		if wide then
			-- line 1: the event's name ("GOLDEN HOUR", or "NEXT: LAVA MOON"); line 2: "Golden x4" and the time
			local title = if live then string.upper(e.name) else `NEXT: {string.upper(e.name)}`
			local room = most - x - 12
			local titleSize = Kit.fitName(title, room, 20, 18)
			local titleW = math.ceil(Kit.textWidth(title, titleSize, "Display"))
			local whatW = math.ceil(Kit.textWidth(e.mutation, 18, "Body"))
			shownTime = if live then s.time else `in {s.time}`
			timeW = math.ceil(Kit.textWidth(shownTime, 19, "Body"))
			w = math.min(most, x + math.max(titleW, whatW + 5 + 20 + 14 + timeW) + 12)
			line1.Text = title
			line1.TextSize = titleSize
			line1.FontFace = (Theme.Font :: any).Display
			line1.Position = UDim2.fromOffset(x, 5)
			line1.Size = UDim2.fromOffset(w - x - 8, 24)
			line1Gradient.Enabled = false
			line1.TextColor3 = if live then Color3.new(1, 1, 1) else SOFT
			what.Text = e.mutation
			what.Position = UDim2.fromOffset(x, 28)
			what.Size = UDim2.fromOffset(whatW + 2, 20)
			colour(what, whatGradient, e.mutation, e.color)
			boost.Text = times
			boost.Position = UDim2.fromOffset(x + whatW + 5, 28)
			boost.Size = UDim2.fromOffset(26, 20)
			time.Position = UDim2.fromOffset(w - 12 - timeW, 28)
			time.Size = UDim2.fromOffset(timeW + 2, 20)
			track.Position = UDim2.fromOffset(x, 49)
			track.Size = UDim2.fromOffset(w - x - 12, 6)
		elseif live then
			-- line 1: the mutation and its boost ("GOLDEN x4"); line 2: the time left and the bar
			local room = most - x - 10 - 5 - math.ceil(Kit.textWidth(times, 18, "Body"))
			local nameSize = Kit.fitName(name, room, 18, 16)
			local nameW = math.ceil(Kit.textWidth(name, nameSize, "Display"))
			w = math.min(most, math.max(x + nameW + 5 + 20 + 10, 150))
			line1.Text = name
			line1.TextSize = nameSize
			line1.FontFace = (Theme.Font :: any).Display
			line1.Position = UDim2.fromOffset(x, 4)
			line1.Size = UDim2.fromOffset(nameW + 2, 22)
			colour(line1, line1Gradient, e.mutation, e.color)
			boost.Text = times
			boost.Position = UDim2.fromOffset(x + nameW + 5, 4)
			boost.Size = UDim2.fromOffset(26, 22)
			time.Position = UDim2.fromOffset(x, 26)
			time.Size = UDim2.fromOffset(timeW + 2, 20)
			track.Position = UDim2.fromOffset(x + timeW + 8, 32)
			track.Size = UDim2.fromOffset(w - (x + timeW + 8) - 10, 9)
		else
			-- quiet: "Next event" and the time until it starts
			local label = "Next event"
			local labelW = math.ceil(Kit.textWidth(label, 18, "Body"))
			w = math.min(most, x + labelW + 12)
			line1.Text = label
			line1.TextSize = 18
			line1.FontFace = (Theme.Font :: any).Body
			line1.Position = UDim2.fromOffset(x, 5)
			line1.Size = UDim2.fromOffset(labelW + 2, 21)
			line1Gradient.Enabled = false
			line1.TextColor3 = SOFT
			time.Position = UDim2.fromOffset(x, 26)
			time.Size = UDim2.fromOffset(timeW + 2, 20)
		end
		local special = Theme.MutationGradients[string.upper(e.mutation)]
		if special then
			fillGradient.Color = special
			fillGradient.Rotation = 0
		else
			local c = readable(e.color)
			fillGradient.Color = ColorSequence.new(c, c:Lerp(Color3.new(0, 0, 0), 0.22))
			fillGradient.Rotation = 90
		end
		size = Vector2.new(w, h)
		frame.Size = UDim2.fromOffset(w, h)
		paintTime(shownTime, s.left, s.urgent)
	end

	local function set(s: State?)
		local was = live
		current = if s then table.clone(s) else nil
		live = s ~= nil and s.event ~= nil
		any = s ~= nil and (s.event ~= nil or s.next ~= nil)
		render()
		-- an event starts: the pill pops (0.3 s Back Out from 1.14)
		if live and not was and not Motion.reduced() and frame.Visible then
			Motion.run(function(t)
				local a = math.min(t / 0.3, 1)
				pop.Scale = 1.14 - 0.14 * Motion.ease(a, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				return a >= 1
			end, root)
		else
			pop.Scale = 1
		end
	end

	local function setTime(text: string, left: number?, urgent: boolean?)
		local s = current
		if not s then
			return
		end
		s.time = text
		s.left = left or s.left
		s.urgent = urgent
		-- the time's width moves the bar (narrow) and the time (wide), so lay the words out again
		render()
	end

	local function shape(isWide: boolean, mostUnits: number)
		wide = isWide
		most = math.floor(math.min(mostUnits, if isWide then WIDE_W else NARROW_W))
		render()
	end

	return {
		set = set,
		setTime = setTime,
		shape = shape,
		size = function()
			return size
		end,
		shown = function()
			return any
		end,
	}
end

return SkyBanner
