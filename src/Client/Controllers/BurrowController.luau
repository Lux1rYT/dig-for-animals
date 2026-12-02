--!strict
-- Dig for Animals: BurrowController (client)
-- Install: StarterPlayerScripts/Client/Controllers/BurrowController (ModuleScript)
--
-- S1 of the game scripting plan (2026-12-02): the burrows in the cliff are gone with the old map, so this module now
-- only keeps the "plot full" choice for haul animals that did not fit: keep one by swapping out an animal you own, or
-- let it go for coins, before the server's deadline. It keeps the player's own list from the server's pushes for the
-- swap rows. S2 draws the animals on the world's plots; S3 moves this panel onto the approved GUI (PlotFull).
-- Status: the panel ran in Studio (2026-11-26: the countdown, a swap, "Time's up", the let-go price, a list of 8
-- rows). The S1 cut (no rooms): reviewed, not run.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local Feedback = require(Shared:WaitForChild("Feedback"))
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local IncomeMath = require(GameShared:WaitForChild("Pure"):WaitForChild("IncomeMath"))
local Ui = require(script.Parent.Ui)
local HudController = require(script.Parent.HudController)
local ArtConfig = require(GameShared:WaitForChild("ArtConfig")) :: any

local HELD = ArtConfig.Held

local BurrowController = {}

local player = Players.LocalPlayer
local ownList: { any } = {}
local heldQueue: { any } = {}
local heldPanel: Frame
local heldTitle: TextLabel
local heldTimer: TextLabel
local heldList: ScrollingFrame
local resolving = false -- a Burrow.ResolveOverflow request is in flight: the panel stays hidden until it answers
local expiredCount, expiredCoins, expiredUntil = 0, 0, 0

-- The server's push for a plot's animals: only the player's own list is kept (the swap rows).
local function apply(_plot: number, userId: number, _rooms: number, list: { any })
	if userId == player.UserId then
		ownList = list
	end
end

local showNextHeld: () -> ()

local function hideHeld()
	heldPanel.Visible = false
	for _, child in heldList:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

-- Seconds until the server lets this animal go (its expiresAt is server time), or nil from an older server.
local function secondsLeft(entry: any): number?
	if type(entry.expiresAt) ~= "number" then
		return nil
	end
	return math.max(0, math.ceil(entry.expiresAt - Workspace:GetServerTimeNow()))
end

-- The countdown line under the title. Only its text changes, so the choice buttons never rebuild under a click.
local function refreshTimer()
	local current = heldQueue[1]
	if not heldPanel.Visible or not current then
		return
	end
	local left = secondsLeft(current)
	local more = if #heldQueue > 1 then `1 of {#heldQueue}` else nil
	local text = if left then `{left} s to choose{if more then "  -  " .. more else ""}` else (more or "")
	if heldTimer.Text ~= text then
		heldTimer.Text = text
	end
	local warn = left ~= nil and left <= HELD.warnFrom
	heldTimer.TextColor3 = Ui.rgb(if warn then HELD.warnColor else HELD.timerColor)
end

showNextHeld = function()
	hideHeld()
	local current = heldQueue[1]
	if not current or resolving then
		return
	end
	local name = HudController.DisplayName(current.species, current.mutation, current.size)
	local income = HudController.Income(current.species, current.mutation, current.size)
	heldTitle.Text = `Plot full! Keep the {name}  (+{Ui.number(income)}/s)?`
	local function choice(text: string, color: Color3, uid: string?)
		local button = Ui.button({ Size = UDim2.new(1, 0, 0, HELD.rowHeight), Text = text, TextScaled = false, TextSize = HELD.textSize, BackgroundColor3 = color, ZIndex = 13 }, heldList)
		button.Activated:Connect(function()
			if resolving then
				return
			end
			resolving = true
			hideHeld()
			local result = Net.Request("Burrow.ResolveOverflow", current.heldId, uid)
			resolving = false
			-- Drop the entry only on a definite answer. After any other failure it stays and the panel comes back,
			-- so the player can choose again (it used to vanish while the server still held the animal, bug 21).
			if result.ok or result.code == "NoHeld" then
				local at = table.find(heldQueue, current)
				if at then
					table.remove(heldQueue, at)
				end
			else
				Feedback.Show("Burrow", Feedback.Text(result.code))
			end
			showNextHeld()
		end)
	end
	-- What letting it go pays comes from the server (no rebirth multiplier, unlike income); older servers: estimate.
	local letGo = if type(current.letGoCoins) == "number"
		then current.letGoCoins
		else IncomeMath.releaseCoins(income, GameConfig.Economy.releaseCoinsPerIncome)
	choice(`Let the {name} go  (+{Ui.number(letGo)} coins)`, Color3.fromRGB(170, 70, 70), nil)
	for _, item in ownList do
		if GameConfig.Animals[item.a] then
			choice(`Swap out {HudController.DisplayName(item.a, item.m, item.s)}  (+{Ui.number(HudController.Income(item.a, item.m, item.s))}/s)`, Color3.fromRGB(60, 120, 90), item.uid)
		end
	end
	heldList.CanvasPosition = Vector2.zero -- the "Let go" row first
	heldPanel.Visible = true
	refreshTimer()
