--!strict
-- Dig for Animals: FxKit (client)
-- Install: StarterPlayerScripts/Client/Controllers/FxKit (ModuleScript)
--
-- The building blocks of the rare-find reveals, the animal auras and the shovel fanfare. Each one is a technique from
-- the showcase clips Max sent on 2026-11-30, redrawn for this game's candy look (bright colours, white cores, dark
-- outlines, voxel cubes) instead of the clips' anime look:
--   circle(cf, radius, palette, opts)   a magic circle: rings with dark outlines, tick marks, a star, a soft fill.
--                                       SurfaceGui shapes on a flat part, so it is crisp at any size and needs no
--                                       uploaded texture. Its Top face points along cf.UpVector (ground or backdrop).
--   shock(cf, r0, r1, seconds, palette) a bright ring over a dark one that expands and thins out (or implodes)
--   pillar(base, palette, opts)         a light shaft from above: three layered beams, wide and faint to thin and hot
--   emitter(parent, spec), host(...)    ParticleEmitters from short specs (VfxTextures names)
--   burst / flash / cubeBurst           one-shot sparkles, a hot star, voxel confetti thrown out
--   cube(size, colour, dark)            a voxel bit with a dark edge (SelectionBox)
--   bolt(a, b, palette)                 a jagged lightning arc that flickers out
--   rim(target, colour)                 an outline-only Highlight (vault: a rim, never a wash)
--   screen()                            the cut-scene layer: letterbox bars, white flash, edge glow, title card
--   grade(on, seconds)                  dims and greys the world with its own ColorCorrection (Max's Grade untouched)
--   shake(strength)                     camera shake on the local camera
--   focus(at, distance, seconds)        holds the camera on a point, then hands it back smoothly
--   animate(step)                       ONE Heartbeat loop for every moving layer, disconnected when idle
-- Everything is client-only, never collides or is queried, casts no shadow, and cleans itself up.
-- Status: run in Studio 2026-11-30 on a test stage (circle, shock, pillar, burst, flash, cubes, rim, screen, grade, freeze
-- seen on frozen frames). Not seen on screen: focus, shake, bolt.

local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local GameShared = ReplicatedStorage:WaitForChild("Game")
local Config = require(GameShared:WaitForChild("RareFxConfig")) :: any
local Textures = require(GameShared:WaitForChild("VfxTextures")) :: any

local K = Config.Kit
local FONT = Enum.Font.FredokaOne
local UP = Vector3.new(0, 1, 0)
local FLAT = CFrame.Angles(math.rad(90), 0, 0) -- a cylinder adornment's axis is its Z; this lays it along Y

local FxKit = {}

export type Palette = { main: Color3, hot: Color3, dark: Color3, accent: Color3, rainbow: boolean }

local rng = Random.new()
local folder: Folder? = nil
local live = 0 -- one-shot effects alive (Kit.maxEffects)

---------------------------------------------------------------------------------------------------------------------
-- Basics
---------------------------------------------------------------------------------------------------------------------

function FxKit.Folder(): Folder
	local current = folder
	if current and current.Parent then
		return current
	end
	local made = Instance.new("Folder")
	made.Name = "FxKit"
	made.Parent = Workspace
	folder = made
	return made
end

function FxKit.rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

function FxKit.palette(theme: { [string]: any }): Palette
	return {
		main = FxKit.rgb(theme.main),
		hot = FxKit.rgb(theme.hot),
		dark = FxKit.rgb(theme.dark),
		accent = FxKit.rgb(theme.accent),
		rainbow = theme.rainbow == true,
	}
end

-- Neon roughly doubles a part colour and clips it (measured 2026-11-27), so Neon parts get a darker part colour.
function FxKit.neonColor(c: Color3): Color3
	return Color3.new(c.R * 0.6, c.G * 0.6, c.B * 0.6)
end

function FxKit.make(className: string, props: { [string]: any }, parent: Instance?): any
	local inst = Instance.new(className)
	for key, value in props do
		(inst :: any)[key] = value
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end
local make = FxKit.make

function FxKit.part(props: { [string]: any }, parent: Instance?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = Vector3.new(0.2, 0.2, 0.2)
	for key, value in props do
		(p :: any)[key] = value
	end
	if parent then
		p.Parent = parent
	end
	return p
end

-- An invisible anchored part that carries attachments, adornments and emitters.
function FxKit.anchor(cf: CFrame, parent: Instance, size: Vector3?): Part
	return FxKit.part({ Name = "Anchor", Transparency = 1, CFrame = cf, Size = size or Vector3.new(0.2, 0.2, 0.2) }, parent)
end

-- A one-shot effect: a Model in the folder, gone after `life` seconds even if a layer fails (Debris).
-- Returns nil when too many one-shots are alive (important ones always play).
function FxKit.group(name: string, life: number?, important: boolean?): Model?
	if not important and live >= K.maxEffects then
		return nil
	end
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = FxKit.Folder()
	live += 1
	model.Destroying:Connect(function()
		live -= 1
	end)
	if life then
		-- Its life runs on the effect clock, so a frozen effect stays whole; Debris is only a last resort.
		local age = 0
		local lifetime = life
		FxKit.animate(function(dt: number): boolean
			if not model.Parent then
				return false
			end
			age += dt
			if age >= lifetime then
				model:Destroy()
				return false
			end
			return true
		end)
		Debris:AddItem(model, life + 120)
	end
	return model
end

function FxKit.ease(x: number): number -- smoothstep
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

function FxKit.easeOut(x: number): number -- cubic out
	x = math.clamp(x, 0, 1)
	return 1 - (1 - x) ^ 3
end

function FxKit.easeBack(x: number): number -- out-back: overshoots a little, then settles
	x = math.clamp(x, 0, 1)
	local c1 = 1.70158
	local c3 = c1 + 1
	return 1 + c3 * (x - 1) ^ 3 + c1 * (x - 1) ^ 2
end

---------------------------------------------------------------------------------------------------------------------
-- One loop for everything that moves
---------------------------------------------------------------------------------------------------------------------

type Step = (dt: number) -> boolean
local steps: { Step } = {}
local loop: RBXScriptConnection? = nil
local timeScale = 1

-- The effect clock's speed (vfxmith: one clock with an exact freeze). 0 freezes every moving layer and every
-- particle this module made, so a moment can be looked at; 1 is normal. Screen tweens are not frozen.
function FxKit.setTimeScale(scale: number)
	timeScale = math.max(0, scale)
	local current = folder
	if current then
		for _, d in current:GetDescendants() do
			if d:IsA("ParticleEmitter") then
				d.TimeScale = timeScale
			end
		end
	end
end

function FxKit.timeScale(): number
	return timeScale
end

-- step(dt) runs every frame until it returns false (or errors: it is dropped with a warning).
function FxKit.animate(step: Step)
	table.insert(steps, step)
	if loop then
		return
	end
	loop = RunService.Heartbeat:Connect(function(realDt: number)
		local dt = realDt * timeScale
		local i = 1
		while i <= #steps do
			local ok, keep = pcall(steps[i], dt)
			if ok and keep then
				i += 1
			else
				if not ok then
					warn("[FxKit] a layer stopped: " .. tostring(keep))
				end
				table.remove(steps, i)
			end
		end
		if #steps == 0 then
			local connection = loop
			loop = nil
			if connection then
				connection:Disconnect()
			end
		end
	end)
end

-- Runs fn(p) with p going 0 -> 1 over `seconds`, then done() once.
function FxKit.over(seconds: number, fn: (p: number) -> (), done: (() -> ())?)
	local t = 0
	FxKit.animate(function(dt: number): boolean
		t += dt
		local p = math.min(1, t / math.max(seconds, 1e-3))
		fn(p)
		if p >= 1 then
			if done then
				done()
			end
			return false
		end
		return true
	end)
end

---------------------------------------------------------------------------------------------------------------------
-- Sequences
---------------------------------------------------------------------------------------------------------------------

local function kp(t: number, v: number): NumberSequenceKeypoint
	return NumberSequenceKeypoint.new(t, v)
end

-- A number, { a, b, c } (start, middle, end) or { { t, v }, ... } -> NumberSequence.
function FxKit.seq(value: any, default: number): NumberSequence
	if typeof(value) == "NumberSequence" then
		return value
	end
	if type(value) == "number" then
		return NumberSequence.new(value)
	end
	if type(value) == "table" then
		if type(value[1]) == "table" then
			local keys = {}
			for _, point in value do
				table.insert(keys, kp(point[1], point[2]))
			end
			return NumberSequence.new(keys)
		elseif #value == 3 then
			return NumberSequence.new({ kp(0, value[1]), kp(0.5, value[2]), kp(1, value[3]) })
		elseif #value == 2 then
			return NumberSequence.new({ kp(0, value[1]), kp(1, value[2]) })
		end
	end
	return NumberSequence.new(default)
end

-- A Color3, a list of Color3 (spread evenly) or a ColorSequence -> ColorSequence.
function FxKit.colors(value: any): ColorSequence
	if typeof(value) == "ColorSequence" then
		return value
	end
	if typeof(value) == "Color3" then
		return ColorSequence.new(value)
	end
	if type(value) == "table" and #value >= 2 then
		local keys = {}
		for index, colour in value do
			table.insert(keys, ColorSequenceKeypoint.new((index - 1) / (#value - 1), colour))
		end
		return ColorSequence.new(keys)
	end
	if type(value) == "table" and #value == 1 then
		return ColorSequence.new(value[1])
	end
	return ColorSequence.new(Color3.new(1, 1, 1))
end

---------------------------------------------------------------------------------------------------------------------
-- Particles
---------------------------------------------------------------------------------------------------------------------

-- spec: texture (VfxTextures name), color, size, alpha, life {a, b}, rate, speed {a, b}, spread, accel, drag,
-- rot {a, b}, spin {a, b}, le, bright, z, locked, orient, dir, squash, shape, inward, style, li.
-- Textures without alpha (alpha = false) only work as pure glow: LightEmission is forced to 1 for them.
function FxKit.emitter(parent: Instance, spec: { [string]: any }): ParticleEmitter
	-- A texture is a VfxTextures name, a RareFxConfig.Textures name, or a raw "rbxasset..." id.
	local name = spec.texture
	local tex = if type(name) == "string" then (Textures[name] or Config.Textures[name]) else nil
	if not tex and type(name) == "string" and string.sub(name, 1, 8) == "rbxasset" then
		tex = { id = name }
	end
	local e = Instance.new("ParticleEmitter")
	e.TimeScale = timeScale
	e.Texture = if tex then tex.id else "rbxasset://textures/particles/sparkles_main.dds"
	e.Rate = spec.rate or 0
	e.Enabled = (spec.rate or 0) > 0
	local life = spec.life or { 0.6, 1 }
	e.Lifetime = NumberRange.new(life[1], life[2] or life[1])
	local speed = spec.speed or { 0, 0 }
	e.Speed = NumberRange.new(speed[1], speed[2] or speed[1])
	local spread = spec.spread or 0
	e.SpreadAngle = Vector2.new(spread, spread)
	e.Acceleration = spec.accel or Vector3.zero
	e.Drag = spec.drag or 0
	local rot = spec.rot or { 0, 0 }
	e.Rotation = NumberRange.new(rot[1], rot[2] or rot[1])
	local spin = spec.spin or { 0, 0 }
	e.RotSpeed = NumberRange.new(spin[1], spin[2] or spin[1])
	e.Size = FxKit.seq(spec.size, 0.5)
	e.Transparency = FxKit.seq(spec.alpha, 0)
	e.Color = FxKit.colors(spec.color)
	e.LightEmission = if tex and tex.alpha == false then 1 else (spec.le or 0)
	e.LightInfluence = spec.li or 0
	e.Brightness = (spec.bright or 1) * (if tex and tex.lift then tex.lift else 1)
	e.ZOffset = spec.z or 0
	e.LockedToPart = spec.locked == true
	e.Orientation = spec.orient or Enum.ParticleOrientation.FacingCamera
	e.EmissionDirection = spec.dir or Enum.NormalId.Top
	if spec.squash ~= nil then
		e.Squash = FxKit.seq(spec.squash, 0)
	end
	if spec.shape then
		e.Shape = spec.shape
		e.ShapeInOut = if spec.inward then Enum.ParticleEmitterShapeInOut.Inward else Enum.ParticleEmitterShapeInOut.Outward
		e.ShapeStyle = spec.style or Enum.ParticleEmitterShapeStyle.Volume
	end
	if tex and tex.grid then
		e.FlipbookLayout = if tex.grid == "4x4" then Enum.ParticleFlipbookLayout.Grid4x4 else Enum.ParticleFlipbookLayout.Grid2x2
		e.FlipbookMode = Enum.ParticleFlipbookMode.Loop
		e.FlipbookStartRandom = true
		e.FlipbookFramerate = NumberRange.new(0)
	end
	e.Parent = parent
	return e
end

-- True when FxKit can draw `name`: a VfxTextures or RareFxConfig.Textures name, or a raw "rbxasset..." id. An unknown
-- name would draw Roblox's default sparkle, so an effect whose texture is not uploaded yet checks this and leaves it out.
function FxKit.hasTexture(name: string?): boolean
	if type(name) ~= "string" then
		return false
	end
	return Textures[name] ~= nil or Config.Textures[name] ~= nil or string.sub(name, 1, 8) == "rbxasset"
end

-- An invisible part that shaped emitters use for their size (sphere, disc, box).
function FxKit.host(cf: CFrame, size: Vector3, parent: Instance): Part
	return FxKit.anchor(cf, parent, size)
end

-- Sparkle stars thrown out from a point: three emitters (main, white-hot, accent) so the colours mix.
-- texture: another image instead of the star (the voxel look throws square pixels).
function FxKit.burst(at: Vector3, pal: Palette, count: number, scale: number, parent: Instance, toward: Vector3?, texture: string?)
	local anchor = FxKit.anchor(CFrame.lookAt(at, at + (toward or UP)), parent)
	local attach = make("Attachment", { Name = "Burst" }, anchor)
	local base = {
		texture = texture or K.burstTexture,
		life = { 0.45, 0.85 },
		speed = { 8 * scale, 17 * scale },
		spread = 180,
		accel = Vector3.new(0, -16 * scale, 0),
		drag = 3,
		rot = { 0, 360 },
		spin = { -260, 260 },
		size = { { 0, 0 }, { 0.15, 0.95 * scale }, { 1, 0 } },
		le = 0.35,
		bright = 1.4,
	}
	local a = table.clone(base)
	a.color = pal.main
	local b = table.clone(base)
	b.color = pal.hot
	b.le = 0.8
	b.size = { { 0, 0 }, { 0.15, 0.7 * scale }, { 1, 0 } }
	local c = table.clone(base)
	c.color = pal.accent
	c.size = { { 0, 0 }, { 0.15, 0.6 * scale }, { 1, 0 } }
	FxKit.emitter(attach, a):Emit(math.ceil(count * 0.5))
	FxKit.emitter(attach, b):Emit(math.ceil(count * 0.3))
	FxKit.emitter(attach, c):Emit(math.ceil(count * 0.2))
end

-- A hot star that flashes for a frame or two: the hit frame (vault: small, short, ahead of the body).
function FxKit.flash(at: Vector3, pal: Palette, size: number, parent: Instance)
	local anchor = FxKit.anchor(CFrame.new(at), parent)
	local attach = make("Attachment", { Name = "Flash" }, anchor)
	FxKit.emitter(attach, {
		texture = K.flashTexture,
		color = pal.hot,
		life = { 0.12, 0.14 },
		size = { { 0, size * 0.6 }, { 0.3, size }, { 1, size * 1.1 } },
		alpha = { { 0, 0 }, { 0.5, 0.2 }, { 1, 1 } },
		rot = { 0, 360 },
		z = 2,
	}):Emit(1)
	FxKit.emitter(attach, {
		texture = K.sparkleTexture,
		color = pal.hot,
		life = { 0.22, 0.26 },
		size = { { 0, size * 0.9 }, { 0.4, size * 1.2 }, { 1, 0 } },
		rot = { 0, 0 },
		spin = { 90, 90 },
		le = 1,
		bright = 2,
		z = 3,
	}):Emit(1)
end

---------------------------------------------------------------------------------------------------------------------
-- Voxel bits
---------------------------------------------------------------------------------------------------------------------

-- A small cube with a dark edge: the game's voxel look in an effect.
function FxKit.cube(size: number, colour: Color3, dark: Color3, parent: Instance, neon: boolean?): Part
	local p = FxKit.part({
		Name = "Cube",
		Size = Vector3.new(size, size, size),
		Color = if neon then FxKit.neonColor(colour) else colour,
		Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic,
	}, parent)
	make("SelectionBox", { Adornee = p, Color3 = dark, LineThickness = math.max(0.02, size * 0.07), SurfaceTransparency = 1, Transparency = 0 }, p)
	return p
end

-- Voxel confetti: cubes thrown out (biased toward the viewer and up), falling, spinning, shrinking away.
function FxKit.cubeBurst(at: Vector3, colours: { Color3 }, dark: Color3, count: number, scale: number, parent: Instance, toward: Vector3?)
	local bias = toward or Vector3.zero
	local bits = {}
	for i = 1, count do
		local size = rng:NextNumber(0.22, 0.42) * scale
		local cube = FxKit.cube(size, colours[(i - 1) % #colours + 1], dark, parent, i % 3 == 0)
		cube.CFrame = CFrame.new(at)
		local dir = (rng:NextUnitVector() + bias * 0.7 + UP * 0.9)
		dir = if dir.Magnitude > 0.01 then dir.Unit else UP
		table.insert(bits, {
			part = cube,
			size = size,
			v = dir * rng:NextNumber(9, 17) * scale,
			spin = Vector3.new(rng:NextNumber(-9, 9), rng:NextNumber(-9, 9), rng:NextNumber(-9, 9)),
			rot = CFrame.Angles(rng:NextNumber(0, 6), rng:NextNumber(0, 6), 0),
		})
	end
	local t = 0
	local life = 1.25
	FxKit.animate(function(dt: number): boolean
		t += dt
		local shrink = 1 - FxKit.ease((t - life * 0.6) / (life * 0.4))
		for _, bit in bits do
			if bit.part.Parent then
				bit.v += Vector3.new(0, -34 * scale, 0) * dt
				bit.v *= (1 - math.min(0.9, 1.6 * dt))
				bit.rot = bit.rot * CFrame.Angles(bit.spin.X * dt, bit.spin.Y * dt, bit.spin.Z * dt)
				local pos = bit.part.Position + bit.v * dt
				bit.part.Size = Vector3.one * math.max(0.02, bit.size * shrink)
				bit.part.CFrame = CFrame.new(pos) * bit.rot
			end
		end
		if t >= life then
			for _, bit in bits do
				bit.part:Destroy()
			end
			return false
		end
		return true
	end)
end

---------------------------------------------------------------------------------------------------------------------
-- Rings (HandleAdornments: flat, unlit, no texture needed; vault lesson 2026-11-26)
---------------------------------------------------------------------------------------------------------------------

function FxKit.ringAdorn(anchor: BasePart, radius: number, width: number, colour: Color3, transparency: number, offset: CFrame?): CylinderHandleAdornment
	return make("CylinderHandleAdornment", {
		Adornee = anchor,
		CFrame = (offset or CFrame.identity) * FLAT,
		Height = K.ringHeight,
		Radius = radius,
		InnerRadius = math.max(0, radius - width),
		Color3 = colour,
		Transparency = transparency,
		AlwaysOnTop = false,
		ZIndex = 1,
	}, anchor)
end

-- A shock ring: white-hot over a slightly wider dark ring; expands (r1 > r0) or implodes (r1 < r0) and fades.
-- cf: position and the ring's normal (UpVector).
function FxKit.shock(cf: CFrame, r0: number, r1: number, seconds: number, pal: Palette, parent: Instance, width: number?)
	local anchor = FxKit.anchor(cf, parent)
	local w0 = width or math.max(0.35, math.max(r0, r1) * 0.16)
	-- The dark ring only edges the bright one (seen 2026-11-30: a thick opaque dark band read as mud on the lime floor).
	local dark = FxKit.ringAdorn(anchor, r0, w0 * 1.2, pal.dark, 0.5, CFrame.new(0, -0.03, 0))
	local bright = FxKit.ringAdorn(anchor, r0, w0, pal.hot, 0, nil)
	local body = FxKit.ringAdorn(anchor, r0, w0 * 0.55, pal.main, 0, CFrame.new(0, 0.02, 0))
	local expand = r1 >= r0
	FxKit.over(seconds, function(p: number)
		local e = if expand then FxKit.easeOut(p) else p * p
		local r = r0 + (r1 - r0) * e
		local w = math.max(0.05, w0 * (1 - p * 0.8))
		bright.Radius = r
		bright.InnerRadius = math.max(0, r - w)
		body.Radius = math.max(0.01, r - w * 0.2)
		body.InnerRadius = math.max(0, r - w * 0.75)
		dark.Radius = r + w * 0.15
		dark.InnerRadius = math.max(0, r - w * 1.05)
		local fade = math.clamp((p - 0.35) / 0.65, 0, 1)
		bright.Transparency = fade
		body.Transparency = fade
		dark.Transparency = 0.5 + 0.5 * fade
	end, function()
		anchor:Destroy()
	end)
end

---------------------------------------------------------------------------------------------------------------------
-- Magic circle (SurfaceGui shapes)
---------------------------------------------------------------------------------------------------------------------

export type Circle = {
	part: Part,
	gui: SurfaceGui,
	scale: UIScale,
	ticks: Frame,
	star: Frame,
	set: (alpha: number, fill: number?) -> (), -- fill: how much of the soft fill shows (0..1), default 1
	tint: (colour: Color3) -> (),
	spin: (dt: number, speeds: { [string]: number }) -> (),
	destroy: () -> (),
}

local function roundFrame(parent: Instance, size: number, props: { [string]: any }): Frame
	local f = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(size, size),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
	})
	for key, value in props do
		(f :: any)[key] = value
	end
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, f)
	f.Parent = parent
	return f
end

-- opts: star (points: 0 none, 5, 6 or 8), ticks (count), fill (transparency of the soft fill), brightness.
-- Line widths are in studs, so a big circle is not drawn with hairlines.
function FxKit.circle(cf: CFrame, radius: number, pal: Palette, opts: { [string]: any }?, parent: Instance?): Circle
	local o = opts or {}
	local S = K.circleCanvas
	local pxPerStud = S / (radius * 2)
	local function px(studs: number): number
		return math.max(1, studs * pxPerStud)
	end
	local part = FxKit.part({ Name = "Circle", Transparency = 1, Size = Vector3.new(radius * 2, 0.05, radius * 2), CFrame = cf }, parent or FxKit.Folder())
	local gui = make("SurfaceGui", {
		Face = Enum.NormalId.Top,
		SizingMode = Enum.SurfaceGuiSizingMode.FixedSize,
		CanvasSize = Vector2.new(S, S),
		LightInfluence = 0,
		Brightness = o.brightness or K.circleBrightness,
		AlwaysOnTop = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, part)
	local root = make("Frame", { Name = "Root", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, gui)
	local scale = make("UIScale", { Scale = 1 }, root)
	local pieces: { { inst: Instance, prop: string, base: number, fill: boolean? } } = {}
	local tinted: { { inst: Instance, prop: string } } = {}
	local function track(inst: Instance, prop: string, base: number, fill: boolean?)
		table.insert(pieces, { inst = inst, prop = prop, base = base, fill = fill })
	end
	-- r: inner radius as a share of the canvas (0..0.5); t: stroke in studs. A UIStroke on a Border draws outward.
	local function ring(r: number, t: number, colour: Color3, z: number, transparency: number?, isMain: boolean?): Frame
		local f = roundFrame(root, r * 2, { ZIndex = z })
		local stroke = make("UIStroke", { Thickness = px(t), Color = colour, Transparency = transparency or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f)
		track(stroke, "Transparency", transparency or 0)
		if isMain then
			table.insert(tinted, { inst = stroke, prop = "Color" })
		end
		return f
	end
	local function disc(r: number, colour: Color3, transparency: number, z: number, isMain: boolean?)
		local f = roundFrame(root, r * 2, { BackgroundColor3 = colour, BackgroundTransparency = transparency, ZIndex = z })
		track(f, "BackgroundTransparency", transparency, true)
		if isMain then
			table.insert(tinted, { inst = f, prop = "BackgroundColor3" })
		end
	end
	-- Layout in studs from the rim inward, so small and big circles keep the same line widths and gaps.
	local function f(studs: number): number -- studs -> share of the canvas (0..1)
		return studs / (radius * 2)
	end
	local bandOut = 0.5 - f(0.06) -- a small margin so the outer stroke stays on the canvas
	local bandIn = bandOut - f(0.4) -- the outer band: dark 0.1, white-hot 0.2, dark 0.1
	local tickR = bandIn - f(0.32)
	local mid = math.max(0.12, bandIn - f(0.72)) -- inner edge of the middle ring
	-- Soft fill, brighter toward the middle.
	disc(bandOut, pal.main, o.fill or 0.84, 1, true)
	disc(mid * 0.85, pal.hot, 0.9, 2)
	-- Outer band: a white-hot ring between two dark lines (the candy outline).
	ring(bandIn, 0.1, pal.dark, 3, 0.1)
	ring(bandIn + f(0.1), 0.2, pal.hot, 4)
	ring(bandIn + f(0.3), 0.1, pal.dark, 5, 0.1)
	-- Middle ring in the main colour, outlined inside.
	ring(mid - f(0.05), 0.05, pal.dark, 3, 0.2)
	ring(mid, 0.12, pal.main, 4, 0, true)
	-- Inner ring.
	local inner = math.max(0.06, mid * 0.42)
	ring(inner, 0.12, pal.hot, 4)
	ring(inner + f(0.12), 0.05, pal.dark, 5, 0.2)
	-- Tick marks between the outer band and the middle ring: diamonds, every other one big and white-hot.
	local ticks = make("Frame", { Name = "Ticks", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 6 }, root)
	local count = o.ticks or 16
	for i = 1, count do
		local a = (i - 1) / count * math.pi * 2
		local big = i % 2 == 1
		local size = px(if big then 0.3 else 0.18)
		local d = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5 + math.cos(a) * tickR, 0.5 + math.sin(a) * tickR),
			Size = UDim2.fromOffset(size, size),
			Rotation = math.deg(a) + 45,
			BackgroundColor3 = if big then pal.hot else pal.main,
			BorderSizePixel = 0,
			ZIndex = 6,
		}, ticks)
		local s = make("UIStroke", { Thickness = px(0.05), Color = pal.dark }, d)
		track(d, "BackgroundTransparency", 0)
		track(s, "Transparency", 0)
		if not big then
			table.insert(tinted, { inst = d, prop = "BackgroundColor3" })
		end
	end
	-- A star inside the middle ring: {5/2}, {6/2} (two triangles) or {8/3}.
	local star = make("Frame", { Name = "Star", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 7 }, root)
	local points = o.star or 0
	if points >= 4 then
		local step = if points == 8 then 3 elseif points >= 5 then 2 else 1
		local r = mid - 0.004
		for i = 0, points - 1 do
			local a1 = i / points * math.pi * 2 - math.pi / 2
			local a2 = ((i + step) % points) / points * math.pi * 2 - math.pi / 2
			local x1, y1 = 0.5 + math.cos(a1) * r, 0.5 + math.sin(a1) * r
			local x2, y2 = 0.5 + math.cos(a2) * r, 0.5 + math.sin(a2) * r
			local length = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2) * S
			local line = make("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale((x1 + x2) / 2, (y1 + y2) / 2),
				Size = UDim2.fromOffset(length, px(0.1)),
				Rotation = math.deg(math.atan2(y2 - y1, x2 - x1)),
				BackgroundColor3 = pal.main,
				BorderSizePixel = 0,
				ZIndex = 7,
			}, star)
			local s = make("UIStroke", { Thickness = px(0.04), Color = pal.dark, Transparency = 0.15 }, line)
			track(line, "BackgroundTransparency", 0)
			track(s, "Transparency", 0.15)
			table.insert(tinted, { inst = line, prop = "BackgroundColor3" })
			-- a white-hot dot at each point
			local dot = roundFrame(star, px(0.22) / S, { Position = UDim2.fromScale(x1, y1), BackgroundColor3 = pal.hot, BackgroundTransparency = 0, ZIndex = 8 })
			local ds = make("UIStroke", { Thickness = px(0.04), Color = pal.dark }, dot)
			track(dot, "BackgroundTransparency", 0)
			track(ds, "Transparency", 0)
		end
	end
	-- The centre: a white-hot diamond.
	local centre = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(px(0.4), px(0.4)), Rotation = 45, BackgroundColor3 = pal.hot, BorderSizePixel = 0, ZIndex = 9 }, root)
	local cs = make("UIStroke", { Thickness = px(0.05), Color = pal.dark }, centre)
	track(centre, "BackgroundTransparency", 0)
	track(cs, "Transparency", 0)

	local circle: Circle
	circle = {
		part = part,
		gui = gui,
		scale = scale,
		ticks = ticks,
		star = star,
		set = function(alpha: number, fill: number?)
			local f = fill or 1
			for _, piece in pieces do
				local a = if piece.fill then alpha * f else alpha
				local target: any = piece.inst -- (a line may not start with "(" after an expression: ambiguous call)
				target[piece.prop] = 1 - (1 - piece.base) * a
			end
		end,
		tint = function(colour: Color3)
			for _, item in tinted do
				(item.inst :: any)[item.prop] = colour
			end
		end,
		spin = function(dt: number, speeds: { [string]: number })
			ticks.Rotation = (ticks.Rotation + (speeds.ticks or 0) * dt) % 360
			star.Rotation = (star.Rotation + (speeds.star or 0) * dt) % 360
			root.Rotation = (root.Rotation + (speeds.circle or 0) * dt) % 360
		end,
		destroy = function()
			part:Destroy()
		end,
	}
	return circle
