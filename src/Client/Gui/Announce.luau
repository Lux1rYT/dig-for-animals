--!strict
-- Dig for Animals: Gui/Announce
-- Install: StarterPlayerScripts/Client/Gui/Announce (ModuleScript)
--
-- Breakthrough announcements (draft, round 9, 2026-12-02). Max's brief: "Breakthrough announcements when
-- anyone reaches a new layer for the first time, or finds a Mythic or higher animal." Two kinds, for everyone
-- in the server:
--   find          "BunnyBoss2015 found a" / MYTHIC PHOENIX! with its odds, the portrait on a turning burst;
--                 a Secret's name runs in a rainbow (Secret's own colour is near black)
--   breakthrough  "BunnyBoss2015 reached" / GLOW CIRCUIT! in that biome's colour, with the depth
--   rush          the brief's server event "Gold Rush" (one layer's dens all glow gold for 3 minutes):
--                 "Gold Rush! Dens glow gold in" / CRYSTAL FALLS! in gold, with how long it lasts
-- The banner drops over the depth gauge, the place eyes go for news: on phones it sits in Roblox's top bar
-- row, where it covers no button (Hud.coverGauge hides the gauge under it). One at a time, 5 s each; while
-- you dig (hold(true)) they wait, because the dig bar's lantern lives in that place. Renders what push() is
-- given; the server decides who and what is announced. Not wired into the game yet.

local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Assets = require(script.Parent.Assets)

local Announce = {}

export type Item = {
	kind: string, -- "find" | "breakthrough" | "rush"
	player: string?, -- find and breakthrough
	animal: { id: string, name: string, rarity: string }?, -- find
	oneIn: string?, -- find: "1 in 24K"
	biome: { name: string, chip: Color3 }?, -- breakthrough
	depth: string?, -- breakthrough: "1,240 m"
	lasts: string?, -- rush: "3 min"
}
export type Announce = {
	push: (Item) -> (),
	show: (Item?) -> (), -- show one at once, no motion (the preview); nil hides
	hold: (boolean) -> (),
	layout: (Device.Profile) -> (),
	shown: BindableEvent, -- Fire(true) when a banner comes, Fire(false) when it goes (Hud.coverGauge)
}

local W, H = 400, 56
local SECONDS = 5
local RAINBOW = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 90, 90)),
	ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 190, 60)),
	ColorSequenceKeypoint.new(0.4, Color3.fromRGB(120, 230, 90)),
	ColorSequenceKeypoint.new(0.6, Color3.fromRGB(80, 200, 255)),
	ColorSequenceKeypoint.new(0.8, Color3.fromRGB(170, 110, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 110, 200)),
})

