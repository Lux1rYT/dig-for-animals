-- Dig for Animals: adds the idle effects to the shovel templates (the "effects on" row of the reference sheets).
-- Run in Studio (Edit mode) AFTER tools/studio/setup_shovels.luau. It only touches ReplicatedStorage.Shovels and
-- only instances it made itself (attribute ShovelFx): run it again after changing a number here, or after a re-import.
-- Effects are plain ParticleEmitters and PointLights on each Body's Blade and Tip attachments, so they can be opened
-- and tuned by hand or with a VFX plugin. They are cosmetic: the game only ever shows them on the client.
-- Textures are Roblox's own built-in particle images (rbxasset), so nothing is uploaded.
-- Each shovel has its own recipe, built from its subject: clay dust, rock chips, gold glints, water (ripples,
-- drips, bubbles, mist), crystal shards, amber, bone and leaves, fire with embers and smoke, stars, dawn light and
-- a rainbow prism. Tiers 1-5 have nothing. Status: run in Studio (2026-11-26).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local FIRE = "rbxasset://textures/particles/fire_main.dds"
local EMBER = "rbxasset://textures/particles/fire_sparks_main.dds"
local SOFT = "rbxasset://textures/particles/smoke_main.dds"
local RING = "rbxasset://textures/particles/explosion01_shockwave_main.dds"
local SQUARE = "rbxasset://textures/particles/SquareParticle.png"

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local function seq(points: { { number } }): NumberSequence
	local keys = {}
	for _, p in points do
		table.insert(keys, NumberSequenceKeypoint.new(p[1], p[2]))
	end
	return NumberSequence.new(keys)
end

local function two(a: Color3, b: Color3?): ColorSequence
	return if b then ColorSequence.new(a, b) else ColorSequence.new(a)
end

-- Every emitter starts from these, then takes the recipe's own values.
local BASE = { Texture = SPARK, LightInfluence = 0, LightEmission = 1, Speed = NumberRange.new(0), Rotation = NumberRange.new(0, 360), LockedToPart = true }

-- WHERE an effect comes from ("at"): "Blade" or "Tip" = that attachment on the Body (a point);
-- "@GlowA", "@Clear", "@Gem"... = that part of the shovel, and the particles are born all over its volume (so flames
-- cover the whole lava blade, mist the whole ice block). A missing part falls back to the Blade point.
-- Daylight: additive sparks vanish against a sunlit cliff, so most effects blend normally (LightEmission well
-- under 1) and are pushed with Brightness instead, and the fire shovels carry one dark smoke layer for contrast.

-- A twinkle.
local function glint(at: string, color: Color3, rate: number, size: number?)
	return { at = at, name = "Glint", Rate = rate, Lifetime = NumberRange.new(0.5, 0.9), Size = seq({ { 0, 0 }, { 0.3, size or 1 }, { 1, 0 } }), RotSpeed = NumberRange.new(60, 120), LightEmission = 0.5, Brightness = 2.5, Color = two(color) }
end
-- Blocky bits: rock chips, crystal shards, bone crumbs, falling leaves, star-metal fragments.
local function chips(at: string, name: string, color: ColorSequence, rate: number, size: number, fall: number, speed: number?)
	return { at = at, name = name, Texture = SQUARE, Rate = rate, Lifetime = NumberRange.new(1, 1.7), Speed = NumberRange.new((speed or 1) * 0.6, speed or 1), SpreadAngle = Vector2.new(180, 180), Size = seq({ { 0, size }, { 0.7, size * 0.8 }, { 1, 0 } }), Acceleration = Vector3.new(0, -fall, 0), RotSpeed = NumberRange.new(-220, 220), LightEmission = 0.1, LockedToPart = false, Color = color }