end

-- The frame a circle needs to face `toward` (its Top face points there).
function FxKit.facing(at: Vector3, toward: Vector3): CFrame
	local n = if toward.Magnitude > 1e-3 then toward.Unit else UP
	local ref = if math.abs(n:Dot(UP)) > 0.95 then Vector3.new(0, 0, -1) else UP
	local x = ref:Cross(n).Unit
	local z = x:Cross(n).Unit
	return CFrame.fromMatrix(at, x, n, z)
end

---------------------------------------------------------------------------------------------------------------------
-- Light pillar: three layered beams (wide and faint, middle, thin and white-hot): soft edges without a texture.
---------------------------------------------------------------------------------------------------------------------

export type Pillar = { anchor: Part, set: (width: number, alpha: number) -> (), destroy: () -> () }

function FxKit.pillar(base: Vector3, pal: Palette, height: number, width: number, parent: Instance): Pillar
	local anchor = FxKit.anchor(CFrame.new(base), parent)
	local a0 = make("Attachment", { Name = "Bottom" }, anchor)
	local a1 = make("Attachment", { Name = "Top", Position = Vector3.new(0, height, 0) }, anchor)
	local layers = {
		{ colour = pal.main, w = 1, alpha = 0.72 },
		{ colour = pal.main, w = 0.55, alpha = 0.45 },
		{ colour = pal.hot, w = 0.2, alpha = 0.1 },
	}
	local beams = {}
	for _, layer in layers do
		local beam = make("Beam", {
			Attachment0 = a0,
			Attachment1 = a1,
			FaceCamera = true,
			LightEmission = 1,
			LightInfluence = 0,
			Brightness = 1.6,
			Segments = 1,
			Width0 = 0,
			Width1 = 0,
			Color = ColorSequence.new(layer.colour),
			Transparency = NumberSequence.new({ kp(0, layer.alpha), kp(0.65, layer.alpha + (1 - layer.alpha) * 0.4), kp(1, 1) }),
		}, anchor)
		table.insert(beams, { beam = beam, layer = layer })
	end
	return {
		anchor = anchor, -- move it to move the pillar (its bottom)
		set = function(w: number, alpha: number)
			for _, item in beams do
				local a = item.layer.alpha + (1 - item.layer.alpha) * (1 - alpha)
				item.beam.Width0 = width * w * item.layer.w
				item.beam.Width1 = width * w * item.layer.w * 1.25
				item.beam.Transparency = NumberSequence.new({ kp(0, a), kp(0.65, a + (1 - a) * 0.4), kp(1, 1) })
			end
		end,
		destroy = function()
			anchor:Destroy()
		end,
	}
