--!strict
-- Dig for Animals: PassService (server)
-- Install: ServerScriptService/Game/Services/PassService (ModuleScript)
--
-- What the three launch game passes do (S5, 2026-12-12; Max's picks 2026-12-10: x2 Coins 399, Fast Dig 199, VIP 249,
-- "Middle"). Ownership, the purchase prompt and the attributes Pass_<key> are the library's Shop (LihFolkConfig.passes,
-- ids in GameConfig.PassIds; an id of 0 means NOT ON SALE and the prompt is refused). This module only applies them:
--   * DoubleCoins: the plot's coins per second x GameConfig.Passes.DoubleCoins.incomeMultiplier, online and offline
--     (IncomeService). Not through Currency.AddMultiplier, whose cap is the last rebirth's multiplier. Coin packs are
--     priced on income without it (the pass doubles income, not packs). A paid modifier: the Shop refuses the prompt to
--     accounts that may not buy paid random items, and the client hides the card for them (Max: "Hide in-game for
--     them"); one bought on the game's page still works (we never take a paid benefit away).
--   * FastDig: the shovel's fall and the animal's ride home take 1/speed of their time (DiveService times the show with
--     DropSpeed and sends it as drop.speed; DropController plays it). The reveal itself is unchanged. Changes no odds.
--   * Vip: a gold name over the head (a BillboardGui on the character, the default name hidden), a gold [VIP] chat tag
--     (the client's ChatTags, from the Pass_Vip attribute) and VIP on the plot sign (PlotService). Looks only.
-- Status: run in Studio 2026-12-12 through DevTools "Pass" (the ids are 0): x2 Coins took plot income 18 -> 36/s and
-- back, coin packs stayed priced at 18/s; Fast Dig sent drop.speed = 1.5; VIP put the gold name on, hid the default
-- name and made the sign gold "VIP <name>". Not run: a real pass bought or owned (needs the ids, staging).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Lib = ServerScriptService:WaitForChild("LihFolk") :: any
local Shop = require(Lib.Shop)

export type Config = {
	DoubleCoins: { incomeMultiplier: number },
	FastDig: { speed: number },
	Vip: { color: { number }, nameOffset: number },
}

local PassService = {}

local cfg: Config? = nil
local vipChanged: { (Player, boolean) -> () } = {}
local studioOwned: { [Player]: { [string]: boolean } } = {} -- DevTools' "Pass" action, Studio only

local function owns(player: Player, key: string): boolean
	if Shop.OwnsPass(player, key) then
		return true
	end
	local fake = studioOwned[player]
	return fake ~= nil and fake[key] == true
end

local function config(): Config
	return assert(cfg, "PassService: Init first")
end

function PassService.Owns(player: Player, key: string): boolean
	return owns(player, key)
end

-- The x2 Coins pass's factor on plot income (1 without the pass).
function PassService.IncomeMultiplier(player: Player): number
	return if owns(player, "DoubleCoins") then config().DoubleCoins.incomeMultiplier else 1
end

-- The Fast Dig pass's speed for the shovel drop (1 without the pass).
function PassService.DropSpeed(player: Player): number
	return if owns(player, "FastDig") then config().FastDig.speed else 1
end

-- Calls fn(player, owns) when a player's VIP pass is known to be owned or bought (PlotService's sign).
function PassService.OnVipChanged(fn: (Player, boolean) -> ())
	table.insert(vipChanged, fn)
end

local function vipName(player: Player, character: Model)
	local head = character:FindFirstChild("Head")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not head or not humanoid then
		return
	end
	local old = head:FindFirstChild("VipName")
	if old then
		old:Destroy()
	end
	if not owns(player, "Vip") then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
		return
	end
	local c = config().Vip
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None -- the gold name takes its place
	local bill = Instance.new("BillboardGui")
	bill.Name = "VipName"
	bill.Size = UDim2.fromOffset(220, 44)
	bill.StudsOffset = Vector3.new(0, c.nameOffset, 0)
	bill.MaxDistance = 100
	bill.ResetOnSpawn = false
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Text = `[VIP] {player.DisplayName}`
	label.TextColor3 = Color3.fromRGB(c.color[1], c.color[2], c.color[3])
	label.TextStrokeTransparency = 0
	label.TextStrokeColor3 = Color3.fromRGB(60, 40, 0)
	label.Parent = bill
	bill.Adornee = head
	bill.Parent = head
end

local function refreshVip(player: Player)
	local character = player.Character
	if character then
		vipName(player, character)
	end
	local has = owns(player, "Vip")
	for _, fn in vipChanged do
		task.spawn(fn, player, has)
	end
end

-- DevTools' "Pass" action (Studio only): acts as if the player owned the pass, attribute and looks included.
function PassService.StudioSet(player: Player, key: string, on: boolean): boolean
	if not RunService:IsStudio() or not (cfg and table.find((cfg :: any).order, key)) then
		return false
	end
	studioOwned[player] = studioOwned[player] or {}
	studioOwned[player][key] = on
	player:SetAttribute(`Pass_{key}`, on or Shop.OwnsPass(player, key))
	if key == "Vip" then
		refreshVip(player)
	end
	return true
end

function PassService.Init(newConfig: Config)
	assert(newConfig.DoubleCoins.incomeMultiplier >= 1, "PassService: DoubleCoins.incomeMultiplier >= 1")
	assert(newConfig.FastDig.speed >= 1 and newConfig.FastDig.speed <= 3, "PassService: FastDig.speed in 1..3")
	assert(#newConfig.Vip.color == 3, "PassService: Vip.color is { r, g, b }")
	cfg = newConfig

	Shop.PassChanged:Connect(function(player: Player, key: string)
		if key == "Vip" then
			refreshVip(player)
		end
	end)
	local function watch(player: Player)
		player.CharacterAdded:Connect(function(character: Model)
			character:WaitForChild("Head", 10)
			character:WaitForChild("Humanoid", 10)
			if character.Parent then
				vipName(player, character)
			end
		end)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(function(player: Player)
		studioOwned[player] = nil
	end)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
end

return PassService
