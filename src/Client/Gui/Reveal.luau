--!strict
-- Dig for Animals: Gui/Reveal
-- Install: StarterPlayerScripts/Client/Gui/Reveal (ModuleScript)
--
-- The reward moment (round 13, 2026-12-02): something comes out of the ground. A dirt mound in
-- the middle of the screen bursts, the reward flies up out of it and lands on turning rays with
-- sparkles round it; a headline ("YOU DUG UP!", "UNLOCKED!") pops over it, its name on a wooden
-- sign under it, and "TAP TO CONTINUE" fades in. Tapping anywhere sends `continue`.
-- For rewards the server has already given (a daily reward, a quest, a code, a bought pass): the
-- show starts after the grant, never before it (robloxdev-reward-moments: server first, show
-- second). Never for paid random items: their result is shown by the roll's own screen.
-- From Max's reference videos (a reward popping up on rays with TAP TO CONTINUE): the convention
-- only. Timing: the whole entrance is 0.9 s; under Reduced Motion everything simply appears.
-- Status: draft, run in the UI preview place with a frozen clock; not wired into the game.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Assets = require(script.Parent.Assets)
local Motion = require(script.Parent.Motion)

local Reveal = {}

export type Opts = {
	headline: string, -- "YOU DUG UP!"
	name: string, -- "GOLDEN TRUFFLE"
	icon: string, -- an Assets name
	count: string?, -- "x3"
	note: string?, -- one line under the name ("From your daily reward")
	color: Color3?, -- the rays and glow (gold when nil)
	gems: boolean?, -- big rewards: gems burst out of the mound with the dirt
	-- round 13, part 2: after TAP TO CONTINUE the reward flies to its counter on the HUD
	collect: { target: GuiObject, image: string, count: number?, onLand: ((number, number) -> ())? }?,
}
export type Reveal = {
	root: Frame,
	show: (Opts) -> (),
	hide: () -> (),
	layout: (Device.Profile) -> (),
	continue: BindableEvent,
	tap: TextButton,
}

local W, H = 640, 460

