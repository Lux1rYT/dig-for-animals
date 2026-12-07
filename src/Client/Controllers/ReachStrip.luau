--!strict
-- Dig for Animals: ReachStrip (client controller)
-- Install: StarterPlayerScripts/Client/Controllers/ReachStrip (ModuleScript)
--
-- Wires the GUI chat's dig reach strip (Gui/DigReach, round 24; Max approved it as drawn on 2026-12-05, G27): while
-- you train at your boulder it shows how deep your Dig Power lets you dig, the level you are digging into, and the Dig
-- Power still missing for the next one.
-- The training ladder's button (Max approved proposal R24 on 2026-12-05; the ladder stops at x16): `offer` is the next
-- step (PaidMath.nextStep over GameConfig.Training and the TrainingMultiplier attribute) with ROBLOX'S price
-- (ProductPrice: never a stored number; no price yet = no button), `cap` the top step once it is owned. The button
-- sends only Shop.PromptProduct(<that step's product key>): the server checks the order and prompts.
--   * Everything shown is read from what the server already publishes: the DigPower, SmashState and
--     TrainingMultiplier attributes and the world's biome rows (levelPower).
--   * A level is "<biome> I / II / III" (Pure/LevelMath); reach is the floor of the deepest open level, in metres.
--   * smash() on each Dig Power gain while training; opened() when training opens a level.
--   * If Gui/DigReach cannot be built the strip is skipped with a warning and training works as before.
-- Status: the display run in Studio 2026-12-05 with the attributes set by hand; the smash kick and the stamp not run.
-- The training ladder: the cap plate ("x16 TRAINING MAX") run in Studio 2026-12-05; the button (it needs a price from
-- Roblox) and its prompt request: reviewed, not run.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameShared = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local ArtConfig = require(GameShared:WaitForChild("ArtConfig")) :: any
local LevelMath = require(GameShared:WaitForChild("Pure"):WaitForChild("LevelMath"))
local PaidMath = require(GameShared:WaitForChild("Pure"):WaitForChild("PaidMath"))
local Net = require(ReplicatedStorage:WaitForChild("LihFolk"):WaitForChild("Net"))
local Feedback = require(ReplicatedStorage:WaitForChild("LihFolk"):WaitForChild("Feedback"))
local ProductPrice = require(script.Parent.ProductPrice)
local Ui = require(script.Parent.Ui)
local World = require(script.Parent.World)

local Gui = script.Parent.Parent:WaitForChild("Gui")

local ReachStrip = {}

local player = Players.LocalPlayer

local TRAINING_MESSAGES: { [string]: string } = {
	Unavailable = "That is not on sale yet.",
	AlreadyOwned = "You already own that step.",
	OutOfOrder = "Buy the step before it first.",
	NotReady = "One moment: your save is still loading.",
}

local function attr(name: string, default: any): any
	local value = player:GetAttribute(name)
	return if value == nil then default else value
end

local function training(): boolean
	local state = attr("SmashState", "Off")
	return state == "On" or state == "Warn"
end

local function colourOf(row: any): Color3
	local style = ArtConfig.Layers[row.id]
	return Ui.rgb(if style then style.shades[1] else row.color)
end

-- The training ladder's part of the strip: the next step with Roblox's price, or the cap once the top step is owned.
local function trainingOffer(): ({ multiplier: number, robux: number? }?, number?, string?)
	local T = GameConfig.Training
	local owned = PaidMath.owned(T.steps, attr("TrainingMultiplier", 1))
	local index, multiplier = PaidMath.nextStep(T.steps, owned)
	if not index or not multiplier then
		return nil, owned, nil -- the top step is owned: "x16 TRAINING MAX"
	end
	if T.enabled ~= true then
		return nil, nil, nil
	end
	local key = T.productKeys[index]
	return { multiplier = multiplier, robux = ProductPrice.get(key) }, nil, key
end

local function levelName(row: any, level: number): string
	return `{row.name} {LevelMath.roman(level)}`
end

-- The deepest level Dig Power has opened: biome index and level (biome 1 level I at the least).
local function deepestOpen(rows: { any }, power: number, count: number): (number, number)
	local biome, level = 1, 1
	for i, row in rows do
		if type(row.powerRequired) ~= "number" then
			break
		end
		local open = math.min(LevelMath.openLevels(row, power), count)
		if open < 1 then
			break
		end
		biome, level = i, open
		if open < count then
			break
		end
	end
	return biome, level
end

-- What the strip shows for a Dig Power, and the open level's number over the whole world (for opened()).
local function stateFor(power: number): ({ [string]: any }, number, string)
	local rows = World.rows()
	local count = GameConfig.Levels.count
	local biome, level = deepestOpen(rows, power, count)
	local here = rows[biome]
	local floor = LevelMath.floor(here, power, count)
	local nextBiome, nextLevel, nextPower = LevelMath.next(rows, power)
	local nextInfo: any = nil
	local beyond: Color3? = nil
	local progress = 1
	if nextBiome and nextLevel and nextPower then
		local from = LevelMath.gate(here, level)
		progress = if nextPower > from then math.clamp((power - from) / (nextPower - from), 0, 1) else 0
		nextInfo = { name = levelName(rows[nextBiome], nextLevel), color = colourOf(rows[nextBiome]), need = math.max(nextPower - power, 0) }
		local afterBiome = LevelMath.next(rows, nextPower)
		if afterBiome then
			beyond = colourOf(rows[afterBiome])
		end
	end
	local name = levelName(here, level)
	local offer, cap = trainingOffer()
	return {
		digging = training(),
		reach = `{math.floor(floor * GameConfig.Depth.metresPerStud + 0.5)} m`,
		here = { name = name, color = colourOf(here) },
		progress = progress,
		next = nextInfo,
		beyond = beyond,
		offer = offer, -- the next training step with Roblox's price (no price: the strip draws no button)
		cap = cap,
	}, (biome - 1) * count + level, name
end

function ReachStrip.Start()
	local ok, err = pcall(function()
		local DigReach = require(Gui:WaitForChild("DigReach")) :: any
		local Device = require(Gui:WaitForChild("Device")) :: any
		local gui = Ui.screen("DigReachHud", 5)
		local strip = DigReach.new(gui)
		strip.root.Visible = false

		local lastPower = attr("DigPower", 0)
		local _, lastOpen = stateFor(lastPower)
		local function refresh()
			local state = stateFor(attr("DigPower", 0))
			strip.root.Visible = state.digging
			strip.set(state)
		end
		Device.Watch(function()
			strip.layout(Device.Profile(gui))
		end, { gui })
		strip.layout(Device.Profile(gui))
		refresh()

		player:GetAttributeChangedSignal("SmashState"):Connect(refresh)
		-- The training ladder: Roblox's prices once (in the background), the owned step as it changes, and the
		-- button, which only asks the server to prompt the next step.
		ProductPrice.load(GameConfig.Training.productKeys, refresh)
		player:GetAttributeChangedSignal("TrainingMultiplier"):Connect(function()
			ProductPrice.load(GameConfig.Training.productKeys, refresh)
			refresh()
		end)
		local asking = false
		strip.buyPressed.Event:Connect(function(_multiplier: number)
			local _, _, key = trainingOffer()
			if not key or asking then
				return
			end
			asking = true
			local result = Net.Request("Shop.PromptProduct", key)
			asking = false
			if not result.ok then
				Feedback.Show("Training", TRAINING_MESSAGES[result.code] or Feedback.Text(result.code))
			end
		end)
		player:GetAttributeChangedSignal("DigPower"):Connect(function()
			local power = attr("DigPower", 0)
			local gained = power - lastPower
			lastPower = power
			local _, open, name = stateFor(power)
			refresh()
			if training() and gained > 0 then
				strip.smash()
				if open > lastOpen then
					strip.opened(string.upper(name))
				end
			end
			lastOpen = open
		end)
	end)
	if not ok then
		warn(`[ReachStrip] the dig reach strip could not be built (training works without it): {err}`)
	end
end

return ReachStrip
