--!strict
-- Dig for Animals: client bootstrap (the ONLY LocalScript)
-- Install: StarterPlayerScripts/Client/Main (LocalScript)
--
-- Starts the controllers in Controllers/. Controllers render server-owned
-- state and send intent through Net; they never decide outcomes.
-- Status: run in Studio (Phase 1). The new world's controllers (S1, 2026-12-02: floors, reveals, ambience): reviewed, not run.

local Controllers = script.Parent:WaitForChild("Controllers")

local World = require(Controllers:WaitForChild("World"))
local Sfx = require(Controllers:WaitForChild("Sfx"))
local Juice = require(Controllers:WaitForChild("Juice"))
local AnimalModels = require(Controllers:WaitForChild("AnimalModels"))
local HudController = require(Controllers:WaitForChild("HudController"))
local BurrowController = require(Controllers:WaitForChild("BurrowController"))
local SmashController = require(Controllers:WaitForChild("SmashController"))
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
local SkyStandIn = require(Controllers:WaitForChild("SkyStandIn"))
local DiveController = require(Controllers:WaitForChild("DiveController"))

-- The world is the world chat's (Workspace.World); the server reads it and publishes the pit and its biomes
-- (ReplicatedStorage.WorldInfo). Wait for that once here (S1, 2026-12-02).
if not World.wait(60) then
	warn("[Client] the server never published the world (ReplicatedStorage.WorldInfo): the game cannot start")
	return
end

-- Order: the HUD first (others write into it), then the world, then input.
Sfx.Start()
Juice.Start()
AnimalModels.Start()
HudController.Start()
AmbienceController.Start()
FloorController.Start()
RevealController.Start()
DropController.Start() -- the shovel drop block-out (GameConfig.Drop; off by default)
BurrowController.Start()
SmashController.Start()
ShopController.Start()
RebirthController.Start()
HubController.Start()
LeaderboardController.Start()
ShovelController.Start()
ThrowStandIns.Start() -- D1's plain stand-ins (the snack chip, backpack full, MY ANIMALS)
SkyStandIn.Start() -- D2: the sky clock's watcher, the greybox event banner and the stand-in daylight
DiveController.Start()
