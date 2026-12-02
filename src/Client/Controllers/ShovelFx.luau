--!strict
-- Dig for Animals: ShovelFx (client)
-- Install: StarterPlayerScripts/Client/Controllers/ShovelFx (ModuleScript)
--
-- Draws every shovel's own effects from ShovelFxConfig with the drawn textures in VfxTextures:
--   Aura    what the shovel wears while it is carried
--   Rig     a small set of ready emitters per player: Hit on every dig, Strike on a power swing
-- Emitters are built once per shovel and re-used (Emit), so a dig costs no new instances. Cosmetic, client only.
-- The Rig and the swing trail are only built while ArtConfig.DigFx switches them on; since 2026-11-26 every dig
-- effect is off (Max: no effects when digging), so only the Aura is in use.
-- Status: run in Studio (2026-11-26); two players and a phone not tested.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local GameShared = ReplicatedStorage:WaitForChild("Game")
local C = require(GameShared:WaitForChild("ShovelFxConfig")) :: any
local Textures = require(GameShared:WaitForChild("VfxTextures")) :: any

local ShovelFx = {}

type Ready = { emitter: ParticleEmitter, count: number, delay: number, rep: number, gap: number }
export type Rig = { tier: number, anchor: BasePart, hit: { Ready }, strike: { Ready }?, strikeAnchor: BasePart?, palette: any, Hit: (Rig, Vector3) -> (), Strike: (Rig, Vector3, number?) -> (), Destroy: (Rig) -> () }

local folder: Folder? = nil

local function home(): Folder
	if not folder or not folder.Parent then
		local made = Instance.new("Folder")
		made.Name = "ShovelFx"
		made.Parent = Workspace
		folder = made
	end
	return folder :: Folder
end

local function seq(curve: { { number } }, mult: number): NumberSequence
	local keys = {}
	for _, point in curve do
		table.insert(keys, NumberSequenceKeypoint.new(point[1], point[2] * mult))
	end
	return NumberSequence.new(keys)
end

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

