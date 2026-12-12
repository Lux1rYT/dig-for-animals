--!strict
-- Dig for Animals: Panel (client helper, greybox)
-- Install: StarterPlayerScripts/Client/Controllers/Panel (ModuleScript)
--
-- One look for every pop-up panel: a dark card with a title, a Close button
-- and a scrolling list. Opening one panel closes the others, so a phone
-- screen never has two stacked. Panels are Active so a tap on them is never a
-- dig or a smash.
-- Status: run in Studio (Phase 2).

local Ui = require(script.Parent.Ui)

local Panel = {}

export type Panel = { frame: Frame, title: TextLabel, list: ScrollingFrame, open: (() -> ())?, onOpen: (() -> ())? }

local DARK = Color3.fromRGB(20, 30, 45)
local all: { Panel } = {}

function Panel.new(gui: ScreenGui, name: string, accent: Color3?): Panel
	local frame = Ui.make("Frame", {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.56, 0.78),
		BackgroundColor3 = DARK,
		BackgroundTransparency = 0.03,
		Visible = false,
		Active = true,
		ZIndex = 20,
	}, gui)
	Ui.corner(frame, 0.03)
	Ui.outline(frame, 4)
	Ui.make("UISizeConstraint", { MinSize = Vector2.new(320, 260) }, frame)
	-- Candy look: a bright header slab in the panel's own colour, the title on it, and a square red close button.
	local header = Ui.make("Frame", { Name = "Header", Position = UDim2.fromScale(0.012, 0.014), Size = UDim2.fromScale(0.976, 0.11), BackgroundColor3 = accent or Color3.fromRGB(255, 160, 50), BorderSizePixel = 0, ZIndex = 21 }, frame)
	Ui.corner(header, 0.3)
	Ui.outline(header, 3)
	Ui.gloss(header)
	local title = Ui.label({ Size = UDim2.fromScale(0.78, 0.08), Position = UDim2.fromScale(0.045, 0.028), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 22 }, frame)
	local close = Ui.button({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(0.975, 0.024), Size = UDim2.fromScale(0.09, 0.09), SizeConstraint = Enum.SizeConstraint.RelativeYY, Text = "X", BackgroundColor3 = Color3.fromRGB(240, 70, 80), ZIndex = 22 }, frame)
	Ui.corner(close, 0.25)
	local list = Ui.make("ScrollingFrame", {
		Position = UDim2.fromScale(0.03, 0.145),
		Size = UDim2.fromScale(0.94, 0.835),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 8,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 21,
	}, frame)
	Ui.make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, list)
	local panel: Panel = { frame = frame, title = title, list = list }
	close.Activated:Connect(function()
		frame.Visible = false
	end)
	table.insert(all, panel)
	return panel
end

function Panel.toggle(panel: Panel)
	local opening = not panel.frame.Visible
	for _, other in all do
		other.frame.Visible = false
	end
	panel.frame.Visible = opening
	if opening and panel.onOpen then
		panel.onOpen()
	end
end

-- Every greybox panel made so far (S3: PanelManager tracks them beside the styled panels).
function Panel.list(): { Panel }
	return table.clone(all)
end

-- Opens a panel (closing the others); does nothing if it is already open.
function Panel.open(panel: Panel)
	if panel.frame.Visible then
		return
	end
	Panel.toggle(panel)
end

-- One row: a text block on the left and up to three buttons on the right.
-- Returns the label and the buttons so the caller can update them.
-- height: pixels (default 64; a row with three lines of text wants about 84).
function Panel.row(panel: Panel, order: number, buttons: number, height: number?): (TextLabel, { TextButton })
	local row = Ui.make("Frame", { Size = UDim2.new(1, -10, 0, height or 64), BackgroundColor3 = Color3.fromRGB(44, 58, 98), LayoutOrder = order, ZIndex = 22 }, panel.list)
	Ui.corner(row, 0.15)
	local textWidth = 1 - buttons * 0.2
	local label = Ui.label({
		Size = UDim2.new(textWidth - 0.03, 0, 1, -8),
		Position = UDim2.new(0.02, 0, 0, 4),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextScaled = false,
		TextSize = 16,
		TextWrapped = true,
		RichText = true,
		Font = Enum.Font.GothamMedium,
		TextStrokeTransparency = 1,
		ZIndex = 23,
	}, row)
	local list = {}
	for i = 1, buttons do
		local button = Ui.button({
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1 - (buttons - i) * 0.2 - 0.01, 0, 0.5, 0),
			Size = UDim2.new(0.185, 0, 0, 48),
			TextScaled = false,
			TextSize = 16,
			TextWrapped = true,
			ZIndex = 23,
		}, row)
		Ui.corner(button, 0.2)
		table.insert(list, button)
	end
	return label, list
end

-- A heading line between groups of rows.
function Panel.heading(panel: Panel, order: number, text: string): TextLabel
	return Ui.label({
		Size = UDim2.new(1, -10, 0, 30),
		LayoutOrder = order,
		Text = text,
		TextScaled = false,
		TextSize = 20,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 22,
	}, panel.list)
end

return Panel
