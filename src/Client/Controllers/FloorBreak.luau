-- Dig for Animals: FloorBreak (client only, cosmetic; the digger's screen only). v4 with the biome looks (the VFX chat's,
-- approved by Max 2026-12-08), installed by game code 2026-12-12 beside FxKit after Max imported FloorBreakPieces and
-- FloorBreakBiomes into ReplicatedStorage. DropController uses it in place of FloorBreakStandIn when it is here.
--
-- Max, 2026-12-07 (through the master chat): "I would also want to change so the WHOLE digging floor 'breaks' when the
-- players presses dig and make it sync with the digging animation and after the animation sync when the shovel 'jumps'
-- up." A new exception to "no effects when digging": the floor's own plates, dirt, dust and chunks; no glow or flash.
--
-- The whole pit floor breaks. The game-code chat hides RestFloor locally and skips crust 1 while this plays, so these
-- plates ARE the floor (the slab from the rest floor's top down to biome 1's ceiling); under it is the biome's open
-- space, and the plates fall into it. Beats, in seconds from ShovelDig's "Dig" marker (all options, from the game's
-- config; the game-code chat's timeline, 2026-12-07):
--   0           crack: cracks race from the blade (`origin`) to the pit wall by `jumpAt`, each plate jolts as the crack
--               reaches it, dust and bits spurt from the seams and the blade
--   jumpAt      0.15: the shovel leaves the hand: the cracked plates heave up and tilt toward the centre
--   apexAt      0.45: the shovel's arc peaks 8 studs over the centre: the heave is highest, the plates hang
--   collapseAt  0.75: the shovel comes down at the centre: the whole floor falls into the biome below, from the centre
--               outward (the game plays its own impact burst, shake and sound here); dust and bits fall with it,
--               a hole opens round the falling shovel, and plates fade near the camera that follows it down
--   Heal(s)     the plates fly back into place (the game calls it 0.3 s before the animal's rise ends); a whole floor
--               then shows until the caller puts RestFloor back and calls Stop
-- A plate under every `feet` point never moves (the characters stand on the hidden real floor). Reduced motion: no-op.
-- Moves on FxKit's clock (DropFreeze captures freeze it). Client only: others see an intact floor.
--
-- The game-code chat's contract (2026-12-07): `local h = FloorBreak.Play(spec, beats)` at the Dig marker; h.Heal(0.3),
-- then h.Stop() (Stop alone on a dropped throw), called with a dot.
--   spec   { origin = the blade's point on the floor, centre = the pit axis at the floor top (y -8), radius = to the
--            24-sided wall's corners (64.55), feet = { Vector3 } (every character in the pit at the hit), look =
--            { color, material } (RestFloor's), floorY = the first floor under the slab (falling plates go before it);
--            optional: sides (24), apothem, thickness (ignored: C.thickness) }
--   beats  { jumpAt, apexAt, collapseAt } (seconds from the call), plus optional: bits = { kind = "petal" | ...,
--            colors = { {r,g,b} } } (GameConfig.Drop.debris.byBiome[i]), floor = BasePart (look and top by raycast when
--            spec.look is missing), ignore, thickness, billow = true, shake = true, seed
-- Extra calls: FloorBreak.Prepare(spec, beats) then h.Start() (build in the wind-up, start at the hit); h.Jump(),
-- h.Collapse() fire that beat now; h.Heal(seconds, done) calls done() once the floor is whole (show RestFloor there),
-- then removes itself. Prepare reads the floor's look and builds the plates; Start reads spec.origin and spec.feet (the
-- caller fills them in at the Dig marker); floorY (spec or opts) is read when the plates fall, so it may change late.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local FxKit = ... -- the test place passes FxKit in; as a ModuleScript it requires it
if not FxKit then
	FxKit = require(script.Parent:WaitForChild("FxKit"))
end

local C = {
	radius = 64.55, -- to the 24-sided wall's corners (the game-code chat's spec.radius; apothem 64 = WorldConfig.PIT_RADIUS)
	sides = 24,
	inset = 0.25, -- the floor stops this far inside the wall (GameConfig.Pit.floorInset)
	thickness = 4, -- studs: the real slab is 16 (y -8 to -24), but 16-stud plates read as dark pillars and fill the
	-- falling camera (the game-code chat's stand-in, 2026-12-07); spec.thickness is ignored, opts.thickness wins
	rings = { 0.1, 0.24, 0.4, 0.58, 0.78, 1 }, -- ring outer edges, shares of the radius
	plates = { 5, 9, 14, 20, 26, 34 }, -- 108 plates (about 450 WedgeParts)
	jitter = 0.3, -- cut wobble, share of a plate's angle
	skew = 0.4, -- a cut's outer end turns by up to this share of a plate's angle: slanted cuts, not a dartboard
	wobble = 0.45, -- inner ring edges wander by up to this share of the ring's width
	seam = 0.06, -- studs each plate is inset from its neighbours
	lift = 0.02, -- studs the plate tops sit over the hidden floor's top
	jumpAt = 0.15,
	apexAt = 0.45,
	collapseAt = 0.75,
	jolt = { seconds = 0.14, lift = { -0.12, 0.2 }, tilt = { 0.6, 2.4 }, keep = 0.5 },
	heave = { lift = { { 1.6, 2.8 }, { 0.4, 1.0 } }, tilt = { { 8, 18 }, { 2, 6 } }, drift = 0.1 }, -- { near the centre }, { at the wall }
	-- down: the shovel punches the middle down (studs/s at the centre, at the wall): the inner plates keep pace with the
	-- falling shovel (about 45 studs/s), so the fall camera sees them tumble beside it
	collapse = { speed = 220, kick = { 1, 4 }, out = { 1.5, 5 }, down = { 20, 4 }, gravity = 110, spin = { 30, 140 }, depth = 150, lead = 0.1 },
	-- lead (v4 pieces): the plates outside the lip fall this many seconds later, so the middle visibly drops first
	-- out: they drift away from the shovel's axis, so a hole opens round it as it falls (drifting in, they walled the view)
	-- v4 (Blender pieces, fracture.py mix R1; research note "Dig for Animals - Floor Break v4 Research"): the ring round the
	-- hole tips steeply up like a crater's upturned rim, the middle inside it rises less, the plates outside barely tilt.
	-- band = shares of the apothem; tilt in degrees; light = how far the lip's top lightens toward white at the apex, so
	-- the hit point reads at phone size. The same numbers as fracture.py heave(lip). Tilt 34-50 (the study) stood ~12 studs
	-- tall and hid the shovel at its apex from the throw camera (2026-12-08): 22-32.
	lip = { band = { 0.12, 0.33 }, inner = { lift = 1.0, tilt = 6 }, lift = { 1.6, 2.2 }, tilt = { 22, 32 }, outer = { lift = { 1.0, 0.4 }, tilt = { 9, 2 } }, light = 0.14 },
	-- ejecta (v4): small clods and pebbles thrown out of the lip's seams at the jump, about 50 degrees up, landing a few
	-- studs out (the research: a crater's ejecta curtain, kept small: no other dig effects)
	ejecta = { count = 14, size = { 0.4, 1.1 }, speed = { 26, 34 }, angle = { 48, 60 }, gravity = 70, spread = 0.08, from = { 0.3, 0.37 } },
	-- from: the seam just outside the lip (from inside the crater the rim hid them: 2026-12-08); about 5 studs up, 12 out
	-- v4 biome looks (Max, 2026-12-08 through the master: "Ember Core, lava glow, Crystal Falls, Wafer Cliffs"; blind
	-- judges for the open choices: lava under the whole floor 22 / bodies only 17, crystals on the lip 20 / in the edges
	-- 17, big wafer squares 21 / small 16). opts.biome = the GameConfig.Biomes index of the throw's target; opts.biomeLook
	-- = that biome's ground look (FloorLooks.soil: color, material, variant), the crust each piece turns to as the crack
	-- reaches it (`turn` seconds; back to the rest floor's look over a Heal, so RestFloor's return does not pop). `crust`
	-- here stands in when biomeLook is missing. `set`: pieces from the one biome import (FloorBreakBiomes): CF's crystal
	-- soils replace R1's of the same piece (shown as the crack reaches them), WC is its own grid set. Every other biome:
	-- R1 in its own crust, the soil `soilDarken` of it.
	biomes = {
		[2] = { -- Crystal Falls: a slate crust over crystal, crystals standing on the lip
			set = "CF",
			crust = { color = { 106, 142, 149 }, material = "Slate" },
			-- the soils a deeper ice blue (the pale one filled the fall camera with white-blue walls), the crystals bright
			soil = { color = { 118, 196, 226 }, material = "Glass" },
			crystal = { color = { 178, 242, 255 }, material = "Glass" },
			crack = { color = { 70, 150, 182 } }, -- a crystal vein, not a glow: (120, 200, 225) read as lit-up lines
		},
		[3] = { -- Wafer Cliffs: wafer squares, cream inside
			set = "WC",
			crust = { color = { 200, 146, 92 }, material = "SmoothPlastic", variant = "DFA_WaferFloor" },
			-- a warm cream: (255, 246, 222) drew white-blue in shade (Studio, 2026-12-08)
			soil = { color = { 246, 210, 150 }, material = "SmoothPlastic" },
			fade = { far = 20, near = 9 }, -- the squares are big: near ones go sooner round the fall camera
		},
		[6] = { -- Ember Core: an ash Basalt crust over lava: the one glow in the floor break (Max's OK)
			crust = { color = { 174, 158, 152 }, material = "Basalt" },
			-- Neon draws far brighter and yellower than its Color: (255, 176, 60) showed as lemon yellow in Studio
			-- molten while the floor heaves; at the collapse the soils cool to dark ember rock (`cooled`) as the lava sheets
			-- go: the lip's Neon inner walls filled the fall camera (Studio, 2026-12-08)
			soil = { color = { 255, 104, 24 }, material = "Neon", cooled = { color = { 112, 44, 30 }, material = "Basalt" } },
			crack = { color = { 255, 128, 32 }, glow = true },
			-- a sheet this far under the floor's top, seen through every seam; the core (radius = share of the apothem,
			-- the crater and its lip) sits higher and yellower: brightest at the crater
			lava = { color = { 232, 72, 12 }, depth = 1.6, core = { color = { 255, 140, 28 }, radius = 0.34, depth = 1.2 } },
		},
	},
	turn = 0.12,
	feetClear = 1.8, -- studs round a feet point where its plate stays put
	fade = { far = 12, near = 5, ground = 6 }, -- after the collapse a plate fades out between `far` and `near` studs from the
	-- camera (it follows the shovel down through the slab layer) and over the last `ground` studs above spec.floorY
	near = 15, -- bits and puffs nearer the camera than this shrink (bits to 0.35, dust to 0.6 at the lens)
	maxSeconds = 40, -- gone by itself if neither Heal nor Stop comes
	cracks = { { texture = "craterCrack", size = 30, darken = 0.78 } }, -- the radial crack only: the network read as a black web at the ground shot
	dust = { light = 0.5 },
	soilDarken = 0.45, -- v3 pieces: the soil body is the floor's colour this far toward black
}

local UP = Vector3.new(0, 1, 0)
local SQUARE = "rbxasset://textures/particles/SquareParticle.png"
local BLACK = Color3.new(0, 0, 0)
local WHITE = Color3.new(1, 1, 1)

local FloorBreak = {}
FloorBreak.Config = C

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function range(rng: Random, r: { number }): number
	return rng:NextNumber(r[1], r[2])
end

local function lerp(a: number, b: number, u: number): number
	return a + (b - a) * u
end

-- the pit's convention (PitGeometry): 0 = north (-Z), clockwise from above
local function dir(a: number): Vector3
	return Vector3.new(math.sin(a), 0, -math.cos(a))
end

local function grow(peak: number, spread: number, at: number, last: number): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0, 0),
		NumberSequenceKeypoint.new(at, peak, peak * spread),
		NumberSequenceKeypoint.new(1, peak * last, peak * last * spread),
	})
