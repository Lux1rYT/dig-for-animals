-- Variants: one model per animal; its size tier and its mutation are applied when it is built.
--   Variants.build(data, cframe, name, { size = "Huge", mutation = "Golden" })   -> Model
--   Variants.apply(model, data, "Frozen")     change the mutation of a built animal ("None" puts it back); size stays
--   Variants.update(model, seconds)           moves what moves (rainbow colours, orbiting cubes, the aura rings);
--                                             call it from the client's frame loop for models whose Animated is true
--   Variants.describe(model)                  -> "Huge Golden Fox", for a nameplate
-- TRUE SIZE: at the Normal tier an animal is built at its real-life size (VariantConfig.TrueSize; the metres come
-- from the Data module's Real field). Variants.trueSize(data) tells how big that is.
-- A SIZE TIER is a scale on top of that, a change of proportions (a Tiny animal gets a baby's big head; a Huge one gets a bigger tail,
-- ears, wings or claws, by the way it moves), its own pieces (fur tufts along the back, a ruff round the head) and,
-- for the rarest tiers, an aura on the ground. Studs stay one stud,
-- so a Huge animal shows more of them.
-- A MUTATION is a recipe from VariantConfig: it recolours the body parts by their palette role, leaves the face marks
-- alone, and adds its own stud parts (Addons: ice crystals and snow, a crown, mud clumps, neon stripes, orbiting cubes).
-- Nothing is modelled per animal, so every animal has every size and every mutation, and they combine.
-- Status: run in Studio (Edit) in art/animals_stud/studio/StudAnimals_Preview.rbxl on 2026-12-01 (recolours) and
-- 2026-12-02 (proportions, added parts, aura). Not wired into the game.
local Config = require(script.Parent.VariantConfig)
local build = require(script.Parent.ModelBuild)
local Addons = require(script.Parent.Addons)
if Config.Kit and Config.Kit.baseTop then
	Addons.baseTop = Config.Kit.baseTop
end

local Variants = {}

local TIP_BONES = { "ear", "tail", "fin", "antenna", "tent", "wingtip" }

local function rgb(t): Color3
	return Color3.fromRGB(t[1], t[2], t[3])
end

local function lightness(c: Color3): number
	return 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B
end

local function smooth(a: number, b: number, x: number): number
	local t = math.clamp((x - a) / math.max(b - a, 1e-4), 0, 1)
	return t * t * (3 - 2 * t)
end

-- "detail" = a face mark (kept), "glow" = one of the animal's own Neon parts, "ground" = what the animal stands on
-- (a cloud, water; the Data module's Ground table): kept, and no kit builds on it, "body" = everything a mutation recolours
local function roleOf(data, key: string): string
	if data.Ground and data.Ground[key] then
		return "ground"
	elseif data.Detail and data.Detail[key] then
		return "detail"
	elseif data.Glow and data.Glow[key] then
		return "glow"
	end
	return "body"
end

-- the game's own tiers and mutations first, then the proposals (which the game never rolls)
local function sizeLook(id: string?)
	local key = id or "Normal"
	return Config.Sizes[key] or (Config.Proposed and Config.Proposed.Sizes[key])
end

local function mutationLook(id: string)
	return Config.Mutations[id] or (Config.Proposed and Config.Proposed.Mutations[id])
end

-- which of a part's own axes points most nearly up (1 = X, 2 = Y, 3 = Z) and which way (1 or -1), the other two
-- axes, and the area of the face that points up. A tilted or turned part's own +Y can point sideways or down, and
-- most boxes from the exporter have their local Z pointing up.
local function upFace(part: BasePart)
	local axes = { part.CFrame.XVector, part.CFrame.YVector, part.CFrame.ZVector }
	local top, sign, best = 2, 1, -1
	for k = 1, 3 do
		local d = axes[k].Y
		if math.abs(d) > best then
			best, top, sign = math.abs(d), k, if d >= 0 then 1 else -1
		end
	end
	local s = { part.Size.X, part.Size.Y, part.Size.Z }
	local a, b = if top == 1 then 2 else 1, if top == 3 then 2 else 3
	return top, sign, a, b, s[a] * s[b]
end

local function addGlints(model: Model, list, look)
	local body = {}
	for _, e in list do
		if e.role == "body" then
			local _, _, _, _, area = upFace(e.part)
			table.insert(body, { part = e.part, area = area })
		end
	end
	table.sort(body, function(a, b) -- the biggest faces that point up first
		return a.area > b.area
	end)
	local scale = model:GetAttribute("Scale") or 1
	-- a glint is a sparkle: it grows with the animal up to glintMax and no further (on a true-size Triceratops
	-- ten glints 0.8 studs wide looked like sugar cubes)
	local size = math.min((look.glintSize or 0.3) * scale, (Config.Kit and Config.Kit.glintMax) or math.huge)
	for i = 1, math.min(look.glints, #body) do
		local host = body[i].part :: BasePart
		local g = Instance.new("Part")
		g.Name = "Glint"
		g.Size = Vector3.one * size
		g.Material = Enum.Material.Neon
		g.Color = rgb(look.glow or { 255, 255, 255 })
		g.CanCollide, g.CanQuery, g.CanTouch, g.CastShadow, g.Massless = false, false, false, false, true
		for _, f in { "TopSurface", "BottomSurface", "FrontSurface", "BackSurface", "LeftSurface", "RightSurface" } do
			(g :: any)[f] = Enum.SurfaceType.Smooth
		end
		g:SetAttribute("Glint", true)
		local sx = if i % 2 == 0 then 1 else -1
		local sz = if i % 3 == 0 then 1 else -1
		-- on the face that points up (a glint on a turned part's own +Y face ended up under a Thunderbird's wing bolt)
		local half = { host.Size.X / 2, host.Size.Y / 2, host.Size.Z / 2 }
		local top, sign, a, b = upFace(host)
		local comp = { 0, 0, 0 }
		comp[top] = sign * (half[top] + size * 0.1)
		comp[a] = sx * (half[a] - size * 0.2)
		comp[b] = sz * (half[b] - size * 0.2)
		local offset = Vector3.new(comp[1], comp[2], comp[3])
		g.CFrame = host.CFrame * CFrame.new(offset)
		local w = Instance.new("Weld")
		w.Part0, w.Part1, w.C0 = host, g, CFrame.new(offset)
		w.Parent = g
		g.Parent = model
	end
end

-- the colour a "dip" or "ramp" recipe gives one body part, and how much of that part it covers (0..1)
local function bodyColour(look, e, base: Color3): (Color3, number)
	local L = lightness(base)
	if look.kind == "dip" then
		local a = 1 - smooth(look.upTo, look.upTo + look.soft, e.up)
		local mud = rgb(look.dark):Lerp(rgb(look.color), smooth(0, look.upTo, e.up) * 0.6 + L * 0.4)
		return base:Lerp(mud, look.strength * a), a
	end
	local c = rgb(look.from):Lerp(rgb(look.to), L ^ 0.8):Lerp(base, look.keep or 0)
	if look.cap and e.topUp >= 1 - look.cap.top then
		c = c:Lerp(rgb(look.cap.color), look.cap.strength)
	end
	if look.facet and e.index % 2 == 0 then
		c = c:Lerp(Color3.new(1, 1, 1), look.facet)
	end
	return c, 1
end

-- how far a recipe moves this animal's colours (0 = not at all): the mean distance over the body parts it covers,
-- bigger parts counting for more
local function change(list, look): number
	local sum, weight = 0, 0
	for _, e in list do
		if e.role == "body" then
			local c, a = bodyColour(look, e, e.base)
			if a > 0 then
				local size = (e.part :: BasePart).Size
				local w = (size.X * size.Y * size.Z) ^ (2 / 3)
				sum += w * math.sqrt(((c.R - e.base.R) ^ 2 + (c.G - e.base.G) ^ 2 + (c.B - e.base.B) ^ 2) / 3)
				weight += w
			end
		end
	end
	return if weight > 0 then sum / weight else 0
end

-- Ice on a white yeti or gold on a golden hamster would hardly show. A recipe that moves this animal's colours less
-- than its minChange is swapped for whichever of its `alts` moves them most. Returns the recipe and the alt's number.
local function choose(list, look)
	local best, bestChange, bestIndex = look, change(list, look), 0
	if not (look.alts and look.minChange) or bestChange >= look.minChange then
		return look, 0
	end
	for i, alt in look.alts do
		local merged = table.clone(look)
		for k, v in alt do
			merged[k] = v
		end
		local c = change(list, merged)
		if c > bestChange then
			best, bestChange, bestIndex = merged, c, i
		end
	end
	return best, bestIndex
end

-- candy (Peppermint): dark markings -> `mark`, parts at least `bigShare` of the biggest -> `base`, the rest striped
-- `colors` along the body like a candy cane. `mean` = the body's mean HSV v * (1 - s / 2), as the VFX chat tested it.
local function candyColour(look, e, mean: number, biggest: number): Color3
	local size = (e.part :: BasePart).Size
	local _, s, val = (e.base :: Color3):ToHSV()
	local c
	if val * (1 - s * 0.5) < mean - (look.darker or 0.18) then
		c = look.mark
	elseif size.X * size.Y * size.Z >= (look.bigShare or 0.3) * biggest then
		c = look.base
	else
		local pos = ((look.start or 0) + look.bands * e.along + look.rise * e.up) % 1
		c = look.colors[math.floor(pos * look.stripes) % #look.colors + 1]
	end
	return rgb(c)
end

-- the same measure as change(), for the candy kind (its `swap` takes the place of a ramp's alts and minChange)
local function candyChange(list, look, mean: number, biggest: number): number
	local sum, weight = 0, 0
	for _, e in list do
		if e.role == "body" then
			local c, b = candyColour(look, e, mean, biggest), e.base :: Color3
			local size = (e.part :: BasePart).Size
			local w = (size.X * size.Y * size.Z) ^ (2 / 3)
			sum += w * math.sqrt(((c.R - b.R) ^ 2 + (c.G - b.G) ^ 2 + (c.B - b.B) ^ 2) / 3)
			weight += w
		end
	end
	return if weight > 0 then sum / weight else 0
end

local function refreshAnimated(model: Model)
	local animated = false
	for _, p in model:GetChildren() do
		if p:GetAttribute("Hue") ~= nil or p:GetAttribute("Speed") ~= nil then
			animated = true
			break
		end
	end
	model:SetAttribute("Animated", animated)
end

-- Nothing a mutation adds may hide an eye (Max's rule): an added piece that covers more than a quarter of an eye part
-- (EY, IR, WH, SH, PU) is left out. The full check of 2026-12-02 found slime slabs laid over the eyes of animals whose
-- eyes sit on top of the head (a crocodile, a hippo). A piece that only grazes an eye's edge stays.
local EYE_KEYS = { EY = true, IR = true, WH = true, SH = true, PU = true }
local function clearEyes(model: Model): number
	local eyes = {}
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") and EYE_KEYS[p.Name] then
			table.insert(eyes, p)
		end
	end
	local removed = 0
	if #eyes == 0 then
		return 0
	end
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") and p:GetAttribute("Addon") and p.Name ~= "Orbiter" and p.Transparency < 1 then
			local s = p.Size / 2
			for _, eye in eyes do
				local rel = eye.CFrame:ToObjectSpace(p.CFrame)
				local hx = math.abs(rel.XVector.X) * s.X + math.abs(rel.YVector.X) * s.Y + math.abs(rel.ZVector.X) * s.Z
				local hy = math.abs(rel.XVector.Y) * s.X + math.abs(rel.YVector.Y) * s.Y + math.abs(rel.ZVector.Y) * s.Z
				local hz = math.abs(rel.XVector.Z) * s.X + math.abs(rel.YVector.Z) * s.Y + math.abs(rel.ZVector.Z) * s.Z
				local e = eye.Size / 2
				local ox = math.min(rel.X + hx, e.X) - math.max(rel.X - hx, -e.X)
				local oy = math.min(rel.Y + hy, e.Y) - math.max(rel.Y - hy, -e.Y)
				local oz = math.min(rel.Z + hz, e.Z) - math.max(rel.Z - hz, -e.Z)
				if ox > 0 and oy > 0 and oz > 0 and ox * oy * oz > 0.25 * eye.Size.X * eye.Size.Y * eye.Size.Z then
					p:Destroy()
					removed += 1
					break
				end
			end
		end
	end
	return removed
end

function Variants.apply(model: Model, data, mutation: string?)
	local id = mutation or "None"
	local look = mutationLook(id)
	assert(look, "unknown mutation " .. tostring(id))
	Addons.clear(model, "Glint")
	Addons.clear(model, "Addon")
	local ctx = Addons.measure(model)
	local list = ctx.parts
	for _, e in list do
		local p = e.part :: BasePart
		if p:GetAttribute("BaseColor") == nil then -- remember the animal's own look once, so a mutation can be changed or removed
			p:SetAttribute("BaseColor", p.Color)
			p:SetAttribute("BaseMaterial", p.Material.Name)
		end
		e.base = p:GetAttribute("BaseColor") :: Color3
		p.Color, p.Material, p.Reflectance = e.base, (Enum.Material :: any)[p:GetAttribute("BaseMaterial")], 0
		p:SetAttribute("Hue", nil)
		e.role = roleOf(data, p.Name)
	end
	Addons.ready(ctx)
	local meanL, weight, biggest = 0, 0, 0
	for _, e in list do
		if e.role == "body" then
			local size = (e.part :: BasePart).Size
			local w = size.X * size.Y * size.Z
			meanL += lightness(e.base) * w
			weight += w
			biggest = math.max(biggest, w)
		end
	end
	meanL = if weight > 0 then meanL / weight else 0.5
	-- candy (Peppermint, the Snowfall event's mutation; VFX chat's recipe, Max approved the look 2026-12-11): its own mean
	-- lightness, HSV v * (1 - s / 2) volume-weighted over the body, as the VFX chat tested it (not `lightness()`)
	local candyMean = 0.5
	if look.kind == "candy" then
		local sum, total = 0, 0
		for _, e in list do
			if e.role == "body" then
				local size = (e.part :: BasePart).Size
				local v = size.X * size.Y * size.Z
				local _, s, val = (e.base :: Color3):ToHSV()
				sum += val * (1 - s * 0.5) * v
				total += v
			end
		end
		candyMean = if total > 0 then sum / total else 0.5
	end
	local alt = 0
	if look.kind == "dip" or look.kind == "ramp" then
		look, alt = choose(list, look)
	elseif look.kind == "candy" and look.swap and candyChange(list, look, candyMean, biggest) < look.swap.minChange then
		-- an animal that is already red and white (the Candy Cane Serpent) would hardly change: it gets the mint colours
		-- (Max, 2026-12-11: "Yes, use mint"); the added parts stay as they are
		local swap = look.swap
		look = table.clone(look)
		look.mark, look.colors, look.glow = swap.mark, swap.colors, swap.glow or look.glow
		alt = 1
	end
	for _, e in list do
		local p, base = e.part :: BasePart, e.base :: Color3
		if look.kind and e.role == "glow" then
			if look.kind == "rainbow" then
				local hue = ((look.start or 0) + look.bands * e.along + look.rise * e.up) % 1
				p.Color = Color3.fromHSV(hue, look.saturation * 0.6, 1)
				p:SetAttribute("Hue", hue)
				p:SetAttribute("HueSat", look.saturation * 0.6)
				p:SetAttribute("HueVal", 1)
			elseif look.glow then
				p.Color = rgb(look.glow)
			elseif look.kind == "neon" then
				p.Color = base:Lerp(rgb(look.color), look.mix)
			end
		elseif look.kind and e.role == "detail" then
			-- a recipe may restyle a named face mark (Frozen turns the claws to crystal); the rest stay as they are
			local d = look.details and look.details[p.Name]
			if d then
				p.Color = rgb(d.color)
				if d.material then
					p.Material = (Enum.Material :: any)[d.material]
				end
			end
		elseif look.kind and e.role == "body" then
			if look.kind == "dip" or look.kind == "ramp" then
				local c = bodyColour(look, e, base)
				p.Color = c
				if look.kind == "ramp" then
					p.Reflectance = look.reflectance or 0
				end
				-- glowing feet (Lava: the animal stands in molten rock): the lowest parts turn to Neon in `feet.color`
				if look.feet and e.up <= look.feet.share then
					p.Color = rgb(look.feet.color)
					p.Material = Enum.Material.Neon
				end
			elseif look.kind == "neon" then
				-- with `accents` only the feet, the top tips and the tail end glow and the rest keeps its studs;
				-- without it the whole body turns to Neon (Neon has no studs)
				local a = look.accents
				local size = (e.part :: BasePart).Size
				local small = size.X * size.Y * size.Z <= (a and a.maxShare or 0.25) * biggest
				local tip = false -- the outer ends of ears, tails, fins, antennae, tentacles and wing tips; not a mimic's lid
				for _, key in TIP_BONES do
					if string.sub(e.bone, 1, #key) == key then
						tip = true
						break
					end
				end
				local lit = not a or e.up <= (a.feet or 0) or (small and tip and (e.topUp >= 1 - (a.top or 0) or e.along >= 1 - (a.tail or 0)))
				if lit then
					local c = base:Lerp(rgb(look.color), look.mix)
					local h, s, v = c:ToHSV()
					p.Color = Color3.fromHSV(h, math.max(s, look.minSaturation or 0), math.max(v, 0.85))
					p.Material = Enum.Material.Neon
				elseif a and a.dim then
					p.Color = base:Lerp(Color3.new(0, 0, 0), a.dim) -- a slightly darker body lets the glow read
				end
			elseif look.kind == "rainbow" then
				-- parts much lighter than the rest of the animal (a fox's white chest) stay pastel, so its pattern still
				-- shows; an animal that is light all over (a white kitsune) stays vivid
				local L = lightness(base)
				local hue = ((look.start or 0) + look.bands * e.along + look.rise * e.up) % 1
				local rel = math.clamp((L - meanL - 0.1) / 0.25, 0, 1)
				local sat = look.saturation * (1 - (look.keepLight or 0) * rel)
				local v = look.value * (0.78 + 0.22 * L)
				p.Color = Color3.fromHSV(hue, sat, v)
				p:SetAttribute("Hue", hue)
				p:SetAttribute("HueSat", sat)
				p:SetAttribute("HueVal", v)
			elseif look.kind == "candy" then
				-- Peppermint: dark markings red (a panda's patches, a fox's socks), big parts white, small parts (ears,
				-- legs, tails) striped red and white along the body like a candy cane. A still pattern (no Hue attribute).
				p.Color = candyColour(look, e, candyMean, biggest)
			end
		end
	end
	if look.glints then
		addGlints(model, list, look)
	end
	if look.addons then
		local kit = {}
		for _, a in look.addons do
			if a.follow then -- takes the recipe's own colours, so an alternate recipe changes its added parts too
				a = table.clone(a)
				a.color, a.dark = look.color or a.color, look.dark or a.dark
			end
			-- a species can tune a kit for its own shape: its Data module's Kit = { crown = { fit = 1.35, ... } } is laid
			-- over the recipe's settings (the Coral Mantis sample's crown, 2026-12-07). No roster animal has one.
			local own = data.Kit and data.Kit[a.kind]
			if own then
				a = table.clone(a)
				for k, v in own do
					a[k] = v
				end
			end
			table.insert(kit, a)
		end
		Addons.kit(ctx, kit)
		clearEyes(model)
	end
	model:SetAttribute("Mutation", id)
	model:SetAttribute("MutationAlt", alt) -- 0 = the main recipe, n = its n-th alternate was needed for this animal
	refreshAnimated(model)
	return model
end

-- Moves what moves on one animal: shifts every Hue part (Rainbow, the orbiting cubes) and turns the hubs of the
-- orbit and of the aura rings. One colour or one weld write per moving part; skip models whose Animated is false.
function Variants.update(model: Model, seconds: number)
	local shift = (seconds * Config.Mutations.Rainbow.speed) % 1
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") then
			local hue = p:GetAttribute("Hue")
			if hue then
				p.Color = Color3.fromHSV((hue + shift) % 1, p:GetAttribute("HueSat"), p:GetAttribute("HueVal"))
			end
			local speed = p:GetAttribute("Speed")
			if speed then
				local w = p:FindFirstChildOfClass("Weld")
				if w then
					w.C0 = (p:GetAttribute("BaseCFrame") :: CFrame) * CFrame.Angles(0, seconds * speed * math.pi * 2, 0)
				end
			end
		end
	end
end
Variants.spin = Variants.update -- the old name

function Variants.scaleOf(size: string?): number
	local look = sizeLook(size)
	return if look then look.scale else 1
end

-- the proportions of a size tier for an animal that moves this way: { head = 1.2, tail = 0.94, ... } or nil
function Variants.groupsFor(size: string?, move: string?)
	local look = sizeLook(size)
	if not look or not (look.head or look.features) then
		return nil
	end
	local groups = {}
	if look.head then
		groups.head = look.head
	end
	if look.features then
		for _, set in { Config.Features.all, Config.Features[move or ""] } do
			for bone, gain in set or {} do
				groups[bone] = (groups[bone] or 1) + gain * look.features
			end
		end
	end
	return groups
end

-- the model's own size in studs at scale 1: width (X), height (Y), length (Z)
local measured = setmetatable({}, { __mode = "k" })
local function modelSize(data): Vector3
	if data.Size then
		return data.Size
	end
	if measured[data] then
		return measured[data]
	end
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, bx in data.Boxes do
		local size, pos, xv, yv, zv = bx[3], bx[4], bx[5], bx[6], bx[7]
		local h = Vector3.new(
			math.abs(xv.X) * size.X + math.abs(yv.X) * size.Y + math.abs(zv.X) * size.Z,
			math.abs(xv.Y) * size.X + math.abs(yv.Y) * size.Y + math.abs(zv.Y) * size.Z,
			math.abs(xv.Z) * size.X + math.abs(yv.Z) * size.Y + math.abs(zv.Z) * size.Z
		) / 2
		lo, hi = lo:Min(pos - h), hi:Max(pos + h)
	end
	measured[data] = hi - lo
	return measured[data]
end

-- How big this animal is at the Normal tier. Its real size in metres (data.Real) becomes studs on the one dimension
-- that was measured: length, height or wingspan. Small animals are eased up to VariantConfig.TrueSize.minStuds.
-- Returns
--   scale        what to build the model at
--   studs        that dimension in studs at the Normal tier
--   metres       its real size (nil when the Data module has none: then scale is 1)
--   shownMetres  what the built animal measures
--   measure      "length" | "height" | "wingspan" | "width"
--   exact        true when it is true to life (no more than TrueSize.trueWithin bigger)
-- The longest side of an animal built at scale 1 with a tier's proportions, measured once per animal and tier from a
-- model built for the purpose. ModelBuild's output grows in exact proportion to the scale, so this times the scale is
-- the longest side of the real build.
local builtCache = setmetatable({}, { __mode = "k" })
local function builtLongest(data, sizeId: string?, groups): number
	local key = if groups then (sizeId or "Normal") else "Normal"
	local per = builtCache[data]
	if not per then
		per = {}
		builtCache[data] = per
	end
	if not per[key] then
		local probe = build(data, CFrame.identity, "_Measure", nil, 1, groups, nil)
		local size = Addons.measure(probe).size
		probe:Destroy()
		per[key] = math.max(size.X, size.Y, size.Z)
	end
	return per[key]
end

function Variants.trueSize(data)
	local T = Config.TrueSize
	local real = data.Real
	local size = modelSize(data)
	if not (T and T.enabled and real and real.metres) then
		return { scale = 1, studs = math.max(size.X, size.Y, size.Z), exact = false }
	end
	local dim = if real.measure == "height" then size.Y elseif real.measure == "wingspan" or real.measure == "width" then size.X else size.Z
	local trueStuds = real.metres * T.studsPerMetre
	local studs = trueStuds
	if (T.minStuds or 0) > 0 then
		-- the minimum is for the animal's longest side, which is not always the side its real size is given for
		-- (a rabbit's length is known, but with its ears up the model is taller than it is long)
		local b = T.blend or 3
		local longest = math.max(size.X, size.Y, size.Z) * trueStuds / dim
		studs = trueStuds * (longest ^ b + T.minStuds ^ b) ^ (1 / b) / longest
	end
	return {
		scale = studs / dim,
		studs = studs,
		metres = real.metres,
		shownMetres = studs / T.studsPerMetre,
		measure = real.measure or "length",
		exact = studs <= trueStuds * (1 + (T.trueWithin or 0.05)),
	}
end

-- "12 m long", "2.1 m wingspan" for a nameplate or the index; a small animal that is shown bigger than life says so
function Variants.realSizeText(data): string
	local t = Variants.trueSize(data)
	if not t.metres then
		return ""
	end
	local word = if t.measure == "height" then "tall"
		elseif t.measure == "length" then "long"
		elseif t.measure == "wingspan" then "wingspan"
		else "wide"
	local function tenths(x: number): string -- 2.05 -> "2.1", 5.0 -> "5" (the 1e-6 keeps 2.05 from rounding down)
		local r = math.floor(x * 10 + 0.5 + 1e-6)
		return if r % 10 == 0 then string.format("%d", r // 10) else string.format("%.1f", r / 10)
	end
	local m = t.metres
	local metres = if m >= 1 then tenths(m) .. " m"
		elseif m >= 0.1 then string.format("%d", math.floor(m * 100 + 0.5 + 1e-6)) .. " cm"
		else tenths(m * 100) .. " cm"
	return metres .. " " .. word .. (if t.exact then "" else " in real life (shown bigger)")
end

-- "Huge Golden Fox": the tier and the mutation in front of the animal's name (Normal and None are left out)
function Variants.describe(model: Model): string
	local words = {}
	local size, mutation = model:GetAttribute("Size"), model:GetAttribute("Mutation")
	if size and size ~= "Normal" then
		table.insert(words, size)
	end
	if mutation and mutation ~= "None" then
		table.insert(words, mutation)
	end
	table.insert(words, model:GetAttribute("Title") or model.Name)
	return table.concat(words, " ")
end

-- opts: size = a tier from VariantConfig.Sizes, mutation = an id from VariantConfig.Mutations,
--       trueSize = false builds the model at its design size instead of its real-life size (for icons and previews),
--       fit = studs: the animal is made smaller, if need be, so that its longest side is no more than this (a card in
--             the index, an icon). It measures the body as built, with the tier's proportions; a Huge tier's ground
--             ring and Rainbow's orbiting cubes reach a little beyond it. The model then carries Fitted = true,
--       scale = a number that replaces all of the above (tests)
function Variants.build(data, place: CFrame, name: string?, opts: { size: string?, scale: number?, mutation: string?, trueSize: boolean?, fit: number? }?)
	local o = opts or {}
	local tier = sizeLook(o.size)
	assert(tier, "unknown size " .. tostring(o.size))
	local species = if o.trueSize == false then { scale = 1, exact = false } else Variants.trueSize(data)
	local scale = o.scale or (species.scale * tier.scale)
	local T = Config.TrueSize
	local groups = Variants.groupsFor(o.size, data.Move)
	local fitted = false
	if not o.scale and ((T and T.maxStuds) or o.fit) then
		-- both measure the animal as it is built: a tier's proportions make wings, tails or tentacles longer
		local unit = builtLongest(data, o.size, groups) -- the longest side at scale 1
		if T and T.maxStuds then
			-- No animal's longest side grows past maxStuds, whatever its tier. Near that limit the tiers grow less (they
			-- stay in order: Big < Huge), and this never makes an animal smaller than its true size at the Normal tier.
			local longest = unit * scale
			local b = T.maxBlend or 4
			local capped = longest * (1 + (longest / T.maxStuds) ^ b) ^ (-1 / b)
			local trueLongest = math.min(longest, builtLongest(data, nil, nil) * species.scale)
			scale = math.max(capped, trueLongest) / unit
		end
		if o.fit and unit * scale > o.fit then
			scale = o.fit / unit
			fitted = true
		end
	end
	local smooth = if T and (T.smoothBelow or 0) > 0 then T.smoothBelow else nil
	local model = build(data, place, name, nil, scale, groups, smooth)
	model:SetAttribute("Size", o.size or "Normal")
	model:SetAttribute("SpeciesScale", species.scale)
	if species.metres then
		model:SetAttribute("RealMetres", species.metres)
		-- life size only at the Normal tier, at the scale the real size gives, and not shrunk to fit
		model:SetAttribute("TrueToLife", species.exact and not fitted and not o.scale and (o.size == nil or o.size == "Normal"))
	end
	if fitted then
		model:SetAttribute("Fitted", true)
	end
	if tier.pieces then -- the tier's own tufts and ruff, before the mutation so it recolours them too
		local pre = Addons.measure(model)
		for _, e in pre.parts do
			e.role = roleOf(data, e.part.Name)
		end
		Addons.ready(pre)
		Addons.tier(pre, tier.pieces)
	end
	Variants.apply(model, data, o.mutation)
	local ctx = Addons.measure(model)
	for _, e in ctx.parts do
		e.role = roleOf(data, e.part.Name)
	end
	Addons.ready(ctx)
	Addons.points(ctx)
	if tier.aura then
		Addons.aura(ctx, tier.aura)
		refreshAnimated(model)
	end
	return model
end

return Variants