end

---------------------------------------------------------------------------------------------------------------------
-- Lightning: straight beams between jittered points, a coloured pass and a thin white pass, re-drawn a few times.
---------------------------------------------------------------------------------------------------------------------

function FxKit.bolt(a: Vector3, b: Vector3, pal: Palette, parent: Instance, width: number?)
	local w = width or 0.16
	local anchor = FxKit.anchor(CFrame.new(a), parent)
	local segments = 6
	local points = {}
	for i = 0, segments do
		points[i] = make("Attachment", {}, anchor)
	end
	for i = 1, segments do
		make("Beam", { Attachment0 = points[i - 1], Attachment1 = points[i], FaceCamera = true, LightEmission = 1, LightInfluence = 0, Brightness = 2, Width0 = w, Width1 = w, Segments = 1, Color = ColorSequence.new(pal.main) }, anchor)
		make("Beam", { Attachment0 = points[i - 1], Attachment1 = points[i], FaceCamera = true, LightEmission = 1, LightInfluence = 0, Brightness = 3, Width0 = w * 0.35, Width1 = w * 0.35, Segments = 1, Color = ColorSequence.new(pal.hot), ZOffset = 0.1 }, anchor)
	end
	local span = b - a
	local side = span:Cross(UP)
	side = if side.Magnitude > 1e-3 then side.Unit else Vector3.new(1, 0, 0)
	local other = span:Cross(side).Unit
	local function jitter()
		for i = 0, segments do
			local f = i / segments
			local amount = if i == 0 or i == segments then 0 else span.Magnitude * 0.12
			local offset = side * rng:NextNumber(-amount, amount) + other * rng:NextNumber(-amount, amount)
			points[i].WorldPosition = a + span * f + offset
		end
	end
	jitter()
	local t, next = 0, 0.05
	FxKit.animate(function(dt: number): boolean
		t += dt
		if t >= next then
			next += 0.05
			jitter()
		end
		if t >= 0.2 then
			anchor:Destroy()
			return false
		end
		return true
	end)
