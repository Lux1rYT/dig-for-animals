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
-- Round 28 (2026-12-05, Max: "Codes in the shop"): the body (the box and REDEEM, the status line, YOUR CODES, the
-- footer) is built by Codes.body, which this panel and the SHOP's CODES tab (Shop.new(gui, "robux")) both use, so the
-- two never drift apart. This panel looks and works as before, with three small fixes: the box is 3 units narrower,
-- so 11 units (8.2 px on the Galaxy A16) part it from REDEEM (8 units drew 6 px, under the 8 px rule); a long status
-- steps its words down to fit the line (24 units, never under 17; two lines at 17 if it still does not fit); and YOUR
-- CODES scrolls past two rows of chips (a third row ran over the footer).
-- Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Assets = require(script.Parent.Assets)

local Codes = {}

export type State = { typed: string?, status: string?, ok: boolean?, used: { string } }
-- round 28: what Codes.body builds. set: typed nil leaves the box as it is (the player may be typing), "" clears it
export type Body = {
	set: (State) -> (),
	box: TextBox, -- the code box: the game may focus it (box:CaptureFocus()) or clear it (set with typed = "")
	redeemButton: TextButton,
	redeem: BindableEvent, -- fires (code): trimmed, upper case, never empty
}
-- round 28: empty: a line under YOUR CODES while no code is used (the SHOP's tab: "Codes you redeem show here."); nil:
-- no line (this panel, as in round 4)
export type BodyOptions = { empty: string? }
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
-- round 28: the body's width in units (the panel less its two 14-unit sides); the SHOP's CODES tab is this wide too
Codes.BodyWidth = WIDTH - 28
-- round 28: the body's height in units (the panel less Kit.panel's 58-unit header and 22 units of frame): 320. The SHOP's
-- CODES tab is this tall too, so its footer sits under YOUR CODES as here on every screen (the SHOP's body is 350 units
-- on phones and up to 540 on tall screens, where a body-tall tab left the footer far below the chips)
Codes.BodyHeight = HEIGHT - 80
-- round 28: the status line's words: 24 units, stepping down to 17 for a long status
local STATUS_SIZE, STATUS_MIN = 24, 17
local HINT = Color3.fromRGB(200, 206, 235) -- the footer's colour (round 4), for the empty line too

