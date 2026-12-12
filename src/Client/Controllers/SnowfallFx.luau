--!strict
-- Dig for Animals: SnowfallFx (client, cosmetic)
-- Install: StarterPlayerScripts/Client/Controllers/SnowfallFx (ModuleScript)
--
-- The Snowfall sky event's snow (Christmas update, live 2026-12-24; Max picked the event 2026-12-09). Gentle, fat
-- flakes drifting down over the hub and into the pit, with a few warm twinkles, so it reads as a calm Christmas
-- snowfall and not as the Blizzard event (which is lighting only today: SkyLight.events.Blizzard).
--   SnowfallFx.start(fadeSeconds?)  the snow starts, its rate rising over fadeSeconds (default Config.fade)
--   SnowfallFx.stop(fadeSeconds?)   it thins out and the emitters go once the last flakes have landed
--   SnowfallFx.running()            true while it falls
-- How: one invisible anchored box per layer follows the camera, ahead of it along the look direction (so most flakes are in
-- view and the count stays low) and its layer's `above` studs over the camera, never lower than `above` over the hub
-- floor, so the snow falls into the pit from above its rim. Its emitters use Rate (the engine thins Rate on low graphics
-- quality; Emit would not), world space particles, and a slow gust that turns over minutes. With the camera
-- Config.underground studs below the hub floor (the biomes, the drop) the rate goes to 0; flakes already falling finish
-- higher up, so none reach the biomes. Reduced motion: no change needed (no camera move, no flash).
-- Budget (Rate x mean life): about 375 flakes alive at full rate on a PC; a touch screen (phone or tablet: the GUI's
-- Device rule, UserInputService.TouchEnabled) takes Config.touchScale of the rate (about 225). The game's GRAPHICS setting (GraphicsQuality, S3b) cuts it again: Medium
-- x0.75, Low x0.5 (a phone on Low about 113), applied here because this module sets Rate every frame and
-- GraphicsQuality lets go of an emitter whose owner sets its rate. Phones: keep the client under about 360 with a
-- reveal's ~150 on top: check on a phone.
-- Textures: VfxTextures snow, puff and star4 (other creators' public images, VFX Studio library; see the texture audit
-- of 2026-12-09). Our own flake art can replace them after an upload by Max.
-- Who wires it: game code (the event's start and end, from Shared/Sky: start when the Snowfall event begins, stop with
-- SkyLight.fadeSeconds before it ends). This file only draws. Status: VFX chat draft 2026-12-09; look approved by Max
-- 2026-12-11 ("Looks good"). Keep it out of the launch build: game code wires it after the switch (Dec 21-23).
-- Run in Studio (Play solo, PC) in the VFX chat's own copy of the world place (build/vfx-ref/snowfall/SnowfallPreview):
-- hub from the player's camera, the pit from its rim, the drop (snow stops below the hub floor - 40). Run 2026-12-11
-- in a Rojo build of test.project.json (build/vfx-ref/snowfall/SnowfallCheck2): the GRAPHICS setting High / Medium / Low
-- gave 77 / 57.75 / 38.5 flakes a second on PC and 46.2 / 34.65 / 23.1 on Studio's device simulator (Galaxy A16,
-- touch). Not run on a real phone; not wired.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local SnowfallFx = {}