end

---------------------------------------------------------------------------------------------------------------------
-- Rim: an outline-only Highlight (FillTransparency 1). The engine draws at most 31; this module keeps a budget.
---------------------------------------------------------------------------------------------------------------------

local rims = 0

function FxKit.rim(target: Instance, colour: Color3, transparency: number?, parent: Instance?): Highlight?
	if rims >= Config.AuraLimits.maxRims then
		return nil
	end
	local h = make("Highlight", {
		Adornee = target,
		FillTransparency = 1,
		OutlineColor = colour,
		OutlineTransparency = transparency or 0.2,
		DepthMode = Enum.HighlightDepthMode.Occluded,
	}, parent or FxKit.Folder())
	rims += 1
	h.Destroying:Connect(function()
		rims -= 1
	end)
	return h
end

---------------------------------------------------------------------------------------------------------------------
-- Camera: shake and focus. Both run after the game's own camera (RenderPriority.Camera + 1 / + 2).
---------------------------------------------------------------------------------------------------------------------

local trauma = 0
local shaking = false

function FxKit.shake(strength: number)
	-- the player's CAMERA SHAKE switch (Settings, saved as the attribute Setting_CameraShake; Max, 2026-12-05: "Yes,
	-- both shakes"): off, no shake (the catch effects call this)
	local player = Players.LocalPlayer
	if player and player:GetAttribute("Setting_CameraShake") == false then
		return
	end
	trauma = math.min(1, trauma + strength)
	if shaking then
		return
	end
	shaking = true
	RunService:BindToRenderStep("FxKitShake", Enum.RenderPriority.Camera.Value + 2, function(dt: number)
		local camera = Workspace.CurrentCamera
		trauma = math.max(0, trauma - dt / K.shakeFalloff)
		local amount = trauma * trauma
		if camera and amount > 0 then
			local t = os.clock() * 26
			camera.CFrame = camera.CFrame * CFrame.Angles(math.noise(t, 0.31) * 0.05 * amount, math.noise(0.73, t) * 0.05 * amount, math.noise(t, t) * 0.02 * amount)
		end
		if trauma <= 0 then
			RunService:UnbindFromRenderStep("FxKitShake")
			shaking = false
		end
	end)
