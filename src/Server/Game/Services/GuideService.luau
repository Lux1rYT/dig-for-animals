--!strict
-- Dig for Animals: GuideService (server)
-- Install: ServerScriptService/Game/Services/GuideService (ModuleScript)
--
-- Saves how far each player has got in the first-minute guide (GUI round 29, Max: "Yes, save progress"; the guide
-- slice of S3, 2026-12-12). The profile's "Guide" slice { v, done = { [step id] = true } } is published as the
-- attribute GuideDone (GuideMath.encode). GuideController (client) reads it and never shows a done step again, in any
-- session.
--   * On load: a profile that already had throws when the slice first loaded counts every step as done (Max: "Players
--     who already have throws count as done"; GuideMath.settle).
--   * The first throw: when the server's throw count (the Dives attribute, set by DiveService) goes above 0, the
--     first-throw steps (GameConfig.Guide.firstThrow) are done. Only the server marks them.
-- Remote: Guide.Done(step)   step: one of GameConfig.Guide.reported (the later steps; nothing sends them yet).
--                            Idempotent; changes nothing but that step's flag; no reward rides on it.
-- Status: run in Studio 2026-12-12 (a fresh profile; the first throw saved first_go,first_dig,first_throw; DevTools
-- Dives and Guide resets). Not run: Guide.Done (nothing sends it yet), a rejoin with a saved profile (staging).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local Lib = ServerScriptService:WaitForChild("LihFolk") :: any
local GameShared = ReplicatedStorage:WaitForChild("Game")

local Net = require(Shared:WaitForChild("Net"))
local PlayerData = require(Lib.PlayerData)
local GuideMath = require(GameShared:WaitForChild("Pure"):WaitForChild("GuideMath"))

local T = Net.T

export type Config = {
	guide: { on: boolean, steps: { string }, firstThrow: { string }, reported: { string } },
	rates: any, -- GameConfig.Guards.rates
}

local GuideService = {}

local cfg: Config? = nil

local function config(): Config
	assert(cfg, "GuideService.Init has not run")
	return cfg
end

local function sliceOf(profile: any): GuideMath.Saved
	local s = profile.Data.Guide
	if type(s) ~= "table" then
		s = {}
		profile.Data.Guide = s
	end
	return s
end

local function dives(profile: any): number
	local dig = profile.Data.Dig
	local n = if type(dig) == "table" then dig.Dives else nil
	return if type(n) == "number" then n else 0
end

-- Settles the slice and publishes it.
local function refresh(player: Player, profile: any)
	local c = config()
	local saved = sliceOf(profile)
	if GuideMath.settle(saved, dives(profile), c.guide.steps, c.guide.firstThrow) then
		PlayerData.MarkDirty(profile)
	end
	player:SetAttribute("GuideDone", GuideMath.encode(saved.done, c.guide.steps))
end

local function done(player: Player, step: string): Net.Result
	local profile = PlayerData.Get(player)
	if not profile then
		return Net.fail("NotReady")
	end
	local saved = sliceOf(profile)
	local set = saved.done
	if type(set) ~= "table" then
		refresh(player, profile)
		set = saved.done
	end
	if (set :: any)[step] ~= true then
		(set :: any)[step] = true
		PlayerData.MarkDirty(profile)
		player:SetAttribute("GuideDone", GuideMath.encode(set, config().guide.steps))
	end
	return Net.ok(nil)
end

-- The steps a player has finished (an empty set before the profile loads).
function GuideService.Done(player: Player): { [string]: boolean }
	local profile = PlayerData.Get(player)
	if not profile then
		return {}
	end
	return table.clone(sliceOf(profile).done or {})
end

-- Studio's DevTools: forget the player's guide progress (with Dives = 0 the first steps show again).
function GuideService.Reset(player: Player): boolean
	local profile = PlayerData.Get(player)
	if not profile then
		return false
	end
	profile.Data.Guide = { v = GuideMath.VERSION, done = {} }
	PlayerData.MarkDirty(profile)
	refresh(player, profile)
	return true
end

function GuideService.Init(newConfig: Config)
	assert(cfg == nil, "GuideService.Init called twice")
	local g = newConfig.guide
	assert(type(g) == "table" and type(g.steps) == "table" and #g.steps > 0, "GuideService: GameConfig.Guide.steps is missing")
	local known: { [string]: boolean } = {}
	for _, id in g.steps do
		assert(type(id) == "string" and #id <= 32 and not string.find(id, ",", 1, true), "GuideService: a step id must be a short string without commas")
		assert(not known[id], `GuideService: step {id} is listed twice`)
		known[id] = true
	end
	local reported: { [string]: boolean } = {}
	for _, id in g.firstThrow do
		assert(known[id], `GuideService: firstThrow names an unknown step {id}`)
	end
	for _, id in g.reported do
		assert(known[id], `GuideService: reported names an unknown step {id}`)
		assert(not table.find(g.firstThrow, id), `GuideService: {id} is marked by the server; no client may report it`)
		reported[id] = true
	end
	cfg = newConfig

	PlayerData.RegisterSlice("Guide", function()
		return { v = 0, done = {} } -- v 0: never settled (GuideMath.settle runs the "already has throws" rule once)
	end)

	Net.Handle("Guide.Done", {
		rate = newConfig.rates.GuideDone,
		args = { T.key(reported) },
		handler = done,
	})

	PlayerData.Loaded:Connect(function(player: Player, profile: any)
		refresh(player, profile)
		-- the first throw is banked: DiveService publishes the new count as Dives
		player:GetAttributeChangedSignal("Dives"):Connect(function()
			local current = PlayerData.Get(player)
			if current and dives(current) > 0 then
				refresh(player, current)
			end
		end)
	end)
	for _, player in Players:GetPlayers() do
		local profile = PlayerData.Get(player)
		if profile then
			refresh(player, profile)
		end
	end
end

return GuideService
