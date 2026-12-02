--!strict
-- Dig for Animals: Gui/Quests
-- Install: StarterPlayerScripts/Client/Gui/Quests (ModuleScript)
--
-- The quest board (draft, round 11, 2026-12-02). The brief lists quests beside codes and daily rewards; the game
-- has no quest rules yet, so this draws the vendored LihFolk Quests module's data (Quests.Get / Quests.Changed:
-- a list of { id, title, objectives = { text, current, amount }, reward, complete }; Quests.Claim(id)) in the
-- vault's quest-board shape ("Menu Archetypes", section 7; "Quests and Objectives"):
--   tabs     DAILY (three quests, "New quests in 5h 12m": UTC resets, which the vendored module does not deal
--            yet) and GOALS (the module's chains: the next goal opens when one is claimed); a red count on a tab
--            with rewards waiting
--   cards    a paper strip per quest: what to do, a gold bar with "12 / 20" inside, the reward (coins, snacks),
--            and the state: in progress (the bar), ready (the card turns lime, CLAIM!), claimed (dimmed, a tick,
--            DONE), pending (the button greys and waits for the server: no double claims)
--   CLAIM ALL  in the strip when two or more wait: one tap, one celebration
-- No pop-up when a quest finishes (vault: progress shows where you look; a toast and the HUD badge say it).
-- Renders data handed to set(); the server counts progress and pays. Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)
local Hud = require(script.Parent.Hud)

local Quests = {}

export type Reward = { icon: string, text: string } -- "icon_coin" / "2.5K"; "snack_Carrot" / "x3"
export type Quest = {
	id: string,
	title: string,
	icon: string, -- what kind of thing to do: icon_paw (catch), shovel art (dig), icon_hammer (smash) ...
	text: string, -- the objective, short ("Catch 5 animals")
	current: number,
	amount: number,
	rewards: { Reward },
	state: string, -- "active" | "ready" | "claimed" | "pending"
}
export type Tab = { id: string, name: string, quests: { Quest }, resetsIn: string? }
export type State = { tabs: { Tab }, tab: string }
export type Quests = {
	root: Frame,
	set: (State) -> (),
	layout: (Device.Profile) -> (),
	open: () -> (),
	close: () -> (),
	closeButton: TextButton,
	pressed: BindableEvent, -- Fire("claim", questId) | Fire("claimAll", tabId) | Fire("tab", tabId)
}

local WIDTH, HEIGHT = 820, 430
local CARD_H = 112
local LIME = Color3.fromRGB(214, 250, 150)

local function clear(container: Instance)
	for _, child in container:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

