--!strict
-- Dig for Animals: Gui/Snacks
-- Install: StarterPlayerScripts/Client/Gui/Snacks (ModuleScript)
--
-- The snack picker (draft, round 3, 2026-12-01). Decision Q5: one snack per dig, picked
-- before it starts; "No snack" is the free baseline. A snack only adds luck (Q18), for that
-- dig. Paper cards (the journal's paper, so they read as food, not gear): the snack, its
-- luck, how many you have, and one button: PICKED (green), USE (blue) when you have some,
-- or BUY with the coin price (grey when you cannot afford it). The bar at the bottom shows
-- the luck your next dig gets: shovel x snack, capped (GameConfig.Luck.cap).
-- Snack names, prices and luck from GameConfig.Snacks; the art is placeholder icons except
-- the fish. Buying and picking go through the server; this only reports the press.
-- Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)

local Snacks = {}

export type Snack = { id: string, name: string, luck: number, price: number, count: number, free: boolean? }
export type State = { snacks: { Snack }, picked: string, coins: number, shovelLuck: number, cap: number }
export type Snacks = {
	root: Frame,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	open: () -> (),
	close: () -> (),
	closeButton: TextButton,
	pressed: BindableEvent, -- fires (kind, id): "pick" | "buy"
}

local WIDTH = 860

local SUFFIXES = { "", "K", "M", "B", "T" }
local function short(value: number): string
	local n = math.floor(value)
	if n < 1000 then
		return tostring(n)
	end
	local i, s = 1, n
	while s >= 1000 and i < #SUFFIXES do
		s /= 1000
		i += 1
	end
	local digits = if s >= 100 then 0 elseif s >= 10 then 1 else 2
	local f = 10 ^ digits
	local text = string.format("%." .. digits .. "f", math.floor(s * f) / f)
	if text:find("%.") then
		text = text:gsub("0+$", ""):gsub("%.$", "")
	end
	return text .. SUFFIXES[i]
end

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

