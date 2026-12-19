--!strict
-- Dig for Animals: Gui/Upgrades
-- Install: StarterPlayerScripts/Client/Gui/Upgrades (ModuleScript)
--
-- The Upgrade workshop (draft, round 6, 2026-12-02): the gear ladders the shops do not carry. Round 22 (2026-12-02,
-- the shovel drop's rules, Max: "Yes, all six"): the lantern and the cage are gone with the hand dig; the ladders are
--   BACKPACK    room for animals off the plot (GameConfig.Backpacks: 10 to 60)
--   HABITAT     the plot's income, every animal on it earns more (GameConfig.Habitats: x1 to x1.95, about +10% a tier)
--   PLOT SPACE  animals living on your plot (GameConfig.Burrow: 2 rooms of 3 to start, then rooms bought in order)
-- The rows are data (Ladder): the same panel shows any ladders the game hands it.
-- One row each: what you have, how far up the ladder you are, the next step and what it adds,
-- and its price. The game's gear rule: bought in order, the best one owned is always in use,
-- nothing to equip. Opens at the hub's Upgrade workshop. Renders data handed to set(); the
-- server sells. Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Hud = require(script.Parent.Hud)

local Upgrades = {}

export type Ladder = {
	id: string, -- "Backpack" | "Habitat" | "Room": Gear.Upgrade's kind
	title: string, -- "BACKPACK"
	icon: string,
	color: Color3, -- the plate behind the icon
	tier: number, -- the owned step, 1-based
	tiers: number,
	now: string, -- "Rucksack, room for 20"
	next: string?, -- "Explorer Pack"; nil: nothing left to buy
	gain: string?, -- "+10 ROOM"
	price: number?,
	expected: number?, -- Gear.Upgrade's expectedTier for the next buy (the server's count after it: gear tier, or rooms)
}
export type State = { coins: number, ladders: { Ladder } }
export type Upgrades = {
	root: Frame,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	open: () -> (),
	close: () -> (),
	closeButton: TextButton,
	pressed: BindableEvent, -- Fire(ladderId, expected) when an affordable BUY is tapped: Gear.Upgrade(ladderId, expected)
	-- 2026-12-18: fires ("SHOVELS") when the header's SHOVELS button is tapped (opts.shovels): the game closes this
	-- panel and opens the SHOVEL SHOP
	jump: BindableEvent,
	setCoins: (coins: number) -> (), -- launch: the wallet's coins only
}

local WIDTH, HEIGHT = 800, 430
local ROW_H = 92

local function clear(container: Instance)
	for _, child in container:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