end

export type Focus = { release: (seconds: number) -> () }
local focusToken = 0

-- Moves the camera to `distance` studs from `at` along the current view direction, holds it there, and on
-- release() blends back to whatever the game's camera does. One focus at a time.
function FxKit.focus(at: Vector3, distance: number, inSeconds: number): Focus
	focusToken += 1
	local token = focusToken
	local name = "FxKitFocus"
	pcall(function()
		RunService:UnbindFromRenderStep(name)
	end)
	local t, outT, outSeconds, releasing = 0, 0, 0.4, false
	local toward: Vector3? = nil
	local function stop()
		if focusToken == token then
			pcall(function()
				RunService:UnbindFromRenderStep(name)
			end)
		end
	end
	RunService:BindToRenderStep(name, Enum.RenderPriority.Camera.Value + 1, function(dt: number)
		if focusToken ~= token then
			return
		end
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		local base = camera.CFrame
		local dir = toward
		if not dir then
			local d = base.Position - at
			dir = if d.Magnitude > 0.01 then d.Unit else Vector3.new(0, 0.3, -1).Unit
			toward = dir
		end
		local w
		if releasing then
			outT += dt
			w = 1 - FxKit.ease(outT / outSeconds)
		else
			t += dt
			w = FxKit.ease(t / inSeconds)
		end
		local goal = CFrame.lookAt(at + (dir :: Vector3) * distance, at)
		camera.CFrame = base:Lerp(goal, w)
		if releasing and outT >= outSeconds then
			stop()
		end
	end)
	return {
		release = function(seconds: number)
			releasing = true
			outSeconds = math.max(0.05, seconds)
		end,
	}
