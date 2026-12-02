--!strict
-- Dig for Animals: Gui/Codes
-- Install: StarterPlayerScripts/Client/Gui/Codes (ModuleScript)
--
-- Codes (draft, round 4, 2026-12-01): type a code, press REDEEM, see what it gave. The box sits
-- at the top of the panel: on a phone in landscape the keyboard takes about 43% of the height
-- (Studio's iPhone 7 preset: 162 of 375 px), so anything lower would be under it. One status line
-- (green when it worked, red when not), the codes you have used as paper chips, and where new
-- codes are posted. Opens at the hub's "Codes and Gifts" stall.
-- The server checks codes and pays rewards; this only reports the press (redeem event).
-- Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Assets = require(script.Parent.Assets)

local Codes = {}

export type State = { typed: string?, status: string?, ok: boolean?, used: { string } }
export type Codes = {
	root: Frame,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	open: () -> (),
	close: () -> (),
	closeButton: TextButton,
	redeem: BindableEvent, -- fires (code)
	box: TextBox,
}

local WIDTH, HEIGHT = 620, 400

function Codes.new(gui: ScreenGui): Codes
	local panel = Kit.panel({ Name = "Codes", Title = "CODES", Icon = "icon_gift", IconSize = 100, Width = WIDTH, Height = HEIGHT, Body = "Dark", Parent = gui })
	local body = panel.body
	local redeem = Instance.new("BindableEvent")

	-- the box and the button, at the top
	-- the box and the button are 64 units tall: 47.8 px on the smallest phone
	local strip = Kit.frame({ Name = "Strip", Position = UDim2.fromOffset(12, 12), Size = UDim2.new(1, -24, 0, 82), BackgroundColor3 = Theme.Color.Paper, ZIndex = 5, Parent = body })
	Kit.corner(strip, 14)
	Kit.stroke(strip, 2.5)
	local grain = Kit.tile("paper", 128, { ImageTransparency = 0.3, ZIndex = 5, Parent = strip })
	Kit.corner(grain, 14)
	local box = Kit.new("TextBox", {
		Name = "Box",
		Position = UDim2.fromOffset(10, 9),
		Size = UDim2.new(1, -200, 1, -18),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Text = "",
		PlaceholderText = "ENTER CODE",
		PlaceholderColor3 = Color3.fromRGB(176, 160, 140),
		TextColor3 = Theme.Color.PaperInk,
		FontFace = Theme.Font.Display,
		TextSize = 28,
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 6,
		Parent = strip,
	})
	Kit.corner(box, 10)
	Kit.stroke(box, 3)
	Kit.padding(box, 14, 0, 14, 0)
	local go = Kit.button({ Name = "Redeem", Swatch = "Green", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(172, 64), Text = "REDEEM", TextSize = 26, Corner = 12, Lip = 6, ZIndex = 7, Parent = strip })
	go.button.Activated:Connect(function()
		local code = string.upper((box.Text:gsub("^%s+", ""):gsub("%s+$", "")))
		if code ~= "" then
			redeem:Fire(code)
		end
	end)

	-- the status line
	local status = Kit.frame({ Name = "Status", Position = UDim2.fromOffset(12, 104), Size = UDim2.new(1, -24, 0, 40), ZIndex = 5, Parent = body })
	local statusRow = Kit.frame({ Size = UDim2.fromScale(1, 1), ZIndex = 5, Parent = status })
	local statusList = Kit.list(statusRow, true, 8, "center")
	statusList.VerticalAlignment = Enum.VerticalAlignment.Center
	local statusIcon = Kit.image("icon_check", { Size = UDim2.fromOffset(34, 34), LayoutOrder = 1, ZIndex = 6, Parent = statusRow })
	local statusText = Kit.text({ Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 24, Font = "Display", Stroke = 2.5, LayoutOrder = 2, ZIndex = 6, Parent = statusRow })

	-- codes you have used
	Kit.text({ Name = "UsedTitle", Text = "YOUR CODES", Position = UDim2.fromOffset(16, 152), Size = UDim2.new(1, -32, 0, 24), TextSize = 19, Font = "Display", Color = Theme.Color.Section, Stroke = 2, X = "left", ZIndex = 5, Parent = body })
	local used = Kit.frame({ Name = "Used", Position = UDim2.fromOffset(14, 180), Size = UDim2.new(1, -28, 0, 88), ZIndex = 5, Parent = body })
	Kit.new("UIGridLayout", { CellSize = UDim2.fromOffset(176, 40), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = used })
	Kit.text({ Name = "Footer", Text = "New codes are posted in our Roblox group.", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.new(1, -24, 0, 22), TextSize = 17, Font = "Body", Color = Color3.fromRGB(200, 206, 235), Stroke = 0, ZIndex = 5, Parent = body })

	local function set(s: State)
		if s.typed then
			box.Text = s.typed
		end
		status.Visible = s.status ~= nil
		statusText.Text = s.status or ""
		statusText.TextColor3 = if s.ok then Color3.fromRGB(150, 245, 110) else Color3.fromRGB(255, 120, 110)
		Assets.Apply(statusIcon, if s.ok then "icon_check" else "icon_lock")
		for _, child in used:GetChildren() do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		for i, code in s.used do
			local chip = Kit.frame({ Name = code, BackgroundColor3 = Theme.Color.Paper, LayoutOrder = i, ZIndex = 6, Parent = used })
			Kit.corner(chip, 8)
			Kit.stroke(chip, 2)
			local row = Kit.frame({ Size = UDim2.fromScale(1, 1), ZIndex = 6, Parent = chip })
			Kit.list(row, true, 6, "center")
			Kit.image("icon_check", { Size = UDim2.fromOffset(22, 22), LayoutOrder = 1, ZIndex = 7, Parent = row })
			Kit.text({ Text = code, Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 18, Font = "Display", Color = Theme.Color.PaperInk, Stroke = 0, LayoutOrder = 2, ZIndex = 7, Parent = row })
		end
	end

	local function layout(p: Device.Profile)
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
		redeem = redeem,
		box = box,
	}
end

return Codes
