--!strict
-- Dig for Animals: GraphicsQuality (client)
-- Install: StarterPlayerScripts/Client/Controllers/GraphicsQuality (ModuleScript)
--
-- S3b (2026-12-10): the Settings' GRAPHICS row (Low / Medium / High, saved by the server as the attribute
-- Setting_Graphics; GameConfig.Settings). This client only, nothing sent anywhere:
--   High    the game as built (the default).
--   Medium  running particle emitters at GameConfig.Settings.graphics.mediumParticleShare of their rate, and lights cast
--           no shadows (PointLight, SpotLight, SurfaceLight; the world has none casting shadows on 2026-12-10).
--   Low     emitters at lowParticleShare, no light shadows, no global shadows, no bloom or sun rays.
--   Bursts fired with :Emit are left as they are.
-- Each change remembers what it replaced (an attribute on the instance) and puts it back on a higher setting, so the
-- world's own values are never lost. An emitter or light whose value something else changed since is left alone.
-- Status: written 2026-12-10, see the scripting plan's S3b section for what ran in Studio.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("GameConfig")) :: any

local GraphicsQuality = {}

local player = Players.LocalPlayer
local LEVEL: { [string]: number } = { Low = 1, Medium = 2, High = 3 }
local level = 3

-- the share of an emitter's rate that runs at this level (1 at High)
local function share(): number
	local g = GameConfig.Settings.graphics or {}
	if level <= 1 then
		return if type(g.lowParticleShare) == "number" then g.lowParticleShare else 0.5
	elseif level == 2 then
		return if type(g.mediumParticleShare) == "number" then g.mediumParticleShare else 0.75
	end
	return 1
end

-- one emitter or light, for the current level
local function apply(x: Instance)
	if x:IsA("ParticleEmitter") then
		local f = share()
		local base = x:GetAttribute("GfxBaseRate")
		if type(base) == "number" then
			if x.Rate ~= x:GetAttribute("GfxSetRate") then
				-- its owner changed the rate since: that rate stands, and this emitter is no longer ours
				x:SetAttribute("GfxBaseRate", nil)
				x:SetAttribute("GfxSetRate", nil)
				return
			end
			if f >= 1 then
				x.Rate = base
				x:SetAttribute("GfxBaseRate", nil)
				x:SetAttribute("GfxSetRate", nil)
			else
				x.Rate = base * f
				x:SetAttribute("GfxSetRate", x.Rate) -- read back: Rate is stored as a float
			end
		elseif f < 1 and x.Rate > 0 then
			x:SetAttribute("GfxBaseRate", x.Rate)
			x.Rate = x.Rate * f
			x:SetAttribute("GfxSetRate", x.Rate)
		end
	elseif x:IsA("Light") then
		local saved = x:GetAttribute("GfxShadows")
		if level <= 2 then
			if saved == nil and x.Shadows then
				x:SetAttribute("GfxShadows", true)
				x.Shadows = false
			end
		elseif saved == true then
			x.Shadows = true
			x:SetAttribute("GfxShadows", nil)
		end
	end
end

local function applyLighting()
	local saved = Lighting:GetAttribute("GfxGlobalShadows")
	if level <= 1 then
		if saved == nil then
			Lighting:SetAttribute("GfxGlobalShadows", Lighting.GlobalShadows)
			Lighting.GlobalShadows = false
		end
	elseif type(saved) == "boolean" then
		Lighting.GlobalShadows = saved
		Lighting:SetAttribute("GfxGlobalShadows", nil)
	end
	for _, effect in Lighting:GetChildren() do
		if effect:IsA("BloomEffect") or effect:IsA("SunRaysEffect") then
			local was = effect:GetAttribute("GfxEnabled")
			if level <= 1 then
				if was == nil then
					effect:SetAttribute("GfxEnabled", effect.Enabled)
					effect.Enabled = false
				end
			elseif type(was) == "boolean" then
				effect.Enabled = was
				effect:SetAttribute("GfxEnabled", nil)
			end
		end
	end
end

local function applyAll()
	applyLighting()
	for _, x in Workspace:GetDescendants() do
		apply(x)
	end
end

function GraphicsQuality.Level(): number
	return level
end

function GraphicsQuality.Start()
	local function read()
		local value = player:GetAttribute("Setting_Graphics")
		local new = LEVEL[if type(value) == "string" then value else GameConfig.Settings.defaults.Graphics] or 3
		if new ~= level then
			level = new
			applyAll()
		end
	end
	player:GetAttributeChangedSignal("Setting_Graphics"):Connect(read)
	Workspace.DescendantAdded:Connect(function(x: Instance)
		if level < 3 and (x:IsA("ParticleEmitter") or x:IsA("Light")) then
			task.defer(apply, x) -- after its creator has set its rate
		end
	end)
	Lighting.ChildAdded:Connect(function()
		if level <= 1 then
			task.defer(applyLighting)
		end
	end)
	read()
end

return GraphicsQuality
