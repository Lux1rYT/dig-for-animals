--!strict
-- Dig for Animals: ShovelStrike (client)
-- Install: StarterPlayerScripts/Client/Controllers/ShovelStrike (ModuleScript)
--
-- The power strike: a short, layered effect in the style of an anime ability (Max's reference, 2026-11-26), played
-- when a dig swing is a power swing. Layers in time order (vault: VFX Design Playbook, "the six phases of a hit"):
--   hot frame   a light pulse (the caller adds the screen flash and the camera shake for the local player)
--   body        a pillar of the shovel's element: white-hot core, element colour, dark shell
--   arcs        jagged lightning bolts, re-drawn every few frames
--   ground      shock rings, a glow pool, a ring of rocks that erupts and sinks back
--   secondary   flying chunks, spikes (crystal, bone, star metal), sparks, flames, drops
--   tail        toon smoke: solid balls that swell, darken and shrink away
-- Built from parts, beams, adornments and Roblox's own particle images, so nothing is uploaded. Cosmetic and client
-- only. Every number comes from ArtConfig.Strikes.
-- Status: run in Studio (2026-11-26): all six recipes play without errors; the magma strike checked in the shaft. Two players and a phone not tested.

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local ArtConfig = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("ArtConfig")) :: any

local ShovelStrike = {}

local S = ArtConfig.Strikes
local UP = Vector3.yAxis
local UPRIGHT = CFrame.Angles(0, 0, math.rad(90)) -- stands a Cylinder part (its axis is X) upright
local SMOOTH = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon
local OUT, IN = Enum.EasingDirection.Out, Enum.EasingDirection.In
local QUAD, BACK = Enum.EasingStyle.Quad, Enum.EasingStyle.Back

local EMBER = "rbxasset://textures/particles/fire_sparks_main.dds"
local FIRE = "rbxasset://textures/particles/fire_main.dds"
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local SOFT = "rbxasset://textures/particles/smoke_main.dds"
local SQUARE = "rbxasset://textures/particles/SquareParticle.png"

type Flying = { part: BasePart, velocity: Vector3, spin: Vector3, born: number, life: number, size: Vector3 }

local rng = Random.new()
local folder: Folder? = nil
local active = 0
local flying: { Flying } = {}
local stepping: RBXScriptConnection? = nil

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

function ShovelStrike.Folder(): Folder
	if not folder or not folder.Parent then
		local made = Instance.new("Folder")
		made.Name = "ShovelStrikes"
		made.Parent = Workspace
		folder = made
	end
	return folder :: Folder
end

local function make(model: Instance, shape: Enum.PartType?, size: Vector3, cframe: CFrame, color: Color3, material: Enum.Material, transparency: number?, class: string?): BasePart
	local part = Instance.new(class or "Part") :: any
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	if shape then
		part.Shape = shape
	end
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = material
	part.Transparency = transparency or 0
	part.Parent = model
	return part
end

local function tween(target: Instance, seconds: number, style: Enum.EasingStyle, direction: Enum.EasingDirection, goal: { [string]: any })
	TweenService:Create(target, TweenInfo.new(seconds, style, direction), goal):Play()
end

-- Runs fn later, unless the effect was already cleaned up.
local function after(model: Instance, seconds: number, fn: () -> ())
	task.delay(seconds, function()
		if model.Parent then
			fn()
		end
	end)
end

-- Flying chunks: one loop for all of them, gone when the last one lands.
local function step(dt: number)
	local now = os.clock()
	for index = #flying, 1, -1 do
		local f = flying[index]
		local age = now - f.born
		if age >= f.life or not f.part.Parent then
			f.part:Destroy()
			table.remove(flying, index)
		else
			f.velocity += Vector3.new(0, -S.gravity, 0) * dt
			local shrink = math.clamp((f.life - age) / (f.life * 0.4), 0, 1)
			f.part.Size = f.size * shrink
			f.part.CFrame = (f.part.CFrame + f.velocity * dt) * CFrame.Angles(f.spin.X * dt, f.spin.Y * dt, f.spin.Z * dt)
		end
	end
	if #flying == 0 and stepping then
		stepping:Disconnect()
		stepping = nil
	end