end

-- One flat triangle as two WedgePart halves (thickness across its plane, the plane centred on a, b, c).
local function triangle(a: Vector3, b: Vector3, c: Vector3, thickness: number, look: { [string]: any }, parent: Instance, out: { BasePart })
	local ab, ac, bc = b - a, c - a, c - b
	local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
	if abd > acd and abd > bcd then
		c, a = a, c
	elseif acd > bcd and acd > abd then
		a, b = b, a
	end
	ab, ac, bc = b - a, c - a, c - b
	local right = ac:Cross(ab)
	if right.Magnitude < 1e-6 then
		return
	end
	right = right.Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local height = math.abs(ab:Dot(up))
	for i = 1, 2 do
		local w = Instance.new("WedgePart")
		w.Anchored = true
		w.CanCollide = false
		w.CanQuery = false
		w.CanTouch = false
		w.CastShadow = true -- tipped plates shade the ones below: depth
		w.TopSurface = Enum.SurfaceType.Smooth
		w.BottomSurface = Enum.SurfaceType.Smooth
		w.Color = look.color
		w.Material = look.material
		if look.variant and look.variant ~= "" then
			w.MaterialVariant = look.variant
		end
		w.Transparency = 1 -- shown at Start
		if i == 1 then
			w.Size = Vector3.new(thickness, height, math.abs(ab:Dot(back)))
			w.CFrame = CFrame.fromMatrix((a + b) / 2, right, up, back)
		else
			w.Size = Vector3.new(thickness, height, math.abs(ac:Dot(back)))
			w.CFrame = CFrame.fromMatrix((a + c) / 2, -right, up, -back)
		end
		w.Parent = parent
		table.insert(out, w)
	end
end