-- A layer's colour: a role of the palette, "a>b" for a fade, "rainbow", or an { r, g, b }. Returns the role that
-- decides how it is drawn (glow or solid paint).
local function colourOf(c: any, palette: any): (ColorSequence, string)
	if type(c) == "table" then
		return ColorSequence.new(rgb(c)), "main"
	end
	if c == "rainbow" then
		local keys = {}
		for index, colour in C.Rainbow do
			table.insert(keys, ColorSequenceKeypoint.new((index - 1) / (#C.Rainbow - 1), rgb(colour)))
		end
		return ColorSequence.new(keys), "rainbow"
	end
	local from, to = string.match(c, "^(%a+)>(%a+)$")
	if from and to then
		return ColorSequence.new(rgb(palette[from]), rgb(palette[to])), from
	end
	return ColorSequence.new(rgb(palette[c])), c
end

-- One layer -> one ParticleEmitter (not yet parented).
local function build(layer: any, palette: any, scale: number): ParticleEmitter?
	local kind, texture = C.Kinds[layer.k], Textures[layer.t]
	if not kind or not texture then
		warn(`[ShovelFx] unknown kind or texture: {layer.k} / {layer.t}`)
		return nil
	end
	local e = Instance.new("ParticleEmitter")
	e.Name = `{layer.k}_{layer.t}`
	e.Enabled = layer.rate ~= nil
	e.Rate = layer.rate or 0
	e.Texture = texture.id
	if texture.grid then
		e.FlipbookLayout = (Enum.ParticleFlipbookLayout :: any)["Grid" .. texture.grid]
		e.FlipbookMode = Enum.ParticleFlipbookMode.Loop
		e.FlipbookStartRandom = true
		pcall(function()
			e.FlipbookFramerate = NumberRange.new(layer.fps or 0) -- 0 = each particle keeps the picture it starts on
		end)
	end
	local life = layer.life or kind.life
	local speed = layer.speed or kind.speed or { 0, 0 }
	local spread = layer.spread or kind.spread or 0
	local rot = layer.rot or kind.rot or { 0, 360 }
	local spin = layer.spin or kind.spin or { 0, 0 }
	local reach = math.sqrt(scale) -- bigger effects throw their bits further, but not in proportion
	e.Size = seq(layer.grow or kind.grow, layer.s * scale)
	e.Transparency = seq(layer.alpha or kind.alpha, 1)
	e.Lifetime = NumberRange.new(life[1], life[2])
	e.Speed = NumberRange.new(speed[1] * reach, speed[2] * reach)
	e.SpreadAngle = Vector2.new(spread, spread)
	e.Acceleration = Vector3.new(0, -(layer.g or kind.g or 0), 0)
	e.Drag = layer.drag or kind.drag or 0
	e.Rotation = NumberRange.new(rot[1], rot[2])
	e.RotSpeed = NumberRange.new(spin[1], spin[2])
	e.ZOffset = layer.z or kind.z or 0
	e.Squash = NumberSequence.new(layer.squash or kind.squash or 0)
	e.LockedToPart = if layer.locked ~= nil then layer.locked else kind.locked == true
	e.LightInfluence = 0
	e.EmissionDirection = Enum.NormalId.Top
	if kind.flat then
		e.Orientation = Enum.ParticleOrientation.VelocityPerpendicular -- lies flat on the ground
	end
	local colour, role = colourOf(layer.c, palette)
	local look = C.Roles[role] or C.Roles.main
	e.Color = colour
	e.LightEmission = if texture.alpha == false then 1 else (layer.le or kind.le or look.le)
	e.Brightness = (layer.bright or kind.bright or look.bright) * (texture.lift or 1)
	return e
end

local function anchorPart(name: string): BasePart
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.one
	part.Parent = home()
	return part
end

-- Layers for the ground: each on its own attachment (height and side offset), ready to Emit.
local function ready(anchor: BasePart, layers: { any }, palette: any, scale: number, countMult: number, into: { Ready })
	for _, layer in layers do
		local emitter = build(layer, palette, scale)
		if emitter then
			local kind = C.Kinds[layer.k]
			local y = layer.y or kind.y or 0
			if kind.tall then
				y = layer.s * scale * y -- a bolt stands on the ground: its centre is part of its height up
			end
			local point = Instance.new("Attachment")
			point.Position = Vector3.new((layer.x or 0) * scale, y * (if kind.tall then 1 else math.sqrt(scale)), 0)
			point.Parent = anchor
			emitter.Parent = point
			table.insert(into, {
				emitter = emitter,
				count = math.max(1, math.floor((layer.n or 1) * (if layer.n and layer.n > 1 then countMult else 1) + 0.5)),
				delay = layer.d or 0,
				rep = layer.rep or kind.rep or 1,
				gap = layer.gap or kind.gap or 0,
			})
		end
	end
end

local function fire(list: { Ready }, anchor: BasePart)
	for _, item in list do
		for turn = 0, item.rep - 1 do
			local wait = item.delay + turn * item.gap
			if wait <= 0 then
				item.emitter:Emit(item.count)
			else
				task.delay(wait, function()
					if anchor.Parent then
						item.emitter:Emit(item.count)
					end
				end)
			end
		end
	end
end

-- The emitters one player needs for one shovel.
function ShovelFx.Rig(tier: number): Rig
	local recipe = C.Shovels[tier] or C.Shovels[1]
	local scale = C.hitScale[1] + tier * C.hitScale[2]
	local rig = { tier = tier, anchor = anchorPart("Hit"), hit = {}, strike = nil, strikeAnchor = nil, palette = recipe.pal } :: any
	ready(rig.anchor, recipe.hit, recipe.pal, scale, 1, rig.hit)

	-- The blade lands at this point on the ground.
	function rig.Hit(self: Rig, origin: Vector3)
		self.anchor.CFrame = CFrame.new(origin)
		fire(self.hit, self.anchor)
	end

	-- The power strike: the same hit, much bigger, with smoke, rays, cracks, and fire or lightning where it fits.
	function rig.Strike(self: Rig, origin: Vector3, size: number?)
		if not self.strike then
			local K = C.Strike
			local big = scale * K.scale * (size or 1)
			local wide = K.commonScale * (size or 1)
			local list: { Ready } = {}
			local anchor = anchorPart("Strike")
			ready(anchor, recipe.hit, recipe.pal, big, K.count, list)
			ready(anchor, K.common, recipe.pal, wide, 1, list)
			if recipe.fire then
				ready(anchor, K.fire, recipe.pal, wide, 1, list)
			end
			for index = 1, math.min(recipe.bolts or 0, #K.bolts) do
				ready(anchor, { K.bolts[index] }, recipe.pal, wide, 1, list)
			end
			self.strike, self.strikeAnchor = list, anchor
		end
		local anchor = self.strikeAnchor :: BasePart
		anchor.CFrame = CFrame.new(origin)
		fire(self.strike :: { Ready }, anchor)
	end

	function rig.Destroy(self: Rig)
		self.anchor:Destroy()
		if self.strikeAnchor then
			self.strikeAnchor:Destroy()
		end
	end

	return rig :: Rig
end

-- Dresses a held shovel (a clone of a template) in its aura. Returns the emitters, for the burst on a dig swing.
-- trail = also leave a streak behind the blade when it swings (ArtConfig.DigFx.swingTrail).
function ShovelFx.Aura(model: Model, tier: number, trail: boolean?): { ParticleEmitter }
	local recipe = C.Shovels[tier] or C.Shovels[1]
	local body = model.PrimaryPart
	local emitters: { ParticleEmitter } = {}
	if not body then
		return emitters
	end
	-- Effects baked into the template by the old setup script are replaced by the ones built here.
	for _, d in model:GetDescendants() do
		if d:GetAttribute("ShovelFx") then
			d:Destroy()
		end
	end
	local blade = body:FindFirstChild("Blade")
	local tip = body:FindFirstChild("Tip")
	if not blade or not blade:IsA("Attachment") or not tip or not tip:IsA("Attachment") then
		return emitters
	end
	-- An unseen box round the blade: layers "at Blade" are born all over it, not at one point.
	local box = Instance.new("Part")
	box.Name = "BladeBox"
	box.Size = Vector3.new(C.bladeBox[1], C.bladeBox[2], C.bladeBox[3])
	box.Transparency = 1
	box.CanCollide = false
	box.CanQuery = false
	box.CanTouch = false
	box.CastShadow = false
	box.Massless = true
	box.CFrame = blade.WorldCFrame
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = body
	weld.Part1 = box
	weld.Parent = box
	box.Parent = model

	for _, layer in recipe.aura do
		local grows = layer.k ~= "flame"
		local emitter = build(layer, recipe.pal, if grows then 1 + tier * C.auraGrow.size else 1)
		if emitter then
			if grows then
				emitter.Rate = layer.rate * (1 + tier * C.auraGrow.rate)
			end
			local parent: Instance = box
			if layer.at == "Tip" then
				parent = tip
			elseif string.sub(layer.at, 1, 1) == "@" then
				parent = model:FindFirstChild(string.sub(layer.at, 2)) or box
			end
			emitter:SetAttribute("EmitCount", math.max(2, math.floor(layer.rate * C.swingBurst + 0.5)))
			emitter.Parent = parent
			table.insert(emitters, emitter)
		end
	end
	if tier >= C.lightFrom then
		local light = Instance.new("PointLight")
		light.Color = rgb(recipe.pal.main)
		light.Range = C.light.range
		light.Brightness = C.light.brightness
		light.Shadows = false
		light.Parent = blade
	end
	if trail and tier >= C.trailFrom then
		local trail = Instance.new("Trail")
		trail.Attachment0 = tip
		trail.Attachment1 = blade
		trail.Lifetime = C.trailSeconds
		trail.MinLength = 0.05
		trail.FaceCamera = true
		trail.LightInfluence = 0
		trail.LightEmission = 0.6
		trail.Brightness = 2.5
		trail.Color = ColorSequence.new(rgb(recipe.pal.hot), rgb(recipe.pal.main))
		trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
		trail.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.15) })
		trail.Parent = body
	end
	return emitters
end

function ShovelFx.Palette(tier: number): any
	return (C.Shovels[tier] or C.Shovels[1]).pal
end

function ShovelFx.Folder(): Folder
	return home()
end

return ShovelFx
