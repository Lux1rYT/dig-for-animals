--!strict
-- Dig for Animals: Gui/Daily
-- Install: StarterPlayerScripts/Client/Gui/Daily (ModuleScript)
--
-- Daily rewards (draft, round 3, 2026-12-01): a seven-day streak in two rows, days 1 to 4
-- on top, 5, 6 and a double-width day 7 (the big chest) below. A claimed day is a paper card
-- with a CLAIMED stamp; today is a gold card on a turning sunburst with a CLAIM! button;
-- days to come are dark cards that still show what they give. The line above says which day
-- it is, the rule, and when the next day opens.
-- The reward amounts in the preview are PLACEHOLDERS for Max's economy (coins and snacks only;
-- no coin sales, Q6). The server owns the streak and the clock; this only shows them.
-- Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)

local Daily = {}

export type Day = { day: number, icon: string, amount: string, label: string? }
export type State = { days: { Day }, today: number, claimedToday: boolean, nextIn: string }
export type Daily = {
	root: Frame,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	open: () -> (),
	close: () -> (),
	closeButton: TextButton,
	claim: BindableEvent,
}

local WIDTH = 860

local function clear(container: Instance)
	for _, child in container:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

function Daily.new(gui: ScreenGui): Daily
	local panel = Kit.panel({ Name = "Daily", Title = "DAILY REWARDS", Icon = "icon_calendar", IconSize = 104, Width = WIDTH, Body = "Dark", Parent = gui })
	panel.title.TextSize = 40
	local body = panel.body
	local claim = Instance.new("BindableEvent")
	local info = Kit.text({ Name = "Info", Text = "", Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -220, 0, 26), TextSize = 18, Font = "Body", Stroke = 2, X = "left", ZIndex = 6, Parent = body })
	local clock = Kit.frame({ Name = "Clock", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 6), Size = UDim2.fromOffset(196, 32), BackgroundColor3 = Color3.fromRGB(18, 20, 40), BackgroundTransparency = 0.25, ZIndex = 6, Parent = body })
	Kit.round(clock)
	Kit.stroke(clock, 2)
	local clockText = Kit.text({ Text = "", TextSize = 17, Font = "Body", Color = Theme.Color.Coin, Stroke = 2, ZIndex = 7, Parent = clock })
	local grid = Kit.frame({ Name = "Days", Position = UDim2.fromOffset(12, 46), Size = UDim2.new(1, -24, 1, -56), ZIndex = 5, Parent = body })

	local state: State? = nil
	local gridW, gridH = 0, 0

	local function dayCard(d: Day, x: number, y: number, w: number, h: number, s: State)
		local claimed = d.day < s.today or (d.day == s.today and s.claimedToday)
		local isToday = d.day == s.today and not s.claimedToday
		local big = d.day == 7
		local holder = Kit.frame({ Name = "Day" .. d.day, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), ZIndex = 6, Parent = grid })
		Kit.shadow(holder, 4, 14, 0.5)
		local face = Kit.frame({ Name = "Face", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), ClipsDescendants = true, ZIndex = 6, Parent = holder })
		Kit.corner(face, 14)
		local stroke = Kit.stroke(face, if isToday then 4 else 3)
		if claimed then
			face.BackgroundColor3 = Theme.Color.Paper
			local grain = Kit.tile("paper", 128, { ImageTransparency = 0.3, ZIndex = 6, Parent = face })
			Kit.corner(grain, 14)
		elseif isToday then
			Kit.gradient(face, Theme.Swatch.Yellow.top, Theme.Swatch.Orange.bottom)
			stroke.Color = Color3.new(1, 1, 1)
			local burst = Kit.image("sunburst", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromOffset(320, 320), ImageTransparency = 0.35, ZIndex = 6, Parent = face })
			Kit.spin(burst, Theme.Motion.sunburstSpeed)
		else
			Kit.gradient(face, Theme.Color.BodyCard:Lerp(Color3.new(1, 1, 1), 0.08), Theme.Color.BodyCard)
		end
		local studs = Kit.tile("stud", 24, { ImageTransparency = 0.88, ZIndex = 6, Parent = face })
		Kit.corner(studs, 14)
		local ink = if claimed then Theme.Color.PaperInk else Color3.new(1, 1, 1)
		Kit.text({ Name = "DayLabel", Text = if big then "DAY 7  BIG CHEST" else `DAY {d.day}`, Position = UDim2.fromOffset(0, 5), Size = UDim2.new(1, 0, 0, 22), TextSize = 18, Font = "Display", Color = ink, Stroke = if claimed then 0 else 2.5, ZIndex = 8, Parent = face })
		local artSize = if big then 92 else 50
		local art = Kit.image(d.icon, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, if big then -70 else 0, 0, 28 + artSize / 2), Size = UDim2.fromOffset(artSize, artSize), ZIndex = 8, Parent = face })
		if claimed then
			art.ImageTransparency = 0.45
		end
		local amount = Kit.text({ Name = "Amount", Text = d.amount, AnchorPoint = Vector2.new(0.5, 0), Position = if big then UDim2.new(0.5, 60, 0, 40) else UDim2.new(0.5, 0, 0, 29 + artSize), Size = UDim2.new(if big then 0.6 else 1, -8, 0, 21), TextSize = 20, Font = "Display", Color = if claimed then Theme.Color.PaperFaint else Color3.new(1, 1, 1), Stroke = if claimed then 0 else 2.5, ZIndex = 8, Parent = face })
		amount.TextScaled = true
		Kit.new("UITextSizeConstraint", { MaxTextSize = 20, MinTextSize = 17, Parent = amount })
		if big and d.label then
			Kit.text({ Text = d.label, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 60, 0, 66), Size = UDim2.new(0.6, -8, 0, 22), TextSize = 17, Font = "Body", Color = if claimed then Theme.Color.PaperFaint else Theme.Color.Coin, Stroke = if claimed then 0 else 2, ZIndex = 8, Parent = face })
		end
		if claimed then
			-- under the amount, not on it (on the amount it made "500 COINS" unreadable)
			Kit.stamp({ Text = "CLAIMED", Color = Color3.fromRGB(46, 150, 46), Size = UDim2.fromOffset(math.min(w - 16, 120), 32), Position = if big then UDim2.new(0.5, 60, 1, -26) else UDim2.new(0.5, 0, 1, -22), Rotation = -6, TextSize = 18, Parent = face, ZIndex = 9 })
		elseif isToday then
			-- the whole card is the tap target (a button under the amount would be under 44 px
			-- on a phone); a green ribbon says what it does
			local ribbon = Kit.frame({ Name = "Ribbon", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.new(1, -14, 0, 34), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 9, Parent = face })
			Kit.corner(ribbon, 10)
			Kit.stroke(ribbon, 2.5)
			Kit.gradient(ribbon, Theme.Swatch.Green.top, Theme.Swatch.Green.bottom)
			Kit.text({ Text = "CLAIM!", TextSize = 21, Font = "Display", Stroke = 2.5, ZIndex = 10, Parent = ribbon })
			local tap = Kit.new("TextButton", { Name = "Claim", Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 11, Parent = holder })
			Kit.pressable(tap, face)
			tap.Activated:Connect(function()
				claim:Fire(d.day)
			end)
		end
	end

	local function render(s: State)
		state = s
		clear(grid)
		info.Text = `Day {s.today} of 7. Come back every day! Miss a day and you start again at day 1.`
		clockText.Text = `NEXT DAY IN {s.nextIn}`
		local gap = 12
		local rowH = math.floor((gridH - gap) / 2)
		local topW = math.floor((gridW - 3 * gap) / 4)
		for i = 1, 4 do
			local d = s.days[i]
			if d then
				dayCard(d, (i - 1) * (topW + gap), 0, topW, rowH, s)
			end
		end
		for i = 5, 6 do
			local d = s.days[i]
			if d then
				dayCard(d, (i - 5) * (topW + gap), rowH + gap, topW, rowH, s)
			end
		end
		local seven = s.days[7]
		if seven then
			dayCard(seven, 2 * (topW + gap), rowH + gap, gridW - 2 * (topW + gap), rowH, s)
		end
	end

	local function layout(p: Device.Profile)
		Kit.fitPanel(panel, p, gui, WIDTH, Theme.Size.panelHeight)
		local width = panel.root.Size.X.Offset
		local height = panel.root.Size.Y.Offset
		gridW = width - 28 - 24
		gridH = height - 58 - 22 - 56
		if state then
			render(state)
		end
	end

	return {
		root = panel.root,
		set = render,
		layout = layout,
		open = function()
			Kit.open(panel.root, panel.pop)
		end,
		close = function()
			Kit.close(panel.root, panel.pop)
		end,
		closeButton = panel.close.button,
		claim = claim,
	}
end

return Daily
