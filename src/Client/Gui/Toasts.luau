--!strict
-- Dig for Animals: Gui/Toasts
-- Install: StarterPlayerScripts/Client/Gui/Toasts (ModuleScript)
--
-- Short messages (draft, round 3, 2026-12-01): pills that pop up at the bottom centre and
-- leave on their own. Bottom centre because on a phone that is the free strip between the
-- move stick and the DIG and jump buttons, and the top is full (menu row, stats, depth gauge,
-- the catch card under the menu). Newest at the bottom, at most three at once (the oldest
-- goes first). Kinds by colour: error red ("NOT ENOUGH COINS!"), success green ("+1 RIVET
-- SHOVEL"), reward gold, info dark, and biome in that biome's own colour ("CRYSTAL FALLS IS
-- OPEN!"). They live in the HUD's scale. Notification and toast patterns: vault, "Notification
-- and Toast Systems".
-- Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)

local Toasts = {}

export type Options = { icon: string?, color: Color3?, seconds: number?, hold: boolean? }
export type Toasts = {
	root: Frame,
	show: (string, string, Options?) -> (),
	clear: () -> (),
	layout: (Device.Profile) -> (),
	setLift: (number) -> (), -- px to keep clear at the bottom (round 5: the dig picker on phones)
}

local MAX = 3
local SWATCH = { error = "Red", success = "Green", reward = "Orange", info = "Dark", biome = "Blue" }

function Toasts.new(gui: ScreenGui): Toasts
	local root = Kit.frame({ Name = "Toasts", AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(640, 220), ZIndex = 30, Parent = gui })
	local fit = Kit.new("UIScale", { Name = "Fit", Parent = root })
	local listLayout = Kit.list(root, false, 8, "center")
	listLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	local order = 0
	local live: { Frame } = {}
	-- phones: two at once and smaller (three full-size ones filled half an iPhone 7 screen and
	-- touched the DIG button on the first capture)
	local maxLive = MAX
	local gap, lift = 40, 0

	local function remove(toast: Frame)
		local index = table.find(live, toast)
		if index then
			table.remove(live, index)
		end
		local pop = toast:FindFirstChild("Pop")
		if pop and pop:IsA("UIScale") then
			local t = Kit.tween(pop, 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Scale = 0 })
			t.Completed:Connect(function()
				toast:Destroy()
			end)
		else
			toast:Destroy()
		end
	end

	local function show(text: string, kind: string, o: Options?)
		local options = o or {}
		order += 1
		while #live >= maxLive do
			remove(live[1])
		end
		local swatch = Theme.Swatch[SWATCH[kind] or "Dark"] or Theme.Swatch.Dark
		local toast = Kit.frame({ Name = "Toast" .. order, Size = UDim2.fromOffset(0, 54), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.new(1, 1, 1), LayoutOrder = order, ZIndex = 30, Parent = root })
		local pop = Kit.new("UIScale", { Name = "Pop", Scale = 0.6, Parent = toast })
		Kit.round(toast)
		Kit.stroke(toast, 3)
		local top, bottom = swatch.top, swatch.bottom
		if options.color then
			top, bottom = options.color:Lerp(Color3.new(1, 1, 1), 0.25), options.color:Lerp(Color3.new(0, 0, 0), 0.18)
		end
		Kit.gradient(toast, top, bottom)
		local studs = Kit.tile("stud", 22, { ImageTransparency = 0.6, ZIndex = 30, Parent = toast })
		Kit.round(studs)
		Kit.padding(toast, if options.icon then 8 else 22, 0, 22, 0)
		local row = Kit.frame({ Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 31, Parent = toast })
		Kit.list(row, true, 8)
		if options.icon then
			Kit.image(options.icon, { Size = UDim2.fromOffset(42, 42), LayoutOrder = 1, ZIndex = 32, Parent = row })
		end
		Kit.text({ Text = text, Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 23, Font = "Display", Stroke = 3, LayoutOrder = 2, ZIndex = 32, Parent = row })
		table.insert(live, toast)
		Kit.tween(pop, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 })
		if not options.hold then
			task.delay(options.seconds or 2.6, function()
				if toast.Parent then
					remove(toast)
				end
			end)
		end
	end

	local function layout(p: Device.Profile)
		local u = p.hud
		local phone = p.kind == "phone"
		-- phones: 80% size (about 34 px tall, text about 14.5 px), two at once, at the bottom
		-- between the thumbs; bigger screens: full size, three, a little higher
		fit.Scale = if phone then u * 0.8 else u
		maxLive = if phone then 2 else MAX
		while #live > maxLive do
			remove(live[1])
		end
		gap = if phone then 8 elseif p.kind == "tablet" then 28 else 40
		root.Position = UDim2.new(0.5, 0, 1, -math.max(gap, lift))
	end

	-- Round 5: on phones the dig picker shares the bottom strip; toasts rise above it while it shows.
	local function setLift(px: number)
		lift = px
		root.Position = UDim2.new(0.5, 0, 1, -math.max(gap, lift))
	end

	return {
		root = root,
		show = show,
		clear = function()
			for _, toast in table.clone(live) do
				toast:Destroy()
			end
			table.clear(live)
		end,
		layout = layout,
		setLift = setLift,
	}
end

return Toasts