-- opts.shovels (2026-12-18, Max: the shovels and the gear at the Upgrades stand): a SHOVELS button in the header, left
-- of the close button (as the SHOP's GIFT). A tap fires jump ("SHOVELS") and the game opens the SHOVEL SHOP, whose
-- UPGRADES tab leads back here. Off unless the game asks for it
function Upgrades.new(gui: ScreenGui, opts: { shovels: boolean? }?): Upgrades
	local panel = Kit.panel({ Name = "Upgrades", Title = "UPGRADES", Icon = "icon_upgrade", Width = WIDTH, Height = HEIGHT, Body = "Dark", Parent = gui })
	local body = panel.body
	local pressed = Instance.new("BindableEvent")
	local jump = Instance.new("BindableEvent")
	-- 156 units (168 reached 7 to 16 px into the title sign on the phones: the Check pass of 2026-12-18)
	local SHOVELS_W = 156
	local shovelsButton: Kit.Button? = nil
	if opts and opts.shovels then
		-- in Kit.panel's open/close frame, so it opens and closes with the panel; 62 units tall (46 px on the smallest phone)
		local popFrame: Instance = panel.root:FindFirstChild("Pop") or panel.root
		local b = Kit.button({ Name = "Shovels", Swatch = "Green", AnchorPoint = Vector2.new(1, 0.5), Size = UDim2.fromOffset(SHOVELS_W, 62), Text = "SHOVELS", TextSize = 21, Icon = "icon_shovel", IconSize = 38, Corner = 12, Lip = 6, ZIndex = 19, Parent = popFrame })
		b.button.Activated:Connect(function()
			jump:Fire("SHOVELS")
		end)
		shovelsButton = b
	end

	Kit.text({ Name = "Rule", Text = "Bought in order. Your best one is always in use, and you keep it when you rebirth.", Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -290, 0, 40), TextSize = 17, Font = "Body", Color = Color3.fromRGB(230, 214, 190), Stroke = 0, X = "left", Wrap = true, ZIndex = 5, Parent = body })
	-- the wallet, as in the Shop
	local wallet = Kit.frame({ Name = "Wallet", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 8), Size = UDim2.fromOffset(0, 40), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.fromRGB(18, 20, 40), BackgroundTransparency = 0.25, ZIndex = 5, Parent = body })
	Kit.round(wallet)
	Kit.stroke(wallet, 2.5)
	Kit.padding(wallet, 8, 0, 16, 0)
	Kit.list(wallet, true, 6)
	Kit.image("icon_coin", { Size = UDim2.fromOffset(34, 34), LayoutOrder = 1, ZIndex = 6, Parent = wallet })
	local coinsText = Kit.text({ Name = "Coins", Text = "0", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 24, Font = "Body", Color = Theme.Color.Coin, Stroke = 2, LayoutOrder = 2, ZIndex = 6, Parent = wallet })

	local rows = Kit.frame({ Name = "Rows", Position = UDim2.fromOffset(8, 56), Size = UDim2.new(1, -16, 0, 3 * ROW_H + 2 * 8), ZIndex = 5, Parent = body })
	Kit.list(rows, false, 8)

	-- One ladder on a paper strip: icon, name, what you have, the steps, the next step, the button.
	local function row(l: Ladder, order: number, coins: number)
		local r = Kit.frame({ Name = l.id, Size = UDim2.new(1, 0, 0, ROW_H), BackgroundColor3 = Theme.Color.Paper, LayoutOrder = order, ZIndex = 6, Parent = rows })
		Kit.corner(r, 14)
		Kit.stroke(r, 2.5)
		local grain = Kit.tile("paper", 128, { ImageTransparency = 0.3, ZIndex = 6, Parent = r })
		Kit.corner(grain, 14)
		local plate = Kit.frame({ Name = "Plate", Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(76, 76), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 7, Parent = r })
		Kit.corner(plate, 14)
		Kit.stroke(plate, 2.5)
		Kit.gradient(plate, l.color:Lerp(Color3.new(1, 1, 1), 0.35), l.color)
		local studs = Kit.tile("stud", 19, { ImageTransparency = 0.6, ZIndex = 7, Parent = plate })
		Kit.corner(studs, 14)
		Kit.image(l.icon, { Name = "Icon", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(68, 68), ZIndex = 8, Parent = plate })

		local ink = Theme.Color.PaperInk
		Kit.text({ Name = "Title", Text = l.title, Position = UDim2.fromOffset(94, 4), Size = UDim2.fromOffset(236, 30), TextSize = 25, Font = "Display", Color = ink, Stroke = 0, X = "left", ZIndex = 7, Parent = r })
		-- the longest line ("Animal Paradise, income x1.95") draws 234 of its 236 units at 19: a size down when it is tight
		local nowSize = if Kit.textWidth(l.now, 19, "Body") > 224 then 17 else 19
		Kit.text({ Name = "Now", Text = l.now, Position = UDim2.fromOffset(94, 33), Size = UDim2.fromOffset(236, 24), TextSize = nowSize, Font = "Body", Color = ink, Stroke = 0, X = "left", ZIndex = 7, Parent = r })
		-- the steps of the ladder: owned ones gold
		local pips = Kit.frame({ Name = "Steps", Position = UDim2.fromOffset(94, 62), Size = UDim2.fromOffset(236, 18), ZIndex = 7, Parent = r })
		Kit.list(pips, true, 5)
		for i = 1, l.tiers do
			local pip = Kit.frame({ Name = "Step" .. i, Size = UDim2.fromOffset(16, 16), BackgroundColor3 = if i <= l.tier then Theme.Color.Coin else Color3.fromRGB(214, 196, 170), LayoutOrder = i, ZIndex = 7, Parent = pips })
			Kit.round(pip)
			Kit.stroke(pip, 2, if i <= l.tier then nil else Color3.fromRGB(150, 120, 90))
		end

		-- the next step
		local nextBox = Kit.frame({ Name = "Next", Position = UDim2.fromOffset(340, 6), Size = UDim2.new(1, -340 - 216, 0, ROW_H - 12), ZIndex = 7, Parent = r })
		if l.next then
			Kit.text({ Text = "NEXT", Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 0, 22), TextSize = 17, Font = "Display", Color = Theme.Color.PaperFaint, Stroke = 0, X = "left", ZIndex = 8, Parent = nextBox })
			Kit.text({ Name = "Name", Text = l.next, Position = UDim2.fromOffset(0, 21), Size = UDim2.new(1, 0, 0, 26), TextSize = 20, Font = "Body", Color = ink, Stroke = 0, X = "left", ZIndex = 8, Parent = nextBox })
			if l.gain then
				Kit.chip({ Parent = nextBox, Text = l.gain, Color = Theme.Swatch.Green.bottom, Height = 28, TextSize = 18, Position = UDim2.fromOffset(0, 50), ZIndex = 8 })
			end
		else
			Kit.text({ Text = "THE BEST ONE!", Position = UDim2.fromOffset(0, 8), Size = UDim2.new(1, 0, 0, 28), TextSize = 22, Font = "Display", Color = Color3.fromRGB(214, 140, 20), Stroke = 0, X = "left", ZIndex = 8, Parent = nextBox })
			Kit.text({ Text = "Nothing left to buy here.", Position = UDim2.fromOffset(0, 38), Size = UDim2.new(1, 0, 0, 24), TextSize = 17, Font = "Body", Color = Theme.Color.PaperFaint, Stroke = 0, X = "left", ZIndex = 8, Parent = nextBox })
		end

		-- the button: the price (green, or grey with pink digits when you can't pay), or MAXED
		local state = if not l.next then "max" elseif coins >= (l.price or math.huge) then "buy" else "poor"
		local b = Kit.button({
			Name = "Buy",
			Swatch = if state == "buy" then "Green" elseif state == "poor" then "Grey" else "Blue",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -10, 0.5, 0),
			Size = UDim2.fromOffset(200, 64),
			Text = if state == "max" then "MAXED" else Hud.Number(l.price or 0),
			TextSize = 26,
			Icon = if state == "max" then "icon_check" else "icon_coin",
			IconSize = 36,
			Corner = 12,
			Lip = 6,
			ZIndex = 9,
			Parent = r,
		})
		if state == "poor" and b.label then
			b.label.TextColor3 = Color3.fromRGB(255, 205, 200)
		end
		b.button.Activated:Connect(function()
			if state == "buy" then
				pressed:Fire(l.id, l.expected)
			end
		end)
	end

	local function set(s: State)
		coinsText.Text = Hud.Number(s.coins)
		clear(rows)
		for i, l in s.ladders do
			row(l, i, s.coins)
		end
	end

	local function layout(p: Device.Profile)
		Kit.fitPanel(panel, p, gui, WIDTH, HEIGHT)
		local b = shovelsButton
		if b then
			-- 12 units left of the close button (62 units, centred on its point), placed after the header is
			local close = panel.close.button
			b.button.Position = close.Position - UDim2.fromOffset(31 + 12, 0)
			-- compact header (phones): the title sign is centred and reached under the button. It and its icon step
			-- left until 12 units are clear; an icon that would enter Roblox's corner (about 172 px) is dropped,
			-- as Kit.panelCompact does
			local sign, icon = panel.sign, panel.icon
			if sign.AnchorPoint.X == 0.5 then
				local w = panel.root.Size.X.Offset
				local buttonLeft = w + close.Position.X.Offset - 43 - SHOVELS_W
				local signRight = w / 2 + sign.Position.X.Offset + sign.Size.X.Offset / 2
				local over = signRight + 12 - buttonLeft
				if over > 0 then
					sign.Position -= UDim2.fromOffset(over, 0)
					if icon and icon.Visible then
						icon.Position -= UDim2.fromOffset(over, 0)
						local scale = panel.fit.Scale
						local leftGap = (gui.AbsoluteSize.X - w * scale) / 2
						if leftGap + (icon.Position.X.Offset - icon.Size.X.Offset / 2) * scale < 172 then
							icon.Visible = false
						end
					end
				end
			end
			-- decor standing where the button now is (the lantern hangs by the close button) steps aside
			local panelW = panel.root.Size.X.Offset
			local right = close.Position.X.Offset + panelW * close.Position.X.Scale - 43
			local left = right - SHOVELS_W
			local d = panel.decor
			if d then
				local pieces: { GuiObject } = { d.lantern, d.flower, d.mushroom }
				for _, tuft in d.tufts do
					table.insert(pieces, tuft.image)
				end
				for _, piece in pieces do
					local x = piece.Position.X.Offset + piece.Position.X.Scale * panelW
					local w = piece.Size.X.Offset
					local pieceLeft = x - piece.AnchorPoint.X * w
					if piece.Visible and pieceLeft < right + 6 and pieceLeft + w > left - 6 then
						piece.Visible = false
					end
				end
			end
		end
	end

	-- launch (2026-12-10, the game-code chat's S3b): the wallet's coins only, when only they change (the rows' BUY or
	-- can't-afford state follows at the next set())
	local function setCoins(coins: number)
		coinsText.Text = Hud.Number(coins)
	end

	return {
		root = panel.root,
		set = set,
		setCoins = setCoins,
		layout = layout,
		open = function()
			Kit.open(panel.root, panel.pop)
		end,
		close = function()
			Kit.close(panel.root, panel.pop)
		end,
		closeButton = panel.close.button,
		pressed = pressed,
		jump = jump,
	}
end

return Upgrades
