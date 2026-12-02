--!strict
-- Dig for Animals: client bootstrap (the ONLY LocalScript)
-- Install: StarterPlayerScripts/Client/Main (LocalScript)
--
-- Starts the controllers in Controllers/. Controllers render server-owned
-- state and send intent through Net; they never decide outcomes.
-- Status: run in Studio (Phase 1).

local Controllers = script.Parent:WaitForChild("Controllers")

local World = require(Controllers:WaitForChild("World"))
local Sfx = require(Controllers:WaitForChild("Sfx"))
local Juice = require(Controllers:WaitForChild("Juice"))
local AnimalModels = require(Controllers:WaitForChild("AnimalModels"))
local HudController = require(Controllers:WaitForChild("HudController"))
local ShaftController = require(Controllers:WaitForChild("ShaftController"))
local BurrowController = require(Controllers:WaitForChild("BurrowController"))
local SmashController = require(Controllers:WaitForChild("SmashController"))
local ShopController = require(Controllers:WaitForChild("ShopController"))
local RebirthController = require(Controllers:WaitForChild("RebirthController"))
local HubController = require(Controllers:WaitForChild("HubController"))
local LeaderboardController = require(Controllers:WaitForChild("LeaderboardController"))
local ShovelController = require(Controllers:WaitForChild("ShovelController"))
local DiveController = require(Controllers:WaitForChild("DiveController"))

-- The map is built by the server and streams in; wait for it once here.
World.wait(60)

-- Order: the HUD first (others write into it), then the world, then input.
Sfx.Start()
Juice.Start()
AnimalModels.Start()
HudController.Start()
ShaftController.Start()
BurrowController.Start()
SmashController.Start()
ShopController.Start()
RebirthController.Start()
HubController.Start()
LeaderboardController.Start()
ShovelController.Start()
DiveController.Start()
