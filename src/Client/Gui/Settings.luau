--!strict
-- Dig for Animals: Gui/Settings
-- Install: StarterPlayerScripts/Client/Gui/Settings (ModuleScript)
--
-- Settings (draft, round 2, 2026-12-01): the crate panel with paper rows, each a title, a
-- short note and a control on the right. Two sliders (music, sounds) and switches. The
-- rows are the vault's usual set (Miner guide: sound volumes, performance mode, screen
-- shake; Settings Menu Design note) fitted to this game. Values come in through set() and
-- leave through the changed event; saving them is the game's job.
-- Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)

local Settings = {}

export type State = { [string]: number | boolean }
export type Settings = {
	root: Frame,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	open: () -> (),
	close: () -> (),
	closeButton: TextButton,
	changed: BindableEvent, -- fires (id, value)
}

-- id, title, note, kind ("slider" | "toggle")
local ROWS = {
	{ "Music", "MUSIC", "Background music", "slider" },
	{ "Sounds", "SOUNDS", "Digs, catches and buttons", "slider" },
	{ "LowGraphics", "LOW GRAPHICS", "Fewer effects. Smoother on older phones.", "toggle" },
	{ "CameraShake", "CAMERA SHAKE", "A shake on big catches", "toggle" },
	{ "QuickReveals", "QUICK REVEALS", "Shorter catch animations", "toggle" },
}

local WIDTH = 640

function Settings.new(gui: ScreenGui): Settings
	local panel = Kit.panel({ Name = "Settings", Title = "SETTINGS", Icon = "icon_gear", IconSize = 104, Width = WIDTH, Body = "Dark", Parent = gui })
	local changed = Instance.new("BindableEvent")
	local list = Kit.scroll({ Name = "List", Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -16, 1, -20), ZIndex = 5, Parent = panel.body })
	Kit.padding(list, 4, 4, 12, 8)
	Kit.list(list, false, 10)
	local controls: { [string]: any } = {}
	local valueLabels: { [string]: TextLabel } = {}
	for order, def in ROWS do
		local id, title, note, kind = def[1], def[2], def[3], def[4]
		-- rows of 76 units hold the 60-unit switches and sliders (44.8 px on the smallest phone)
		local slotW = if kind == "slider" then 250 else 128
		local _, slot = Kit.paperRow({ Parent = list, Title = title, Note = note, Height = 76, LayoutOrder = order, SlotWidth = slotW })
		if kind == "slider" then
			local slider = Kit.slider({ Parent = slot, Position = UDim2.new(0, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), Width = slotW - 70, Value = 0.5, Swatch = if id == "Music" then "Purple" else "Orange" })
			local valueText = Kit.text({ Text = "50%", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(60, 30), TextSize = 22, Font = "Display", Color = Theme.Color.PaperInk, Stroke = 0, X = "right", ZIndex = 7, Parent = slot })
			valueLabels[id] = valueText
			slider.changed.Event:Connect(function(v: number)
				valueText.Text = `{math.floor(v * 100 + 0.5)}%`
				changed:Fire(id, v)
			end)
			controls[id] = slider
		else
			local toggle = Kit.toggle({ Parent = slot, Position = UDim2.new(1, 0, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), On = false })
			toggle.changed.Event:Connect(function(on: boolean)
				changed:Fire(id, on)
			end)
			controls[id] = toggle
		end
	end
	Kit.text({ Name = "Footer", Text = "Your settings are saved with your game.", Size = UDim2.new(1, -8, 0, 24), TextSize = 17, Font = "Body", Color = Color3.fromRGB(190, 196, 225), Stroke = 0, LayoutOrder = #ROWS + 1, ZIndex = 6, Parent = list })

	local function set(s: State)
		for id, value in s do
			local control = controls[id]
			if control then
				control.set(value)
				local label = valueLabels[id]
				if label and type(value) == "number" then
					label.Text = `{math.floor(value * 100 + 0.5)}%`
				end
			end
		end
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
	}
end

return Settings
