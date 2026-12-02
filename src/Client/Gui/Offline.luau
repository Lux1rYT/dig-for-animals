--!strict
-- Dig for Animals: Gui/Offline
-- Install: StarterPlayerScripts/Client/Gui/Offline (ModuleScript)
--
-- Welcome back (draft, round 2, 2026-12-01): what your animals earned while you were
-- away, and one CLAIM button. The server pays offline coins when the profile loads
-- (decision Q9: small and capped, GameConfig.Income: 5% of live income for up to 2 hours,
-- nothing under 60 s); this screen only shows the amount.
-- No "x2 for Robux" button, unlike many games: decision Q6 says coins can never be bought
-- with Robux, directly or indirectly, and a paid doubling of offline coins would be that.
-- Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)

local Offline = {}

export type State = { coins: string, away: string, note: string }
export type Offline = {
	root: Frame,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	open: () -> (),
	close: () -> (),
	closeButton: TextButton,
	claim: TextButton,
}

local WIDTH, HEIGHT = 560, 414 -- 390 put the note's second line under the button (phone capture)

function Offline.new(gui: ScreenGui): Offline
	local panel = Kit.panel({ Name = "Offline", Title = "WELCOME BACK!", Width = WIDTH, Height = HEIGHT, Body = "Dark", Parent = gui })
	panel.title.TextSize = 40
	local body = panel.body
	local away = Kit.text({ Name = "Away", Text = "", Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -20, 0, 28), TextSize = 21, Font = "Body", Stroke = 2, ZIndex = 6, Parent = body })
	local burst = Kit.image("sunburst", { Name = "Burst", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 104), Size = UDim2.fromOffset(330, 330), ImageTransparency = 0.6, ImageColor3 = Theme.Color.Coin, ZIndex = 5, Parent = body })
	Kit.spin(burst, Theme.Motion.sunburstSpeed)
	Kit.image("glow", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 100), Size = UDim2.fromOffset(220, 160), ImageColor3 = Theme.Color.Coin, ImageTransparency = 0.5, ZIndex = 5, Parent = body })
	-- a little pile of coins
	for i, c in { { -46, 104, 70, -14 }, { 46, 108, 66, 16 }, { 0, 92, 92, -4 } } do
		Kit.image("icon_coin", { Name = "Coin" .. i, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, c[1], 0, c[2]), Size = UDim2.fromOffset(c[3], c[3]), Rotation = c[4], ZIndex = 6 + i, Parent = body })
	end
	local amount = Kit.text({ Name = "Amount", Text = "", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 150), Size = UDim2.new(1, -20, 0, 56), TextSize = 56, Font = "Display", Color = Theme.Color.Coin, Stroke = 4, ZIndex = 9, Parent = body })
	local note = Kit.text({ Name = "Note", Text = "", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 206), Size = UDim2.new(1, -40, 0, 44), TextSize = 17, Font = "Body", Color = Color3.fromRGB(200, 206, 235), Stroke = 0, Wrap = true, ZIndex = 6, Parent = body })
	local claim = Kit.button({ Name = "Claim", Swatch = "Green", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.fromOffset(250, 62), Text = "CLAIM!", TextSize = 32, Icon = "icon_coin", IconSize = 36, Corner = 12, Lip = 6, ZIndex = 8, Parent = body })

	local function set(s: State)
		away.Text = s.away
		amount.Text = s.coins
		note.Text = s.note
	end

	local function layout(p: Device.Profile)
		Kit.fitPanel(panel, p, gui, WIDTH, HEIGHT)
	end

	return {
		root = panel.root,
		set = set,
		layout = layout,
		open = function()
			Kit.open(panel.root, panel.pop)
		end,
		close = function()
			Kit.close(panel.root, panel.pop)
		end,
		closeButton = panel.close.button,
		claim = claim.button,
	}
end

return Offline