end
-- A soft puff: dust, cold mist, or dark smoke.
local function puff(at: string, name: string, color: ColorSequence, rate: number, size: number, strength: number, rise: number)
	return { at = at, name = name, Texture = SOFT, Rate = rate, Lifetime = NumberRange.new(1, 1.6), Speed = NumberRange.new(0.3, 0.8), SpreadAngle = Vector2.new(60, 60), RotSpeed = NumberRange.new(-40, 40), Size = seq({ { 0, size * 0.5 }, { 1, size } }), Transparency = seq({ { 0, 1 }, { 0.2, 1 - strength }, { 1, 1 } }), Acceleration = Vector3.new(0, rise, 0), LightEmission = 0, LockedToPart = false, Color = color }
end
-- Drops that fall away.
local function drips(at: string, color: Color3, rate: number)
	return { at = at, name = "Drips", Texture = SOFT, Rate = rate, Lifetime = NumberRange.new(0.6, 0.9), Speed = NumberRange.new(0.2, 0.7), SpreadAngle = Vector2.new(180, 180), Size = seq({ { 0, 0.44 }, { 1, 0.16 } }), Squash = seq({ { 0, 0.8 }, { 1, 1.6 } }), Transparency = seq({ { 0, 0 }, { 1, 0.3 } }), Acceleration = Vector3.new(0, -11, 0), LightEmission = 0.15, Brightness = 1.6, LockedToPart = false, Color = two(color) }
end
-- Bubbles: little rings wobbling upward.
local function bubbles(at: string, color: Color3, rate: number)
	return { at = at, name = "Bubbles", Texture = RING, Rate = rate, Lifetime = NumberRange.new(1.1, 1.8), Speed = NumberRange.new(0.3, 0.7), SpreadAngle = Vector2.new(180, 180), Size = seq({ { 0, 0.2 }, { 0.8, 0.5 }, { 1, 0.6 } }), Transparency = seq({ { 0, 0.1 }, { 0.8, 0.2 }, { 1, 1 } }), Acceleration = Vector3.new(0, 2.2, 0), LightEmission = 0.15, Brightness = 1.6, LockedToPart = false, Color = two(color) }
end
-- Small lights drifting up and out: pollen, star dust, crystal glitter.
local function motes(at: string, color: ColorSequence, rate: number, size: number, rise: number?)
	return { at = at, name = "Motes", Rate = rate, Lifetime = NumberRange.new(1.2, 2), Speed = NumberRange.new(0.4, 1.1), SpreadAngle = Vector2.new(180, 180), Size = seq({ { 0, 0 }, { 0.3, size }, { 1, 0 } }), Acceleration = Vector3.new(0, rise or 0.7, 0), RotSpeed = NumberRange.new(-90, 90), LightEmission = 0.6, Brightness = 2.5, LockedToPart = false, Color = color }
end
local function embers(at: string, color: Color3, rate: number)
	return { at = at, name = "Embers", Texture = EMBER, Rate = rate, Lifetime = NumberRange.new(0.9, 1.6), Speed = NumberRange.new(1.2, 3), SpreadAngle = Vector2.new(50, 50), Size = seq({ { 0, 0.5 }, { 1, 0 } }), Acceleration = Vector3.new(0, 3.5, 0), LightEmission = 0.7, Brightness = 4, LockedToPart = false, Color = two(color) }
end
-- Flames that rise off the part.
local function flames(at: string, color: ColorSequence, rate: number, size: number)
	return { at = at, name = "Flames", Texture = FIRE, Rate = rate, Lifetime = NumberRange.new(0.45, 0.8), Speed = NumberRange.new(1.2, 2.4), SpreadAngle = Vector2.new(25, 25), Size = seq({ { 0, size * 0.5 }, { 0.3, size }, { 1, size * 0.25 } }), Transparency = seq({ { 0, 0.2 }, { 0.6, 0.35 }, { 1, 1 } }), Acceleration = Vector3.new(0, 4, 0), RotSpeed = NumberRange.new(-60, 60), LightEmission = 0.55, Brightness = 3.5, ZOffset = 0.3, Color = color }
