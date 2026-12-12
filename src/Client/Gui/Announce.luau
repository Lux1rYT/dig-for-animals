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
--   sky           round 27: a sky event starts (GameConfig.SkyEvents: two a day, 3 minutes each, one mutation 4
--                 times as likely): "Golden animals x4 for" / GOLDEN HOUR! in the mutation's colour, with how long
--                 it lasts; the event's picture on a burst in that colour (Rainbow runs in the rainbow). The first
--                 line is the longest wording that fits the banner ("Sky event!" in front when there is room),
--                 never cut with "..."
-- The banner drops over the depth gauge, the place eyes go for news: on phones it sits in Roblox's top bar
-- row, where it covers no button (Hud.coverGauge hides the gauge under it). One at a time, 5 s each; while
-- you dig (hold(true)) they wait, because the dig bar's lantern lives in that place. Renders what push() is
-- given; the server decides who and what is announced. Not wired into the game yet.
-- Round 27: a sky event is pushed by each client itself when Sky.Changed shows a new event (every server and client
-- works out the same sky from the server time), so everyone in the server sees it without a remote. A new event: its
-- key (event.id .. event.startsAt) was not pushed before, and it started at most about 10 s ago (Sky.Start's first
-- heartbeat fires Changed with an event already running: a player who joins mid-event, or a DevTools SkyOffset jump,
-- gets no banner; the HUD's sky pill already shows the event). The item carries expires (os.clock() + 30): one that
-- waits longer in the queue (hold(true) through a throw, other banners first) is dropped unshown. A sky item with no
-- event is ignored.

local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Assets = require(script.Parent.Assets)

local Announce = {}

-- round 27: the sky event that has just started (Sky.state().event, its mutation's name and colour from
-- GameConfig.Mutations)
export type SkyEvent = {
	id: string, -- GameConfig.SkyEvents.events' id: the picture is "sky_" .. id ("sky_GoldenHour" while it is not drawn)
	name: string, -- "Golden Hour"
	mutation: string, -- the mutation's name: "Golden"
	color: Color3, -- GameConfig.Mutations' colour, made a Color3 (Color3.fromRGB(table.unpack(row.color))): any other
	-- value (the config's { r, g, b } as it is) draws in the coin colour
	boost: number?, -- GameConfig.SkyEvents.boost: 4 (4 when nil, as on the HUD's sky pill)
}
export type Item = {
	kind: string, -- "find" | "breakthrough" | "rush" | "sky" (round 27)
	player: string?, -- find and breakthrough
	animal: { id: string, name: string, rarity: string }?, -- find
	oneIn: string?, -- find: "1 in 24K"
	tag: string?, -- find, round 25 (D3): the catch's luck tag ("IMPOSSIBLE!", Den.RareCatch's tag); hangs under the banner
	tagLevel: number?, -- its index in GameConfig.Roll.tags (its colour); nil: by the default four texts
	biome: { name: string, chip: Color3 }?, -- breakthrough
	depth: string?, -- breakthrough: "1,240 m"
	lasts: string?, -- rush: "3 min"; round 27: sky too (the event's length)
	event: SkyEvent?, -- sky, round 27: the event that has just started (a sky item without it is ignored)
	expires: number?, -- round 27: os.clock() after which the item, if it still waits in the queue, is dropped unshown (a
	-- sky event: os.clock() + 30; later than that it is no news, and its "3 min" would be wrong); nil: it waits
}
export type Announce = {
	push: (Item) -> (), -- round 27: a sky item without its event is ignored
	show: (Item?) -> (), -- show one at once, no motion (the preview); nil hides (round 27: so does a sky item without its event)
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
	-- round 27: a Rainbow sky event's burst turns in the rainbow
	local burstGradient = Kit.new("UIGradient", { Name = "Special", Enabled = false, Parent = burst })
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

	local luckTag: Frame? = nil
	local queue: { Item } = {}
	local held = false
	local running = false
	local current: Item? = nil -- round 27: the item painted last (layout() fits a sky event's lines to a new width)

	-- round 27: a sky event's first line, the longest wording that fits `room` units at 18 (never cut with "..."): with
	-- "Sky event!" in front, then without it, then without "animals". "x4" is in the Body font like the whole line
	-- (LuckiestGuy draws "X4"). Measured from the fonts: with "3 min" at the right the 400-unit banner leaves 261 units,
	-- so "Sky event!" fits for no mutation (Lava, the shortest, 267) and the second wording for every one (Diamond, the
	-- longest, 204); with no time at the right (314 units) the first wording fits for all
	local function skyLine(mutation: string, boost: number?, lasts: boolean, room: number): string
		local times = `x{boost or 4}`
		local tail = if lasts then " for" else ""
		for _, line in { `Sky event! {mutation} animals {times}{tail}`, `{mutation} animals {times}{tail}`, `{mutation} {times}{tail}` } do
			if Kit.textWidth(line, 18, "Body") <= room then
				return line
			end
		end
		return `{mutation} {times}`
	end

	local function paint(item: Item)
		local accent: Color3
		local secret = false
		local special: ColorSequence? = nil
		local sky: SkyEvent? = nil -- round 27
		current = item
		what.TextSize = 22
		what.Size = UDim2.new(1, -76, 0, 28) -- round 27: a Rainbow sky event's headline is as wide as its words (below)
		if luckTag then
			luckTag:Destroy()
			luckTag = nil
		end
		if item.kind == "rush" and item.biome then
			-- gold, with a paw (a den) on a gold disc: what the event does, in the brief's words
			accent = Theme.Color.Coin
			who.Text = "Gold Rush! Dens glow gold in"
			what.Text = `{string.upper(item.biome.name)}!`
			extra.Text = item.lasts or ""
			Assets.Apply(picture, "icon_paw")
			picture.Rotation = -10
			burst.Visible = true
		elseif item.kind == "sky" and item.event then
			-- round 27: a sky event starts: its name as the headline ("GOLDEN HOUR!", 22 units, down to 18 for a long
			-- name; the longest, METEOR SHOWER!, is 172 of the 322 there), how long it lasts, its picture on the burst.
			-- The first line and the colours follow below, once the extra's width is known
			-- The fields are checked (the controllers require this module as any: no type check sees what they pass,
			-- and an error here would stop the queue): a colour that is not a Color3 (the config's { r, g, b } as it is)
			-- draws in the coin colour, a missing mutation reads "Mutated", a missing name "SKY EVENT!", a missing id
			-- shows sky_GoldenHour
			local raw = item.event :: any
			local e: SkyEvent = {
				id = if type(raw.id) == "string" then raw.id else "GoldenHour",
				name = if type(raw.name) == "string" and raw.name ~= "" then raw.name else "Sky event",
				mutation = if type(raw.mutation) == "string" and raw.mutation ~= "" then raw.mutation else "Mutated",
				color = if typeof(raw.color) == "Color3" then raw.color else Theme.Color.Coin,
				boost = if type(raw.boost) == "number" then raw.boost else nil,
			}
			sky = e
			accent = Kit.mutationText(e.color)
			who.Text = ""
			local headline = `{string.upper(e.name)}!`
			local size = 22
			while size > 18 and Kit.textWidth(headline, size, "Display") > holder.Size.X.Offset - 78 do
				size -= 1
			end
			what.TextSize = size
			what.Text = headline
			local lasts = item.lasts
			extra.Text = if type(lasts) == "string" then lasts else ""
			Assets.Apply(picture, if Assets.Has("sky_" .. e.id) then "sky_" .. e.id else "sky_GoldenHour")
			picture.Rotation = 0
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
			special = Theme.RarityEdge[a.rarity]
			accent = Theme.Rarity[a.rarity] or Theme.Rarity.Mythic
			who.Text = `{item.player or ""} found a`
			-- round 25 (D3): a rare catch's name carries its size and mutation ("TITAN RAINBOW ALBINO CROCODILE"): the
			-- headline steps down to 18 units, then leaves the rarity word out (the colours still say it)
			local headline = `{string.upper(a.rarity)} {string.upper(a.name)}!`
			local size = 22
			while size > 18 and Kit.textWidth(headline, size, "Display") > W - 78 do
				size -= 1
			end
			if Kit.textWidth(headline, size, "Display") > W - 78 then
				headline = `{string.upper(a.name)}!`
			end
			what.TextSize = size
			what.Text = headline
			-- "found an UNCOMMON MOLE!", "found an EPIC ...": an before a vowel (the headline's first letter; "a UNICORN")
			if string.find(headline, "^[AEIOU]") and not string.find(headline, "^UNI") then
				who.Text = `{item.player or ""} found an`
			end
			extra.Text = item.oneIn or ""
			if item.tag and item.tag ~= "" then
				-- the luck tag hangs from the banner's lower left, under the picture (on the right it reached the
				-- phone HUD's coin sign)
				luckTag = Kit.luckTag({ Text = item.tag, Level = item.tagLevel, AnchorPoint = Vector2.new(0, 0), Position = UDim2.new(0, 52, 1, -4), Rotation = -3, TextSize = 18, Height = 30, Parent = slide, ZIndex = 23 })
			end
			Assets.Apply(picture, "animal_" .. a.id)
			picture.Rotation = 0
			burst.Visible = true
		end
		-- Secret's own colour is near black: its name and edge run in a rainbow instead
		local tint = accent:Lerp(Color3.new(1, 1, 1), 0.3)
		what.TextColor3 = if secret then Color3.new(1, 1, 1) else tint
		whatGradient.Enabled = secret
		whatGradient.Color = RAINBOW
		-- round 25: Divine's and Celestial's own edges beside Secret's rainbow (Theme.RarityEdge)
		edge.Color = if secret or special then Color3.new(1, 1, 1) else accent:Lerp(Color3.new(1, 1, 1), 0.15)
		edgeGradient.Enabled = secret or special ~= nil
		edgeGradient.Color = if secret then RAINBOW else (special or RAINBOW)
		-- round 25: the odds line is as wide as its text ("1 in 104T" passed the old 84 units); the first line gets the rest
		local extraW = if extra.Text == "" then 0 else math.ceil(Kit.textWidth(extra.Text, 18, "Body")) + 6
		extra.Size = UDim2.fromOffset(extraW, 22)
		who.Size = UDim2.new(1, -(64 + extraW + 20), 0, 22)
		burst.ImageColor3 = if secret then Color3.fromRGB(255, 240, 160) else accent
		discGradient.Color = ColorSequence.new(accent:Lerp(Color3.new(1, 1, 1), 0.45), if secret then Color3.fromRGB(70, 60, 90) else accent)
		-- round 27: a sky event in its mutation's colour: the headline, the edge and the burst as text on the dark plate
		-- (Kit.mutationText: Shadow's dark purple stays visible), the disc's gradient in the colour itself; a mutation
		-- drawn in a gradient (Theme.MutationGradients: Rainbow) runs it over the headline, the edge, the burst and the disc
		local skyGradient = if sky then Theme.MutationGradients[string.upper(sky.mutation)] else nil
		burstGradient.Enabled = skyGradient ~= nil
		if sky then
			local white = Color3.new(1, 1, 1)
			what.TextColor3 = if skyGradient then white else accent
			whatGradient.Enabled = skyGradient ~= nil
			whatGradient.Color = skyGradient or RAINBOW
			if skyGradient then
				-- a gradient spans its whole label: the headline is as wide as its words, so the whole rainbow runs over
				-- them (in the full 324-unit line RAINBOW SKY! showed only red to yellow), as SkyBanner sizes its name
				local words = math.ceil(Kit.textWidth(what.Text, what.TextSize, "Display")) + 4
				what.Size = UDim2.fromOffset(math.min(words, holder.Size.X.Offset - 76), 28)
			end
			edge.Color = if skyGradient then white else accent
			edgeGradient.Enabled = skyGradient ~= nil
			edgeGradient.Color = skyGradient or RAINBOW
			burst.ImageColor3 = if skyGradient then white else accent
			burstGradient.Color = skyGradient or RAINBOW
			discGradient.Color = skyGradient or ColorSequence.new(sky.color:Lerp(white, 0.45), sky.color)
			-- the first line's room: the banner's width in units (layout() caps it on phones) less the picture, the extra
			-- and their gaps, and 2 for the text's ink stroke
			who.Text = skyLine(sky.mutation, sky.boost, extra.Text ~= "", holder.Size.X.Offset - (64 + extraW + 20) - 2)
		end
	end

	local function show(item: Item?)
		-- round 27: a sky item without its event has nothing to show (it fell through to a find with no animal: " found a
		-- MYTHIC PHOENIX!"), so it hides like nil
		if not item or (item.kind == "sky" and type(item.event) ~= "table") then
			holder.Visible = false
			shown:Fire(false)
			return
		end
		paint(item)
		slide.Position = UDim2.new()
		holder.Visible = true
		Kit.sound("banner") -- launch: the banner's drop-in (the "banner" slot; the game's player picks the take)
		shown:Fire(true)
	end

	local function nextOne()
		if running or held or #queue == 0 then
			return
		end
		-- round 27: an item that waited past its expires (a sky event behind a throw or other banners) is dropped unshown
		local item: Item? = nil
		while #queue > 0 and not item do
			local first = table.remove(queue, 1) :: Item
			local expires = first.expires
			if not expires or os.clock() < expires then
				item = first
			end
		end
		if not item then
			return
		end
		running = true
		-- round 27: an item that cannot be painted (the controllers require this module as any) is skipped with a warning:
		-- an error here left running set for good, and no banner showed again
		local painted, err = pcall(paint, item)
		if not painted then
			warn(`[Announce] an announcement could not be shown, skipped: {err}`)
			running = false
			nextOne()
			return
		end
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
		-- round 27: the banner's width may have changed: a sky event's first line and headline are fitted to it again
		if current and current.kind == "sky" and holder.Visible then
			paint(current)
		end
	end

	return {
		push = function(item: Item)
			-- round 27: a sky item without its event is ignored (it fell through to a find with no animal: " found a
			-- MYTHIC PHOENIX!"; Sky.Changed also fires when an event ends, with no event)
			if item.kind == "sky" and type(item.event) ~= "table" then
				return
			end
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