end

-- Called with a dive's haul: entries that carry a heldId did not fit.
function BurrowController.OfferHeld(haul: { any })
	for _, entry in haul do
		if entry.heldId then
			table.insert(heldQueue, entry)
		end
	end
	if not heldPanel.Visible then
		showNextHeld()
	end
end

function BurrowController.Start()
	local gui = Ui.screen("Burrow", 4)
	heldPanel = Ui.make("Frame", {
		Name = "Held",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.52),
		Size = UDim2.fromScale(0.42, 0.52),
		BackgroundColor3 = Color3.fromRGB(20, 30, 45),
		BackgroundTransparency = 0.05,
		Visible = false,
		Active = true, -- a click on the panel is not a dig
		ZIndex = 12,
	}, gui)
	Ui.corner(heldPanel, 0.05)
	heldTitle = Ui.label({ Size = UDim2.fromScale(0.9, 0.11), Position = UDim2.fromScale(0.05, 0.03), ZIndex = 13 }, heldPanel)
	-- No outline: on a phone this line is only about 12 px tall and the 2 px outline would blur its digits (vault:
	-- UIStroke on Text); light text on the dark panel reads without one.
	heldTimer = Ui.label({ Size = UDim2.fromScale(0.9, 0.075), Position = UDim2.fromScale(0.05, 0.145), ZIndex = 13, TextStrokeTransparency = 1 }, heldPanel)
	-- A scrolling list: with 3 or more rooms the swap rows ran out of the panel (bug 19).
	heldList = Ui.make("ScrollingFrame", {
		Position = UDim2.fromScale(0.05, 0.235),
		Size = UDim2.fromScale(0.9, 0.735),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
		ScrollBarThickness = HELD.scrollBar,
		ZIndex = 13,
	}, heldPanel)
	Ui.make("UIListLayout", { Padding = UDim.new(0, HELD.rowGap), SortOrder = Enum.SortOrder.LayoutOrder }, heldList)

	Net.On("Burrow.Changed", apply)
	-- The server let a waiting animal go for coins at the deadline: say so (it used to vanish without a word).
	Net.On("Burrow.HeldExpired", function(heldId: string, coins: number?)
		local name: string? = nil
		for position, entry in heldQueue do
			if entry.heldId == heldId then
				name = HudController.DisplayName(entry.species, entry.mutation, entry.size)
				table.remove(heldQueue, position)
				break
			end
		end
		local paid = if type(coins) == "number" then coins else 0
		if name or paid > 0 then
			local now = os.clock()
			if now >= expiredUntil then
				expiredCount, expiredCoins = 0, 0
			end
			expiredCount += 1
			expiredCoins += paid
			expiredUntil = now + HELD.expiredBannerSeconds
			local text = if expiredCount > 1 then `Time's up! {expiredCount} animals were let go: +{Ui.number(expiredCoins)} coins`
				elseif name then `Time's up! The {name} was let go: +{Ui.number(paid)} coins`
				else `Time's up! An animal that did not fit was let go: +{Ui.number(paid)} coins`
			HudController.Banner(text, Ui.rgb(HELD.expiredColor), HELD.expiredBannerSeconds)
		end
		showNextHeld()
	end)
	local nextTimer = 0
	RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if now >= nextTimer then
			nextTimer = now + HELD.refreshSeconds
			refreshTimer()
		end
	end)
	task.spawn(function()
		local result = Net.Request("Burrow.Snapshot")
		if result.ok then
			for _, burrow in result.data do
				apply(burrow.plot, burrow.userId, burrow.rooms, burrow.animals)
			end
		end
	end)
end

return BurrowController