-- `floor` is RestFloor: a Model of parts since the world's rebuild (its Disc at the centre), once a single Part; the look
-- comes from the part the ray hits (game code's install fix, 2026-12-12: v4 read .Color off the Model and failed)
local function readFloor(point: Vector3, floor: Instance?, ignore: { Instance }): (number, { [string]: any })
	local params = RaycastParams.new()
	if floor then -- only the floor counts (the shovel stands in it at the blade)
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { floor }
	else
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = ignore
	end
	local hit = Workspace:Raycast(point + UP * 6, Vector3.new(0, -14, 0), params)
	local part: BasePart? = if floor and floor:IsA("BasePart") then floor
		elseif hit and hit.Instance:IsA("BasePart") then hit.Instance :: BasePart
		else nil
	return if hit then hit.Position.Y else point.Y, {
		color = if part then part.Color else Color3.fromRGB(108, 88, 72),
		material = if part then part.Material else Enum.Material.SmoothPlastic,
		variant = if part then part.MaterialVariant else nil,
	}
end

local function noop() end

function FloorBreak.Prepare(at: { [string]: any }, opts: { [string]: any }?)
	local o = opts or {}
	if GuiService.ReducedMotionEnabled then
		return {
			Start = noop,
			Jump = noop,
			Collapse = noop,
			Stop = noop,
			Heal = function(_: number?, done: (() -> ())?)
				if done then
					done()
				end
			end,
		}
	end
	local rng = Random.new(o.seed or os.clock() * 1000)
	local A = at.radius or C.radius -- to the polygon's corners
	local sides = at.sides or C.sides
	local beats = { jump = o.jumpAt or C.jumpAt, apex = o.apexAt or C.apexAt, collapse = o.collapseAt or C.collapseAt }
	local thickness = o.thickness or C.thickness
	local folder = Instance.new("Folder")
	folder.Name = "FloorBreak"
	folder.Parent = FxKit.Folder()
	local handle: { [string]: any } = { alive = true }
	local ignore: { Instance } = { folder }
	local character = Players.LocalPlayer and Players.LocalPlayer.Character
	if character then
		table.insert(ignore, character)
	end
	for _, inst in o.ignore or {} do
		table.insert(ignore, inst)
	end
	local topY, look
	if at.look then -- the caller's RestFloor look; the floor's top is the centre's height
		topY = at.centre.Y
		look = { color = at.look.color, material = at.look.material or Enum.Material.SmoothPlastic, variant = at.look.variant }
	else
		topY, look = readFloor(at.centre, o.floor, ignore) -- RestFloor is still showing in the wind-up
	end
	local centre = Vector3.new(at.centre.X, topY, at.centre.Z)
	-- origin and feet are read at Start (the caller fills them in at the Dig marker: Prepare runs in the wind-up)
	local origin = centre
	local feet: { Vector3 } = {}
	local floorColour: Color3 = look.color
	-- the biome's look (v4 biome looks): the crust the pieces turn to, their soil, the crack
	local function toColour(c: any): Color3
		return if typeof(c) == "Color3" then c else rgb(c)
	end
	local function toMaterial(m: any, fallback: Enum.Material): Enum.Material
		if typeof(m) == "EnumItem" then
			return m
		end
		local ok, item = pcall(function()
			return (Enum.Material :: any)[m]
		end)
		return if ok and item then item else fallback
	end
	local B = if o.biome then C.biomes[o.biome] else nil
	local crust: { [string]: any }? = nil
	if o.biomeLook then
		local bl = o.biomeLook
		crust = { color = toColour(bl.color), material = toMaterial(bl.material, look.material), variant = bl.variant }
	elseif B and B.crust then
		local v = B.crust.variant
		crust = {
			color = rgb(B.crust.color),
			material = toMaterial(B.crust.material, look.material),
			variant = if v and game:GetService("MaterialService"):FindFirstChild(v) then v else nil,
		}
	end
	local crustColour: Color3 = if crust then crust.color else floorColour
	local soilLook = if B and B.soil
		then { color = rgb(B.soil.color), material = toMaterial(B.soil.material, look.material) }
		else { color = crustColour:Lerp(BLACK, C.soilDarken), material = if crust then crust.material else look.material }
	local soilCooled = if B and B.soil and B.soil.cooled
		then { color = rgb(B.soil.cooled.color), material = toMaterial(B.soil.cooled.material, Enum.Material.Basalt) }
		else nil
	local fade = if B and B.fade then B.fade else C.fade -- the near-camera fade after the collapse
	local dustLight = crustColour:Lerp(WHITE, C.dust.light) -- the crust is what breaks (the floor's look without a biome)
	local chunkColours = { crustColour, crustColour, crustColour:Lerp(BLACK, 0.3), crustColour:Lerp(BLACK, 0.5), crustColour:Lerp(WHITE, 0.2) }
	local biomeColours = {}
	for _, c in (o.bits and o.bits.colors) or {} do
		table.insert(biomeColours, rgb(c))
	end
	local petals = o.bits and o.bits.kind == "petal"

	-- the pit's edge: the floor's polygon, inset
	local apothem = at.apothem or (A * math.cos(math.pi / sides) - C.inset)
	local step = math.pi * 2 / sides
	local function wall(a: number): number
		local k = math.floor(a / step + 0.5)
		return apothem / math.cos(a - k * step)
	end
	local function onPlane(a: number, r: number): Vector3
		local d = dir(a)
		return Vector3.new(centre.X + d.X * r, topY + C.lift - thickness / 2, centre.Z + d.Z * r)
	end

	-- the plates: rings of slanted quads between wobbly ring edges (the middle is triangles, the outer edge the wall)
	local ringR = {}
	for i, share in C.rings do
		ringR[i] = share * apothem
	end
	local edge = {}
	for i = 1, #ringR do
		if i == #ringR then
			edge[i] = wall
		else
			local p1, p2 = rng:NextNumber(0, math.pi * 2), rng:NextNumber(0, math.pi * 2)
			local amp = C.wobble * (ringR[i] - (ringR[i - 1] or 0)) * 0.5
			local f1, f2 = rng:NextInteger(2, 4), rng:NextInteger(5, 8)
			local r0 = ringR[i]
			edge[i] = function(a: number): number
				return r0 + amp * (0.65 * math.sin(a * f1 + p1) + 0.35 * math.sin(a * f2 + p2))
			end
		end
	end
	local plates = {}
	local function addPlate(parts: { BasePart }, surface: Vector3, outward: Vector3, hinge: Vector3, corners: { Vector3 }, lipped: boolean?): { [string]: any }
		local rest = {}
		for k, w in parts do
			rest[k] = w.CFrame
		end
		local fromCentre = (surface - centre).Magnitude
		local share = math.clamp(fromCentre / apothem, 0, 1)
		local jaxis = Vector3.new(rng:NextNumber(-1, 1), 0, rng:NextNumber(-1, 1))
		jaxis = if jaxis.Magnitude > 1e-3 then jaxis.Unit else UP:Cross(outward)
		local spinAxis = Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-0.25, 0.25), rng:NextNumber(-1, 1))
		local hlift = lerp(range(rng, C.heave.lift[1]), range(rng, C.heave.lift[2]), share)
		local htilt = math.rad(lerp(range(rng, C.heave.tilt[1]), range(rng, C.heave.tilt[2]), share))
		local fallAt = fromCentre / C.collapse.speed
		local inLip = false
		if lipped then
			local L = C.lip
			if share < L.band[1] then
				hlift, htilt = L.inner.lift, math.rad(L.inner.tilt)
			elseif share < L.band[2] then
				hlift, htilt = range(rng, L.lift), math.rad(range(rng, L.tilt))
				inLip = true
			else
				local u = (share - L.band[2]) / (1 - L.band[2])
				hlift, htilt = lerp(L.outer.lift[1], L.outer.lift[2], u), math.rad(lerp(L.outer.tilt[1], L.outer.tilt[2], u))
				fallAt += C.collapse.lead
			end
		end
		local plate = {
			parts = parts,
			rest = rest,
			centroid = surface,
			tangent = UP:Cross(outward),
			hinge = hinge,
			corners = corners, -- for the feet check at Start
			still = false,
			fromOrigin = 0,
			jaxis = jaxis,
			jlift = range(rng, C.jolt.lift),
			jtilt = math.rad(range(rng, C.jolt.tilt)),
			hlift = hlift,
			htilt = htilt,
			inLip = inLip,
			-- the turn about the tangent: -1 is the v2/v3 way (measured 2026-12-08: it dips the inner edge, a shallow funnel;
			-- small tilts hid it), +1 raises the inner edge as fracture.py does, which the v4 lip needs
			tiltSign = if lipped then 1 else -1,
			fallAt = fallAt,
			vel = UP * (range(rng, C.collapse.kick) - lerp(C.collapse.down[1], C.collapse.down[2], share)) + outward * range(rng, C.collapse.out),
			spinAxis = if spinAxis.Magnitude > 1e-3 then spinAxis.Unit else UP:Cross(outward),
			spin = math.rad(range(rng, C.collapse.spin)) * (if rng:NextNumber() < 0.5 then -1 else 1),
		}
		table.insert(plates, plate)
		return plate
	end

	-- v3: pieces made in Blender (art/model_lab/floor_break/fracture.py, mix E): PieceNNN_Skin / PieceNNN_Soil MeshParts
	-- laid out round an `Origin` marker (the pit centre on the floor's top, north = -Z). The game: the import Max makes,
	-- ReplicatedStorage.Game.FloorBreakPieces; the test place builds the same meshes from Blender's data. The skin takes
	-- the floor's colour and material (so one set serves every biome), the soil a darker shade of it. Without the
	-- template: v2's plates.
	local gameFolder = ReplicatedStorage:FindFirstChild("Game")
	-- where the import lives is the game-code chat's call: ReplicatedStorage.Game is Rojo's folder, so it may sit beside it
	local template = o.pieces
		or (gameFolder and gameFolder:FindFirstChild("FloorBreakPieces"))
		or ReplicatedStorage:FindFirstChild("FloorBreakPieces")
	-- the one biome import: CFPieceNNN_Soil, WCPieceNNN_Skin / _Soil and its own Origin (v4 biome looks)
	local biomeModel = o.biomePieces
		or (gameFolder and gameFolder:FindFirstChild("FloorBreakBiomes"))
		or ReplicatedStorage:FindFirstChild("FloorBreakBiomes")
	local copies: { Instance } = {}
	-- the pieces of one model whose names match `prefix`PieceNNN_Kind, moved to the pit (their Origin = its centre)
	local function collect(model: Instance, prefix: string): { [string]: { [string]: BasePart } }
		local copy = model:Clone()
		table.insert(copies, copy)
		local origin = copy:FindFirstChild("Origin", true)
		local ref = if origin and origin:IsA("BasePart") then origin.Position else Vector3.zero
		local shift = CFrame.new(centre + UP * C.lift) * CFrame.new(-ref)
		local groups: { [string]: { [string]: BasePart } } = {}
		for _, d in copy:GetDescendants() do
			if d:IsA("BasePart") then
				local key, kind = string.match(d.Name, "^" .. prefix .. "(Piece%d+)_(%a+)$")
				if key then
					groups[key] = groups[key] or {}
					groups[key][kind] = d
					d.CFrame = shift * d.CFrame
				end
			end
		end
		return groups
	end
	local groups: { [string]: { [string]: BasePart } } = {}
	local late: { [BasePart]: boolean } = {} -- shown as the crack reaches their piece (CF's crystals)
	if B and B.set == "WC" and biomeModel then
		groups = collect(biomeModel, "WC")
		if next(groups) == nil then
			groups = if template then collect(template, "") else {}
		end
	elseif template then
		groups = collect(template, "")
		if B and B.set == "CF" and biomeModel then
			for key, g in collect(biomeModel, "CF") do
				local own = groups[key]
				if own and g.Soil then
					if own.Soil then
						own.Soil:Destroy()
					end
					own.Soil = g.Soil
					late[g.Soil] = true
				end
			end
		end
	end
	if next(groups) ~= nil then
		template = template or biomeModel
		for _, g in groups do
			local skin, soil = g.Skin, g.Soil
			if not skin then
				continue
			end
			local parts: { BasePart } = {}
			for _, part in { skin, soil } do
				if part then
					part.Anchored = true
					part.CanCollide = false
					part.CanQuery = false
					part.CanTouch = false
					part.CastShadow = true
					part.Transparency = 1 -- shown at Start
					part.Material = look.material
					part.Parent = folder
					table.insert(parts, part)
				end
			end
			skin.Color = floorColour -- the rest floor's look at Start; it turns to the crust as the crack arrives
			if look.variant and look.variant ~= "" then
				skin.MaterialVariant = look.variant
			end
			if soil then
				local own = if late[soil] and B and B.crystal then B.crystal else nil
				soil.Color = if own then rgb(own.color) else soilLook.color
				soil.Material = if own then toMaterial(own.material, soilLook.material) else soilLook.material
			end
			local c = skin.Position
			local surface = Vector3.new(c.X, topY, c.Z)
			local flat = surface - centre
			local outward = if flat.Magnitude > 1e-3 then flat.Unit else Vector3.new(0, 0, -1)
			local hx, hz = skin.Size.X / 2, skin.Size.Z / 2
			local corners = { -- its footprint's box, for the feet check (generous: a neighbour may stay still too)
				surface + Vector3.new(-hx, 0, -hz),
				surface + Vector3.new(hx, 0, -hz),
				surface + Vector3.new(hx, 0, hz),
				surface + Vector3.new(-hx, 0, hz),
			}
			local plate = addPlate(parts, surface, outward, centre + outward * (flat.Magnitude + math.max(hx, hz)), corners, o.lip ~= false)
			plate.skin = skin
			plate.soil = soil
			plate.reach = math.max(hx, hz) -- the crack meets its near edge this much before its centre
			if plate.inLip then
				plate.lightSkin = skin -- lightens toward white with the heave (C.lip.light)
			end
			if soil and late[soil] then
				plate.late = soil
			end
		end
	end
	for _, copy in copies do
		copy:Destroy()
	end
	for ring = 1, if template then 0 else #ringR do
		local n = C.plates[ring]
		local turn = rng:NextNumber(0, math.pi * 2)
		local cuts, skews = {}, {}
		for j = 1, n do
			cuts[j] = turn + (j - 1 + rng:NextNumber(-C.jitter, C.jitter)) / n * math.pi * 2
			skews[j] = if ring == 1 then 0 else rng:NextNumber(-C.skew, C.skew) / n * math.pi * 2
		end
		for j = 1, n do
			local a0, a1 = cuts[j], cuts[j % n + 1]
			if a1 < a0 then
				a1 += math.pi * 2
			end
			local o0, o1 = a0 + skews[j], a1 + skews[j % n + 1]
			local corners
			if ring == 1 then
				local mid = onPlane(0, 0) + Vector3.new(rng:NextNumber(-0.6, 0.6), 0, rng:NextNumber(-0.6, 0.6))
				corners = { mid, onPlane(a0, edge[1](a0)), onPlane(a1, edge[1](a1)) }
			else
				corners = { onPlane(a0, edge[ring - 1](a0)), onPlane(o0, edge[ring](o0)) }
				if ring == #ringR then -- the wall's corners inside this plate's span, so it meets the wall with no gap
					local k = math.ceil((o0 - step / 2) / step)
					while k * step + step / 2 < o1 do
						table.insert(corners, onPlane(k * step + step / 2, apothem / math.cos(step / 2)))
						k += 1
					end
				end
				table.insert(corners, onPlane(o1, edge[ring](o1)))
				table.insert(corners, onPlane(a1, edge[ring - 1](a1)))
			end
			local c = Vector3.zero
			for _, p in corners do
				c += p
			end
			c /= #corners
			for k, p in corners do
				local d = p - c
				corners[k] = c + d * math.max(0, 1 - C.seam / math.max(d.Magnitude, 1e-3))
			end
			local model = Instance.new("Folder")
			model.Name = `Plate{ring}_{j}`
			model.Parent = folder
			local parts: { BasePart } = {}
			for k = 2, #corners - 1 do -- a fan: the plates are convex
				triangle(corners[1], corners[k], corners[k + 1], thickness, look, model, parts)
			end
			local am = (a0 + a1 + o0 + o1) / 4
			local outward = dir(am)
			local surface = Vector3.new(c.X, topY, c.Z)
			addPlate(parts, surface, outward, centre + outward * (if ring == #ringR then wall(am) else edge[ring](am)), corners)
		end
	end
	local lavaSheets: { BasePart } = {}
	if B and B.lava and template then
		local function sheet(name: string, radius: number, depth: number, colour: { number })
			table.insert(lavaSheets, FxKit.part({
				Name = name,
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(0.4, radius * 2, radius * 2),
				CFrame = CFrame.new(centre + UP * (C.lift - depth)) * CFrame.Angles(0, 0, math.pi / 2),
				Color = rgb(colour),
				Material = Enum.Material.Neon,
				Transparency = 1, -- shown at Start, gone at the collapse
			}, folder))
		end
		sheet("Lava", apothem, B.lava.depth, B.lava.color)
		if B.lava.core then
			sheet("LavaCore", apothem * B.lava.core.radius, B.lava.core.depth, B.lava.core.color)
		end
	end
	local function showLava(shown: boolean)
		for _, s in lavaSheets do
			s.Transparency = if shown then 0 else 1
		end
	end
	local waveSpeed = 1 -- set at Start: the cracks reach the wall from the blade as the shovel leaves the hand
	-- the rings' edges are chords of one curve at different points, so thin slivers stay open between rings: fine as
	-- cracks during the break, but after a Heal the floor must be whole, so this backing (the floor's look, just under
	-- the plates' tops) shows then
	local backing = FxKit.part({
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.2, A * 2, A * 2),
		CFrame = CFrame.new(centre + UP * (C.lift - 0.2)) * CFrame.Angles(0, 0, math.rad(90)),
		Color = floorColour,
		Material = look.material,
		Transparency = 1,
	}, folder)

	-- emission points (one Attachment per point)
	local function pointAt(p: Vector3): Attachment
		return FxKit.make("Attachment", {}, FxKit.anchor(CFrame.new(p), folder))
	end
	local function dustSpec(peak: number, life: { number }, speed: { number }, extra: { [string]: any }?): { [string]: any }
		local s: { [string]: any } = {
			texture = "puff",
			size = { { 0, 0 }, { 0.15, peak * 0.8 }, { 1, peak } },
			color = { dustLight, crustColour },
			life = life,
			speed = speed,
			drag = 5,
			spread = 25,
			rot = { 0, 360 },
			spin = { -20, 20 },
			alpha = { { 0, 1 }, { 0.08, 0.25 }, { 0.45, 0.35 }, { 1, 1 } },
			li = 0.3,
			bright = 1.8,
			z = 0.3,
		}
		for key, v in extra or {} do
			s[key] = v
		end
		return s
	end
	local function dirtBits(parent: Instance, count: number, spec: { [string]: any }): { { any } }
		-- three emitters a point (the floor's colour, a dark shade, and one biome colour picked per point), not one per
		-- colour: 47 points with eight colours each made 461 emitters (measured 2026-12-07)
		local out = {}
		local mix = {
			{ colour = crustColour, texture = SQUARE, share = 0.35 },
			{ colour = crustColour:Lerp(BLACK, 0.4), texture = SQUARE, share = 0.25 },
		}
		if #biomeColours > 0 then
			table.insert(mix, { colour = biomeColours[rng:NextInteger(1, #biomeColours)], texture = if petals then "petal" else SQUARE, share = 0.4 })
		else
			table.insert(mix, { colour = crustColour:Lerp(WHITE, 0.2), texture = SQUARE, share = 0.4 })
		end
		for _, m in mix do
			local s = table.clone(spec)
			s.color = m.colour
			s.texture = m.texture
			if m.texture ~= SQUARE then
				s.size = { { 0, 0 }, { 0.15, 0.5 }, { 1, 0 } }
			end
			table.insert(out, { FxKit.emitter(parent, s), math.max(1, math.round(count * m.share)) })
		end
		return out
	end
	local BITS = {
		life = { 0.4, 0.7 },
		speed = { 10, 18 },
		spread = 40,
		drag = 3,
		accel = Vector3.new(0, -60, 0),
		rot = { 0, 360 },
		spin = { -180, 180 },
		size = { { 0, 0 }, { 0.15, 0.45 }, { 1, 0 } },
		dir = Enum.NormalId.Top,
		li = 0.5,
		z = 0.6,
	}
	-- bits and puffs near the camera of the moment shrink (the cinematic's ground shot at the crack, the throw views later)
	local baseSize: { [ParticleEmitter]: NumberSequence } = {}
	local function emit(e: ParticleEmitter, n: number, least: number?)
		local cam = Workspace.CurrentCamera
		local parent = e.Parent
		if cam and parent and parent:IsA("Attachment") then
			baseSize[e] = baseSize[e] or e.Size
			local s = math.clamp((parent.WorldPosition - cam.CFrame.Position).Magnitude / C.near, least or 0.35, 1)
			local keys = {}
			for i, kp in baseSize[e].Keypoints do
				keys[i] = NumberSequenceKeypoint.new(kp.Time, kp.Value * s, kp.Envelope * s)
			end
			e.Size = NumberSequence.new(keys)
		end
		e:Emit(n)
	end
	local function fire(list: { { any } })
		for _, pair in list do
			emit(pair[1], pair[2])
		end
	end

	-- crack: our crater cracks at the blade (gone as the plates heave), the blade's puff and bits, seam spurts on the way out
	local crackAtt = pointAt(centre + UP * (C.lift + 0.05)) -- moved to the blade at Start
	local cracks = {}
	for _, kk in C.cracks do
		if FxKit.hasTexture(kk.texture) then
			local life = beats.jump + 0.12
			local size = kk.size / 2
			table.insert(cracks, FxKit.emitter(crackAtt, {
				texture = kk.texture,
				color = if B and B.crack then rgb(B.crack.color) else crustColour:Lerp(BLACK, kk.darken),
				size = { { 0, size * 0.3 }, { 0.1 / life, size }, { 1, size * 1.03 } },
				life = { life, life },
				speed = { 0.01, 0.01 },
				rot = { 0, 360 },
				orient = Enum.ParticleOrientation.VelocityPerpendicular,
				alpha = { { 0, 0 }, { beats.jump / life, 0 }, { 1, 1 } },
				li = if B and B.crack and B.crack.glow then 0 else 0.3,
				-- unlit, a little additive: at 1 the orange washed out to cream on the grey crust (Studio, 2026-12-08)
				le = if B and B.crack and B.crack.glow then 0.2 else nil,
			}))
		end
	end
	local bladeAtt = pointAt(centre + UP * 0.5) -- moved to the blade at Start
	local bladePuffs = FxKit.emitter(bladeAtt, dustSpec(1.8, { 0.4, 0.75 }, { 8, 16 }, { drag = 7, spread = 80, dir = Enum.NormalId.Top }))
	local bladeBits = dirtBits(bladeAtt, 10, BITS)
	local spurts = {}
	for i = 1, #ringR - 1 do
		local count = ({ 3, 4, 5, 5, 5 })[i] or 4
		local turn = rng:NextNumber(0, math.pi * 2)
		for j = 1, count do
			local a = turn + (j - 1) / count * math.pi * 2
			local p = onPlane(a, edge[i](a))
			local att = pointAt(Vector3.new(p.X, topY + 0.3, p.Z))
			table.insert(spurts, {
				point = Vector3.new(p.X, topY, p.Z),
				at = 0, -- set at Start, by its distance from the blade
				puff = FxKit.emitter(att, dustSpec(1.4 + 0.25 * i, { 0.4, 0.7 }, { 5, 11 }, { dir = Enum.NormalId.Top, spread = 30 })),
				bits = if j % 2 == 1 then dirtBits(att, 5, BITS) else {},
			})
		end
	end
	-- jump: dust rising out of the opening seams round the middle
	local heaveDust = {}
	for i = 2, 4 do
		local turn = rng:NextNumber(0, math.pi * 2)
		for j = 1, 4 do
			local a = turn + (j - 1) / 4 * math.pi * 2
			local p = onPlane(a, edge[i](a))
			local att = pointAt(Vector3.new(p.X, topY + 0.2, p.Z))
			table.insert(heaveDust, { FxKit.emitter(att, dustSpec(2.6, { 0.6, 1.0 }, { 3, 7 }, { dir = Enum.NormalId.Top, drag = 3, accel = Vector3.new(0, 3, 0) })), if j % 2 == 1 then dirtBits(att, 4, BITS) else {} })
		end
	end
	-- collapse: a billow where the shovel lands, dust falling with the plates, bits, chunks
	local k = math.clamp(A / 32, 1, 2)
	local billow = FxKit.emitter(pointAt(centre + UP * 1), dustSpec(7 * k, { 1.0, 1.6 }, { 4, 10 }, {
		drag = 3,
		spread = 50,
		accel = Vector3.new(0, 4, 0),
		alpha = { { 0, 1 }, { 0.1, 0.3 }, { 0.6, 0.45 }, { 1, 1 } },
		dir = Enum.NormalId.Top,
	}))
	billow.Size = grow(7 * k, 0.3, 0.3, 1.25)
	local fallDust = {}
	for i = 2, #ringR - 1 do
		local turn = rng:NextNumber(0, math.pi * 2)
		for j = 1, 4 do
			local a = turn + (j - 1) / 4 * math.pi * 2
			local p = onPlane(a, edge[i](a))
			local att = pointAt(Vector3.new(p.X, topY, p.Z))
			local e = FxKit.emitter(att, dustSpec(5, { 1.2, 1.8 }, { 2, 6 }, { dir = Enum.NormalId.Bottom, drag = 1, accel = Vector3.new(0, -25, 0), spread = 40 }))
			e.Size = grow(5, 0.3, 0.3, 1.2)
			table.insert(fallDust, {
				e = e,
				at = (Vector3.new(p.X, topY, p.Z) - centre).Magnitude / C.collapse.speed,
				bits = dirtBits(att, 4, {
					life = { 0.8, 1.4 },
					speed = { 4, 12 },
					spread = 60,
					drag = 1,
					accel = Vector3.new(0, -70, 0),
					rot = { 0, 360 },
					spin = { -180, 180 },
					size = { { 0, 0 }, { 0.15, 0.6 }, { 1, 0.2 } },
					dir = Enum.NormalId.Bottom,
					li = 0.5,
					z = 0.6,
				}),
			})
		end
	end
	local chunks = {}
	for _ = 1, 6 do
		local d = dir(rng:NextNumber(0, math.pi * 2))
		local size = rng:NextNumber(0.5, 1.2)
		local p = FxKit.part({
			Size = Vector3.new(size, size * rng:NextNumber(0.5, 0.9), size * rng:NextNumber(0.7, 1)),
			CFrame = CFrame.new(centre + d * ringR[1] + UP * 0.4),
			Color = chunkColours[rng:NextInteger(1, 4)], -- not the pale one: it read as white dice
			Transparency = 1,
		}, folder)
		table.insert(chunks, {
			part = p,
			size = p.Size,
			from = p.Position,
			vel = d * rng:NextNumber(5, 12) + UP * rng:NextNumber(12, 24),
			spinAxis = Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-1, 1), rng:NextNumber(-1, 1)).Unit,
			spin = math.rad(rng:NextNumber(180, 420)),
			life = rng:NextNumber(1.0, 1.5),
		})
	end

	-- ejecta: clods (soil) and pebbles out of the lip's seams at the jump; they land a few studs out and are gone
	local clodColours = { soilLook.color, soilLook.color, crustColour:Lerp(BLACK, 0.3), crustColour }
	if template and o.lip ~= false then
		local E = C.ejecta
		local turn = rng:NextNumber(0, math.pi * 2)
		for j = 1, E.count do
			local a = turn + (j - 1 + rng:NextNumber(-0.35, 0.35)) / E.count * math.pi * 2
			local d = dir(a)
			local size = rng:NextNumber(E.size[1], E.size[2])
			local speed, elev = range(rng, E.speed), math.rad(range(rng, E.angle))
			local vy = speed * math.sin(elev)
			local p = FxKit.part({
				Size = Vector3.new(size, size * rng:NextNumber(0.55, 0.9), size * rng:NextNumber(0.7, 1)),
				CFrame = CFrame.new(centre + d * (range(rng, E.from) * apothem) + UP * 0.5),
				Color = clodColours[rng:NextInteger(1, #clodColours)],
				Transparency = 1,
			}, folder)
			if p.Color == soilLook.color then
				p.Material = soilLook.material -- embers glow, crystal bits shine
			elseif crust then
				p.Material = crust.material
			end
			table.insert(chunks, {
				part = p,
				size = p.Size,
				from = p.Position,
				vel = d * speed * math.cos(elev) + UP * vy,
				gravity = E.gravity,
				beat = "jump",
				delay = rng:NextNumber(0, E.spread),
				spinAxis = Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-1, 1), rng:NextNumber(-1, 1)).Unit,
				spin = math.rad(rng:NextNumber(240, 520)),
				life = 2 * vy / E.gravity * 0.97, -- back down to the floor's top: gone as it lands
			})
		end
	end

	-- the plates' motion: a CFrame applied to each plate's rest
	local function hingeAt(point: Vector3, axis: Vector3, angle: number): CFrame
		return CFrame.new(point) * CFrame.fromAxisAngle(axis, angle) * CFrame.new(-point)
	end
	local function joltM(p: any, t: number): CFrame
		local arrive = p.fromOrigin / waveSpeed
		if t < arrive then
			return CFrame.identity
		end
		local u = math.clamp((t - arrive) / C.jolt.seconds, 0, 1)
		local amount = if u < 0.35 then FxKit.easeOut(u / 0.35) else C.jolt.keep + (1 - C.jolt.keep) * (1 - FxKit.ease((u - 0.35) / 0.65))
		return CFrame.new(0, p.jlift * amount, 0) * hingeAt(p.centroid, p.jaxis, p.jtilt * amount)
	end
	local function heaveU(t: number): number
		if t <= beats.jump then
			return 0
		elseif t < beats.apex then
			return FxKit.easeOut((t - beats.jump) / math.max(beats.apex - beats.jump, 0.01))
		end
		return 1 + C.heave.drift * math.clamp((t - beats.apex) / math.max(beats.collapse - beats.apex, 0.01), 0, 1) -- hanging: a little more
	end
	local function heaveM(p: any, t: number): CFrame
		if t <= beats.jump then
			return CFrame.identity
		end
		local u = heaveU(t)
		-- tilt about the plate's outer edge (tiltSign: which way, see addPlate)
		return CFrame.new(0, p.hlift * u, 0) * hingeAt(p.hinge, p.tangent, p.tiltSign * p.htilt * u)
	end
	local function plateM(p: any, t: number): CFrame
		local m = heaveM(p, t) * joltM(p, t)
		local s = t - beats.collapse - p.fallAt
		if s > 0 then
			local disp = p.vel * s + Vector3.new(0, -0.5 * C.collapse.gravity * s * s, 0)
			local c = m * p.centroid
			m = CFrame.new(disp) * hingeAt(c, p.spinAxis, p.spin * s) * m
		end
		return m
	end

	-- Ember Core: the molten soils cool to dark rock (at the collapse, or a Heal)
	local function coolSoils()
		if not soilCooled then
			return
		end
		for _, p in plates do
			if p.soil and not p.cooled then
				p.cooled = true
				p.soil.Color = soilCooled.color
				p.soil.Material = soilCooled.material
			end
		end
	end

	-- the clock
	local t = 0
	local started = false
	local fired: { [string]: boolean } = {}
	local heal: { [string]: any }? = nil
	local healed = false
	local partsList, cfList = {}, {}
	local function setShown(p: any, shown: boolean)
		for _, w in p.parts do
			-- CF's crystal soil waits for the crack (tick shows it); a Heal shows it at once
			w.Transparency = if shown and (w ~= p.late or p.lateShown) then 0 else 1
		end
	end
	local function tick(dt: number): boolean
		if not handle.alive or not folder.Parent then
			return false
		end
		t += dt
		if not fired.crack then
			fired.crack = true
			for _, e in cracks do
				e:Emit(1)
			end
			emit(bladePuffs, 6, 0.6)
			fire(bladeBits)
		end
		for _, s in spurts do
			if not s.fired and t >= s.at then
				s.fired = true
				emit(s.puff, 2, 0.6)
				fire(s.bits)
			end
		end
		if not fired.jump and t >= beats.jump then
			fired.jump = true
			for _, pair in heaveDust do
				emit(pair[1], 1, 0.6)
				fire(pair[2])
			end
		end
		if not fired.collapse and t >= beats.collapse then
			fired.collapse = true
			-- the game plays its own impact burst, shake and LayerBreak sound here (the game-code chat's contract): ours
			-- only when asked, and the billow would fill the camera that follows the shovel down through the centre
			if o.billow then
				emit(billow, 10, 0.6)
			end
			if o.shake then
				FxKit.shake(0.4) -- off with the player's CAMERA SHAKE setting (FxKit checks it)
			end
			showLava(false) -- the lava sheets go with the floor
			coolSoils()
		end
		for _, f in fallDust do
			if not f.fired and t >= beats.collapse + f.at then
				f.fired = true
				local cam = Workspace.CurrentCamera
				local at = f.e.Parent and (f.e.Parent :: Attachment).WorldPosition
				-- none within 10 studs (across) of the camera's column: it falls through there
				if not (cam and at and (Vector3.new(at.X, 0, at.Z) - Vector3.new(cam.CFrame.Position.X, 0, cam.CFrame.Position.Z)).Magnitude < 10) then
					emit(f.e, 2, 0.6)
					fire(f.bits)
				end
			end
		end
		-- plates
		table.clear(partsList)
		table.clear(cfList)
		local cam = Workspace.CurrentCamera
		-- the skins: the rest floor's look turns to the biome's crust as the crack reaches each piece, and back over a
		-- Heal; the lip lightens with the heave
		local light = if heal or healed then 0 else C.lip.light * math.min(heaveU(t), 1)
		local back = if heal then 1 - math.clamp((t - heal.start) / heal.seconds, 0, 1) elseif healed then 0 else nil
		for _, p in plates do
			local skin = p.skin
			if not skin then
				continue
			end
			local arrive = math.max(p.fromOrigin - (p.reach or 0), 0) / waveSpeed
			local u = if crust then (back or math.clamp((t - arrive) / C.turn, 0, 1)) else 0
			local l = if p.lightSkin then light else 0
			if math.abs(u - (p.u or 0)) > 0.01 or math.abs(l - (p.light or 0)) > 0.01 or (u == 1) ~= (p.u == 1) then
				p.u, p.light = u, l
				skin.Color = floorColour:Lerp(crustColour, u):Lerp(WHITE, l)
				local isCrust = crust ~= nil and u >= 0.5
				if isCrust ~= (p.isCrust == true) then
					p.isCrust = isCrust
					skin.Material = if isCrust and crust then crust.material else look.material
					skin.MaterialVariant = if isCrust and crust then (crust.variant or "") else (look.variant or "")
				end
			end
			if p.late and not p.lateShown and t >= arrive and not healed then
				p.lateShown = true
				p.late.Transparency = p.alpha or 0
			end
		end
		for _, p in plates do
			if p.still or p.resting or healed then
				continue
			end
			local m
			if heal then
				local u = math.clamp((t - heal.start - p.healDelay) / heal.each, 0, 1)
				m = p.healFrom:Lerp(CFrame.identity, FxKit.easeOut(u))
				if u >= 0.5 and p.late and p.late.Transparency < 1 then
					p.late.Transparency = 1 -- nearly home: CF's crystals would stand up through the whole floor
				end
			else
				m = plateM(p, t)
				-- from the collapse every plate fades near the camera, not only the falling ones: the v4 lip stands up
				-- round the fall camera's start (14 studs out, 10 up) and filled its first frames (2026-12-08)
				if t > beats.collapse then
					local c = m * p.centroid
					local alpha = 0
					if t > beats.collapse + p.fallAt then
						local floorY = at.floorY or o.floorY -- read live: the strike's reply may change it
						local bottom = if floorY then math.max(floorY + 1, topY - C.collapse.depth) else topY - C.collapse.depth
						if c.Y < bottom then
							p.resting = true -- gone before the floor under it (or far down): hidden and still until a Heal
							p.restM = m
							setShown(p, false)
							continue
						end
						if floorY then
							alpha = math.clamp(1 - (c.Y - bottom) / C.fade.ground, 0, 1)
						end
					end
					if cam then
						local d = (c - cam.CFrame.Position).Magnitude
						alpha = math.max(alpha, math.clamp((fade.far - d) / (fade.far - fade.near), 0, 1))
					end
					if math.abs(alpha - (p.alpha or 0)) > 0.04 or (alpha == 1) ~= ((p.alpha or 0) == 1) then
						p.alpha = alpha
						for _, w in p.parts do
							w.Transparency = alpha
						end
					end
				end
			end
			p.lastM = m
			for i, w in p.parts do
				table.insert(partsList, w)
				table.insert(cfList, m * p.rest[i])
			end
		end
		if #partsList > 0 then
			Workspace:BulkMoveTo(partsList, cfList, Enum.BulkMoveMode.FireCFrameChanged)
		end
		-- chunks
		for _, ch in chunks do
			local s = t - beats[ch.beat or "collapse"] - (ch.delay or 0)
			if s > 0 and s < ch.life then
				local u = s / ch.life
				local pos = ch.from + ch.vel * s + Vector3.new(0, -0.5 * (ch.gravity or C.collapse.gravity) * s * s, 0)
				local scale = if u < 0.08 then u / 0.08 elseif u > 0.65 then 1 - (u - 0.65) / 0.35 else 1
				if cam then
					local d = (pos - cam.CFrame.Position).Magnitude
					scale *= if d < 3 then 0 else math.clamp(d / C.near, 0.35, 1)
				end
				ch.part.Transparency = 0
				ch.part.Size = ch.size * math.max(scale, 0.02)
				ch.part.CFrame = CFrame.new(pos) * CFrame.fromAxisAngle(ch.spinAxis, ch.spin * s)
			elseif s >= ch.life and ch.part.Transparency < 1 then
				ch.part.Transparency = 1
			end
		end
		if heal and t >= heal.start + heal.seconds then
			-- every plate is home: a whole floor shows until the caller puts RestFloor back and calls Stop
			local done = heal.done
			heal = nil
			healed = true
			backing.Transparency = 0
			if done then
				-- the caller shows RestFloor in done(), so the plates can go now; without done they stay (a whole floor)
				-- until the caller's Stop
				done()
				handle.Stop()
				return false
			end
		end
		if t >= C.maxSeconds then
			handle.Stop()
			return false
		end
		return true
	end

	-- true when a character at `f` stands on this plate or within C.feetClear of its edge (a big outer plate can hold
	-- the feet far from its middle and its corners: a centre-and-corners test missed that, measured 2026-12-07)
	local function standsOn(corners: { Vector3 }, f: Vector3): boolean
		local n = #corners
		local inside, sign = true, 0
		for i = 1, n do
			local a, b = corners[i], corners[i % n + 1]
			local ex, ez = b.X - a.X, b.Z - a.Z
			local px, pz = f.X - a.X, f.Z - a.Z
			local cross = ex * pz - ez * px
			if cross ~= 0 then
				local s = if cross > 0 then 1 else -1
				if sign == 0 then
					sign = s
				elseif s ~= sign then
					inside = false
				end
			end
			local len2 = ex * ex + ez * ez
			local u = if len2 > 0 then math.clamp((px * ex + pz * ez) / len2, 0, 1) else 0
			local dx, dz = px - ex * u, pz - ez * u
			if dx * dx + dz * dz < C.feetClear * C.feetClear then
				return true
			end
		end
		return inside
	end

	-- the blade and the characters as they are at the Dig marker
	local function bind()
		origin = if at.origin then Vector3.new(at.origin.X, topY, at.origin.Z) else centre
		table.clear(feet)
		for _, f in at.feet or {} do
			table.insert(feet, Vector3.new(f.X, topY, f.Z))
		end
		local farthest = 0
		for _, p in plates do
			p.fromOrigin = (p.centroid - origin).Magnitude
			farthest = math.max(farthest, p.fromOrigin + 8)
			p.still = false
			for _, f in feet do
				if standsOn(p.corners, f) then
					p.still = true
				end
			end
		end
		waveSpeed = farthest / beats.jump
		for _, s in spurts do
			s.at = (s.point - origin).Magnitude / waveSpeed
		end
		;(crackAtt.Parent :: BasePart).CFrame = CFrame.new(origin + UP * (C.lift + 0.05))
		;(bladeAtt.Parent :: BasePart).CFrame = CFrame.new(origin + UP * 0.5)
	end

	function handle.Start()
		if started or not handle.alive then
			return
		end
		started = true
		bind()
		for _, p in plates do
			setShown(p, true)
		end
		showLava(true)
		FxKit.animate(tick)
	end
	function handle.Jump()
		beats.jump = math.min(beats.jump, t)
		beats.apex = math.max(beats.apex, beats.jump + 0.05)
	end
	function handle.Collapse()
		beats.collapse = math.min(beats.collapse, t)
	end
	function handle.Heal(seconds: number?, done: (() -> ())?)
		if not handle.alive then
			if done then
				done()
			end
			return
		end
		local total = math.max(seconds or 0.3, 0.05)
		for _, p in plates do
			if not p.still then
				if p.resting then
					p.healFrom = p.restM
					p.resting = false
				else
					p.healFrom = p.lastM or CFrame.identity
				end
				p.alpha = 0
				if p.late then
					p.lateShown = true
				end
				setShown(p, true)
				p.healDelay = rng:NextNumber(0, total * 0.3)
			end
		end
		heal = { start = t, seconds = total, each = total * 0.7, done = done }
		showLava(false)
		coolSoils() -- they stay dark: Neon glinted in the healed seams
		if not started then
			handle.Start()
		end
	end
	function handle.Stop()
		handle.alive = false
		folder:Destroy()
	end
	handle.Plates = #plates
	return handle
end

function FloorBreak.Play(at: { [string]: any }, opts: { [string]: any }?)
	local h = FloorBreak.Prepare(at, opts)
	h.Start()
	return h
end

return FloorBreak