end

local function fling(part: BasePart, velocity: Vector3, life: number)
	table.insert(flying, { part = part, velocity = velocity, spin = Vector3.new(rng:NextNumber(-9, 9), rng:NextNumber(-9, 9), rng:NextNumber(-9, 9)), born = os.clock(), life = life, size = part.Size })
	if not stepping then
		stepping = RunService.RenderStepped:Connect(step)
	end
end

local function around(index: number, count: number): Vector3
	local angle = (index / count) * math.pi * 2 + rng:NextNumber(-0.3, 0.3)
	return Vector3.new(math.cos(angle), 0, math.sin(angle))
end

-- body: a column that shoots up, then thins out and fades
local function pillar(model: Instance, origin: Vector3, height: number, radius: number, color: Color3, material: Enum.Material, transparency: number, hold: number, fade: number)
	local d = radius * 2
	local column = make(model, Enum.PartType.Cylinder, Vector3.new(0.6, d, d), CFrame.new(origin + UP * 0.3) * UPRIGHT, color, material, transparency)
	local top = CFrame.new(origin + UP * height / 2) * UPRIGHT
	tween(column, S.rise, QUAD, OUT, { Size = Vector3.new(height, d, d), CFrame = top })
	after(model, S.rise + hold, function()
		tween(column, fade, QUAD, IN, { Size = Vector3.new(height * 1.1, d * 0.06, d * 0.06), CFrame = CFrame.new(origin + UP * height * 0.55) * UPRIGHT, Transparency = 1 })
	end)
end

-- ground: a flat ring that grows while it fades
local function ring(model: Instance, anchor: BasePart, color: Color3, from: number, to: number, seconds: number, delay: number, band: number, transparency: number)
	local adorn = Instance.new("CylinderHandleAdornment")
	adorn.Adornee = anchor
	adorn.Color3 = color
	adorn.Height = 0.14
	adorn.Radius = from
	adorn.InnerRadius = from * (1 - band)
	adorn.CFrame = CFrame.new(0, 0.12, 0) * CFrame.Angles(math.rad(90), 0, 0)
	adorn.Transparency = 1
	adorn.Parent = anchor
	after(model, delay, function()
		adorn.Transparency = transparency
		tween(adorn, seconds, QUAD, OUT, { Radius = to, InnerRadius = to * (1 - band * 0.35), Transparency = 1 })
	end)
end

-- arcs: a jagged bolt of straight beams between jittered points, re-drawn a few times
local function bolt(model: Instance, anchor: BasePart, from: Vector3, to: Vector3, color: Color3, hot: Color3, width: number)
	local segments = S.boltSegments
	local points: { Attachment } = {}
	for index = 0, segments do
		local point = Instance.new("Attachment")
		point.Parent = anchor
		points[index + 1] = point
	end
	local axis = to - from
	local side = axis:Cross(Vector3.new(0.31, 0.17, 0.93)).Unit
	local side2 = axis:Cross(side).Unit
	local function redraw()
		for index = 0, segments do
			local sway = if index == 0 then 0 else axis.Magnitude * S.boltSway
			points[index + 1].WorldPosition = from + axis * (index / segments) + side * rng:NextNumber(-sway, sway) + side2 * rng:NextNumber(-sway, sway)
		end
	end
	redraw()
	local beams: { Beam } = {}
	for index = 1, segments do
		for pass = 1, 2 do -- 1 = coloured body, 2 = thin white core
			local beam = Instance.new("Beam")
			beam.Attachment0 = points[index]
			beam.Attachment1 = points[index + 1]
			beam.FaceCamera = true
			beam.Segments = 1
			beam.LightEmission = if pass == 1 then 0.6 else 1
			beam.LightInfluence = 0
			beam.Brightness = if pass == 1 then 3 else 6
			local thin = if pass == 1 then 1 else 0.38
			beam.Width0 = width * thin * (1 - (index - 1) / segments * 0.7)
			beam.Width1 = width * thin * (1 - index / segments * 0.7)
			beam.Color = ColorSequence.new(if pass == 1 then color else hot)
			beam.Transparency = NumberSequence.new(0)
			beam.ZOffset = if pass == 1 then 0 else 0.2
			beam.Parent = anchor
			table.insert(beams, beam)
		end
	end
	for flicker = 1, S.boltFlickers do
		after(model, flicker * S.boltFrame, redraw)
	end
	after(model, (S.boltFlickers + 1) * S.boltFrame, function()
		for _, beam in beams do
			beam:Destroy()
		end
	end)