end

---------------------------------------------------------------------------------------------------------------------
-- World grade: dims and greys the world for a cut-scene; its own effect, so Max's Lighting.Grade is never touched.
---------------------------------------------------------------------------------------------------------------------

local gradeEffect: ColorCorrectionEffect? = nil

function FxKit.grade(on: boolean, seconds: number)
	local effect = gradeEffect
	if not effect or not effect.Parent then
		effect = make("ColorCorrectionEffect", { Name = "FxGrade", Enabled = true }, Lighting)
		gradeEffect = effect
	end
	local g = Config.Cinematic.grade
	local goal = if on
		then { Brightness = g.brightness, Contrast = g.contrast, Saturation = g.saturation }
		else { Brightness = 0, Contrast = 0, Saturation = 0 }
	TweenService:Create(effect :: ColorCorrectionEffect, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
end

---------------------------------------------------------------------------------------------------------------------
-- Screen layer: bars, flash, edge glow, title card
---------------------------------------------------------------------------------------------------------------------

export type Title = { out: (seconds: number) -> () }
export type Screen = {
	gui: ScreenGui,
	hud: (show: boolean) -> (),
	bars: (on: boolean, seconds: number) -> (),
	flash: (colour: Color3, seconds: number, strength: number?) -> (),
	edge: (colour: Color3, strength: number, seconds: number) -> (),
	title: (info: { [string]: any }) -> Title,
}

local screen: Screen? = nil

local function tween(inst: Instance, seconds: number, goal: { [string]: any }, style: Enum.EasingStyle?, direction: Enum.EasingDirection?)
	TweenService:Create(inst, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out), goal):Play()