SnowfallFx.Config = {
	underground = 40, -- the camera this far below the hub floor: the rate goes to 0
	fade = 5, -- seconds to start or stop (SkyLight.fadeSeconds)
	gust = { 2.4, 1.6, 140 }, -- sideways drift (x, z studs/s²) and the seconds one gust takes to turn round
	touchScale = 0.6, -- the rate on a touch screen (phones and tablets), before the GRAPHICS setting's share
	-- per layer: size = { start, peak, end } half-widths in studs; life and speed in seconds and studs/s; rate per second;
	-- above and ahead (studs) place the layer's box over and in front of the camera (above is also its least height over
	-- the hub floor); box is its width, height its depth (default 1); glow = LightEmission
	layers = {
		{ -- the fat flakes, the main layer, close in front of the camera so most of them are seen
			name = "Flakes", texture = "snow", box = 56, above = 16, ahead = 16, rate = 42, life = { 4, 5.5 }, speed = { 5, 7 },
			size = { 0.34, 0.46, 0.38 }, spin = { -50, 50 }, color = { 255, 255, 255 }, glow = 0.2, brightness = 2,
		},
		{ -- soft round flakes, smaller, wider and further: depth behind the fat ones
			name = "Soft", texture = "puff", box = 90, above = 22, ahead = 26, rate = 26, life = { 5, 7 }, speed = { 4, 5.5 },
			size = { 0.18, 0.26, 0.2 }, spin = { -20, 20 }, color = { 246, 250, 255 }, glow = 0.25, brightness = 2,
		},
		{ -- a few big flakes drifting close past the camera
			name = "Close", texture = "snow", box = 24, above = 12, ahead = 8, rate = 3, life = { 4, 5 }, speed = { 4, 5.5 },
			size = { 0.6, 0.8, 0.7 }, spin = { -35, 35 }, color = { 255, 255, 255 }, glow = 0.2, brightness = 2,
		},
		{ -- warm Christmas twinkles: flakes that catch the light for a moment
			name = "Twinkle", texture = "star4", box = 50, above = 6, ahead = 18, height = 18, rate = 6, life = { 0.7, 1.1 },
			speed = { 0.5, 1.5 }, size = { 0, 0.4, 0 }, spin = { -90, 90 }, color = { 255, 226, 150 }, glow = 0.55, brightness = 1.4,
		},
	},
}

local C = SnowfallFx.Config
local folder: Folder? = nil
local emitters: { [string]: { emitter: ParticleEmitter, part: Part, layer: any } } = {}
local level, target = 0, 0
local fadeFor = C.fade
local stepping: RBXScriptConnection? = nil
local started = 0

local function textureId(name: string): string
	local ok, VfxTextures = pcall(function()
		return require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("VfxTextures")) :: any
	end)
	local t = ok and VfxTextures and VfxTextures[name]
	return if t then t.id else "rbxasset://textures/particles/sparkles_main.dds"
end

-- the hub floor's height: World.restY (the client's World controller beside this one), else 0; read once per start
local function surfaceY(): number
	local ok, y = pcall(function()
		local W = require((script :: any).Parent.World) :: any
		return W.restY()
	end)
	return if ok and type(y) == "number" then y else 0
end
local floorY = 0
local touch = 1

-- the game's GRAPHICS setting: GraphicsQuality.Level() (1 Low, 2 Medium, 3 High) and GameConfig.Settings.graphics shares
local quality: any = nil
local shares: any = {}
local function readQuality()
	if quality ~= nil then
		return
	end
	local ok, Q = pcall(require, (script :: any).Parent:FindFirstChild("GraphicsQuality"))
	quality = if ok and type(Q) == "table" and type(Q.Level) == "function" then Q else false
	local ok2, G = pcall(function()
		return require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("GameConfig")) :: any
	end)
	shares = if ok2 and G.Settings and G.Settings.graphics then G.Settings.graphics else {}
end
local function gfxShare(): number
	local level = if quality then quality.Level() else 3
	if level <= 1 then
		return shares.lowParticleShare or 0.5
	elseif level == 2 then
		return shares.mediumParticleShare or 0.75
	end
	return 1
end

local function seq(a: number, b: number, c: number): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, a),
		NumberSequenceKeypoint.new(0.2, b),
		NumberSequenceKeypoint.new(1, c),
	})
end