function Snacks.new(gui: ScreenGui): Snacks
	local panel = Kit.panel({ Name = "Snacks", Title = "SNACKS", Icon = "snack_Carrot", IconSize = 108, Width = WIDTH, Body = "Dark", Parent = gui })
	local body = panel.body
	local pressed = Instance.new("BindableEvent")
	Kit.text({ Name = "Intro", Text = "Pick one snack for your next dig. It adds luck to that dig only.", Position = UDim2.fromOffset(12, 8), Size = UDim2.new(1, -24, 0, 26), TextSize = 18, Font = "Body", Stroke = 2, X = "left", ZIndex = 6, Parent = body })
	local list = Kit.scroll({ Name = "List", Position = UDim2.fromOffset(8, 38), Size = UDim2.new(1, -12, 1, -92), ZIndex = 5, Parent = body })
	Kit.padding(list, 6, 6, 14, 10)
	local grid = Kit.new("UIGridLayout", { CellSize = UDim2.fromOffset(168, 224), CellPadding = UDim2.fromOffset(12, 14), SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })
	-- the luck your next dig gets
	local bar = Kit.frame({ Name = "LuckBar", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.new(1, -20, 0, 42), BackgroundColor3 = Color3.fromRGB(18, 20, 40), BackgroundTransparency = 0.25, ZIndex = 6, Parent = body })
	Kit.round(bar)
	Kit.stroke(bar, 2.5)
	local barRow = Kit.frame({ Size = UDim2.fromScale(1, 1), ZIndex = 6, Parent = bar })
	local barList = Kit.list(barRow, true, 8, "center")
	barList.VerticalAlignment = Enum.VerticalAlignment.Center
	Kit.image("icon_clover", { Size = UDim2.fromOffset(34, 34), LayoutOrder = 1, ZIndex = 7, Parent = barRow })
	local barText = Kit.text({ Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 19, Font = "Body", Stroke = 2, LayoutOrder = 2, Rich = true, ZIndex = 7, Parent = barRow })

	local state: State? = nil

	local function card(s: State, snack: Snack, order: number)
		local picked = s.picked == snack.id
		local holder = Kit.frame({ Name = snack.id, LayoutOrder = order, ZIndex = 6, Parent = list })
		Kit.shadow(holder, 5, 14, 0.5)
		local face = Kit.frame({ Name = "Face", Size = UDim2.new(1, 0, 1, -24), BackgroundColor3 = Theme.Color.Paper, ZIndex = 6, Parent = holder })
		Kit.corner(face, 14)
		Kit.stroke(face, if picked then 4.5 else 3, if picked then Theme.Swatch.Green.bottom else nil)
		local grain = Kit.tile("paper", 128, { ImageTransparency = 0.3, ZIndex = 6, Parent = face })
		Kit.corner(grain, 14)
		if picked then
			local glow = Kit.image("sunburst", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 62), Size = UDim2.fromOffset(240, 240), ImageColor3 = Theme.Swatch.Green.top, ImageTransparency = 0.55, ZIndex = 6, Parent = face })
			Kit.spin(glow, Theme.Motion.sunburstSpeed)
			face.ClipsDescendants = true
		end
		if snack.free then
			-- "No snack": an empty plate
			local plate = Kit.frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 62), Size = UDim2.fromOffset(86, 86), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 7, Parent = face })
			Kit.round(plate)
			Kit.stroke(plate, 3)
			local rim = Kit.frame({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.62, 0.62), BackgroundColor3 = Color3.fromRGB(226, 230, 240), ZIndex = 7, Parent = plate })
			Kit.round(rim)
		else
			Kit.image("snack_" .. snack.id, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 62), Size = UDim2.fromOffset(100, 100), Rotation = -6, ZIndex = 7, Parent = face })
		end
		-- name and luck sit above the button's top edge (the first capture had the button over the luck chip)
		Kit.text({ Name = "Name", Text = string.upper(snack.name), Position = UDim2.fromOffset(6, 108), Size = UDim2.new(1, -12, 0, 22), TextSize = 19, Font = "Display", Color = Theme.Color.PaperInk, Stroke = 0, ZIndex = 8, Parent = face })
		Kit.chip({ Parent = face, Text = if snack.free then "NO EXTRA LUCK" else `{luckText(snack.luck)} LUCK`, Color = if snack.free then Color3.fromRGB(150, 150, 165) else Theme.Swatch.Green.bottom, Height = 28, TextSize = 17, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 132), ZIndex = 8 })
		if not snack.free then
			local count = Kit.frame({ Name = "Count", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = if snack.count > 0 then Theme.Ink else Color3.fromRGB(150, 140, 130), ZIndex = 9, Parent = face })
			Kit.round(count)
			Kit.padding(count, 9, 0, 9, 0)
			Kit.text({ Text = `x{snack.count}`, Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 17, Font = "Display", Stroke = 0, ZIndex = 10, Parent = count })
		end
		local canUse = snack.free or snack.count > 0
		local swatch, text, icon =
			if picked then "Green" elseif canUse then "Blue" elseif s.coins >= snack.price then "Green" else "Grey",
			if picked then "PICKED" elseif canUse then "USE" else short(snack.price),
			if picked then "icon_check" elseif canUse then nil else "icon_coin"
		-- 60 units: 44.8 px on the smallest phone (50 drew 37)
		local b = Kit.button({ Name = "Action", Swatch = swatch, Size = UDim2.new(1, -16, 0, 60), Position = UDim2.new(0, 8, 1, -62), Text = text, TextSize = 22, Icon = icon, IconSize = 28, Corner = 10, Lip = 6, ZIndex = 10, Parent = holder })
		if not picked and not canUse and s.coins < snack.price and b.label then
			b.label.TextColor3 = Color3.fromRGB(255, 205, 200)
		end
		b.button.Activated:Connect(function()
			if picked then
				return
			end
			pressed:Fire(if canUse then "pick" else "buy", snack.id)
		end)
	end

	local function render(s: State)
		state = s
		clear(list)
		local pickedLuck = 1
		local pickedName = "no snack"
		for order, snack in s.snacks do
			card(s, snack, order)
			if snack.id == s.picked then
				pickedLuck = snack.luck
				pickedName = snack.name
			end
		end
		local total = math.min(s.shovelLuck * pickedLuck, s.cap)
		barText.Text = `Next dig: shovel {luckText(s.shovelLuck)} × {pickedName} {luckText(pickedLuck)} = <font color="#A0FA78">LUCK {luckText(total)}</font>`
	end

	local function layout(p: Device.Profile)
		Kit.fitPanel(panel, p, gui, WIDTH, p.panelHeight)
		local width = panel.root.Size.X.Offset
		local inner = width - 28 - 12 - 6 - 14 - 8
		local cols = math.max(3, math.floor((inner + 12) / (160 + 12)))
		grid.CellSize = UDim2.fromOffset(math.floor((inner - (cols - 1) * 12) / cols), 224)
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
		pressed = pressed,
	}
end

return Snacks