end

function FxKit.screen(): Screen
	local current = screen
	if current and current.gui.Parent then
		return current
	end
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	-- 2026-12-19 (Max, iPhone 16 Pro: a cut-scene's black bars stopped short of the left and right edges): no insets, so
	-- the bars, the flash and the edge glow reach every edge, the Dynamic Island's strip too. The title card keeps to the
	-- area it had (IgnoreGuiInset alone meant DeviceSafeInsets): the frame Safe follows an empty probe ScreenGui with
	-- those insets. (IgnoreGuiInset = true turns CoreUISafeInsets into DeviceSafeInsets and leaves None as it is.)
	local gui = make("ScreenGui", { Name = "FxScreen", ScreenInsets = Enum.ScreenInsets.None, IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 60, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, playerGui)
	local probe = make("ScreenGui", { Name = "FxScreenSafeProbe", ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 60 }, playerGui)
	local safe = make("Frame", { Name = "Safe", BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 6 }, gui)
	local function fitSafe()
		local at, size = probe.AbsolutePosition - gui.AbsolutePosition, probe.AbsoluteSize
		if size.X > 0 and size.Y > 0 then
			safe.Position = UDim2.fromOffset(at.X, at.Y)
			safe.Size = UDim2.fromOffset(size.X, size.Y)
		end
	end
	fitSafe()
	probe:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitSafe)
	probe:GetPropertyChangedSignal("AbsolutePosition"):Connect(fitSafe)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitSafe)
	local barH = Config.Cinematic.bars
	local top = make("Frame", { Name = "BarTop", BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Size = UDim2.fromScale(1, 0), ZIndex = 5 }, gui)
	local bottom = make("Frame", { Name = "BarBottom", BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0), ZIndex = 5 }, gui)
	local flashFrame = make("Frame", { Name = "Flash", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 9 }, gui)
	-- Edge glow: four strips, each fading toward the middle of the screen.
	local edges: { Frame } = {}
	local function strip(name: string, size: UDim2, pos: UDim2, anchor: Vector2, rotation: number)
		local f = make("Frame", { Name = name, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Size = size, Position = pos, AnchorPoint = anchor, ZIndex = 2 }, gui)
		make("UIGradient", { Rotation = rotation, Transparency = NumberSequence.new({ kp(0, 0), kp(1, 1) }) }, f)
		table.insert(edges, f)
	end
	strip("EdgeTop", UDim2.fromScale(1, 0.22), UDim2.fromScale(0, 0), Vector2.zero, 90)
	strip("EdgeBottom", UDim2.fromScale(1, 0.22), UDim2.fromScale(0, 1), Vector2.new(0, 1), -90)
	strip("EdgeLeft", UDim2.fromScale(0.16, 1), UDim2.fromScale(0, 0), Vector2.zero, 0)
	strip("EdgeRight", UDim2.fromScale(0.16, 1), UDim2.fromScale(1, 0), Vector2.new(1, 0), 180)

	-- The game's other screens, hidden for a cut-scene (vault: a big roll screen hides the HUD) and given back after.
	local hiddenGuis: { ScreenGui } = {}

	local s: Screen
	s = {
		gui = gui,
		hud = function(show: boolean)
			if show then
				for _, other in hiddenGuis do
					if other.Parent then
						other.Enabled = true
					end
				end
				table.clear(hiddenGuis)
			else
				for _, other in playerGui:GetChildren() do
					if other:IsA("ScreenGui") and other ~= gui and other ~= probe and other.Enabled and not table.find(hiddenGuis, other) then
						other.Enabled = false
						table.insert(hiddenGuis, other)
					end
				end
			end
		end,
		bars = function(on: boolean, seconds: number)
			local h = if on then barH else 0
			tween(top, seconds, { Size = UDim2.fromScale(1, h) })
			tween(bottom, seconds, { Size = UDim2.fromScale(1, h) })
		end,
		flash = function(colour: Color3, seconds: number, strength: number?)
			flashFrame.BackgroundColor3 = colour
			flashFrame.BackgroundTransparency = 1 - (strength or 0.9)
			tween(flashFrame, seconds, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		end,
		edge = function(colour: Color3, strength: number, seconds: number)
			for _, f in edges do
				f.BackgroundColor3 = colour
				tween(f, seconds, { BackgroundTransparency = 1 - strength })
			end
		end,
		title = function(info: { [string]: any }): Title
			local pal: Palette = info.palette
			local holder = make("Frame", { Name = "Title", AnchorPoint = Vector2.new(0.5, 0.5), Position = info.position or UDim2.fromScale(0.5, 0.3), Size = info.size or UDim2.fromScale(0.92, 0.34), BackgroundTransparency = 1, ZIndex = 6 }, safe)
			local pop = make("UIScale", { Scale = 0.35 }, holder)
			local fades: { { inst: Instance, prop: string, base: number } } = {}
			local rays = make("ImageLabel", {
				Name = "Rays",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1.5, 1.5),
				SizeConstraint = Enum.SizeConstraint.RelativeYY,
				BackgroundTransparency = 1,
				Image = Textures.rays.id,
				ImageColor3 = pal.main,
				ImageTransparency = 0.35,
				ZIndex = 6,
			}, holder)
			table.insert(fades, { inst = rays, prop = "ImageTransparency", base = 0.35 })
			local function line(text: string, y: number, h: number, colour: Color3, stroke: number, gradient: ColorSequence?, maxSize: number): TextLabel
				local label = make("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, y),
					Size = UDim2.fromScale(1, h),
					BackgroundTransparency = 1,
					Font = FONT,
					Text = text,
					TextColor3 = colour,
					TextScaled = true,
					ZIndex = 8,
				}, holder)
				make("UITextSizeConstraint", { MaxTextSize = maxSize }, label)
				local st = make("UIStroke", { Color = pal.dark, Thickness = stroke, LineJoinMode = Enum.LineJoinMode.Round }, label)
				if gradient then
					make("UIGradient", { Color = gradient, Rotation = 0 }, label)
				end
				table.insert(fades, { inst = label, prop = "TextTransparency", base = 0 })
				table.insert(fades, { inst = st, prop = "Transparency", base = 0 })
				return label
			end
			local rainbow = info.rainbow == true
			local wordColours = if rainbow
				then FxKit.colors((function()
					local list = {}
					for _, c in Config.Rainbow do
						table.insert(list, FxKit.rgb(c))
					end
					return list
				end)())
				else FxKit.colors({ pal.hot, pal.main, pal.hot })
			local word = line(info.word or "", 0.13, 0.24, Color3.new(1, 1, 1), 4, wordColours, 64)
			local odds = line(info.odds or "", 0.5, 0.42, Color3.new(1, 1, 1), 5, FxKit.colors({ Color3.new(1, 1, 1), pal.hot, pal.accent }), 110)
			line(info.name or "", 0.86, 0.2, info.nameColour or pal.main, 3, nil, 52)
			-- Pop in (ease-out-back), then a shimmer runs across the word and the number, and the rays turn.
			tween(pop, Config.Cinematic.titleIn, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			local wordGradient = word:FindFirstChildOfClass("UIGradient")
			local oddsGradient = odds:FindFirstChildOfClass("UIGradient")
			local alive = true
			local spin = Config.Cinematic.raysSpin
			FxKit.animate(function(dt: number): boolean
				if not alive or not holder.Parent then
					return false
				end
				rays.Rotation = (rays.Rotation + spin * dt) % 360
				local shimmer = (os.clock() * 0.9) % 2 - 1
				if wordGradient then
					wordGradient.Offset = Vector2.new(shimmer, 0)
				end
				if oddsGradient then
					oddsGradient.Offset = Vector2.new(-shimmer * 0.6, 0)
				end
				return true
			end)
			return {
				out = function(seconds: number)
					tween(pop, seconds, { Scale = 1.15 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
					for _, item in fades do
						tween(item.inst, seconds, { [item.prop] = 1 })
					end
					task.delay(seconds + 0.05, function()
						alive = false
						holder:Destroy()
					end)
				end,
			}
		end,
	}
	screen = s
	return s
end

-- Cleans every effect this module made (for a respawn or a test reset).
function FxKit.clear()
	local current = folder
	if current then
		current:Destroy()
		folder = nil
	end
	pcall(function()
		RunService:UnbindFromRenderStep("FxKitFocus")
	end)
	focusToken += 1
	if gradeEffect then
		gradeEffect.Brightness = 0
		gradeEffect.Contrast = 0
		gradeEffect.Saturation = 0
	end
end

return FxKit
