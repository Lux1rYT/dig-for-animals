--!strict
-- BiomeRevealPreview (LocalScript, StarterPlayerScripts): the trigger of the biome reveal in the world place
-- (research/phase3/reveal_spec_v001.md). Five times a second it checks the character. When the character has stood on
-- ground (Humanoid.FloorMaterial not Air) for two checks in a row inside a biome, under its ceiling, it plays that
-- biome's reveal, the first time only: once per biome per session here, while the game keeps a profile flag
-- (BiomesSeen). A fall, a drop or a teleport therefore never starts it in mid-air. A biome counts as seen only when its
-- reveal started. The player attribute BiomeRevealReset (set by Dev.actions.revealTest on the server) forgets the seen
-- biomes, so a play test can replay one.
-- Its "own floor" is the world place's test floor (World._Test.TestFloor and TestFloorEdge); in the game it is the
-- player's dig layer.
-- Data: ReplicatedStorage.WorldReveal.BiomeRevealData, generated from WorldConfig by BiomeReveal.install.
-- A preview only: no remotes, no gameplay state. Source of truth: art/world/gen in the repo.
-- v2 (2026-12-02): after the static review (grounded trigger, pcall, seen on success, the reset attribute).
-- Status: run in Studio 2026-12-02 (play solo: a full reveal, the cut path, a skip with Space, a death mid-reveal; all restore). Not run: reduced motion, touch, gamepad, phones.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local CHECK_SECONDS = 0.2 -- how often the character is checked
local GROUNDED_CHECKS = 2 -- checks in a row on ground before a reveal starts
local TELEPORT_STUDS = 20 -- a move this long between two checks is a teleport: the count of ground checks starts again
local CAMERA_NEAR = 40 -- studs: the player's camera must have caught up with the character (it lags a teleport)
local RESET_ATTRIBUTE = "BiomeRevealReset"

local folder = ReplicatedStorage:WaitForChild("WorldReveal")
local Data = require(folder:WaitForChild("BiomeRevealData")) :: any
local RevealPlayer = require(folder:WaitForChild("BiomeRevealPlayer")) :: any

local player = Players.LocalPlayer
local seen: { [number]: boolean } = {}
local grounded = 0
local lastPosition: Vector3? = nil

player:GetAttributeChangedSignal(RESET_ATTRIBUTE):Connect(function()
	table.clear(seen)
end)

-- The prototype's "own floor": the test floor and its edge ring, if they are streamed in.
local function ownFloor(): { Instance }
	local roots: { Instance } = {}
	local world = Workspace:FindFirstChild("World")
	local test = world and world:FindFirstChild("_Test")
	if test then
		for _, name in { "TestFloor", "TestFloorEdge" } do
			local found = test:FindFirstChild(name)
			if found then
				table.insert(roots, found)
			end
		end
	end
	return roots
end

-- The biome whose reveal is due for a character standing at height y, if any.
local function due(y: number): any
	for _, entry in Data.biomes do
		if not seen[entry.index] and y < entry.ceilingY and y > entry.bottomY then
			return entry
		end
	end
	return nil
end

while true do
	task.wait(CHECK_SECONDS)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local onGround = humanoid ~= nil and humanoid.Health > 0 and humanoid.FloorMaterial ~= Enum.Material.Air
	-- a teleport (or a fall) restarts the count, and the camera must be back with the character: the reveal starts from
	-- the player's camera and returns to it (the first play test started one from the hub's camera after a teleport)
	local position = if root and root:IsA("BasePart") then root.Position else nil
	local jumped = position ~= nil and lastPosition ~= nil and (position - lastPosition).Magnitude > TELEPORT_STUDS
	lastPosition = position
	local camera = Workspace.CurrentCamera
	local cameraNear = position ~= nil and camera ~= nil and (camera.CFrame.Position - position).Magnitude < CAMERA_NEAR
	grounded = if onGround and cameraNear and not jumped and not RevealPlayer.busy() then grounded + 1 else 0
	if grounded >= GROUNDED_CHECKS and root and root:IsA("BasePart") then
		local entry = due(root.Position.Y)
		if entry then
			grounded = 0
			local ok, started = pcall(RevealPlayer.play, entry, Data.params, ownFloor())
			if ok and started then
				seen[entry.index] = true
			elseif not ok then
				warn("BiomeReveal: the reveal of " .. tostring(entry.name) .. " failed: " .. tostring(started))
				seen[entry.index] = true -- do not retry a reveal that throws every time
			end
		end
	end
end
