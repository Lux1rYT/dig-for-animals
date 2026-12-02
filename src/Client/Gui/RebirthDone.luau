--!strict
-- Dig for Animals: Gui/RebirthDone
-- Install: StarterPlayerScripts/Client/Gui/RebirthDone (ModuleScript)
--
-- The moment after a rebirth (draft, round 10, 2026-12-02). The Rebirth panel (round 2) asks; this celebrates,
-- once, over everything: REBIRTH! on a turning burst with the rebirth emblem and the count, the new coin
-- multiplier ("COINS x2 FOREVER": GameConfig.Rebirth, multiplierBase ^ rebirths), what stayed and what starts
-- fresh (decision Q8, the same words as the panel), and LET'S DIG! (one tap closes it). A reward moment: big,
-- short, nothing to read twice (vault: reward moments). Renders what set() is given; the server rebirths.
-- Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)

local RebirthDone = {}

export type State = { rebirths: number, multiplier: number, keep: { string }, reset: { string } }
export type RebirthDone = {
	root: Frame,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	go: TextButton,
}

local W, H = 660, 460 -- 460 tall: 0.69 on the smallest phone, so its 18-unit text draws 12.4 px

function RebirthDone.new(gui: ScreenGui): RebirthDone
	local root = Kit.frame({ Name = "RebirthDone", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(16, 10, 30), BackgroundTransparency = 0.35, Active = true, ZIndex = 60, Parent = gui })
	local block = Kit.frame({ Name = "Block", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W, H), ZIndex = 61, Parent = root })
	local fit = Kit.new("UIScale", { Name = "Fit", Parent = block })
	local burst = Kit.image("sunburst", { Name = "Burst", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(W / 2, 86), Size = UDim2.fromOffset(620, 620), ImageColor3 = Color3.fromRGB(210, 140, 255), ImageTransparency = 0.55, ZIndex = 61, Parent = block })
	Kit.spin(burst, 24)
	Kit.image("glow", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(W / 2, 86), Size = UDim2.fromOffset(300, 300), ImageColor3 = Color3.fromRGB(230, 180, 255), ImageTransparency = 0.35, ZIndex = 61, Parent = block })

	-- the emblem with the count
	local emblem = Kit.image("icon_rebirth", { Name = "Emblem", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(W / 2, 86), Size = UDim2.fromOffset(160, 160), ZIndex = 62, Parent = block })
	local count = Kit.frame({ Name = "Count", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -18, 1, -22), Size = UDim2.fromOffset(64, 64), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 63, Parent = emblem })
	Kit.round(count)
	Kit.stroke(count, 4)
	Kit.gradient(count, Color3.fromRGB(255, 236, 130), Color3.fromRGB(236, 160, 30))
	local countText = Kit.text({ Name = "N", Text = "1", TextSize = 38, Font = "Display", Color = Theme.Ink, Stroke = 0, ZIndex = 64, Parent = count })

	-- the words
	local title = Kit.text({ Name = "Title", Text = "REBIRTH!", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 160), Size = UDim2.fromOffset(W, 74), TextSize = 70, Font = "Display", Stroke = 6, ZIndex = 62, Parent = block })
	Kit.gradient(title, Color3.fromRGB(255, 240, 140), Color3.fromRGB(255, 150, 40))
	local pill = Kit.frame({ Name = "Multiplier", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 238), Size = UDim2.fromOffset(0, 50), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 62, Parent = block })
	Kit.round(pill)
	Kit.stroke(pill, 3.5)
	Kit.gradient(pill, Theme.Swatch.Green.top, Theme.Swatch.Green.bottom)
	Kit.padding(pill, 14, 0, 22, 0)
	Kit.list(pill, true, 8)
	Kit.image("icon_coin", { Size = UDim2.fromOffset(40, 40), LayoutOrder = 1, ZIndex = 63, Parent = pill })
	local multText = Kit.text({ Name = "Text", Text = "", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 30, Font = "Display", Stroke = 3, LayoutOrder = 2, ZIndex = 63, Parent = pill })

	-- kept and fresh, side by side (18 units: 12.4 px on the smallest phone, where the block draws at 0.69)
	local columns = Kit.frame({ Name = "Columns", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 300), Size = UDim2.fromOffset(W - 40, 80), ZIndex = 62, Parent = block })
	local function column(name: string, heading: string, color: Color3, x: number): TextLabel
		local col = Kit.frame({ Name = name, Position = UDim2.new(x, if x > 0 then 10 else 0, 0, 0), Size = UDim2.new(0.5, -10, 1, 0), BackgroundColor3 = Color3.fromRGB(20, 18, 44), BackgroundTransparency = 0.25, ZIndex = 62, Parent = columns })
		Kit.corner(col, 12)
		Kit.stroke(col, 2.5, color, 0.2)
		Kit.text({ Text = heading, Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 24), TextSize = 20, Font = "Display", Color = color, Stroke = 2, ZIndex = 63, Parent = col })
		return Kit.text({ Name = "List", Text = "", Position = UDim2.fromOffset(10, 28), Size = UDim2.new(1, -20, 1, -30), TextSize = 18, Font = "Body", Color = Color3.fromRGB(226, 230, 250), Stroke = 0, Wrap = true, ZIndex = 63, Parent = col })
	end
	local keptText = column("Kept", "YOU KEEP", Color3.fromRGB(150, 245, 120), 0)
	local freshText = column("Fresh", "FRESH START", Color3.fromRGB(255, 190, 110), 0.5)

	local go = Kit.button({ Name = "Go", Swatch = "Green", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.fromOffset(280, 68), Text = "LET'S DIG!", TextSize = 34, Icon = "shovel_FieldSpade", IconSize = 44, Corner = 16, Lip = 8, ZIndex = 63, Parent = block })

	local function set(s: State)
		countText.Text = tostring(s.rebirths)
		multText.Text = `COINS x{s.multiplier} FOREVER`
		-- two items a line, so a list breaks between items, never inside one ("Deepest / record" on the A16)
		local function lines(items: { string }): string
			local out = {}
			for i = 1, #items, 2 do
				table.insert(out, if items[i + 1] then `{items[i]}, {items[i + 1]}` else items[i])
			end
			return table.concat(out, "\n")
		end
		keptText.Text = lines(s.keep)
		freshText.Text = lines(s.reset)
	end

	local function layout(_p: Device.Profile)
		local area = gui.AbsoluteSize
		fit.Scale = math.clamp(math.min(area.Y * 0.94 / H, area.X * 0.9 / W), 0.5, 1.3)
	end

	return { root = root, set = set, layout = layout, go = go.button }
end

return RebirthDone