function Reveal.new(gui: ScreenGui): Reveal
	local continue = Instance.new("BindableEvent")
	local tap = Kit.new("TextButton", { Name = "Reveal", Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(10, 6, 4), BackgroundTransparency = 0.4, Size = UDim2.fromScale(1, 1), Visible = false, Parent = gui })
	local stage = Kit.frame({ Name = "Stage", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W, H), ZIndex = 2, Parent = tap })
	local fit = Kit.new("UIScale", { Name = "Fit", Parent = stage })
	local CY = 176 -- the reward's centre (it lands on top of the mound)

	local rays = Kit.image("sunburst", { Name = "Rays", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(W / 2, CY), Size = UDim2.fromOffset(620, 620), ImageColor3 = Theme.Color.Coin, ImageTransparency = 0.3, ZIndex = 2, Parent = stage })
	local glow = Kit.image("glow", { Name = "Glow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(W / 2, CY), Size = UDim2.fromOffset(330, 330), ImageColor3 = Theme.Color.Coin, ImageTransparency = 0.25, ZIndex = 3, Parent = stage })
	local mound = Kit.image("decor_pile", { Name = "Mound", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromOffset(W / 2, CY + 166), Size = UDim2.fromOffset(250, 118), ZIndex = 6, Parent = stage })
	local moundPop = Kit.new("UIScale", { Name = "Pop", Parent = mound })
	local item = Kit.image("snack_GoldenTruffle", { Name = "Item", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(W / 2, CY), Size = UDim2.fromOffset(176, 176), ZIndex = 7, Parent = stage })
	local itemPop = Kit.new("UIScale", { Name = "Pop", Parent = item })
	local count = Kit.text({ Name = "Count", Text = "", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromOffset(W / 2 + 58, CY + 86), Size = UDim2.fromOffset(120, 50), TextSize = 46, Font = "Display", Stroke = 4, X = "left", ZIndex = 8, Parent = stage })
	local countPop = Kit.new("UIScale", { Name = "Pop", Parent = count })
	local sparkles = {}
	for i, at in { Vector2.new(-118, -70), Vector2.new(112, -96), Vector2.new(128, 46), Vector2.new(-132, 58) } do
		sparkles[i] = Kit.image("decor_sparkle", { Name = "Sparkle", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(W / 2 + at.X, CY + at.Y), Size = UDim2.fromOffset(34, 34), ImageTransparency = 1, ZIndex = 7, Parent = stage })
	end
	local headline = Kit.text({ Name = "Headline", Text = "YOU DUG UP!", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(W / 2, 34), Size = UDim2.fromOffset(W, 64), TextSize = 56, Font = "Display", Stroke = 4.5, ZIndex = 9, Parent = stage })
	local headlinePop = Kit.new("UIScale", { Name = "Pop", Parent = headline })
	local sign, signText = Kit.sign({ Name = "Name", Text = "", Height = 54, TextSize = 32, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(W / 2, CY + 190), Rotation = -1.5, ZIndex = 9, Parent = stage })
	local signPop = Kit.new("UIScale", { Name = "Pop", Parent = sign })
	local note = Kit.text({ Name = "Note", Text = "", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(W / 2, CY + 224), Size = UDim2.fromOffset(W - 40, 24), TextSize = 20, Font = "Body", Stroke = 2.5, ZIndex = 9, Parent = stage })
	local prompt = Kit.text({ Name = "Prompt", Text = "TAP TO CONTINUE", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromOffset(W / 2, H - 2), Size = UDim2.fromOffset(W, 34), TextSize = 28, Font = "Display", Stroke = 3, ZIndex = 9, Parent = stage })
	local fx = Kit.frame({ Name = "Fx", Size = UDim2.fromScale(1, 1), ZIndex = 20, Parent = stage })
	-- the collect flight's layer: beside the reveal (not in it), so it keeps flying after the reveal hides
	local flyLayer = Kit.frame({ Name = "Fly", Size = UDim2.fromScale(1, 1), ZIndex = 50, Parent = gui })

	local intent = 0
	local idle: Motion.Handle? = nil
	local current: Opts? = nil
	local GEMS = { "decor_gem_blue", "decor_clod1", "decor_gem_gold", "decor_clod2", "decor_gem_purple", "decor_gem_green", "decor_clod3", "decor_gem_red" }

	local function show(o: Opts)
		intent += 1
		local mine = intent
		current = o
		local tint = o.color or Theme.Color.Coin
		rays.ImageColor3 = tint
		glow.ImageColor3 = tint
		Assets.Apply(item, o.icon)
		headline.Text = o.headline
		signText.Text = o.name
		count.Text = o.count or ""
		note.Text = o.note or ""
		tap.Visible = true
		if idle then
			idle.stop()
		end
		idle = Motion.idle(tap, function(t)
			if Motion.reduced() then
				return
			end
			rays.Rotation = (t * 16) % 360
			-- a gentle bob once it has landed (the entrance moves it before that), sparkles taking turns
			if t > 1.0 then
				item.Position = UDim2.fromOffset(W / 2, CY + 4 * math.sin((t - 1.0) * math.pi * 2 / 1.6))
			end
			for i, sp in sparkles do
				local u = ((t + i * 0.37) % 1.5) / 0.6
				if t > 0.55 and u < 1 then
					local b = Motion.hump(u)
					sp.ImageTransparency = 1 - b
					sp.Size = UDim2.fromOffset(12 + 30 * b, 12 + 30 * b)
					sp.Rotation = u * 90
				else
					sp.ImageTransparency = 1
				end
			end
			if t > 0.9 then
				prompt.TextTransparency = 0.15 + 0.35 * (0.5 + 0.5 * math.sin((t - 0.9) * math.pi * 2 / 1.2))
				local stroke = prompt:FindFirstChildOfClass("UIStroke")
				if stroke then
					stroke.Transparency = prompt.TextTransparency
				end
			end
		end)
		if Motion.reduced() then
			moundPop.Scale, itemPop.Scale, headlinePop.Scale, signPop.Scale, countPop.Scale = 1, 1, 1, 1, 1
			item.Position = UDim2.fromOffset(W / 2, CY)
			tap.BackgroundTransparency = 0.4
			prompt.TextTransparency = 0.15
			return
		end
		-- the entrance: the mound pops, bursts, the reward flies up out of it and lands
		local burstDone = false
		Motion.run(function(t)
			if intent ~= mine then
				return true
			end
			tap.BackgroundTransparency = 1 - 0.6 * Motion.ease(t / 0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			moundPop.Scale = 0.6 + 0.4 * Motion.ease(t / 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			if t >= 0.12 and not burstDone then
				burstDone = true
				Motion.burst(fx, Vector2.new(W / 2, CY + 78), { count = if o.gems then 22 else 16, spread = 170, up = 560, side = 320, size = 34, life = 0.75, puffs = 3, zIndex = 21, images = if o.gems then GEMS else nil })
				Kit.sound("reveal")
			end
			local a = math.clamp((t - 0.12) / 0.45, 0, 1)
			local e = Motion.ease(a, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			itemPop.Scale = 0.35 + 0.65 * e
			item.ImageTransparency = if t < 0.12 then 1 else 0
			local r = math.clamp((t - 0.25) / 0.35, 0, 1)
			rays.ImageTransparency = 1 - 0.7 * r
			glow.ImageTransparency = 1 - 0.75 * r
			rays.Size = UDim2.fromOffset(620 * (0.6 + 0.4 * r), 620 * (0.6 + 0.4 * r))
			headlinePop.Scale = Motion.ease((t - 0.35) / 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			signPop.Scale = Motion.ease((t - 0.5) / 0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			countPop.Scale = Motion.ease((t - 0.62) / 0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			note.TextTransparency = 1 - math.clamp((t - 0.7) / 0.2, 0, 1)
			local ns = note:FindFirstChildOfClass("UIStroke")
			if ns then
				ns.Transparency = note.TextTransparency
			end
			if t < 0.9 then
				prompt.TextTransparency = 1
				local ps = prompt:FindFirstChildOfClass("UIStroke")
				if ps then
					ps.Transparency = 1
				end
			end
			item.Position = UDim2.fromOffset(W / 2, CY + 110 * (1 - e))
			item.ZIndex = if a < 0.45 then 5 else 7
			return t >= 1.0
		end, tap)
	end

	local function hide()
		intent += 1
		local mine = intent
		local c = current and current.collect
		if c then
			-- the reward flies to its counter: up to 4 sprites, a landing sound rising in pitch
			local onLand = c.onLand
			Motion.fly({
				layer = flyLayer,
				from = item.AbsolutePosition + item.AbsoluteSize / 2,
				target = c.target,
				image = c.image,
				count = c.count or 4,
				size = 64 * fit.Scale,
				onLand = function(i: number, n: number)
					Kit.sound("land", math.min(1 + 0.12 * (i - 1), 2.2))
					if onLand then
						onLand(i, n)
					end
				end,
			})
		end
		if Motion.reduced() then
			tap.Visible = false
			return
		end
		local s0 = itemPop.Scale
		Motion.run(function(t)
			if intent ~= mine then
				return true
			end
			local a = math.clamp(t / 0.2, 0, 1)
			local e = Motion.ease(a, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			itemPop.Scale = s0 * (1 - 0.4 * e)
			item.ImageTransparency = if c then 1 else e
			headlinePop.Scale = 1 - e
			signPop.Scale = 1 - e
			moundPop.Scale = 1 - 0.3 * e
			tap.BackgroundTransparency = 0.4 + 0.6 * e
			rays.ImageTransparency = 0.3 + 0.7 * e
			glow.ImageTransparency = 0.25 + 0.75 * e
			if a >= 1 then
				tap.Visible = false
				return true
			end
			return false
		end, tap)
	end

	tap.Activated:Connect(function()
		continue:Fire()
	end)

	local function layout(p: Device.Profile)
		local area = gui.AbsoluteSize
		local scale = math.min(area.Y * 0.94 / H, area.X * 0.94 / W, if p.kind == "phone" then 1 else 1.4)
		fit.Scale = scale
		fit:SetAttribute("Base", scale)
	end

	return { root = tap :: any, show = show, hide = hide, layout = layout, continue = continue, tap = tap }
end

return Reveal
