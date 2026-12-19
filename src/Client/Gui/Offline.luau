--!strict
-- Dig for Animals: Gui/Offline
-- Install: StarterPlayerScripts/Client/Gui/Offline (ModuleScript)
--
-- Welcome back: what your animals earned while you were away. Rebuilt 2026-12-18 from the sample Max approved
-- (art/ui/offline/sample_offline.jpg, "Build it"; Max: "add an offline earning when the players join the game after
-- being offline for a while so they know how much they earned"). The panel WELCOME BACK!, the gold heading OFFLINE
-- EARNINGS, a coin pile on a turning sunburst, the amount ("+4,320"), the time away ("Your animals earned this in
-- 1 h 12 min.") and CLAIM!.
-- The server pays offline coins when the profile loads (IncomeService.PayOffline; decision Q9: small and capped,
-- GameConfig.Income: 5% of live income for up to 2 hours, nothing under 60 s) and tells the client in the attributes
-- OfflineCoins and OfflineSeconds; this screen only shows the amount. CLAIM! closes it, and the caller flies coins
-- from `coin` to the HUD's coin counter (Motion.fly): the coins are already in the balance, so no remote.
-- No "x5 for Robux" button, unlike many games: decision Q6 says coins can never be bought with Robux, directly or
-- indirectly, and a paid multiplier on offline coins would be that.
-- Status: reviewed, not run in the game; Check clean in the UI preview place on iPhone 7, Galaxy A16, iPad and desktop
-- (2026-12-18, state "offline"; smallest text 14.9 px, smallest tap 46.3 px on the Galaxy A16).

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Motion = require(script.Parent.Motion)

local Offline = {}

export type State = {
	coins: string, -- the amount, formatted by the caller ("+4,320")
	away: string, -- the time line ("Your animals earned this in 1 h 12 min.")
}
export type Offline = {
	root: Frame,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	open: () -> (),
	close: () -> (),
	closeButton: TextButton,
	claim: TextButton,
	coin: ImageLabel, -- the pile's top coin: where the caller's coin flight starts
}

-- the body is WIDTH - 28 by HEIGHT - 80 units (Kit.panel): 532 x 334
local WIDTH, HEIGHT = 560, 414
local GOLD_TOP, GOLD_FOOT = Color3.fromRGB(255, 238, 120), Color3.fromRGB(255, 168, 36)

function Offline.new(gui: ScreenGui): Offline
	local panel = Kit.panel({ Name = "Offline", Title = "WELCOME BACK!", Width = WIDTH, Height = HEIGHT, Body = "Dark", Parent = gui })
	panel.title.TextSize = 40
	local body = panel.body

	local heading = Kit.text({ Name = "Heading", Text = "OFFLINE EARNINGS", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.new(1, -20, 0, 44), TextSize = 36, Font = "Display", Stroke = 3.5, ZIndex = 9, Parent = body })
	Kit.gradient(heading, GOLD_TOP, GOLD_FOOT)

	local burst = Kit.image("sunburst", { Name = "Burst", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 116), Size = UDim2.fromOffset(300, 300), ImageTransparency = 0.6, ImageColor3 = Theme.Color.Coin, ZIndex = 5, Parent = body })
	Kit.spin(burst, Theme.Motion.sunburstSpeed)
	Kit.image("glow", { Name = "Glow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 112), Size = UDim2.fromOffset(230, 160), ImageColor3 = Theme.Color.Coin, ImageTransparency = 0.5, ZIndex = 5, Parent = body })
	-- a little pile of coins: two at the sides, the big one on top
	local top: ImageLabel? = nil
	for i, c in { { -48, 120, 70, -14 }, { 48, 124, 66, 16 }, { 0, 106, 92, -4 } } do
		top = Kit.image("icon_coin", { Name = "Coin" .. i, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, c[1], 0, c[2]), Size = UDim2.fromOffset(c[3], c[3]), Rotation = c[4], ZIndex = 6 + i, Parent = body })
	end

	local amount = Kit.text({ Name = "Amount", Text = "", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 154), Size = UDim2.new(1, -20, 0, 62), TextSize = 60, Font = "Display", Stroke = 4.5, ZIndex = 10, Parent = body })
	Kit.gradient(amount, GOLD_TOP, GOLD_FOOT)
	local away = Kit.text({ Name = "Away", Text = "", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 216), Size = UDim2.new(1, -24, 0, 28), TextSize = 20, Font = "Body", Stroke = 2, ZIndex = 9, Parent = body })
	local claim = Kit.button({ Name = "Claim", Swatch = "Green", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.fromOffset(260, 64), Text = "CLAIM!", TextSize = 34, Icon = "icon_coin", IconSize = 38, Corner = 12, Lip = 6, ZIndex = 8, Parent = body })

	local function set(s: State)
		amount.Text = s.coins
		away.Text = s.away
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
			-- the amount bumps once the panel has landed
			task.delay(Theme.Motion.openTime + 0.05, function()
				if panel.root.Visible then
					Motion.bump(amount, 1.14)
				end
			end)
		end,
		close = function()
			Kit.close(panel.root, panel.pop)
		end,
		closeButton = panel.close.button,
		claim = claim.button,
		coin = top :: ImageLabel,
	}
end

return Offline