end
-- A soft cloud of light that stays on the shovel: the aura.
local function aura(at: string, color: ColorSequence, size: number, strength: number)
	return { at = at, name = "Aura", Texture = SOFT, Rate = 3, Lifetime = NumberRange.new(0.9, 1.3), RotSpeed = NumberRange.new(-20, 20), Size = seq({ { 0, size * 0.7 }, { 0.5, size }, { 1, size * 0.8 } }), Transparency = seq({ { 0, 1 }, { 0.3, 1 - strength }, { 1, 1 } }), ZOffset = -0.6, LightEmission = 0.8, Brightness = 2, Color = color }
end
-- A flat ring round the handle's axis that grows and fades: ripples, a glow disc, a halo, a heat ring.
local function ring(at: string, name: string, color: ColorSequence, rate: number, from: number, to: number, strength: number)
	return { at = at, name = name, Texture = RING, Rate = rate, Lifetime = NumberRange.new(1, 1.4), Speed = NumberRange.new(0.02), Rotation = NumberRange.new(0), Orientation = Enum.ParticleOrientation.VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top, Size = seq({ { 0, from }, { 1, to } }), Transparency = seq({ { 0, 1 }, { 0.25, 1 - strength }, { 1, 1 } }), LightEmission = 0.6, Brightness = 2.5, Color = color }
end
-- A streak that follows the blade when the shovel swings.
local function trail(color: ColorSequence, seconds: number)
	return { name = "Trail", class = "Trail", Lifetime = seconds, MinLength = 0.05, LightInfluence = 0, LightEmission = 0.7, Brightness = 2.5, FaceCamera = true, Transparency = seq({ { 0, 0.25 }, { 1, 1 } }), WidthScale = seq({ { 0, 1 }, { 1, 0.2 } }), Color = color }
end
local function light(color: Color3, range: number, brightness: number)
	return { at = "Blade", name = "Light", class = "PointLight", Color = color, Range = range, Brightness = brightness, Shadows = false }
end

local RAINBOW = ColorSequence.new({
	ColorSequenceKeypoint.new(0, rgb(255, 90, 190)), ColorSequenceKeypoint.new(0.25, rgb(255, 215, 70)), ColorSequenceKeypoint.new(0.5, rgb(80, 235, 170)),
	ColorSequenceKeypoint.new(0.75, rgb(90, 170, 255)), ColorSequenceKeypoint.new(1, rgb(190, 120, 255)),
})

