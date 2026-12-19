--!strict
-- Dig for Animals: FenceBuild (client)
-- Install: StarterPlayerScripts/Client/Controllers/FenceBuild (ModuleScript), beside FxKit and FenceController.
--
-- The build-in that plays when a plot's fence goes up a level (Max, 2026-12-18: "Create an animation like these when
-- the fences get upgraded", after video 1 of Research/TikTok study 2026-12-17). Its beats, on ONE effect clock
-- (FxKit.animate; never task.delay or Debris, so a frozen capture shows exactly one moment):
--   0.00-0.45  anticipation: dust runs round the plot, the old fence sinks (only when passed), the gate shivers
--   0.45-2.67  build: every piece rises out of the ground in turn, from the gate round both sides to the back middle,
--              mirrored, with an overshoot; a puff of dust at its foot as it starts, four sparkles at its top as it pops
--   2.55-2.92  the plot's gate hops up and slams down (a fence with its own gate piece drops that piece from above)
--   2.92 (T)   the hit: a white flash over fence and gate, a pool of light over the paddock, a light column at the
--              gate, a ring of light born at the fence line that runs out over the ground, sparkles rising along all
--              four sides, dust thrown out of the gate
--   to 4.40    settle; then everything it made is gone and every piece stands exactly at home.
-- Level-agnostic: it reads the pieces of whatever fence it is given (direct children: Models or BaseParts; Folders are
-- opened; parts at Transparency 1 such as collision boxes are left alone), so the six looks can change freely.
-- Every number is in FenceBuildConfig (to be folded into GameConfig.Plot.fences.build).
-- Client only and cosmetic: it moves (PivotTo) and hides (LocalTransparencyModifier) the server's parts on this client
-- and puts them all back; it destroys only what it made. Peak about 90-100 particles (counted from the code).
-- Status: reviewed, run in a test copy only (2026-12-18): a copy of VFX_RefTest with Part stand-ins of the props
-- chat's fence levels 1 and 2 (fences.py). Not run in the game, not on a phone.
--
-- FenceBuild.play(plotModel, fence, gate)   game code's form: frame = the fence's pivot, level = plotModel's
--                                            FenceLevel attribute, FxKit and config found beside this module
-- FenceBuild.play({
--   fence = Model,          the NEW fence (required); its pieces rise
--   frame = CFrame?,        the plot frame: origin on the paddock ground at its middle, -Z toward the gate
--                           (default: the fence's pivot, which PlotService sets to the plot frame)
--   gate = PVInstance | Vector3 | nil,  the plot's own gate (the template's): an Instance shivers, hops and slams and is
--                           never moved for good; a Vector3 only says where the gate stands (the column, the order)
--   old = Instance?,        the old fence, if this client still sees it: it sinks and is left hidden
--   level = number?,        the level reached (2..6): picks the colours
--   fx = FxKit?,            the FxKit module (default: the FxKit beside this module)
--   config = table?,        FenceBuildConfig; default GameConfig.Plot.fences.build, then Game.FenceBuildConfig
--   onPop = (index, position)?   each piece as it pops (sound hook: throttle, about 50 pieces in 2 s)
--   onHit = ()?             the hit at T (sound hook: the thump)
--   onDone = (stopped: boolean)?  after the cleanup; stopped = true when stop() ended it early
--   alive = (() -> boolean)?  optional guard: when it returns false the build stops (a test bench's run token)
-- }) -> { stop = () -> (), done = () -> boolean }
-- stop() snaps every piece home and visible, puts the gate back and removes every effect at once.

local ContentProvider = game:GetService("ContentProvider")

local FenceBuild = {}

export type Handle = { stop: () -> (), done: () -> boolean }

type Unit = { inst: PVInstance, home: CFrame }
type Piece = {
	units: { Unit },
	parts: { BasePart },
	centre: Vector3,
	top: number,
	key: number,
	start: number,
	dist: number,
	state: number, -- 0 waiting under the ground, 1 rising, 2 home
	popped: boolean,
}

local UP = Vector3.new(0, 1, 0)

local function defaultConfig(): any
	local shared = game:GetService("ReplicatedStorage"):FindFirstChild("Game")
	if shared then
		local gameConfig = shared:FindFirstChild("GameConfig")
		if gameConfig and gameConfig:IsA("ModuleScript") then
			local ok, cfg = pcall(require, gameConfig)
			if ok and type(cfg) == "table" then
				local plot = (cfg :: any).Plot
				if plot and plot.fences and plot.fences.build then
					return plot.fences.build
				end
			end
		end
		local own = shared:FindFirstChild("FenceBuildConfig")
		if own and own:IsA("ModuleScript") then
			return (require :: any)(own)
		end
	end
	error("[FenceBuild] no config: pass opts.config or install FenceBuildConfig")
end

-- The world-space box round a set of parts (MeshPart sizes are their mesh's box).
local function aabb(parts: { BasePart }): (Vector3, Vector3)
	local lo = Vector3.new(math.huge, math.huge, math.huge)
	local hi = Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, p in parts do
		local cf, half = p.CFrame, p.Size / 2
		local x, y, z = cf.XVector, cf.YVector, cf.ZVector
		local ext = Vector3.new(
			math.abs(x.X) * half.X + math.abs(y.X) * half.Y + math.abs(z.X) * half.Z,
			math.abs(x.Y) * half.X + math.abs(y.Y) * half.Y + math.abs(z.Y) * half.Z,
			math.abs(x.Z) * half.X + math.abs(y.Z) * half.Y + math.abs(z.Z) * half.Z
		)
		lo = lo:Min(cf.Position - ext)
		hi = hi:Max(cf.Position + ext)
	end
	return lo, hi
end

local function collect(container: Instance, out: { PVInstance })
	for _, child in container:GetChildren() do
		if child:IsA("Folder") then
			collect(child, out)
		elseif child:IsA("Model") or child:IsA("BasePart") then
			table.insert(out, child :: any)
		end
	end
end

local function shown(inst: Instance): { BasePart }
	local list: { BasePart } = {}
	if inst:IsA("BasePart") and inst.Transparency < 1 then
		table.insert(list, inst)
	end
	for _, d in inst:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			table.insert(list, d)
		end
	end
	return list
end

-- Pieces = units whose centres lie within `radius` studs of each other seen from above (a post's meshes rise as one).
-- A unit whose name contains "gate" is the fence's own gate (the hero): it drops from above instead of rising.
local function gather(fence: Instance, radius: number): ({ Piece }, Piece?)
	local list: { PVInstance } = {}
	collect(fence, list)
	local pieces: { Piece } = {}
	local hero: Piece? = nil
	for _, inst in list do
		local parts = shown(inst)
		if #parts > 0 then
			local lo, hi = aabb(parts)
			local centre = (lo + hi) / 2
			local unit: Unit = { inst = inst, home = inst:GetPivot() }
			local isGate = string.find(string.lower(inst.Name), "gate", 1, true) ~= nil
			local target: Piece? = nil
			if isGate then
				target = hero
			else
				for _, piece in pieces do
					local dx, dz = piece.centre.X - centre.X, piece.centre.Z - centre.Z
					if dx * dx + dz * dz <= radius * radius then
						target = piece
						break
					end
				end
			end
			if target then
				table.insert(target.units, unit)
				for _, p in parts do
					table.insert(target.parts, p)
				end
				target.top = math.max(target.top, hi.Y)
			else
				local piece: Piece = {
					units = { unit },
					parts = parts,
					centre = centre,
					top = hi.Y,
					key = 0,
					start = 0,
					dist = 0,
					state = 0,
					popped = false,
				}
				if isGate then
					hero = piece
				else
					table.insert(pieces, piece)
				end
			end
		end
	end
	return pieces, hero
end

-- key 0 at the gate, 1 at the back middle: the angle round the plot's middle away from the gate, ranked, so the pieces
-- pop on an even beat; pieces at the same angle (a mirrored pair) share one beat.
local function order(pieces: { Piece }, centre: Vector3, toGate: Vector3, tol: number)
	local angle: { [Piece]: number } = {}
	for _, piece in pieces do
		local d = Vector3.new(piece.centre.X - centre.X, 0, piece.centre.Z - centre.Z)
		angle[piece] = if d.Magnitude < 1e-3 then math.pi else math.acos(math.clamp(d.Unit:Dot(toGate), -1, 1))
	end
	table.sort(pieces, function(a: Piece, b: Piece): boolean
		return angle[a] < angle[b]
	end)
	local group: { [Piece]: number } = {}
	local groups, first = 0, -math.huge
	for _, piece in pieces do
		if angle[piece] - first > tol then
			groups += 1
			first = angle[piece]
		end
		group[piece] = groups
	end
	for _, piece in pieces do
		piece.key = if groups > 1 then (group[piece] - 1) / (groups - 1) else 0
	end
end

local function copy(base: { [string]: any }, extra: { [string]: any }): { [string]: any }
	local out = table.clone(base)
	for k, v in extra do
		out[k] = v
	end
	return out
end

local function defaultFx(): any
	-- beside this module in the game (Controllers/FxKit); a test bench passes opts.fx
	local here = if typeof(script) == "Instance" then (script :: Instance).Parent else nil
	local fx = here and here:FindFirstChild("FxKit")
	if fx and fx:IsA("ModuleScript") then
		return (require :: any)(fx)
	end
	error("[FenceBuild] no FxKit: pass opts.fx or install FenceBuild beside FxKit")
end

function FenceBuild.play(a: any, b: any?, c: any?): Handle
	-- two forms: play(opts) and game code's play(plotModel, fence, gate), where the frame is the fence's pivot
	-- (PlotService pivots Level<n> to the plot frame), the level the plot's FenceLevel attribute, and gate the plot's
	-- gate (an Instance hops and slams; a Vector3 only says where the gate stands)
	local opts: { [string]: any } = if typeof(a) == "Instance" then { plot = a, fence = b, gate = c } else a
	local FxKit = opts.fx or defaultFx()
	local C = opts.config or defaultConfig()
	local fence: Instance = opts.fence
	local frame: CFrame = opts.frame or (fence :: any):GetPivot()
	if opts.level == nil and opts.plot then
		opts.level = opts.plot:GetAttribute("FenceLevel")
	end
	local gatePoint: Vector3? = if typeof(opts.gate) == "Vector3" then opts.gate else nil
	local gate: PVInstance? = if typeof(opts.gate) == "Instance" then opts.gate else nil
	local old: Instance? = opts.old
	local alive: (() -> boolean)? = opts.alive
	local B, H, S, R, F, K = C.build, C.hop, C.sizes, C.ring, C.flash, C.column
	local tex = C.textures

	local look = C.levels[opts.level or 2] or C.default
	local main = FxKit.rgb(look.main)
	local hot = FxKit.rgb(C.hot)
	local dustColor = FxKit.rgb(C.dustColor)
	local ink = if look.ink then FxKit.rgb(look.ink) else nil
	local hideProp = C.hideWith or "LocalTransparencyModifier"
	local ground = frame.Position.Y

	-- the pieces, their order and how far each must rise
	local pieces, hero = gather(fence, B.cluster or 2.5)
	local gateHome: CFrame? = if gate then gate:GetPivot() else nil
	local gateAt = if gateHome
		then gateHome.Position
		elseif hero then hero.centre
		elseif gatePoint then gatePoint
		else frame.Position + frame.LookVector * 24
	local toGate = Vector3.new(gateAt.X - frame.Position.X, 0, gateAt.Z - frame.Position.Z)
	toGate = if toGate.Magnitude > 1e-3 then toGate.Unit else Vector3.new(frame.LookVector.X, 0, frame.LookVector.Z).Unit
	order(pieces, frame.Position, toGate, B.groupTol or 0.03)
	local fenceTop = ground + 8
	local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge
	for _, piece in pieces do
		piece.start = B.from + piece.key * B.span
		piece.dist = piece.top - ground + B.below
		fenceTop = math.max(fenceTop, piece.top)
		local p = frame:PointToObjectSpace(piece.centre)
		minX, maxX = math.min(minX, p.X), math.max(maxX, p.X)
		minZ, maxZ = math.min(minZ, p.Z), math.max(maxZ, p.Z)
	end
	if #pieces == 0 then
		minX, maxX, minZ, maxZ = -32, 32, -24, 24
	end
	local fenceH = fenceTop - ground

	-- hiding and placing (the values found are put back at the end)
	local saved: { [BasePart]: number } = {}
	local function hide(parts: { BasePart }, hidden: boolean)
		for _, p in parts do
			if saved[p] == nil then
				saved[p] = (p :: any)[hideProp]
			end
			(p :: any)[hideProp] = if hidden then 1 else saved[p]
		end
	end
	local function place(piece: Piece, dy: number)
		for _, u in piece.units do
			u.inst:PivotTo(u.home + UP * dy)
		end
	end

	local oldUnits: { Unit } = {}
	local oldParts: { BasePart } = {}
	local oldDist = 0
	if old then
		local list: { PVInstance } = {}
		collect(old, list)
		for _, inst in list do
			table.insert(oldUnits, { inst = inst, home = inst:GetPivot() })
		end
		oldParts = shown(old)
		if #oldParts > 0 then
			local _, hi = aabb(oldParts)
			oldDist = hi.Y - ground + B.below
		end
	end

	---------------------------------------------------------------------------------------------------------------
	-- Layers: every emitter is built here, before the clock starts (an emitter must not fire in the frame it is made)
	---------------------------------------------------------------------------------------------------------------
	local folder = FxKit.make("Folder", { Name = "FenceBuild" }, FxKit.Folder())
	local function point(pos: Vector3): Attachment
		return FxKit.make("Attachment", {}, FxKit.anchor(CFrame.new(pos), folder))
	end

	-- matter: cream dust at LightEmission 0; low light influence and Brightness 2 so it reads white on grass in daylight
	local DUST = {
		texture = tex.dust,
		color = dustColor,
		size = { { 0, 0 }, { 0.3, S.dust * 0.75 }, { 1, S.dust } },
		alpha = { { 0, 0.15 }, { 0.6, 0.45 }, { 1, 1 } },
		life = { 0.45, 0.7 },
		speed = { 3, 6 },
		spread = 85,
		drag = 3,
		accel = Vector3.new(0, 1.5, 0),
		rot = { 0, 360 },
		spin = { -40, 40 },
		le = 0,
		li = 0.2,
		bright = 2,
		z = 0.5,
	}
	-- light: the level's colour keeps its hue at LightEmission 0.5 and Brightness 1.3; white-hot only in the core
	local SPARK = {
		texture = tex.spark,
		color = main,
		size = { { 0, 0 }, { 0.2, S.spark }, { 1, 0 } },
		life = { 0.35, 0.6 },
		speed = { 6, 12 },
		spread = 70,
		drag = 4,
		accel = Vector3.new(0, 4, 0),
		rot = { 0, 360 },
		spin = { -120, 120 },
		le = 0.5,
		bright = 1.3,
		z = 1.5,
	}
	local SPARK_HOT = copy(SPARK, { color = hot, size = { { 0, 0 }, { 0.2, S.sparkHot }, { 1, 0 } }, le = 1, bright = 2 })

	-- the pool: one anchor per slot, round robin, so two pieces popping in one frame never share an Attachment
	type Slot = { top: Attachment, base: Attachment, spark: ParticleEmitter, sparkHot: ParticleEmitter, dust: ParticleEmitter }
	local pool: { Slot } = {}
	for i = 1, B.pool do
		local anchor = FxKit.anchor(CFrame.new(frame.Position), folder)
		local top = FxKit.make("Attachment", { Name = "Top" }, anchor)
		local base = FxKit.make("Attachment", { Name = "Base" }, anchor)
		pool[i] = {
			top = top,
			base = base,
			spark = FxKit.emitter(top, SPARK),
			sparkHot = FxKit.emitter(top, SPARK_HOT),
			dust = FxKit.emitter(base, DUST),
		}
	end
	local nextSlot = 0
	local function slot(): Slot
		nextSlot = nextSlot % #pool + 1
		return pool[nextSlot]
	end

	-- the four sides: a thin box on the ground for dust, a tall one for the rising sparkles
	local midX, midZ = (minX + maxX) / 2, (minZ + maxZ) / 2
	local sideBoxes = {
		{ c = Vector3.new(minX, 0, midZ), s = Vector3.new(2, 0, maxZ - minZ + 2) },
		{ c = Vector3.new(maxX, 0, midZ), s = Vector3.new(2, 0, maxZ - minZ + 2) },
		{ c = Vector3.new(midX, 0, maxZ), s = Vector3.new(maxX - minX + 2, 0, 2) },
		{ c = Vector3.new(midX, 0, minZ), s = Vector3.new(maxX - minX + 2, 0, 2) },
	}
	type Side = { dust: ParticleEmitter, spark: ParticleEmitter, sparkHot: ParticleEmitter }
	local sides: { Side } = {}
	local SIDE_SPARK = copy(SPARK, {
		size = { { 0, 0 }, { 0.25, S.sideSpark }, { 1, 0 } },
		life = { 0.8, 1.3 },
		speed = { 6, 14 },
		spread = 12,
		drag = 0.6,
		accel = Vector3.new(0, 3, 0),
		z = 2,
		shape = Enum.ParticleEmitterShape.Box,
	})
	for _, box in sideBoxes do
		local dustHost = FxKit.host(frame * CFrame.new(box.c + Vector3.new(0, 0.4, 0)), Vector3.new(box.s.X, 0.4, box.s.Z), folder)
		local sparkHost = FxKit.host(frame * CFrame.new(box.c + Vector3.new(0, fenceH * 0.5, 0)), Vector3.new(box.s.X, fenceH, box.s.Z), folder)
		table.insert(sides, {
			dust = FxKit.emitter(dustHost, copy(DUST, {
				size = { { 0, 0 }, { 0.3, S.dust }, { 1, S.dust * 1.3 } },
				life = { 0.6, 0.9 },
				speed = { 2, 5 },
				shape = Enum.ParticleEmitterShape.Box,
			})),
			spark = FxKit.emitter(sparkHost, SIDE_SPARK),
			sparkHot = FxKit.emitter(sparkHost, copy(SIDE_SPARK, {
				color = hot,
				size = { { 0, 0 }, { 0.25, S.sideSpark * 0.7 }, { 1, 0 } },
				le = 1,
				bright = 2,
			})),
		})
	end

	-- the gate: a column of needles and one tall glow, dust thrown out along the ground
	local gateBase = Vector3.new(gateAt.X, ground, gateAt.Z)
	local aNeedle = point(gateBase + UP * 1)
	local NEEDLE = {
		texture = tex.spark,
		color = { hot, main },
		size = { { 0, S.needle }, { 1, S.needle * 0.3 } },
		squash = -3,
		life = { 0.35, 0.55 },
		speed = { 60, 90 },
		drag = 2.5,
		spread = 4,
		orient = Enum.ParticleOrientation.VelocityParallel,
		le = 0.6,
		bright = 1.5,
		z = 2,
	}
	local needleMain = FxKit.emitter(aNeedle, NEEDLE)
	local needleHot = FxKit.emitter(aNeedle, copy(NEEDLE, { color = hot, size = { { 0, S.needle * 0.6 }, { 1, 0.2 } }, le = 1, bright = 2.2 }))
	local glow = if K.glow
		then FxKit.emitter(point(gateBase + UP * K.glowUp), {
			texture = tex.glow,
			color = main,
			size = { { 0, K.glowSize * 0.4 }, { 0.15, K.glowSize }, { 1, K.glowSize * 0.8 } },
			squash = K.glowSquash,
			alpha = { { 0, 0.35 }, { 0.3, 0.5 }, { 1, 1 } },
			life = { 0.5, 0.5 },
			le = 1,
			bright = 0.9,
			z = 1,
		})
		else nil
	local gateDust = FxKit.emitter(point(gateBase + UP * 0.6), copy(DUST, {
		size = { { 0, 0 }, { 0.3, S.gateDust * 0.75 }, { 1, S.gateDust } },
		life = { 0.6, 0.9 },
		speed = { 22, 32 },
		spread = 88,
		z = 1,
	}))

	-- the ground ring: flat cards of our ring drawings, ONE particle per layer, Size = 1.25 x the radius
	local function ringSize(scale: number): { { number } }
		local keys = {}
		for _, p in { 0, 0.08, 0.18, 0.3, 0.45, 0.65, 1 } do
			table.insert(keys, { p, scale * 1.25 * (R.r0 + (R.r1 - R.r0) * FxKit.easeOut(p)) })
		end
		return keys
	end
	local aRing = point(frame.Position + UP * R.lift)
	local FLAT = {
		life = { R.seconds, R.seconds },
		speed = { 0.01, 0.01 },
		orient = Enum.ParticleOrientation.VelocityPerpendicular,
	}
	local ring: { ParticleEmitter } = {}
	-- the light pool: one flat soft glow over the paddock for the hit's first moment (additive, short: a wide glow left
	-- alive tints a daylight floor)
	local P = C.pool
	local lightPool = if P
		then FxKit.emitter(aRing, copy(FLAT, {
			texture = tex.glow,
			color = { hot, main },
			size = { { 0, P.size * 0.7 }, { 0.2, P.size }, { 1, P.size * 1.1 } },
			alpha = { { 0, 0.15 }, { 0.3, 0.45 }, { 1, 1 } },
			life = { P.seconds, P.seconds },
			le = 1,
			bright = 1,
			z = 0.01,
		}))
		else nil
	if ink then
		table.insert(ring, FxKit.emitter(aRing, copy(FLAT, {
			texture = tex.ringShock,
			color = ink,
			size = ringSize(1.04),
			alpha = { { 0, 0.2 }, { 0.4, 0.35 }, { 1, 1 } },
			le = 0,
		})))
	end
	table.insert(ring, FxKit.emitter(aRing, copy(FLAT, {
		texture = tex.ringShock,
		color = main,
		size = ringSize(1),
		alpha = { { 0, 0 }, { 0.45, 0 }, { 1, 1 } },
		le = 0.45,
		bright = 1.3,
		z = 0.02,
	})))
	table.insert(ring, FxKit.emitter(aRing, copy(FLAT, {
		texture = tex.ringGlow,
		color = main,
		size = ringSize(1),
		alpha = { { 0, 0.15 }, { 0.45, 0.25 }, { 1, 1 } },
		le = 0.45,
		bright = 1.3,
		z = 0.03,
	})))
	table.insert(ring, FxKit.emitter(aRing, copy(FLAT, {
		texture = tex.ringGlow,
		color = hot,
		size = ringSize(1),
		alpha = { { 0, 0.45 }, { 0.3, 0.6 }, { 1, 1 } },
		le = 0.7,
		bright = 1.5,
		z = 0.04,
	})))

	-- textures load while the anticipation plays (not a timer: nothing waits on it)
	local emitters = {}
	for _, d in folder:GetDescendants() do
		if d:IsA("ParticleEmitter") then
			table.insert(emitters, d)
		end
	end
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync(emitters)
		end)
	end)

	---------------------------------------------------------------------------------------------------------------
	-- The clock
	---------------------------------------------------------------------------------------------------------------
	for _, piece in pieces do
		place(piece, -piece.dist)
		hide(piece.parts, true)
	end
	if hero then
		hide(hero.parts, true)
	end

	local t = 0
	local finished = false
	local dusted, oldGone, shivered, hopped, hit = false, old == nil, false, false, false
	local highlights: { Highlight } = {}
	local hlFrom = -1

	local function finish(stopped: boolean)
		if finished then
			return
		end
		finished = true
		for _, piece in pieces do
			place(piece, 0)
			hide(piece.parts, false)
		end
		if hero then
			place(hero, 0)
			hide(hero.parts, false)
		end
		if gate and gateHome then
			gate:PivotTo(gateHome)
		end
		for _, u in oldUnits do
			u.inst:PivotTo(u.home)
		end
		hide(oldParts, true)
		folder:Destroy()
		if opts.onDone then
			task.spawn(opts.onDone, stopped)
		end
	end

	FxKit.animate(function(dt: number): boolean
		if finished then
			return false
		end
		if (alive and not alive()) or fence.Parent == nil then
			finish(true)
			return false
		end
		t += dt

		-- beat 1: anticipation
		if not dusted and t >= C.dust.at then
			dusted = true
			for _, side in sides do
				side.dust:Emit(C.dust.perSide)
			end
		end
		if not oldGone then
			local u = math.clamp((t - C.sink.from) / C.sink.seconds, 0, 1)
			for _, unit in oldUnits do
				unit.inst:PivotTo(unit.home - UP * (oldDist * u * u))
			end
			if u >= 1 then
				oldGone = true
				hide(oldParts, true)
			end
		end
		if gate and gateHome and not shivered then
			local W = C.shiver
			if t >= W.to then
				shivered = true
				gate:PivotTo(gateHome)
			elseif t >= W.from then
				local u = (t - W.from) / (W.to - W.from)
				local dx = W.amp * math.sin(math.pi * u) * math.sin(2 * math.pi * W.hz * (t - W.from))
				gate:PivotTo(gateHome * CFrame.new(dx, 0, 0))
			end
		end

		-- beat 2: the build
		for index, piece in pieces do
			if piece.state < 2 and t >= piece.start then
				local u = math.clamp((t - piece.start) / B.rise, 0, 1)
				if piece.state == 0 then
					piece.state = 1
					hide(piece.parts, false)
					local s = slot()
					s.base.WorldPosition = Vector3.new(piece.centre.X, ground + 0.3, piece.centre.Z)
					s.dust:Emit(B.dust)
				end
				place(piece, -piece.dist * (1 - FxKit.easeBack(u)))
				if not piece.popped and u >= B.popAt then
					piece.popped = true
					local s = slot()
					local at = Vector3.new(piece.centre.X, piece.top + 0.3, piece.centre.Z)
					s.top.WorldPosition = at
					s.spark:Emit(math.ceil(B.sparks / 2))
					s.sparkHot:Emit(math.floor(B.sparks / 2))
					if opts.onPop then
						task.spawn(opts.onPop, index, at)
					end
				end
				if u >= 1 then
					piece.state = 2
					place(piece, 0)
				end
			end
		end

		-- beat 3: the gate (the fence's own gate drops from above; else the plot's gate hops and slams)
		if hero and hero.state < 2 and t >= H.up then
			if hero.state == 0 then
				hero.state = 1
				hide(hero.parts, false)
			end
			local u = math.clamp((t - H.up) / (H.hit - H.up), 0, 1)
			place(hero, C.heroDrop * (1 - u * u))
			if u >= 1 then
				hero.state = 2
			end
		elseif not hero and gate and gateHome and not hopped and t >= H.up then
			if t >= H.hit then
				hopped = true
				gate:PivotTo(gateHome)
			elseif t >= H.top then
				local u = (t - H.top) / (H.hit - H.top)
				gate:PivotTo(gateHome + UP * (H.height * (1 - u * u)))
			else
				gate:PivotTo(gateHome + UP * (H.height * FxKit.easeOut((t - H.up) / (H.top - H.up))))
			end
		end

		-- the hit
		if not hit and t >= H.hit then
			hit = true
			for _, target in { fence, gate } do
				if target then
					table.insert(highlights, FxKit.make("Highlight", {
						Adornee = target,
						FillColor = hot,
						OutlineColor = main,
						FillTransparency = F.fill,
						OutlineTransparency = F.outline,
						DepthMode = Enum.HighlightDepthMode.Occluded,
					}, folder))
				end
			end
			hlFrom = t
			local hotNeedles = math.floor(K.needles * 0.3)
			needleMain:Emit(K.needles - hotNeedles)
			needleHot:Emit(hotNeedles)
			if glow then
				glow:Emit(1)
			end
			for _, layer in ring do
				layer:Emit(1)
			end
			if lightPool then
				lightPool:Emit(1)
			end
			for _, side in sides do
				side.spark:Emit(math.ceil(C.sparkle.perSide / 2))
				side.sparkHot:Emit(math.floor(C.sparkle.perSide / 2))
			end
			gateDust:Emit(C.gateDust)
			if opts.onHit then
				task.spawn(opts.onHit)
			end
		end
		if hlFrom >= 0 then
			local u = math.clamp((t - hlFrom) / F.seconds, 0, 1)
			for _, h in highlights do
				h.FillTransparency = F.fill + (1 - F.fill) * u
				h.OutlineTransparency = F.outline + (1 - F.outline) * u
			end
			if u >= 1 then
				for _, h in highlights do
					h:Destroy()
				end
				table.clear(highlights)
				hlFrom = -1
			end
		end

		-- beat 4: settle
		if t >= C.done then
			finish(false)
			return false
		end
		return true
	end)

	return {
		stop = function()
			finish(true)
		end,
		done = function(): boolean
			return finished
		end,
	}
end

return FenceBuild