function Quests.new(gui: ScreenGui): Quests
	local panel = Kit.panel({ Name = "Quests", Title = "QUESTS", Icon = "icon_scroll", Width = WIDTH, Height = HEIGHT, Body = "Dark", Parent = gui })
	local body = panel.body
	local pressed = Instance.new("BindableEvent")

	-- the strip: the tabs and CLAIM ALL on the left, the reset time on the right (CLAIM ALL on the right sat
	-- 5 px under the close button of a phone's compact header; tabs 12 units apart: 9 px on the smallest phone)
	local strip = Kit.frame({ Name = "Strip", Position = UDim2.fromOffset(8, 6), Size = UDim2.new(1, -16, 0, 60), ZIndex = 5, Parent = body })
	local left = Kit.frame({ Name = "Left", Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 5, Parent = strip })
	Kit.list(left, true, 16)
	local tabRow = Kit.frame({ Name = "Tabs", Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1, ZIndex = 5, Parent = left })
	Kit.list(tabRow, true, 12)
	local claimAll = Kit.button({ Name = "ClaimAll", Swatch = "Green", Size = UDim2.fromOffset(190, 60), Text = "CLAIM ALL", TextSize = 22, Icon = "icon_check", IconSize = 30, Corner = 12, Lip = 6, LayoutOrder = 2, ZIndex = 7, Parent = left })
	local resets = Kit.text({ Name = "Resets", Text = "", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -4, 0, 0), Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 18, Font = "Body", Color = Color3.fromRGB(200, 206, 235), Stroke = 0, ZIndex = 6, Parent = strip })

	-- the cards: a list that scrolls; the third card peeks on a phone
	local list = Kit.scroll({ Name = "Cards", Position = UDim2.fromOffset(8, 74), Size = UDim2.new(1, -16, 1, -82), ZIndex = 5, Parent = body })
	Kit.list(list, false, 10)
	Kit.padding(list, 2, 2, 14, 6)

	local current: State? = nil
	local tabButtons: { [string]: Kit.Button } = {}
	-- connected once: a connection made in set() would pile up and claim once per refresh
	claimAll.button.Activated:Connect(function()
		local s = current
		if s then
			pressed:Fire("claimAll", s.tab)
		end
	end)

	local function card(q: Quest, order: number)
		local ready, claimed, pending = q.state == "ready", q.state == "claimed", q.state == "pending"
		local paper = if ready then LIME else Theme.Color.Paper
		local r = Kit.frame({ Name = q.id, Size = UDim2.new(1, 0, 0, CARD_H), BackgroundColor3 = paper, LayoutOrder = order, ZIndex = 6, Parent = list })
		Kit.corner(r, 14)
		Kit.stroke(r, if ready then 3.5 else 2.5, if ready then Theme.Swatch.Green.lip else nil)
		local grain = Kit.tile("paper", 128, { ImageTransparency = 0.3, ZIndex = 6, Parent = r })
		Kit.corner(grain, 14)
		-- what kind of thing to do
		local plate = Kit.frame({ Name = "Plate", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(84, 84), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 7, Parent = r })
		Kit.corner(plate, 14)
		Kit.stroke(plate, 2.5)
		Kit.gradient(plate, Color3.fromRGB(150, 214, 255), Color3.fromRGB(70, 150, 230))
		local studs = Kit.tile("stud", 20, { ImageTransparency = 0.6, ZIndex = 7, Parent = plate })
		Kit.corner(studs, 14)
		local art = Kit.image(q.icon, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(70, 70), ZIndex = 8, Parent = plate })
		if string.sub(q.icon, 1, 7) == "shovel_" then
			art.Rotation = 30
		end
		-- the words and the bar
		local ink = Theme.Color.PaperInk
		local x0 = 106
		local rightW = 250
		Kit.text({ Name = "Title", Text = string.upper(q.title), Position = UDim2.fromOffset(x0, 8), Size = UDim2.new(1, -x0 - rightW, 0, 28), TextSize = 23, Font = "Display", Color = ink, Stroke = 0, X = "left", ZIndex = 7, Parent = r })
		Kit.text({ Name = "Goal", Text = q.text, Position = UDim2.fromOffset(x0, 38), Size = UDim2.new(1, -x0 - rightW, 0, 24), TextSize = 18, Font = "Body", Color = Theme.Color.PaperFaint, Stroke = 0, X = "left", ZIndex = 7, Parent = r })
		local share = math.clamp(q.current / math.max(q.amount, 1), 0, 1)
		Kit.progress({ Size = UDim2.new(1, -x0 - rightW, 0, 28), Position = UDim2.fromOffset(x0, 70), Fill = share, Swatch = if ready or claimed then "Green" else "Yellow", Text = `{Hud.Number(math.min(q.current, q.amount))} / {Hud.Number(q.amount)}`, TextSize = 18, ZIndex = 7, Parent = r })
		-- the reward and the button, on the right
		local side = Kit.frame({ Name = "Side", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 0), Size = UDim2.new(0, rightW - 20, 1, 0), ZIndex = 7, Parent = r })
		local rewardRow = Kit.frame({ Name = "Rewards", Position = UDim2.fromOffset(0, 8), Size = UDim2.new(1, 0, 0, 36), ZIndex = 7, Parent = side })
		Kit.list(rewardRow, true, 8, "center")
		for i, reward in q.rewards do
			local chip = Kit.frame({ Name = "Reward" .. i, Size = UDim2.fromOffset(0, 36), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.fromRGB(255, 250, 236), LayoutOrder = i, ZIndex = 7, Parent = rewardRow })
			Kit.round(chip)
			Kit.stroke(chip, 2, Color3.fromRGB(196, 150, 90))
			Kit.padding(chip, 4, 0, 10, 0)
			Kit.list(chip, true, 3)
			Kit.image(reward.icon, { Size = UDim2.fromOffset(30, 30), LayoutOrder = 1, ZIndex = 8, Parent = chip })
			Kit.text({ Text = reward.text, Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 19, Font = "Body", Color = Color3.fromRGB(196, 132, 20), Stroke = 0, LayoutOrder = 2, ZIndex = 8, Parent = chip })
		end
		if claimed then
			-- done: the card dims under a navy wash (tinting the card alone did not show through the paper grain on
			-- the iPad capture); the tick and DONE sit above the wash, in the right column
			local wash = Kit.frame({ Name = "Wash", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Color.BodyBottom, BackgroundTransparency = 0.55, ZIndex = 8, Parent = r })
			Kit.corner(wash, 14)
			local done = Kit.frame({ Name = "Done", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(1, -10 - (rightW - 20) / 2, 1, -10), Size = UDim2.fromOffset(0, 50), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 9, Parent = r })
			Kit.list(done, true, 6, "center")
			Kit.image("icon_check", { Size = UDim2.fromOffset(40, 40), LayoutOrder = 1, ZIndex = 10, Parent = done })
			Kit.text({ Text = "DONE", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 26, Font = "Display", Stroke = 2.5, LayoutOrder = 2, ZIndex = 10, Parent = done })
		elseif ready or pending then
			local b = Kit.button({ Name = "Claim", Swatch = if pending then "Grey" else "Green", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.new(1, 0, 0, 60), Text = if pending then "..." else "CLAIM!", TextSize = 26, Corner = 12, Lip = 6, ZIndex = 9, Parent = side })
			b.button.Activated:Connect(function()
				if q.state == "ready" then
					pressed:Fire("claim", q.id)
				end
			end)
		end
	end

	local function set(s: State)
		current = s
		local tab: Tab? = nil
		clear(tabRow)
		table.clear(tabButtons)
		for i, t in s.tabs do
			local active = t.id == s.tab
			if active then
				tab = t
			end
			local ready = 0
			for _, q in t.quests do
				if q.state == "ready" then
					ready += 1
				end
			end
			-- tabs are 60 units: 44.8 px on the smallest phone (panels draw at 0.747 there)
			local b = Kit.button({ Name = t.id, Swatch = if active then "Blue" else "Dark", Size = UDim2.fromOffset(150, 60), Text = t.name, TextSize = 22, Corner = 12, Lip = 6, LayoutOrder = i, ZIndex = 6, Parent = tabRow })
			if ready > 0 then
				Kit.badge(b.visual, tostring(ready), "Red", 28)
			end
			b.button.Activated:Connect(function()
				pressed:Fire("tab", t.id)
			end)
			tabButtons[t.id] = b
		end
		clear(list)
		local ready = 0
		if tab then
			resets.Text = if tab.resetsIn then `New quests in {tab.resetsIn}` else ""
			resets.Visible = tab.resetsIn ~= nil
			-- ready first, then in progress (fullest first), then done
			local sorted = table.clone(tab.quests)
			local rank = { ready = 1, pending = 1, active = 2, claimed = 3 }
			table.sort(sorted, function(a, b)
				local ra, rb = rank[a.state] or 2, rank[b.state] or 2
				if ra ~= rb then
					return ra < rb
				end
				return a.current / math.max(a.amount, 1) > b.current / math.max(b.amount, 1)
			end)
			for i, q in sorted do
				card(q, i)
				if q.state == "ready" then
					ready += 1
				end
			end
			claimAll.button.Visible = ready >= 2
		end
		list.CanvasPosition = Vector2.zero
	end

	local function layout(p: Device.Profile)
		-- phones 430 tall (Kit.fitPanel caps it); taller panels elsewhere show more cards
		Kit.fitPanel(panel, p, gui, WIDTH, p.panelHeight or HEIGHT)
		local s = current
		if s then
			set(s)
		end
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
		pressed = pressed,
	}
end

return Quests