-- One recipe per shovel, each built from that shovel's own subject.
local white, steel, gold = rgb(255, 255, 255), rgb(150, 160, 178), rgb(255, 205, 70)
local aqua, pale = rgb(40, 215, 215), rgb(190, 250, 255)
local violet, mint, pink = rgb(170, 110, 245), rgb(95, 235, 205), rgb(245, 140, 255)
local amber, cream, bone, leaf = rgb(255, 160, 30), rgb(255, 232, 160), rgb(238, 230, 208), rgb(80, 190, 70)
local lava, hot, deep, soot = rgb(255, 110, 20), rgb(255, 214, 110), rgb(230, 50, 20), rgb(50, 40, 44)
local navy, star = rgb(60, 80, 190), rgb(255, 243, 176)
local RECIPES: { [number]: { any } } = {
	-- Clay and stone: nothing magical yet, just the stuff they dig through
	[6] = { glint("Blade", white, 1), puff("Tip", "Dust", two(rgb(214, 130, 80)), 2, 1.1, 0.4, 0.4) },
	[7] = { glint("Blade", white, 1.2), chips("Tip", "Chips", two(steel), 2, 0.12, 8) },
	[8] = { glint("Blade", white, 1.4), chips("Tip", "Chips", two(steel, rgb(96, 104, 122)), 4, 0.16, 8), puff("Tip", "Dust", two(steel), 2, 1.2, 0.35, 0.3) },
	[9] = { glint("Blade", gold, 3, 1.3), motes("Blade", two(gold, star), 3, 0.3) },
	-- Hidden Lake: water
	[10] = { ring("Tip", "Ripple", two(pale, aqua), 1.6, 0.5, 2.6, 0.7), drips("Blade", pale, 6), bubbles("Blade", white, 6), aura("Blade", two(aqua), 2, 0.3), light(aqua, 7, 0.8) },
	[11] = { bubbles("Blade", white, 10), drips("Blade", pale, 8), ring("Tip", "Ripple", two(pale, aqua), 1, 0.5, 2.2, 0.6), aura("Blade", two(aqua), 2.2, 0.25), trail(two(pale, aqua), 0.3), light(aqua, 8, 0.9) },
	[12] = { puff("@Clear", "Mist", two(white, pale), 7, 1.7, 0.55, -0.6), drips("@Clear", pale, 7), glint("@Clear", white, 3, 0.9), bubbles("@Clear", white, 5), ring("Tip", "Ripple", two(pale, aqua), 1.2, 0.6, 2.8, 0.6), trail(two(pale, aqua), 0.3), light(aqua, 9, 1) },
	-- Crystal Caverns: shards and glitter
	[13] = { chips("Blade", "Shards", two(violet, pink), 5, 0.16, -0.6, 0.8), glint("Blade", pink, 3, 1), aura("Blade", two(violet), 2.2, 0.25), trail(two(violet, mint), 0.28), light(violet, 8, 0.9) },
	[14] = { chips("@Gem", "Shards", two(violet, pink), 7, 0.18, -0.6, 0.9), glint("@Gem", mint, 5, 1.3), motes("@GlowA", two(mint, white), 5, 0.4), aura("Blade", two(violet, mint), 2.6, 0.3), trail(two(violet, mint), 0.3), light(mint, 9, 1) },
	[15] = { chips("@Gem", "Shards", two(violet, pink), 11, 0.2, -0.5, 1.1), chips("@Gem", "Glitter", two(mint), 4, 0.1, -1, 1.4), glint("@Gem", white, 7, 1.5), aura("Blade", two(violet, pink), 3, 0.32), ring("Tip", "Pulse", two(pink, violet), 0.8, 0.8, 3, 0.5), trail(two(pink, mint), 0.32), light(violet, 10, 1.1) },
	-- Dino Valley: amber, bone and leaves
	[16] = { embers("@GlowA", amber, 6), chips("Tip", "Bone", two(bone), 3, 0.14, 7), aura("Blade", two(amber), 2.4, 0.3), ring("Tip", "Disc", two(amber), 1, 1.2, 2.8, 0.5), trail(two(amber, deep), 0.26), light(amber, 9, 1) },
	[17] = { chips("Blade", "Leaves", two(leaf, rgb(150, 215, 80)), 6, 0.2, 2.2, 1.2), motes("@Clear", two(amber, cream), 9, 0.4, 1.4), glint("@Clear", cream, 3, 1.1), aura("Blade", two(amber), 2.8, 0.34), ring("Tip", "Disc", two(amber), 1.2, 1.4, 3.2, 0.55), trail(two(cream, amber), 0.28), light(amber, 10, 1.1) },
	[18] = { flames("@GlowA", two(cream, amber), 11, 1.3), embers("@GlowA", amber, 11), chips("Tip", "Bone", two(bone), 4, 0.16, 7), aura("Blade", two(amber), 3, 0.36), ring("Tip", "Disc", two(amber, deep), 1.4, 1.6, 3.6, 0.6), trail(two(amber, deep), 0.3), light(amber, 11, 1.2) },
	-- Magma Core: fire, embers and smoke
	[19] = { embers("@GlowA", hot, 12), flames("@GlowA", two(hot, lava), 6, 1.1), puff("Blade", "Smoke", two(soot), 3, 2, 0.4, 2.5), aura("Blade", two(lava), 2.8, 0.34), trail(two(hot, deep), 0.3), light(lava, 10, 1.2) },
	[20] = { flames("@GlowA", two(hot, lava), 16, 1.6), embers("@GlowA", hot, 14), puff("Blade", "Smoke", two(soot), 4, 2.4, 0.45, 2.8), aura("Blade", two(lava, deep), 3.2, 0.38), trail(two(hot, deep), 0.34), light(lava, 12, 1.5) },
	[21] = { flames("@GlowA", two(white, hot), 12, 1.5), flames("@GlowB", two(hot, lava), 14, 2.1), embers("@GlowA", hot, 20), puff("Blade", "Smoke", two(soot), 5, 2.8, 0.5, 3), ring("Tip", "Heat", two(hot, deep), 1.4, 1, 3.6, 0.6), aura("Blade", two(lava, deep), 3.8, 0.42), trail(two(white, deep), 0.38), light(lava, 14, 1.9) },
	-- Beyond the Core: stars, dawn light, prism
	[22] = { glint("Blade", white, 4, 1.2), chips("Blade", "Fragments", two(navy, star), 5, 0.16, -0.3, 0.9), motes("Blade", two(star, rgb(150, 180, 255)), 9, 0.45), aura("Blade", two(navy, star), 3, 0.24), ring("Blade", "Halo", two(star), 1.2, 1.6, 3.4, 0.6), trail(two(star, navy), 0.34), light(star, 12, 1) },
	[23] = { aura("@GlowA", two(star, gold), 3.4, 0.3), motes("@GlowA", two(star, gold), 14, 0.5, 1.8), glint("@GlowA", white, 5, 1.3), ring("Blade", "Halo", two(star, gold), 1.8, 1.8, 4, 0.7), ring("Tip", "Dawn", two(white, star), 1, 1, 3.4, 0.5), trail(two(white, gold), 0.38), light(star, 14, 1.2) },
	[24] = { motes("@Gem", RAINBOW, 18, 0.55), chips("@Gem", "Prisms", RAINBOW, 8, 0.18, -0.4, 1.2), glint("@Gem", white, 5, 1.4), aura("Blade", RAINBOW, 3.8, 0.26), ring("Blade", "Halo", RAINBOW, 2, 1.8, 4.4, 0.75), ring("Tip", "Burst", RAINBOW, 1.2, 1, 3.6, 0.55), trail(RAINBOW, 0.42), light(white, 14, 1.3) },
}

