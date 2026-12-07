--!strict
-- Dig for Animals: Gui/DigReach
-- Install: StarterPlayerScripts/Client/Gui/DigReach (ModuleScript)
--
-- Dig reach (draft, round 24, 2026-12-05; Max's clip of another game's training strip: "When the player is training
-- they can see how far they can throw, but in my case it would be how far down they can dig"). A strip shown while
-- you train at your boulder (Hud.setMode("smash")):
--   header    "YOU CAN DIG 412 m" (the depth your Dig Power opens now) and the next step of the training ladder as a
--             button: "x2 TRAINING" with Roblox's price (x2, x4 .. x64, bought in order, kept for good)
--   track     a cut through the ground, deeper to the right: the level you are digging into, with a tunnel as far as
--             your Dig Power reaches and your shovel at its head; then the next level, locked, with the Dig Power
--             still missing; then a sliver of the level after it
--   opened()  the NEW LEVEL! stamp when training opens a level
-- Only Dig Power opens depth (decision Q18); the levels and their Dig Power are GameConfig.Biomes[i].levelPower.
-- Renders data handed to set(); the server owns Dig Power, the ladder and every purchase. Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Motion = require(script.Parent.Motion)

local DigReach = {}

export type Level = { name: string, color: Color3 }
export type Offer = {
	multiplier: number, -- the next step of the ladder: 2, 4 .. 64
	robux: number?, -- Roblox's price at runtime (GetProductInfoAsync); nil = not on sale yet: no button
}
export type State = {
	digging: boolean, -- training runs: the shovel digs
	reach: string, -- "412 m": how deep your Dig Power lets you dig now (the server's number)
	here: Level, -- the deepest level that is open
	progress: number, -- 0 .. 1 of the Dig Power between this level and the next
	next: { name: string, color: Color3, need: number }?, -- need = Dig Power still missing; nil = every level is open
	beyond: Color3?, -- the level after next: a sliver with no words
	offer: Offer?, -- nil at the cap (x64)
	cap: number?, -- set with no offer: the multiplier you own is the cap ("x64 MAX")
}
export type DigReach = {
	root: Frame,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	smash: () -> (), -- one smash landed: the shovel bites and dirt flies
	opened: (string) -> (), -- "WAFER CLIFFS 1": the NEW LEVEL! stamp
	buyPressed: BindableEvent, -- Fire(multiplier): the server prompts the purchase
	buyButton: TextButton,
}

local H = 80
local PAD = 6
local HEAD_Y, HEAD_H = 4, 32
local TRACK_Y, TRACK_H = 38, 38
local TEXT = 18 -- 12.6 px on the smallest phone (HUD scale 0.70)
local TUNNEL_Y, TUNNEL_H = 20, 16
local SHOVEL = 40
local SHOVEL_TURN = -90 -- icon_shovel points down and left; turned, its blade leads the tunnel down and right
local HIT = 64 -- the buy button's tap height (HUD rule: 64 units, 44.8 px on the smallest phone)
local ROBUX = utf8.char(0xE002)
local GOLD = Theme.Color.Coin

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

function DigReach.new(gui: ScreenGui): DigReach
	local buyPressed = Instance.new("BindableEvent")
	local root = Kit.frame({ Name = "DigReach", Size = UDim2.fromOffset(456, H), ZIndex = 10, Parent = gui })
	local fit = Kit.new("UIScale", { Name = "Fit", Parent = root })
	Kit.shadow(root, 5, 16, 0.5)
	local card = Kit.frame({ Name = "Card", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), ClipsDescendants = true, ZIndex = 10, Parent = root })
	Kit.corner(card, 14)
	Kit.stroke(card, 3.5)
	Kit.gradient(card, Theme.Color.BodyTop, Theme.Color.BodyBottom)
	local studs = Kit.tile("stud", 26, { ImageTransparency = 0.9, ZIndex = 10, Parent = card })
	Kit.corner(studs, 14)

	-------------------------------------------------------------------- header
	local head = Kit.frame({ Name = "Reach", Position = UDim2.fromOffset(12, HEAD_Y), Size = UDim2.fromOffset(0, HEAD_H), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 11, Parent = card })
	Kit.list(head, true, 7)
	Kit.text({ Name = "Label", Text = "YOU CAN DIG", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 19, Font = "Display", Stroke = 2.5, LayoutOrder = 1, ZIndex = 12, Parent = head })
	-- Body: Luckiest Guy has no small letters, and "412 M" would read as millions
	local reachText = Kit.text({ Name = "Value", Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 22, Font = "Body", Color = GOLD, Stroke = 2.5, LayoutOrder = 2, ZIndex = 12, Parent = head })

	-- the next step of the training ladder: a low tab whose tap area reaches down over the track
	local buy = Kit.button({ Name = "Train", Swatch = "Green", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, HEAD_Y), Size = UDim2.fromOffset(200, HEAD_H - 2), HitBelow = HIT - (HEAD_H - 2), Corner = 9, Lip = 4, ZIndex = 14, Parent = root })
	local buyText = Kit.text({ Name = "Step", Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = TEXT, Font = "Body", Stroke = 2.5, LayoutOrder = 1, ZIndex = 15, Parent = buy.content })
	local pricePill = Kit.frame({ Name = "Price", Size = UDim2.fromOffset(0, 22), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Ink, BackgroundTransparency = 0.2, LayoutOrder = 2, ZIndex = 15, Parent = buy.content })
	Kit.round(pricePill)
	Kit.padding(pricePill, 0, 0, 9, 0)
	Kit.new("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9), Parent = pricePill })
	local priceText = Kit.text({ Name = "Robux", Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = TEXT, Font = "Body", Stroke = 0, ZIndex = 16, Parent = pricePill })
	buy.button.Activated:Connect(function()
		local m = buy.button:GetAttribute("Multiplier")
		if typeof(m) == "number" then
			buyPressed:Fire(m)
		end
	end)
	-- at the cap there is nothing to buy: a gold plate, not a button
	local maxPlate = Kit.frame({ Name = "Max", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, HEAD_Y + 3), Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = GOLD, Visible = false, ZIndex = 12, Parent = card })
	Kit.round(maxPlate)
	Kit.stroke(maxPlate, 2.5)
	Kit.new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), Parent = maxPlate })
	local maxText = Kit.text({ Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = TEXT, Font = "Body", Color = Theme.Ink, Stroke = 0, ZIndex = 13, Parent = maxPlate })

	-------------------------------------------------------------------- track
	local track = Kit.frame({ Name = "Track", Position = UDim2.fromOffset(PAD, TRACK_Y), Size = UDim2.new(1, -2 * PAD, 0, TRACK_H), BackgroundColor3 = Theme.Color.Trench, ClipsDescendants = true, ZIndex = 11, Parent = card })
	Kit.corner(track, 9)
	local bands = Kit.frame({ Name = "Bands", Size = UDim2.fromScale(1, 1), ZIndex = 11, Parent = track })
	local trackEdge = Kit.frame({ Name = "Edge", Position = UDim2.fromOffset(PAD, TRACK_Y), Size = UDim2.new(1, -2 * PAD, 0, TRACK_H), ZIndex = 13, Parent = card })
	Kit.corner(trackEdge, 9)
	Kit.stroke(trackEdge, 2.5)
	-- the shovel and its dirt are drawn over the card, so they may stick out of the track
	local fx = Kit.frame({ Name = "Fx", Size = UDim2.fromScale(1, 1), ZIndex = 16, Parent = root })
	local shovel = Kit.image("icon_shovel", { Name = "Shovel", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(SHOVEL, SHOVEL), ZIndex = 16, Parent = fx })
	local stamp = Kit.frame({ Name = "Opened", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, TRACK_Y + TRACK_H / 2), Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = GOLD, Visible = false, ZIndex = 18, Parent = fx })
	Kit.corner(stamp, 10)
	Kit.stroke(stamp, 3)
	Kit.new("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14), Parent = stamp })
	local stampScale = Kit.new("UIScale", { Name = "Pop", Parent = stamp })
	local stampText = Kit.text({ Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 20, Font = "Display", Color = Theme.Ink, Stroke = 0, ZIndex = 19, Parent = stamp })

	local last: State? = nil
	local width = 456
	local minText = TEXT -- the smallest text in units that still draws 12 px (set by layout)
	local headX = 0 -- the tunnel's head in the card's units
	local kick = -1 -- Motion clock of the last smash

	local function nameLabel(parent: Instance, text: string, w: number, color: Color3)
		local size = TEXT
		while size > minText and Kit.textWidth(text, size, "Display") > w do
			size -= 1
		end
		local label = Kit.text({ Name = "Name", Text = text, Position = UDim2.fromOffset(8, 1), Size = UDim2.fromOffset(w, 20), TextSize = size, Font = "Display", Color = color, Stroke = 2.5, X = "left", ZIndex = 12, Parent = parent })
		label.TextTruncate = Enum.TextTruncate.AtEnd
	end

	local function band(name: string, x: number, w: number, color: Color3, shade: number): Frame
		local f = Kit.frame({ Name = name, Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(w, TRACK_H), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 11, Parent = bands })
		local black = Color3.new(0, 0, 0)
		Kit.gradient(f, color:Lerp(black, shade), color:Lerp(black, shade + 0.3))
		Kit.tile("stud", 20, { ImageTransparency = 0.86, ZIndex = 11, Parent = f })
		-- a few stones in the ground, placed from the level's name so they stay put between updates
		local seed = 0
		for i = 1, #name do
			seed = (seed * 31 + string.byte(name, i)) % 9973
		end
		local random = Random.new(seed + w)
		for _ = 1, math.max(2, math.floor(w / 46)) do
			local size = random:NextInteger(4, 8)
			local stone = Kit.frame({ Name = "Stone", Position = UDim2.fromOffset(random:NextInteger(6, math.max(7, w - 12)), random:NextInteger(22, TRACK_H - 9)), Size = UDim2.fromOffset(size + random:NextInteger(0, 3), size), BackgroundColor3 = color:Lerp(black, shade + random:NextNumber(0.38, 0.5)), Rotation = random:NextInteger(-25, 25), ZIndex = 11, Parent = f })
			Kit.corner(stone, 3)
		end
		if x > 0 then
			Kit.frame({ Name = "Cut", Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = Theme.Ink, ZIndex = 12, Parent = f })
		end
		return f
	end

	local function render()
		local s = last
		if not s then
			return
		end
		reachText.Text = s.reach
		-- the ladder's next step, or the cap
		local offer = s.offer
		local selling = offer ~= nil and offer.robux ~= nil
		buy.button.Visible = selling
		maxPlate.Visible = offer == nil and s.cap ~= nil
		if offer and offer.robux then
			buy.button:SetAttribute("Multiplier", offer.multiplier)
			buyText.Text = `x{offer.multiplier} TRAINING`
			priceText.Text = `{ROBUX} {offer.robux}`
			local w = Kit.textWidth(buyText.Text, TEXT, "Body") + Kit.textWidth(priceText.Text, TEXT, "Body") + 18 + 6 + 26
			buy.button.Size = UDim2.fromOffset(math.ceil(w), HIT)
		elseif s.cap then
			maxText.Text = `x{s.cap} TRAINING MAX`
		end
		-- the ground
		for _, child in bands:GetChildren() do
			child:Destroy()
		end
		local trackW = width - 2 * PAD
		local nextLevel = s.next
		local hereW = if nextLevel then math.floor(trackW * 0.52) else trackW
		local sliverW = if nextLevel and s.beyond then math.floor(trackW * 0.07) else 0
		local here = band(s.here.name, 0, hereW, s.here.color, 0.08)
		nameLabel(here, string.upper(s.here.name), hereW - 14, Color3.new(1, 1, 1))
		local reachX = math.floor(hereW * (0.14 + 0.76 * math.clamp(s.progress, 0, 1)))
		local tunnel = Kit.frame({ Name = "Tunnel", Position = UDim2.fromOffset(-12, TUNNEL_Y), Size = UDim2.fromOffset(reachX + 12, TUNNEL_H), BackgroundColor3 = Theme.Color.Trench, ZIndex = 12, Parent = here })
		Kit.corner(tunnel, 8)
		Kit.stroke(tunnel, 2)
		headX = PAD + reachX
		if nextLevel then
			local nextW = trackW - hereW - sliverW
			local locked = band(nextLevel.name, hereW, nextW, nextLevel.color, 0.42)
			nameLabel(locked, string.upper(nextLevel.name), nextW - 14, Color3.fromRGB(235, 225, 215))
			local need = Kit.frame({ Name = "Need", Position = UDim2.fromOffset(8, 19), Size = UDim2.new(1, -12, 0, 18), ZIndex = 12, Parent = locked })
			Kit.list(need, true, 4)
			Kit.image("icon_lock", { Size = UDim2.fromOffset(17, 17), LayoutOrder = 1, ZIndex = 12, Parent = need })
			Kit.image("icon_hammer", { Size = UDim2.fromOffset(17, 17), LayoutOrder = 2, ZIndex = 12, Parent = need })
			Kit.text({ Text = `{short(nextLevel.need)} MORE`, Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = TEXT, Font = "Body", Color = GOLD, Stroke = 2, LayoutOrder = 3, ZIndex = 12, Parent = need })
			if s.beyond then
				band("Beyond", hereW + nextW, sliverW, s.beyond, 0.6)
			end
		else
			Kit.text({ Name = "Deepest", Text = "DEEPEST LEVEL!", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 19), Size = UDim2.fromOffset(200, 18), TextSize = TEXT, Font = "Display", Color = GOLD, Stroke = 2.5, X = "right", ZIndex = 12, Parent = here })
		end
	end

	local function set(s: State)
		last = s
		render()
	end

	-- the shovel at the tunnel's head: it digs while training runs, and bites on every smash
	Motion.idle(root, function(t)
		local s = last
		local dig = if s and s.digging and not Motion.reduced() then math.sin(t * math.pi * 4) else 0
		local bite = math.clamp(1 - (Motion.now() - kick) / 0.16, 0, 1)
		shovel.Position = UDim2.fromOffset(headX - 2 + 3 * dig + 5 * bite, TRACK_Y + TUNNEL_Y + TUNNEL_H / 2 - 5 - 2 * math.abs(dig))
		shovel.Rotation = SHOVEL_TURN + 8 * dig + 14 * bite
	end)

	local function smash()
		kick = Motion.now()
		Motion.burst(fx, Vector2.new(headX + 8, TRACK_Y + TUNNEL_Y + 4), { count = 3, spread = 6, up = 150, side = 70, size = 7, life = 0.45, puffs = 0, zIndex = 17 })
	end

	local function opened(name: string)
		stampText.Text = `NEW LEVEL!  {string.upper(name)}`
		stamp.Visible = true
		Kit.sound("reveal")
		Motion.run(function(t)
			local grow = Motion.ease(math.clamp(t / 0.3, 0, 1), Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			local leave = Motion.ease(math.clamp((t - 2.0) / 0.14, 0, 1), Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			stampScale.Scale = if Motion.reduced() then 1 else (0.6 + 0.4 * grow) * (1 - 0.3 * leave)
			if t >= 2.14 then
				stamp.Visible = false
				return true
			end
			return false
		end, root)
	end

	local function layout(p: Device.Profile)
		local u = p.hud
		local edgePx = math.floor(10 * math.max(u, 1))
		local top = edgePx + (p.insetTop or 0)
		local area = gui.AbsoluteSize
		fit.Scale = u
		minText = math.min(TEXT, math.ceil(12.3 / u))
		if p.kind == "phone" then
			-- between the MENU button (76 units) and the coins (260 units), in the menu's row
			local left = edgePx + (76 + 16) * u
			local right = area.X - edgePx - (260 + 12) * u
			width = math.floor((right - left) / u)
			root.AnchorPoint = Vector2.zero
			root.Position = UDim2.fromOffset(left, top + 3 * u)
		elseif p.touch then
			-- tablets: over UPGRADE BOULDER on the right (SmashHud keeps that button's middle at 0.42 of the height,
			-- 64 units tall). Under the boulder card the strip would reach the DIG button; here it is a little
			-- smaller, so it stays clear of the menu row's right end
			local scale = u * 0.8
			fit.Scale = scale
			minText = math.min(TEXT, math.ceil(12.3 / scale))
			width = 474
			root.AnchorPoint = Vector2.new(1, 1)
			root.Position = UDim2.new(1, -edgePx, 0.42, -(32 + 10) * u)
		else
			-- mouse screens: under the boulder card, as wide as it (SmashHud: 440 x 136 units; lay it out first)
			width = 440
			local card = gui:FindFirstChild("SmashCard")
			local y = if card and card:IsA("GuiObject") then card.Position.Y.Offset + (136 + 10) * u else top + (108 + 136 + 10) * u
			root.AnchorPoint = Vector2.new(0.5, 0)
			root.Position = UDim2.new(0.5, 0, 0, y)
		end
		root.Size = UDim2.fromOffset(width, H)
		render()
	end

	return { root = root, set = set, layout = layout, smash = smash, opened = opened, buyPressed = buyPressed, buyButton = buy.button }
end

return DigReach
