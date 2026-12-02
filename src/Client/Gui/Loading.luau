--!strict
-- Dig for Animals: Gui/Loading
-- Install: ReplicatedFirst/Loading (a LocalScript requires it there; it needs Theme, Kit and Assets
-- copied into ReplicatedFirst or loaded first)
--
-- The loading screen (draft, round 7, 2026-12-02): the first thing a player sees. The title on a
-- turning sunburst, five of our animals on rarity plates, a progress bar ("LOADING 64%") and a tip
-- that changes; when the game is ready the bar gives way to PLAY! (the first minute starts on that
-- tap). Its own images must be preloaded first (ContentProvider:PreloadAsync on the icon and
-- animal sheets), or it shows empty plates. Renders what set() is given. Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)

local Loading = {}

export type State = { progress: number, tip: string, done: boolean }
export type Loading = {
	root: Frame,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	play: TextButton,
	hide: () -> (),
}

local W, H = 900, 560 -- the centre block's design size; its scale keeps the tip at 12 px or more on phones
local ANIMALS = { { "Bunny", "Common" }, { "Fox", "Uncommon" }, { "DiamondRhino", "Legendary" }, { "Axolotl", "Uncommon" }, { "Hedgehog", "Rare" } }

function Loading.new(gui: ScreenGui): Loading
	local root = Kit.frame({ Name = "Loading", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 50, Parent = gui })
	Kit.gradient(root, Theme.Color.BodyTop, Theme.Color.BodyBottom)
	Kit.tile("stud", 44, { Name = "Studs", ImageTransparency = 0.88, ZIndex = 50, Parent = root })
	local burst = Kit.image("sunburst", { Name = "Burst", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.3), Size = UDim2.fromScale(1.5, 1.5), SizeConstraint = Enum.SizeConstraint.RelativeXX, ImageTransparency = 0.82, ImageColor3 = Theme.Color.Coin, ZIndex = 50, Parent = root })
	Kit.spin(burst, Theme.Motion.sunburstSpeed)

	local block = Kit.frame({ Name = "Block", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W, H), ZIndex = 51, Parent = root })
	local fit = Kit.new("UIScale", { Name = "Fit", Parent = block })

	-- the title: DIG FOR over a big gold ANIMALS, a shovel leaning on it
	local title = Kit.frame({ Name = "Title", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10), Size = UDim2.fromOffset(760, 200), Rotation = -3, ZIndex = 52, Parent = block })
	Kit.text({ Name = "DigFor", Text = "DIG FOR", Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 0, 74), TextSize = 70, Font = "Display", Stroke = 5, ZIndex = 54, Parent = title })
	local animals = Kit.text({ Name = "Animals", Text = "ANIMALS", Position = UDim2.fromOffset(0, 66), Size = UDim2.new(1, 0, 0, 120), TextSize = 116, Font = "Display", Stroke = 7, ZIndex = 54, Parent = title })
	Kit.gradient(animals, Color3.fromRGB(255, 238, 120), Color3.fromRGB(255, 150, 30))
	-- the shovel leans on the end of ANIMALS (at the title block's left edge it floated alone)
	Kit.image("shovel_FieldSpade", { Name = "Shovel", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -70, 0, 104), Size = UDim2.fromOffset(150, 150), Rotation = 0, ZIndex = 53, Parent = title })

	-- five animals on rarity plates, from a bunny to a legend
	local row = Kit.frame({ Name = "Animals", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 222), Size = UDim2.fromOffset(620, 112), ZIndex = 52, Parent = block })
	Kit.list(row, true, 18, "center")
	for i, a in ANIMALS do
		local rarity = Theme.Rarity[a[2]] or Theme.Rarity.Common
		local big = a[2] == "Legendary"
		local s = if big then 112 else 96
		local plate = Kit.frame({ Name = a[1], Size = UDim2.fromOffset(s, s), BackgroundColor3 = Color3.new(1, 1, 1), LayoutOrder = i, ZIndex = 52, Parent = row })
		Kit.round(plate)
		Kit.stroke(plate, 3.5)
		Kit.gradient(plate, rarity:Lerp(Color3.new(1, 1, 1), 0.45), rarity)
		local studs = Kit.tile("stud", 20, { ImageTransparency = 0.6, ZIndex = 52, Parent = plate })
		Kit.round(studs)
		Kit.image("animal_" .. a[1], { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(1.08, 1.08), ZIndex = 53, Parent = plate })
		if big then
			Kit.rock(plate, 4, 2.2)
		end
	end

	-- the bar (while loading) or PLAY! (when ready), and a tip
	local bar = Kit.progress({ Size = UDim2.fromOffset(560, 40), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 368), Fill = 0, Swatch = "Yellow", Text = "", TextSize = 22, ZIndex = 52, Parent = block })
	local play = Kit.button({ Name = "Play", Swatch = "Green", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 352), Size = UDim2.fromOffset(320, 86), Text = "PLAY!", TextSize = 46, Corner = 18, Lip = 8, ZIndex = 53, Parent = block })
	local tip = Kit.text({ Name = "Tip", Text = "", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 452), Size = UDim2.fromOffset(700, 60), TextSize = 22, Font = "Body", Color = Color3.fromRGB(214, 220, 245), Stroke = 0, Wrap = true, ZIndex = 52, Parent = block })

	local function set(s: State)
		local p = math.clamp(s.progress, 0, 1)
		bar.set(p, `LOADING  {math.floor(p * 100)}%`)
		bar.root.Visible = not s.done
		play.button.Visible = s.done
		tip.Text = s.tip
	end

	local function layout(p: Device.Profile)
		-- 0.58 at the least keeps the tip at 12.7 px; the block fills most of a phone screen
		local area = gui.AbsoluteSize
		fit.Scale = math.max(math.min(area.Y / H, area.X / W, 1.4), 0.58)
	end

	return {
		root = root,
		set = set,
		layout = layout,
		play = play.button,
		hide = function()
			Kit.tween(root, 0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { BackgroundTransparency = 1 })
			task.delay(0.4, function()
				root.Visible = false
			end)
		end,
	}
end

return Loading
