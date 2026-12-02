--!strict
-- Dig for Animals: Gui/BiomeBanner
-- Install: StarterPlayerScripts/Client/Gui/BiomeBanner (ModuleScript)
--
-- The biome banner: the name card a player sees on entering a biome (round 17 drew a first version; round 18,
-- 2026-12-02, fits it to the reveal: Max's brief through the master chat, the world session's reveal spec
-- art/world/research/phase3/reveal_spec_v001.md and the game scripting plan, section 2.5).
--   show(index, first, info?)  first = true: the first time into a biome. The world's reveal camera dives (1.2 s),
--                              holds on the biome (1.8 s) and returns (0.9 s); this card fades in over 0.3 s when
--                              the hold starts and fades out when it ends. With reduced motion the camera cuts to
--                              the hold at once, so the card shows at once, for the hold.
--                              first = false: every later entry: a smaller card for a moment while digging goes on.
--   hide()                     ends it early (the reveal was skipped)
-- The card: the biome's slice of ground (the Index's pixel art, atlas_banners: no new upload), its name in big
-- letters, a chip in the biome's colour, how deep it lies, grass on top that follows the card's corners; the first
-- entry adds a rocking NEW BIOME! sticker and sparkles.
-- Where (the reveal spec): the hold looks at the biome's landmark, so the first card stays in the screen's top band
-- (the top bar row's free middle, clear of Roblox's own buttons), and on phones inside the centre 60% of the width.
-- It has no skip control: the reveal's Skip button lives in its own ScreenGui (bottom right) and this never reaches it.
-- Timings are data: BiomeBanner.new(gui, timing). Agreed with the scripting session (2026-12-02): dive and hold come
-- from the world's reveal data (ReplicatedStorage.WorldReveal.BiomeRevealData.params), so the card never drifts from
-- the camera shot it labels; fade and repeatSeconds come from GameConfig.Reveal (added at its S3).
-- GUI only: the camera, the trigger and the HUD hiding belong to the scripting session's BiomeRevealController
-- (it calls Hud.setHidden and DiveHud.setHidden round the reveal). Use a DeviceSafeInsets ScreenGui.
-- Status: draft, run in the UI preview place with a frozen clock; not wired in.

local GuiService = game:GetService("GuiService")

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Assets = require(script.Parent.Assets)
local Motion = require(script.Parent.Motion)

local BiomeBanner = {}

export type Timing = {
	dive: number, -- seconds from the reveal's start to the hold (the card waits this long)
	hold: number, -- seconds of the hold (the card shows this long)
	fade: number, -- seconds of its fade in
	repeatSeconds: number, -- seconds a later entry's card shows
}
export type Info = { depth: string?, name: string? } -- "38 m"; a name to show instead of Theme.Biomes'
export type BiomeBanner = {
	root: Frame,
	show: (number, boolean, Info?) -> (),
	hide: () -> (),
	layout: (Device.Profile, { GuiObject }?) -> (),
}

local WHITE = Color3.new(1, 1, 1)
local W, H = 540, 80 -- the first entry's card (design units); the later one is the same card at 0.78