function Announce.new(gui: ScreenGui, topRow: GuiObject?): Announce
	local shown = Instance.new("BindableEvent")
	local holder = Kit.frame({ Name = "Announce", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(W, H), ClipsDescendants = false, Visible = false, ZIndex = 20, Parent = gui })
	local fit = Kit.new("UIScale", { Name = "Fit", Parent = holder })
	local slide = Kit.frame({ Name = "Slide", Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = holder })
	local plate = Kit.frame({ Name = "Plate", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 20, Parent = slide })
	Kit.corner(plate, 16)
	local edge = Kit.stroke(plate, 3)
	local edgeGradient = Kit.new("UIGradient", { Enabled = false, Parent = edge })
	Kit.gradient(plate, Theme.Color.BodyTop, Theme.Color.BodyBottom)
	local studs = Kit.tile("stud", 22, { ImageTransparency = 0.88, ZIndex = 20, Parent = plate })
	Kit.corner(studs, 16)

	-- the picture: the animal on a turning burst, or a shovel on the biome's colour
	local burst = Kit.image("sunburst", { Name = "Burst", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(30, H / 2), Size = UDim2.fromOffset(110, 110), ImageTransparency = 0.35, ZIndex = 20, Parent = slide })
	Kit.spin(burst, 40)
	local disc = Kit.frame({ Name = "Disc", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(30, H / 2), Size = UDim2.fromOffset(52, 52), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 21, Parent = slide })
	Kit.round(disc)
	Kit.stroke(disc, 2.5)
	local discGradient = Kit.gradient(disc, Color3.new(1, 1, 1), Color3.new(1, 1, 1))
	local picture = Kit.image("animal_Phoenix", { Name = "Picture", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.2, 1.2), ZIndex = 22, Parent = disc })

	-- the words: who, and what (18 and 21 units: 12.6 and 14.7 px in the smallest phone's top row)
	local who = Kit.text({ Name = "Who", Text = "", Position = UDim2.fromOffset(64, 4), Size = UDim2.new(1, -150, 0, 22), TextSize = 18, Font = "Body", Stroke = 2, X = "left", ZIndex = 22, Parent = slide })
	local extra = Kit.text({ Name = "Extra", Text = "", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 4), Size = UDim2.fromOffset(84, 22), TextSize = 18, Font = "Body", Color = Theme.Color.Coin, Stroke = 2, X = "right", ZIndex = 22, Parent = slide })
	-- the headline: one fixed size, never shrunk to fit (TextScaled drew "GLOW CIRCUIT!" smaller than the line
	-- above it on the iPad capture); a name too long for the plate is cut with "..."
	local what = Kit.text({ Name = "What", Text = "", Position = UDim2.fromOffset(64, 25), Size = UDim2.new(1, -76, 0, 28), TextSize = 22, Font = "Display", Stroke = 2.5, X = "left", ZIndex = 22, Parent = slide })
	what.TextTruncate = Enum.TextTruncate.AtEnd
	local whatGradient = Kit.new("UIGradient", { Enabled = false, Parent = what })

	local queue: { Item } = {}
	local held = false
	local running = false

	local function paint(item: Item)
		local accent: Color3
		local secret = false
		if item.kind == "rush" and item.biome then
			-- gold, with a paw (a den) on a gold disc: what the event does, in the brief's words
			accent = Theme.Color.Coin
			who.Text = "Gold Rush! Dens glow gold in"
			what.Text = `{string.upper(item.biome.name)}!`
			extra.Text = item.lasts or ""
			Assets.Apply(picture, "icon_paw")
			picture.Rotation = -10
			burst.Visible = true
		elseif item.kind == "breakthrough" and item.biome then
			accent = item.biome.chip
			who.Text = `{item.player or ""} reached`
			what.Text = `{string.upper(item.biome.name)}!`
			extra.Text = item.depth or ""
			Assets.Apply(picture, "shovel_FieldSpade")
			picture.Rotation = 0 -- round 16: the long shovels' renders already lean
			burst.Visible = false
		else
			local a = item.animal or { id = "Phoenix", name = "Phoenix", rarity = "Mythic" }
			secret = a.rarity == "Secret"
			accent = Theme.Rarity[a.rarity] or Theme.Rarity.Mythic
			who.Text = `{item.player or ""} found a`
			what.Text = `{string.upper(a.rarity)} {string.upper(a.name)}!`
			extra.Text = item.oneIn or ""
			Assets.Apply(picture, "animal_" .. a.id)
			picture.Rotation = 0
			burst.Visible = true
		end
		-- Secret's own colour is near black: its name and edge run in a rainbow instead
		local tint = accent:Lerp(Color3.new(1, 1, 1), 0.3)
		what.TextColor3 = if secret then Color3.new(1, 1, 1) else tint
		whatGradient.Enabled = secret
		whatGradient.Color = RAINBOW
		edge.Color = if secret then Color3.new(1, 1, 1) else accent:Lerp(Color3.new(1, 1, 1), 0.15)
		edgeGradient.Enabled = secret
		edgeGradient.Color = RAINBOW
		burst.ImageColor3 = if secret then Color3.fromRGB(255, 240, 160) else accent
		discGradient.Color = ColorSequence.new(accent:Lerp(Color3.new(1, 1, 1), 0.45), if secret then Color3.fromRGB(70, 60, 90) else accent)
	end

	local function show(item: Item?)
		if not item then
			holder.Visible = false
			shown:Fire(false)
			return
		end
		paint(item)
		slide.Position = UDim2.new()
		holder.Visible = true
		shown:Fire(true)
	end

	local function nextOne()
		if running or held or #queue == 0 then
			return
		end
		running = true
		local item = table.remove(queue, 1) :: Item
		paint(item)
		slide.Position = UDim2.fromOffset(0, -90)
		holder.Visible = true
		shown:Fire(true)
		TweenService:Create(slide, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new() }):Play()
		task.delay(SECONDS, function()
			local away = TweenService:Create(slide, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromOffset(0, -90) })
			away:Play()
			away.Completed:Wait()
			holder.Visible = false
			shown:Fire(false)
			running = false
			nextOne()
		end)
	end

	local function layout(p: Device.Profile)
		local u = p.hud
		local phone = p.kind == "phone"
		if phone and topRow then
			-- in the top bar row, over the depth gauge, capped to the row's height, and as wide as the room
			-- left of the daily gift (centred in the whole row it covered the gift on the iPhone 7 capture);
			-- the gift's place is Hud's: edge + (64 + 14) x its fit from the row's right end
			local rowH, rowW = topRow.AbsoluteSize.Y, topRow.AbsoluteSize.X
			local rowFit = math.min(u, (rowH - 2) / H)
			local gearFit = math.min(u, (rowH - 2) / 64)
			local edgePx = math.floor(10 * math.max(u, 1))
			local giftLeft = rowW - (edgePx + (64 + 14) * gearFit) - 64 * gearFit
			local room = giftLeft - 16
			holder.Parent = topRow
			holder.Size = UDim2.fromOffset(math.min(W, math.floor(room / rowFit)), H)
			holder.Position = UDim2.new(0, 8 + room / 2, 0.5, 0)
			fit.Scale = rowFit
		else
			-- over the depth gauge at the top centre (92 units tall at the HUD scale)
			local edgePx = math.floor(10 * math.max(u, 1))
			-- over the depth gauge, centred, as big as the room between the coin card and the gear allows (at 1.1x
			-- it still ran 60 px over the coin card on the iPad; found by round 12's full HUD check). Hud's places:
			-- the stats card at edge + 10u, 260 wide, its tape about 14 more; the gear 64 wide at the right edge
			local area = gui.AbsoluteSize
			local statsRight = edgePx + 284 * u
			local gearLeft = area.X - edgePx - 64 * u
			local centre = area.X / 2
			local half = math.min(centre - statsRight - 8, gearLeft - 8 - centre)
			holder.Parent = gui
			holder.Size = UDim2.fromOffset(W, H)
			holder.Position = UDim2.new(0.5, 0, 0, edgePx + (p.insetTop or 0) + 46 * u)
			fit.Scale = math.min(u * 1.1, 2 * half / W)
		end
	end

	return {
		push = function(item: Item)
			table.insert(queue, item)
			nextOne()
		end,
		show = show,
		hold = function(on: boolean)
			held = on
			if not on then
				nextOne()
			end
		end,
		layout = layout,
		shown = shown,
	}
end

return Announce
