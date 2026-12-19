--!strict
-- Dig for Animals: client bootstrap (the ONLY LocalScript)
-- Install: StarterPlayerScripts/Client/Main (LocalScript)
--
-- Starts the controllers in Controllers/. Controllers render server-owned
-- state and send intent through Net; they never decide outcomes.
-- Status: run in Studio (Phase 1). The new world's controllers (S1, 2026-12-02: floors, reveals, ambience): reviewed, not run.

local Controllers = script.Parent:WaitForChild("Controllers")

-- The camera's zoom-out limit first, so it holds from the first frame (ArtConfig.Camera.maxZoom: farther out, players
-- see the island's edge and the shaft under it; Max, 2026-12-07).
do
	local ArtConfig = require(game:GetService("ReplicatedStorage"):WaitForChild("Game"):WaitForChild("ArtConfig")) :: any
	game:GetService("Players").LocalPlayer.CameraMaxZoomDistance = ArtConfig.Camera.maxZoom
end

local World = require(Controllers:WaitForChild("World"))
local Sfx = require(Controllers:WaitForChild("Sfx"))
local Juice = require(Controllers:WaitForChild("Juice"))
local AnimalModels = require(Controllers:WaitForChild("AnimalModels"))
local HudController = require(Controllers:WaitForChild("HudController"))
local BurrowController = require(Controllers:WaitForChild("BurrowController"))
local SmashController = require(Controllers:WaitForChild("SmashController"))
local ReachStrip = require(Controllers:WaitForChild("ReachStrip"))
local ShopController = require(Controllers:WaitForChild("ShopController"))
local RebirthController = require(Controllers:WaitForChild("RebirthController"))
local HubController = require(Controllers:WaitForChild("HubController"))
local LeaderboardController = require(Controllers:WaitForChild("LeaderboardController"))
local ShovelController = require(Controllers:WaitForChild("ShovelController"))
local FloorController = require(Controllers:WaitForChild("FloorController"))
local RevealController = require(Controllers:WaitForChild("RevealController"))
local DropController = require(Controllers:WaitForChild("DropController"))
local AmbienceController = require(Controllers:WaitForChild("AmbienceController"))
local ThrowStandIns = require(Controllers:WaitForChild("ThrowStandIns"))
local OddsScreens = require(Controllers:WaitForChild("OddsScreens"))
local SkyStandIn = require(Controllers:WaitForChild("SkyStandIn"))
local SkyController = require(Controllers:WaitForChild("SkyController"))
local DiveController = require(Controllers:WaitForChild("DiveController"))
local PlotView = require(Controllers:WaitForChild("PlotView"))
local FenceController = require(Controllers:WaitForChild("FenceController")) -- fence levels (2026-12-18)
local StationController = require(Controllers:WaitForChild("StationController"))
local ShopScreens = require(Controllers:WaitForChild("ShopScreens"))
local GraphicsQuality = require(Controllers:WaitForChild("GraphicsQuality"))
local HudScreen = require(Controllers:WaitForChild("HudScreen"))
local GuideController = require(Controllers:WaitForChild("GuideController"))
local ChatTags = require(Controllers:WaitForChild("ChatTags")) -- S5: the VIP pass's chat tag
local OfflineScreen = require(Controllers:WaitForChild("OfflineScreen")) -- 2026-12-18: welcome back panel, leave line

-- The world is the world chat's (Workspace.World); the server reads it and publishes the pit and its biomes
-- (ReplicatedStorage.WorldInfo). Wait for that once here (S1, 2026-12-02).
if not World.wait(60) then
	warn("[Client] the server never published the world (ReplicatedStorage.WorldInfo): the game cannot start")
	return
end

-- Order: the HUD first (others write into it), then the world, then input.
Sfx.Start()
-- S4 (2026-12-10): the GUI's sound slots (Kit.sound) play through Sfx, with AudioConfig's ids, buses and cooldowns (the
-- GUI chat's UI sound list). Slots not listed stay silent: the drop's own moments (dig, strike, perfect, reveal, land)
-- have the game's sounds in DropController.
do
	local ok, Kit = pcall(function()
		return require(script.Parent:WaitForChild("Gui"):WaitForChild("Kit")) :: any
	end)
	if ok and Kit and Kit.setSoundPlayer then
		local UI_SOUND = { click = "Click", open = "UiOpen", close = "UiClose", banner = "Banner", guideDone = "GuideDone", guideEnd = "GuideEnd" }
		Kit.setSoundPlayer(function(slot: string, pitch: number?)
			local name = UI_SOUND[slot]
			if name then
				Sfx.play(name, nil, pitch)
			end
		end)
	end
end
Juice.Start()
AnimalModels.Start()
HudController.Start()
AmbienceController.Start()
FloorController.Start()
RevealController.Start()
DropController.Start() -- the shovel drop block-out (GameConfig.Drop; off by default)
BurrowController.Start()
SmashController.Start()
ReachStrip.Start() -- round 24 (G27): the dig reach strip while training, with the training ladder's button (R24)
ShopController.Start()
RebirthController.Start()
HubController.Start()
LeaderboardController.Start()
ShovelController.Start()
ThrowStandIns.Start() -- D1's plain stand-ins (the snack chip, backpack full, MY ANIMALS)
OddsScreens.Start() -- round 25 (G28): the styled Odds panel, the Index and the server-wide rare catch
SkyStandIn.Start() -- D2: the sky clock's watcher, the Lucky Hour stand-in line (and the greybox event line when not styled)
SkyController.Start() -- round 27 (G31): the GUI chat's sky pill in place of the greybox event line
DiveController.Start()
StationController.Start() -- S2: the station prompts open their panels; the Sell stand
PlotView.Start() -- S2: the stud animals on every plot, the podium, the caught animal's walk
FenceController.Start() -- fence levels (2026-12-18): a bought fence level builds in on the plot
GraphicsQuality.Start() -- S3b: the Settings' GRAPHICS row (Low / Medium / High)
ShopScreens.Start() -- S3b: the styled SHOVEL SHOP, SHOP, Upgrades, Snacks and Rebirth in place of the greybox panels
HudScreen.Start() -- S3a: the styled HUD, toasts and Settings in place of the greybox (last: it wires the panels above)
GuideController.Start() -- the guide slice of S3 (2026-12-12): the first-minute guide's first steps, on the styled HUD
ChatTags.Start()
OfflineScreen.Start() -- after HudScreen: CLAIM!'s coins fly to the styled HUD's counter