local function recipe(tier: number): { any }
	return RECIPES[tier] or {}
end

local folder = ReplicatedStorage:FindFirstChild("Shovels")
if not folder then
	return "ReplicatedStorage.Shovels not found: run setup_shovels.luau first"
end
local made, report = 0, {}
for _, model in folder:GetChildren() do
	local body = model:IsA("Model") and model.PrimaryPart
	local tier = model:GetAttribute("Tier")
	if not body or type(tier) ~= "number" then
		continue
	end
	for _, d in model:GetDescendants() do
		if d:GetAttribute("ShovelFx") then
			d:Destroy()
		end
	end
	local count = 0
	for _, spec in recipe(tier) do
		local parent: Instance?
		if spec.class == "Trail" then
			parent = body
		elseif string.sub(spec.at, 1, 1) == "@" then
			parent = model:FindFirstChild(string.sub(spec.at, 2)) or body:FindFirstChild("Blade")
		else
			parent = body:FindFirstChild(spec.at)
		end
		if not parent then
			continue
		end
		local fx = Instance.new(spec.class or "ParticleEmitter")
		if fx:IsA("ParticleEmitter") then
			for key, value in BASE do
				(fx :: any)[key] = value
			end
		end
		for key, value in spec do
			if key ~= "at" and key ~= "name" and key ~= "class" then
				(fx :: any)[key] = value
			end
		end
		if fx:IsA("Trail") then
			fx.Attachment0 = body:FindFirstChild("Tip") :: Attachment
			fx.Attachment1 = body:FindFirstChild("Blade") :: Attachment
		elseif fx:IsA("ParticleEmitter") then
			-- The burst on a dig swing, in the attribute VFX plugins use for "emit": change it there or here.
			fx:SetAttribute("EmitCount", math.max(2, math.floor(fx.Rate * 0.7)))
		end
		fx.Name = "Fx" .. spec.name
		fx:SetAttribute("ShovelFx", true)
		fx.Parent = parent
		count += 1
	end
	made += count
	table.insert(report, string.format("T%02d %s: %d", tier, model.Name, count))
end
table.sort(report)
return `{made} effect parts on {#report} shovels\n` .. table.concat(report, ", ")