local function build()
	local f = Instance.new("Folder")
	f.Name = "SnowfallFx"
	for _, L in C.layers do
		-- a Box emitter takes its box from the part it sits in: one part per layer, flat (or `height` tall)
		local p = Instance.new("Part")
		p.Name = L.name
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Transparency = 1
		p.Size = Vector3.new(L.box, L.height or 1, L.box)
		p.Parent = f
		local e = Instance.new("ParticleEmitter")
		e.Name = L.name
		e.Texture = textureId(L.texture)
		e.Shape = Enum.ParticleEmitterShape.Box
		e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
		e.EmissionDirection = Enum.NormalId.Bottom
		e.Rate = 0
		e.Lifetime = NumberRange.new(L.life[1], L.life[2])
		e.Speed = NumberRange.new(L.speed[1], L.speed[2])
		e.SpreadAngle = Vector2.new(8, 8)
		e.Rotation = NumberRange.new(0, 360)
		e.RotSpeed = NumberRange.new(L.spin[1], L.spin[2])
		e.Size = seq(L.size[1], L.size[2], L.size[3])
		-- fade in fast, hold, fade out over the last fifth (the flake lands or melts)
		e.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.08, 0),
			NumberSequenceKeypoint.new(0.8, 0),
			NumberSequenceKeypoint.new(1, 1),
		})
		e.Color = ColorSequence.new(Color3.fromRGB(L.color[1], L.color[2], L.color[3]))
		e.LightEmission = L.glow
		e.LightInfluence = 0.1 -- white matter that must read white in daylight (oneshot-vfx pitfall 24)
		e.Brightness = L.brightness
		e.ZOffset = 0
		e.LockedToPart = false
		e.Parent = p
		emitters[L.name] = { emitter = e, part = p, layer = L }
	end
	f.Parent = Workspace.CurrentCamera or Workspace
	folder = f
end

local function teardown()
	if stepping then
		stepping:Disconnect()
		stepping = nil
	end
	if folder then
		folder:Destroy()
	end
	folder = nil
	table.clear(emitters)
	level = 0
end

local function step(dt: number)
	local cam = Workspace.CurrentCamera
	if not cam or not folder then
		return
	end
	-- the fade: level runs toward target over fadeFor seconds
	local rate = if fadeFor > 0 then dt / fadeFor else 1
	level = if target > level then math.min(target, level + rate) else math.max(target, level - rate)
	local camCF = cam.CFrame
	local deep = camCF.Position.Y < floorY - C.underground
	local look = Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
	look = if look.Magnitude > 1e-3 then look.Unit else Vector3.zAxis
	local t = os.clock() - started
	local turn = t / C.gust[3] * math.pi * 2
	local wind = Vector3.new(C.gust[1] * math.sin(turn), 0, C.gust[2] * math.cos(turn * 0.7))
	local scale = level * touch * gfxShare()
	for _, s in emitters do
		local L = s.layer
		local y = math.max(camCF.Position.Y + L.above, floorY + L.above)
		local centre = Vector3.new(camCF.Position.X, y, camCF.Position.Z) + look * L.ahead
		s.part.CFrame = CFrame.new(centre)
		s.emitter.Acceleration = wind
		s.emitter.Rate = if deep then 0 else L.rate * scale
	end
	if level <= 0 and target <= 0 then
		-- every emitter is at 0: wait for the last flakes, then go
		local longest = 0
		for _, s in emitters do
			longest = math.max(longest, s.layer.life[2])
		end
		local folderNow = folder
		task.delay(longest, function()
			if folderNow == folder and target <= 0 then
				teardown()
			end
		end)
		if stepping then
			stepping:Disconnect()
			stepping = nil
		end
	end
end

function SnowfallFx.start(fadeSeconds: number?)
	fadeFor = fadeSeconds or C.fade
	target = 1
	if not folder then
		floorY = surfaceY()
		readQuality()
		local UserInputService = game:GetService("UserInputService")
		touch = if UserInputService.TouchEnabled then C.touchScale else 1
		build()
		started = os.clock()
	end
	if not stepping then
		stepping = RunService.RenderStepped:Connect(step)
	end
end

function SnowfallFx.stop(fadeSeconds: number?)
	fadeFor = fadeSeconds or C.fade
	target = 0
end

function SnowfallFx.running(): boolean
	return target > 0
end

return SnowfallFx