end

local function burst(anchor: Attachment, count: number, props: { [string]: any })
	local emitter = Instance.new("ParticleEmitter") :: any
	emitter.Enabled = false
	emitter.LightInfluence = 0
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.EmissionDirection = Enum.NormalId.Top
	for key, value in props do
		emitter[key] = value
	end
	emitter.Parent = anchor
	emitter:Emit(count)
end

local function seq(points: { { number } }): NumberSequence
	local keys = {}
	for _, p in points do
		table.insert(keys, NumberSequenceKeypoint.new(p[1], p[2]))
	end
	return NumberSequence.new(keys)
end

-- Plays one strike at a point on the ground.
--   recipe   one entry of ArtConfig.Strikes (earth, or a band)
--   options  scale, ground (colour of the layer being dug), lite (far away: pillar, rings, arcs and light only),
--            rainbow (the last shovel)
function ShovelStrike.Play(origin: Vector3, recipe: any, options: { scale: number?, ground: Color3?, lite: boolean?, rainbow: boolean?, palette: any }?)
	local opts = options or {}
	local s = (recipe.scale or 1) * (opts.scale or 1)
	local lite = opts.lite == true or active >= S.maxFull
	local pal = opts.palette or recipe -- the shovel's own colours when the caller has them
	local main, hot, dark = rgb(pal.main), rgb(pal.hot), rgb(pal.dark)
	local ground = opts.ground or rgb(S.earth.dark)
	local hue = rng:NextNumber()
	local function tone(index: number): Color3 -- the element colour, or a walk round the rainbow
		return if opts.rainbow then Color3.fromHSV((hue + index * 0.17) % 1, 0.75, 1) else main
	end

	local model = Instance.new("Model")
	model.Name = "Strike"
	model.Parent = ShovelStrike.Folder()
	Debris:AddItem(model, S.life)
	active += 1
	task.delay(S.life * 0.6, function()
		active -= 1
	end)

	local anchor = make(model, nil, Vector3.one, CFrame.new(origin), main, SMOOTH, 1)
	local centre = Instance.new("Attachment")
	centre.Parent = anchor

	-- hot frame: a light pulse
	local light = Instance.new("PointLight")
	light.Color = main
	light.Range = S.lightRange * s
	light.Brightness = 0
	light.Shadows = false
	light.Parent = centre
	tween(light, 0.05, QUAD, OUT, { Brightness = S.lightBrightness })
	after(model, 0.07, function()
		tween(light, 0.55, QUAD, IN, { Brightness = 0 })
	end)

	-- hot frame: a white-hot ball that pops to full size at once and is gone in a few frames
	local pop = make(model, Enum.PartType.Ball, Vector3.one * S.popSize * s * 0.5, CFrame.new(origin + UP * 0.6), hot, NEON, 0.05)
	tween(pop, 0.05, QUAD, OUT, { Size = Vector3.one * S.popSize * s })
	after(model, 0.06, function()
		tween(pop, 0.16, QUAD, IN, { Size = Vector3.one * 0.1, Transparency = 1 })
	end)

	-- body: pillar with a white core and a dark shell behind it, and thin streaks racing up round it
	if recipe.pillar then
		local height, radius = recipe.pillar.height * s, recipe.pillar.radius * s
		pillar(model, origin, height * 0.92, radius * 1.4, dark, SMOOTH, 0.6, 0.05, 0.26)
		pillar(model, origin, height, radius, tone(1), NEON, 0.45, 0.1, 0.42)
		pillar(model, origin, height * 1.06, radius * 0.36, hot, NEON, 0, 0.06, 0.3)
		for index = 1, if lite then 0 else S.streaks do
			local dir = around(index, S.streaks)
			local foot = origin + dir * radius * rng:NextNumber(1.1, 2.3)
			local tall = height * rng:NextNumber(0.35, 0.8)
			after(model, rng:NextNumber(0, 0.12), function()
				local streak = make(model, Enum.PartType.Cylinder, Vector3.new(0.4, 0.16 * s, 0.16 * s), CFrame.new(foot) * UPRIGHT, if index % 2 == 0 then hot else tone(index), NEON, 0.1)
				tween(streak, 0.16, QUAD, OUT, { Size = Vector3.new(tall, 0.2 * s, 0.2 * s), CFrame = CFrame.new(foot + UP * tall * 0.9) * UPRIGHT })
				after(model, 0.16, function()
					tween(streak, 0.2, QUAD, IN, { Size = Vector3.new(tall * 0.3, 0.03, 0.03), CFrame = CFrame.new(foot + UP * tall * 1.9) * UPRIGHT, Transparency = 1 })
				end)
			end)
		end
	end

	-- arcs
	for index = 1, if lite then math.min(recipe.bolts or 0, 2) else (recipe.bolts or 0) do
		local dir = around(index, recipe.bolts)
		local reach = rng:NextNumber(4.5, 8.5) * s
		bolt(model, anchor, origin + UP * 0.4, origin + dir * reach * 0.55 + UP * reach, if recipe.boltColor then rgb(recipe.boltColor) else tone(index + 2), hot, S.boltWidth * s)
	end

	-- ground: rings (bright over dark), glow pool
	for index = 1, recipe.rings or 0 do
		local delay = (index - 1) * 0.07
		local reach = (3.6 + index * 1.5) * s
		ring(model, anchor, dark, 0.8 * s, reach * 1.08, 0.5, delay, 0.5, 0.35)
		ring(model, anchor, if index == 1 then hot else tone(index), 0.6 * s, reach, 0.42, delay + 0.02, 0.3, 0.05)
	end
	if recipe.pool then
		local d = 5.6 * s
		local under = make(model, Enum.PartType.Cylinder, Vector3.new(0.1, d * 1.2, d * 1.2), CFrame.new(origin + UP * 0.06) * UPRIGHT, dark, SMOOTH, 0.35)
		local pool = make(model, Enum.PartType.Cylinder, Vector3.new(0.12, d * 0.5, d * 0.5), CFrame.new(origin + UP * 0.1) * UPRIGHT, tone(4), NEON, 0.1)
		tween(pool, 0.16, QUAD, OUT, { Size = Vector3.new(0.12, d, d) })
		after(model, 0.3, function()
			tween(pool, 0.6, QUAD, IN, { Transparency = 1 })
			tween(under, 0.7, QUAD, IN, { Transparency = 1 })
		end)
	end
	if lite then
		return
	end

	-- ground: a ring of rocks erupts, holds, sinks back
	local rockColor = if recipe.rockColor then rgb(recipe.rockColor) else ground
	for index = 1, recipe.rocks or 0 do
		local dir = around(index, recipe.rocks)
		local size = Vector3.new(rng:NextNumber(0.8, 1.5), rng:NextNumber(1, 1.9), rng:NextNumber(0.8, 1.4)) * s
		local at = origin + dir * rng:NextNumber(2.5, 3.4) * s
		local facing = CFrame.lookAt(at, at + dir) * CFrame.Angles(math.rad(-rng:NextNumber(16, 42)), rng:NextNumber(-0.5, 0.5), rng:NextNumber(-0.3, 0.3))
		local buried, raised = facing - UP * size.Y, facing + UP * size.Y * 0.18
		local glowing = recipe.rockGlow and index % 3 == 0
		local rock = make(model, nil, size * 0.5, buried, if glowing then tone(index) else rockColor:Lerp(Color3.new(0, 0, 0), rng:NextNumber(0, 0.25)), if glowing then NEON else SMOOTH)
		after(model, index * 0.008, function()
			tween(rock, 0.12, BACK, OUT, { Size = size, CFrame = raised })
		end)
		after(model, rng:NextNumber(0.6, 0.78), function()
			tween(rock, 0.3, QUAD, IN, { Size = size * 0.2, CFrame = buried })
		end)
	end

	-- secondary: spikes that erupt in a tighter ring
	for index = 1, recipe.spikes or 0 do
		local dir = around(index, recipe.spikes)
		local height, width = rng:NextNumber(2.4, 4.6) * s, rng:NextNumber(0.5, 0.95) * s
		local at = origin + dir * rng:NextNumber(1.5, 2.6) * s
		local facing = CFrame.lookAt(at, at + dir) * CFrame.Angles(math.rad(-rng:NextNumber(8, 26)), rng:NextNumber(-0.4, 0.4), 0)
		local colors = recipe.spikeColors
		local neon = recipe.spikeNeon and index % 2 == 0
		local color = if opts.rainbow then tone(index) else rgb(colors[(index - 1) % #colors + 1])
		local spike = make(model, nil, Vector3.new(width * 0.5, 0.2, width * 0.5), facing, color, if neon then NEON else SMOOTH, 0, "WedgePart")
		after(model, 0.02 + index * 0.012, function()
			tween(spike, 0.1, BACK, OUT, { Size = Vector3.new(width, height, width * 1.2), CFrame = facing * CFrame.new(0, height * 0.45, 0) })
		end)
		after(model, rng:NextNumber(0.55, 0.75), function()
			tween(spike, 0.26, QUAD, IN, { Size = Vector3.new(width * 0.2, 0.2, width * 0.2), CFrame = facing })
		end)
	end

	-- secondary: chunks thrown up and out
	for index = 1, recipe.chunks or 0 do
		local dir = around(index, recipe.chunks)
		local glowing = recipe.rockGlow and index % 2 == 0
		local size = rng:NextNumber(0.3, 0.7) * s
		local chunk = make(model, nil, Vector3.one * size, CFrame.new(origin + dir * 0.8 * s + UP * 0.5), if glowing then tone(index) else rockColor, if glowing then NEON else SMOOTH)
		fling(chunk, dir * rng:NextNumber(5, 13) * s + UP * rng:NextNumber(18, 30) * math.sqrt(s), rng:NextNumber(0.55, 0.95))
	end

	-- secondary: dark blades that spin away (the dark shapes that give a bright effect its contrast)
	for index = 1, recipe.shards or 0 do
		local dir = around(index, recipe.shards)
		local blade = make(model, nil, Vector3.new(0.14, rng:NextNumber(1.6, 2.8), rng:NextNumber(0.6, 1)) * s, CFrame.lookAt(origin + UP, origin + UP + dir), if index % 3 == 0 then tone(index) else dark, if index % 3 == 0 then NEON else SMOOTH, 0, "WedgePart")
		fling(blade, dir * rng:NextNumber(9, 17) * s + UP * rng:NextNumber(14, 26) * math.sqrt(s), rng:NextNumber(0.5, 0.8))
	end

	-- secondary: particle bursts
	local flames, embers, drops, glitter = recipe.flames or 0, recipe.embers or 0, recipe.drops or 0, recipe.glitter or 0
	if flames > 0 then
		burst(centre, flames, { Texture = FIRE, Lifetime = NumberRange.new(0.3, 0.6), Speed = NumberRange.new(9, 20), SpreadAngle = Vector2.new(22, 22), Size = seq({ { 0, 1.6 * s }, { 0.4, 3.2 * s }, { 1, 0.8 * s } }), Transparency = seq({ { 0, 0.15 }, { 0.6, 0.3 }, { 1, 1 } }), LightEmission = 0.6, Brightness = 4, Drag = 2, Color = ColorSequence.new(hot, main) })
	end
	if embers > 0 then
		burst(centre, embers, { Texture = EMBER, Lifetime = NumberRange.new(0.5, 1.1), Speed = NumberRange.new(10, 26), SpreadAngle = Vector2.new(48, 48), Size = seq({ { 0, 0.7 * s }, { 1, 0 } }), Acceleration = Vector3.new(0, -14, 0), Drag = 1.5, LightEmission = 0.8, Brightness = 5, Color = ColorSequence.new(hot, main) })
	end
	if drops > 0 then
		burst(centre, drops, { Texture = SOFT, Lifetime = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(12, 24), SpreadAngle = Vector2.new(40, 40), Size = seq({ { 0, 0.5 * s }, { 1, 0.2 * s } }), Squash = seq({ { 0, 1.2 }, { 1, 0.4 } }), Transparency = seq({ { 0, 0 }, { 1, 0.3 } }), Acceleration = Vector3.new(0, -60, 0), LightEmission = 0.2, Brightness = 2, Color = ColorSequence.new(hot, main) })
	end
	if glitter > 0 then
		burst(centre, glitter, { Texture = if recipe.glitterSquare then SQUARE else SPARK, Lifetime = NumberRange.new(0.5, 1), Speed = NumberRange.new(6, 18), SpreadAngle = Vector2.new(70, 70), Size = seq({ { 0, 0 }, { 0.2, (if recipe.glitterSquare then 0.3 else 1.4) * s }, { 1, 0 } }), RotSpeed = NumberRange.new(-200, 200), Drag = 3, LightEmission = 0.7, Brightness = 4, Color = if opts.rainbow then ColorSequence.new(tone(1), tone(3)) else ColorSequence.new(hot, main) })
	end

	-- tail: toon smoke, solid balls that swell, darken and shrink away
	-- (now drawn by ShovelFx with textures; kept for recipes that still set puffs)
	if not recipe.puffs or recipe.puffs <= 0 then
		return
	end
	local from, to = rgb(recipe.puffFrom), rgb(recipe.puffTo)
	for index = 1, recipe.puffs or 0 do
		local dir = around(index, recipe.puffs)
		local start = origin + dir * rng:NextNumber(0.6, 1.5) * s + UP * rng:NextNumber(0.4, 1.1)
		local swell = start + dir * rng:NextNumber(1.2, 2.6) * s + UP * rng:NextNumber(0.5, 2.4) * s
		-- every third ball is dark from the start and a little bigger: lit tops over dark cores, not one flat colour
		local shadowed = index % 3 == 0
		local size = rng:NextNumber(2, 3.3) * s * (if shadowed then 1.2 else 1)
		local first = if shadowed then to:Lerp(from, 0.15) else from
		local puff = make(model, Enum.PartType.Ball, Vector3.one * size * 0.4, CFrame.new(start), first, SMOOTH)
		tween(puff, 0.24, QUAD, OUT, { Size = Vector3.one * size, Position = swell, Color = first:Lerp(to, 0.6) })
		after(model, 0.24, function()
			tween(puff, rng:NextNumber(0.45, 0.75), QUAD, IN, { Size = Vector3.one * 0.05, Position = swell + UP * rng:NextNumber(0.8, 2.2) * s + dir * 0.6 * s, Color = to })
		end)
	end
end

-- The recipe and size for a shovel tier: a band's own strike from tier 10, a plain earth hit below.
function ShovelStrike.For(tier: number): (any, number, boolean)
	local recipe = S.bands[math.ceil(tier / 3)]
	if recipe then
		return recipe, 1 + ((tier - 1) % 3) * S.tierStep, tier == S.rainbowTier
	end
	return S.earth, S.earthScale[1] + tier * S.earthScale[2], false
end

return ShovelStrike