-- Round 28: the CODES body, built in `parent` (the panel's body, or a frame in the SHOP's body) that is `width` units wide,
-- placed as the round 4 panel placed it: the box and REDEEM at the top, the status line, YOUR CODES, the footer at the
-- bottom. Returns set(State), the box, REDEEM's button and the redeem event.
function Codes.body(parent: GuiObject, width: number, options: BodyOptions?): Body
	local redeem = Instance.new("BindableEvent")

	-- the box and the button, at the top
	-- 2026-12-17: 72 units tall (64 before): the game draws the SHOP at 0.62 on a Galaxy A16, where 64 was 39 px and 72
	-- is 44. The strip is 8 taller, so the status line, YOUR CODES and the chips sit 8 lower; the footer stays
	local strip = Kit.frame({ Name = "Strip", Position = UDim2.fromOffset(12, 12), Size = UDim2.new(1, -24, 0, 90), BackgroundColor3 = Theme.Color.Paper, ZIndex = 5, Parent = parent })
	Kit.corner(strip, 14)
	Kit.stroke(strip, 2.5)
	local grain = Kit.tile("paper", 128, { ImageTransparency = 0.3, ZIndex = 5, Parent = strip })
	Kit.corner(grain, 14)
	-- round 28: 203 units less than the strip (200 in round 4): 11 units to REDEEM, 8.2 px on the Galaxy A16
	local box: TextBox = Kit.new("TextBox", {
		Name = "Box",
		Position = UDim2.fromOffset(10, 9),
		Size = UDim2.new(1, -203, 1, -18),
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
	local go = Kit.button({ Name = "Redeem", Swatch = "Green", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(172, 72), Text = "REDEEM", TextSize = 26, Corner = 12, Lip = 6, ZIndex = 7, Parent = strip })
	go.button.Activated:Connect(function()
		local code = string.upper((box.Text:gsub("^%s+", ""):gsub("%s+$", "")))
		if code ~= "" then
			redeem:Fire(code)
		end
	end)

	-- the status line
	local status = Kit.frame({ Name = "Status", Position = UDim2.fromOffset(12, 112), Size = UDim2.new(1, -24, 0, 40), ZIndex = 5, Parent = parent })
	local statusRow = Kit.frame({ Size = UDim2.fromScale(1, 1), ZIndex = 5, Parent = status })
	local statusList = Kit.list(statusRow, true, 8, "center")
	statusList.VerticalAlignment = Enum.VerticalAlignment.Center
	local statusIcon = Kit.image("icon_check", { Size = UDim2.fromOffset(34, 34), LayoutOrder = 1, ZIndex = 6, Parent = statusRow })
	-- round 28: sized to its measured words in set() (it grew with AutomaticSize in round 4: under a panel's UIScale that
	-- cut a tag's last letter in round 21)
	local statusText = Kit.text({ Text = "", Size = UDim2.new(0, 0, 1, 0), TextSize = STATUS_SIZE, Font = "Display", Stroke = 2.5, LayoutOrder = 2, ZIndex = 6, Parent = statusRow })
	-- the words' room: the line less its icon and the gap beside it
	local statusRoom = width - 24 - 34 - 8

	-- codes you have used
	Kit.text({ Name = "UsedTitle", Text = "YOUR CODES", Position = UDim2.fromOffset(16, 160), Size = UDim2.new(1, -32, 0, 24), TextSize = 19, Font = "Display", Color = Theme.Color.Section, Stroke = 2, X = "left", ZIndex = 5, Parent = parent })
	-- round 28: a scroller (a frame 88 units tall in round 4): past two rows of chips it scrolls. It stands 3 units out
	-- round the chips' old place and is padded 3, so the chips sit where they did and their ink edges are not cut
	local used = Kit.scroll({ Name = "Used", Position = UDim2.fromOffset(11, 185), Size = UDim2.new(1, -22, 0, 94), ZIndex = 5, Parent = parent })
	Kit.padding(used, 3)
	Kit.new("UIGridLayout", { CellSize = UDim2.fromOffset(176, 40), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = used })
	local emptyText = if options then options.empty else nil
	local emptyLine: TextLabel? = nil
	if emptyText then
		-- round 28: where the first chip will be, while there is none
		local line = Kit.text({ Name = "Empty", Text = emptyText, Position = UDim2.fromOffset(16, 188), Size = UDim2.new(1, -32, 0, 40), TextSize = 18, Font = "Body", Color = HINT, Stroke = 0, X = "left", ZIndex = 5, Parent = parent })
		line.Visible = false
		emptyLine = line
	end
	Kit.text({ Name = "Footer", Text = "New codes are posted in our Roblox group.", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.new(1, -24, 0, 22), TextSize = 17, Font = "Body", Color = HINT, Stroke = 0, ZIndex = 5, Parent = parent })

	local function set(s: State)
		if s.typed then
			box.Text = s.typed
		end
		status.Visible = s.status ~= nil
		local text = s.status or ""
		statusText.Text = text
		-- round 28: the words fit their room: 24 units, down to 17; still too long at 17, they take two lines
		local size = STATUS_SIZE
		while size > STATUS_MIN and Kit.textWidth(text, size, "Display") > statusRoom do
			size -= 1
		end
		local wide = Kit.textWidth(text, size, "Display")
		statusText.TextSize = size
		statusText.TextWrapped = wide > statusRoom
		statusText.Size = UDim2.new(0, math.min(math.ceil(wide) + 6, statusRoom), 1, 0)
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
		if emptyLine then
			emptyLine.Visible = #s.used == 0
		end
	end

	return { set = set, box = box, redeemButton = go.button, redeem = redeem }
end

function Codes.new(gui: ScreenGui): Codes
	local panel = Kit.panel({ Name = "Codes", Title = "CODES", Icon = "icon_gift", IconSize = 100, Width = WIDTH, Height = HEIGHT, Body = "Dark", Parent = gui })
	local body = panel.body
	-- round 28: the body is Codes.body (the SHOP's CODES tab builds the same)
	local view = Codes.body(body, Codes.BodyWidth)

	local function layout(p: Device.Profile)
		Kit.fitPanel(panel, p, gui, WIDTH, HEIGHT)
	end

	return {
		root = panel.root,
		set = view.set,
		layout = layout,
		open = function()
			Kit.open(panel.root, panel.pop)
		end,
		close = function()
			Kit.close(panel.root, panel.pop)
		end,
		closeButton = panel.close.button,
		redeem = view.redeem,
		box = view.box,
	}
end

return Codes