function BiomeBanner.new(gui: ScreenGui, timing: Timing): BiomeBanner
	assert(timing and timing.dive and timing.hold and timing.fade and timing.repeatSeconds, "BiomeBanner.new: pass GameConfig.Reveal's dive, hold, fade and repeatSeconds")

	local root = Kit.frame({ Name = "BiomeBanner", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(W, H + 34), Visible = false, Parent = gui })
	local fit = Kit.new("UIScale", { Name = "Fit", Parent = root })
	local slide = Kit.frame({ Name = "Slide", Size = UDim2.fromScale(1, 1), Parent = root })
	local card = Kit.frame({ Name = "Card", Position = UDim2.fromOffset(0, 12), Size = UDim2.fromOffset(W, H), BackgroundColor3 = Theme.Color.BodyBottom, ZIndex = 2, Parent = slide })
	Kit.corner(card, 16)
	Kit.stroke(card, 3.5)
	-- the art fills the card (cropped to its middle band: the surface and the first layers)
	local window = Kit.frame({ Name = "Window", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Color.BodyBottom, ClipsDescendants = true, ZIndex = 2, Parent = card })
	Kit.corner(window, 16)
	local art = Kit.image("banner_BlossomValley", { Name = "Art", Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop, ZIndex = 2, Parent = window })
	art.ResampleMode = Enum.ResamplerMode.Pixelated
	Kit.corner(art, 16)
	-- a dark wash from the left and the bottom, so the name reads over any biome's art
	local wash = Kit.frame({ Name = "Wash", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Ink, ZIndex = 2, Parent = window })
	Kit.corner(wash, 16)
	Kit.new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(0.6, 0.5), NumberSequenceKeypoint.new(1, 0.75) }), Parent = wash })
	Kit.grassTop(card, { radius = 16, band = 9, z = 4, fringe = 10 })
	local chip = Kit.frame({ Name = "Chip", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 18, 0.5, 4), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = WHITE, ZIndex = 4, Parent = card })
	Kit.corner(chip, 7)
	Kit.stroke(chip, 2.5)
	-- the name: Luckiest Guy, nudged down by Kit.DisplayLift so it sits in the card's middle
	local nameText = Kit.text({ Name = "Name", Text = "", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 56, 0.5, 4 + math.floor(42 * Kit.DisplayLift + 0.5)), Size = UDim2.new(1, -206, 0, 48), TextSize = 42, Font = "Display", Stroke = 3.5, X = "left", ZIndex = 4, Parent = card })
	-- 24 units: 13.1 px at the smallest card scale (0.546, a later entry on the Galaxy A16; 22 drew 12.0)
	local depthText = Kit.text({ Name = "Depth", Text = "", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 4), Size = UDim2.fromOffset(140, 32), TextSize = 24, Font = "Body", Stroke = 2.5, X = "right", ZIndex = 4, Parent = card })
	-- 22 units: 12.6 px at the smallest phone's card scale (0.574)
	local tag = Kit.tag({ Text = "NEW BIOME!", Swatch = "Yellow", Position = UDim2.fromOffset(88, 10), Rotation = -7, TextSize = 22, Height = 32, ZIndex = 8, Parent = slide })
	local tagPop = Kit.new("UIScale", { Name = "Pop", Parent = tag })
	Kit.rock(tag, 5, 1.4)
	local sparkles = {}
	for i, at in { Vector2.new(-0.42, 0.1), Vector2.new(0.4, 0.05), Vector2.new(-0.2, 1.0), Vector2.new(0.3, 1.05) } do
		sparkles[i] = Kit.image("decor_sparkle", { Name = "Sparkle", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5 + at.X, 0, 0, 12 + H * at.Y), Size = UDim2.fromOffset(24, 24), ImageTransparency = 1, ZIndex = 9, Parent = slide })
	end

	-------------------------------------------------------------------- fading the whole card
	-- every drawn piece's own transparency is kept, then raised toward 1 by `alpha` (1 = shown)
	local base: { [Instance]: { [string]: number } } = {}
	local function remember()
		for _, d in root:GetDescendants() do
			if base[d] == nil then
				local t: { [string]: number } = {}
				if d:IsA("GuiObject") then
					t.BackgroundTransparency = d.BackgroundTransparency
				end
				if d:IsA("ImageLabel") then
					t.ImageTransparency = d.ImageTransparency
				end
				if d:IsA("TextLabel") then
					t.TextTransparency = d.TextTransparency
				end
				if d:IsA("UIStroke") then
					t.Transparency = d.Transparency
				end
				base[d] = t
			end
		end
	end
	local alpha = 1
	local function setAlpha(a: number)
		alpha = a
		for d, t in base do
			if d.Parent ~= nil and not (d:IsA("ImageLabel") and d.Name == "Sparkle") then
				for prop, value in t do
					(d :: any)[prop] = 1 - (1 - value) * a
				end
			end
		end
	end
	remember()

	-------------------------------------------------------------------- motion
	local intent = 0
	local first = true

	local function hide()
		intent += 1
		local mine = intent
		if not root.Visible then
			return
		end
		if Motion.reduced() then
			root.Visible = false
			setAlpha(1)
			return
		end
		local a0 = alpha
		Motion.run(function(t)
			if intent ~= mine then
				return true
			end
			local a = math.clamp(t / 0.2, 0, 1)
			setAlpha(a0 * (1 - a))
			slide.Position = UDim2.fromOffset(0, -8 * a)
			if a >= 1 then
				root.Visible = false
				slide.Position = UDim2.new()
				setAlpha(1)
				return true
			end
			return false
		end, root)
	end

	local placeCard: () -> () = function() end

	local function show(index: number, isFirst: boolean, info: Info?)
		local b = Theme.Biomes[index]
		if not b then
			return
		end
		intent += 1
		local mine = intent
		first = isFirst
		Assets.Apply(art, "banner_" .. b.id)
		nameText.Text = string.upper(if info and info.name then info.name else b.name)
		-- a long name gets smaller type (never under 26 units), so it stays on one line
		local room = W - 206
		local size = 42
		while size > 26 and Kit.textWidth(nameText.Text, size, "Display") > room do
			size -= 1
		end
		nameText.TextSize = size
		nameText.Position = UDim2.new(0, 56, 0.5, 4 + math.floor(size * Kit.DisplayLift + 0.5))
		local depth = info and info.depth
		depthText.Text = if depth then (if isFirst then `{depth} DOWN` else depth) else ""
		chip.BackgroundColor3 = b.chip
		tag.Visible = isFirst
		root.Visible = true
		placeCard()
		remember()
		local reduced = Motion.reduced()
		-- first entry: wait for the hold (no wait with reduced motion: the camera cuts straight to it)
		local delay = if isFirst and not reduced then timing.dive else 0
		local stay = if isFirst then timing.hold else timing.repeatSeconds
		local fadeIn = if isFirst then timing.fade else 0.2
		setAlpha(0)
		Motion.run(function(t)
			if intent ~= mine then
				return true
			end
			local u = t - delay
			if u < 0 then
				setAlpha(0)
				return false
			end
			local a = math.clamp(u / math.max(fadeIn, 0.01), 0, 1)
			setAlpha(Motion.ease(a, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
			if not reduced then
				-- a small drop as it fades in, the sticker pops after it
				slide.Position = UDim2.fromOffset(0, -10 * (1 - Motion.ease(a, Enum.EasingStyle.Back, Enum.EasingDirection.Out)))
				tagPop.Scale = Motion.ease((u - fadeIn * 0.6) / 0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			else
				slide.Position = UDim2.new()
				tagPop.Scale = 1
			end
			for i, sp in sparkles do
				local w = ((u - 0.2 + i * 0.31) % 1.2) / 0.55
				if isFirst and not reduced and u > 0.2 and w < 1 then
					local hump = Motion.hump(w)
					sp.ImageTransparency = 1 - hump * alpha
					sp.Size = UDim2.fromOffset(8 + 22 * hump, 8 + 22 * hump)
					sp.Rotation = w * 90
				else
					sp.ImageTransparency = 1
				end
			end
			if u >= stay then
				hide()
				return true
			end
			return false
		end, root)
	end

	-------------------------------------------------------------------- layout
	-- First entry: the top band. The card sits in the top bar row's free middle (clear of Roblox's own buttons on
	-- the left: GuiService.TopbarInset, else their default 170 px), and on phones inside the centre 60% of the width.
	-- Later entries: the same card at 0.78, under the top bar, inside the centre 60% on phones and left of what sits
	-- on the screen's right half there (`avoid`: the coin card); on bigger screens centred under every HUD frame it
	-- would overlap (`avoid`: the dig bar, the cage strip, the stats).
	local lastProfile: Device.Profile? = nil
	local lastAvoid: { GuiObject }? = nil
	placeCard = function()
		local p = lastProfile
		if not p then
			return
		end
		local area = gui.AbsoluteSize
		local origin = gui.AbsolutePosition
		local u = p.hud
		local centre = area.X / 2
		if first then
			local free = GuiService.TopbarInset
			local leftLimit = if free.Width > 0 then free.Min.X - origin.X else 170
			local maxW = 2 * (centre - leftLimit - 8)
			if p.kind == "phone" then
				maxW = math.min(maxW, area.X * 0.6)
			end
			fit.Scale = math.min(u * 1.05, maxW / W)
			root.Position = UDim2.fromOffset(centre, 4)
			return
		end
		local shown: { GuiObject } = {}
		for _, g in lastAvoid or {} do
			if g.Visible and g.AbsoluteSize.X > 0 and g:IsDescendantOf(game) then
				table.insert(shown, g)
			end
		end
		local top = (p.insetTop or 0) + 8
		if p.kind == "phone" then
			local left, right = area.X * 0.2, area.X * 0.8
			local y = top
			for _, g in shown do
				local gx = g.AbsolutePosition.X - origin.X
				if gx + g.AbsoluteSize.X / 2 > centre then
					right = math.min(right, gx - 12)
				end
			end
			fit.Scale = math.min(u * 0.78, (right - left) / W)
			-- under the top bar and the hint line at the top left
			root.Position = UDim2.fromOffset((left + right) / 2, y + 40 * u)
			return
		end
		fit.Scale = u * 0.78
		local w = W * fit.Scale
		local x0, x1 = centre - w / 2, centre + w / 2
		local yTop = top
		for _, g in shown do
			local gx = g.AbsolutePosition.X - origin.X
			if gx < x1 and gx + g.AbsoluteSize.X > x0 then
				yTop = math.max(yTop, g.AbsolutePosition.Y - origin.Y + g.AbsoluteSize.Y + 12)
			end
		end
		root.Position = UDim2.fromOffset(centre, yTop)
	end

	return {
		root = root,
		show = show,
		hide = hide,
		layout = function(p: Device.Profile, avoid: { GuiObject }?)
			lastProfile, lastAvoid = p, avoid
			placeCard()
		end,
	}
end

return BiomeBanner
